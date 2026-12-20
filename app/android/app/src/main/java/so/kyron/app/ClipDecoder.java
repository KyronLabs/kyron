package so.kyron.app;

import android.media.AudioFormat;
import android.media.MediaCodec;
import android.media.MediaDataSource;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.os.SystemClock;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.nio.ShortBuffer;
import java.util.concurrent.Callable;

/** Decode one bounded, in-memory recording on the vinyl worker. No network or file access. */
final class ClipDecoder {
    static short[] decode(byte[] input, Callable<Boolean> cancelled) throws Exception {
        if (input.length == 0 || input.length > 8 * 1024 * 1024) throw new IOException();
        MediaExtractor extractor = new MediaExtractor();
        try {
            extractor.setDataSource(new MediaDataSource() {
                @Override public long getSize() { return input.length; }
                @Override public int readAt(long offset, byte[] buffer, int start, int count) {
                    if (offset < 0 || offset >= input.length) return -1;
                    int n = Math.min(count, input.length - (int)offset);
                    System.arraycopy(input, (int)offset, buffer, start, n);
                    return n;
                }
                @Override public void close() {}
            });
            if (extractor.getTrackCount() != 1) throw new IOException();
            MediaFormat format = extractor.getTrackFormat(0);
            String mime = format.getString(MediaFormat.KEY_MIME);
            if (!("audio/vorbis".equals(mime) || "audio/mpeg".equals(mime)
                    || "audio/opus".equals(mime) || "audio/flac".equals(mime))) throw new IOException();
            extractor.selectTrack(0);
            MediaCodec codec = MediaCodec.createDecoderByType(mime);
            try {
                codec.configure(format, null, null, 0);
                codec.start();
                return read(extractor, codec, cancelled);
            } finally {
                codec.release();
            }
        } finally {
            extractor.release();
        }
    }

    private static short[] read(MediaExtractor extractor, MediaCodec codec,
                                Callable<Boolean> cancelled) throws Exception {
        short[] pcm = new short[2 * VinylTransport.LENGTH];
        long deadline = SystemClock.elapsedRealtime() + 15000;
        MediaCodec.BufferInfo info = new MediaCodec.BufferInfo();
        boolean sentEnd = false;
        int written = 0;
        long phase = 0, sum = 0;
        int samples = 0;
        while (written < pcm.length) {
            if (cancelled.call() || SystemClock.elapsedRealtime() > deadline) throw new IOException();
            if (!sentEnd) {
                int index = codec.dequeueInputBuffer(2000);
                if (index >= 0) {
                    ByteBuffer buffer = codec.getInputBuffer(index);
                    if (buffer == null) throw new IOException();
                    int size = extractor.readSampleData(buffer, 0);
                    sentEnd = size < 0;
                    codec.queueInputBuffer(index, 0, Math.max(size, 0),
                            sentEnd ? 0 : extractor.getSampleTime(),
                            sentEnd ? MediaCodec.BUFFER_FLAG_END_OF_STREAM : 0);
                    if (!sentEnd) extractor.advance();
                }
            }
            int index = codec.dequeueOutputBuffer(info, 2000);
            if (index < 0) continue;
            try {
                if (info.size > 0) {
                    MediaFormat fmt = codec.getOutputFormat(index);
                    int channels = fmt.getInteger(MediaFormat.KEY_CHANNEL_COUNT);
                    int rate = fmt.getInteger(MediaFormat.KEY_SAMPLE_RATE);
                    if (channels < 1 || channels > 2 || rate < 8000 || rate > 192000 ||
                        (fmt.containsKey("pcm-encoding") &&
                         fmt.getInteger("pcm-encoding") != AudioFormat.ENCODING_PCM_16BIT))
                        throw new IOException();
                    ByteBuffer bytes = codec.getOutputBuffer(index);
                    if (bytes == null) throw new IOException();
                    bytes.position(info.offset);
                    bytes.limit(info.offset + info.size);
                    ShortBuffer frames = bytes.order(ByteOrder.nativeOrder()).asShortBuffer();
                    while (frames.remaining() >= channels && written < pcm.length) {
                        for (int c = 0; c < channels; c++) sum += frames.get();
                        samples += channels;
                        phase += VinylTransport.RATE;
                        if (phase >= rate) {
                            short mono = (short)(sum / samples);
                            while (phase >= rate && written < pcm.length) {
                                pcm[written++] = mono;
                                phase -= rate;
                            }
                            sum = samples = 0;
                        }
                    }
                }
            } finally {
                codec.releaseOutputBuffer(index, false);
            }
            if ((info.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) break;
        }
        if (written < VinylTransport.LENGTH) throw new IOException();
        return pcm;
    }
}

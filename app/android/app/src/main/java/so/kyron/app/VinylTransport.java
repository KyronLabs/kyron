package so.kyron.app;

// Single-owner PCM transport. The mixer thread consumes the latest gesture
// position every 10 ms. Scratch speed and direction come from sample travel.
final class VinylTransport {
    static final int RATE = 24000;
    static final int LENGTH = RATE * 30;
    private final short[] pcm;
    private int start, cursor, target;
    private boolean running, touching;

    VinylTransport(short[] pcm) {
        if (pcm.length < LENGTH) throw new IllegalArgumentException("Short recording");
        this.pcm = pcm;
    }

    synchronized void select(int seconds) {
        start = Math.min(pcm.length - LENGTH, Math.max(0, seconds) * RATE);
        cursor = target = 0;
        running = touching = false;
    }

    synchronized void play(boolean value) {
        running = value;
        touching = false;
    }

    synchronized void seek(int sample) {
        touching = true;
        target = Math.max(0, Math.min(LENGTH - 1, sample));
    }

    synchronized void release() {
        if (touching) cursor = target;
        touching = false;
    }

    synchronized boolean active() { return running || touching; }
    synchronized int position() { return cursor; }
    synchronized boolean playing() { return running; }

    synchronized void render(short[] out) {
        int delta = touching ? target - cursor : running ? out.length : 0;
        int limit = 6 * out.length;
        delta = Math.max(-limit, Math.min(limit, delta));
        for (int i = 0; i < out.length; i++) {
            int index = cursor + delta * i / out.length;
            out[i] = delta == 0 || index >= LENGTH ? 0 : pcm[start + index];
        }
        cursor += delta;
        if (cursor >= LENGTH) select(start / RATE);
    }

    // Original instrumental fixtures. No catalogue calls or third-party samples.
    static short[] demo(int song) {
        short[] data = new short[45 * RATE];
        int[] notes = song == 0 ? new int[]{57,64,68,71,64,61,59,64}
                : new int[]{60,67,63,70,65,60,58,55};
        for (int i = 0; i < data.length; i++) {
            double time = i / (double) RATE;
            double beat = time * (song == 0 ? 3.2 : 4.0);
            int step = (int) beat;
            double t = beat - step;
            double phase = 2 * Math.PI * time * 440 *
                    Math.pow(2, (notes[step % notes.length] - 69) / 12.0);
            double bell = (Math.sin(phase) + .3 * Math.sin(2 * phase)) *
                    Math.sin(Math.PI * t) * Math.exp(-2 * t);
            double kick = step % 2 == 0 ? Math.sin(110 * t - 40 * t * t) * Math.exp(-9 * t) : 0;
            data[i] = (short) (14000 * bell + 8500 * kick);
        }
        return data;
    }
}

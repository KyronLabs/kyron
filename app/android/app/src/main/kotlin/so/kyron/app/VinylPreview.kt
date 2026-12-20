package so.kyron.app

import android.content.Context
import android.media.AudioManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

@Suppress("DEPRECATION")
internal class VinylPreview(context: Context, messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "so.kyron.app/vinyl")
    @Volatile private var current: VinylTransport? = null
    @Volatile private var generation = 0
    @Volatile private var failed = false

    @Volatile private var worker: Thread? = null
    private fun wake() = java.util.concurrent.locks.LockSupport.unpark(worker)

    private val manager = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private var foreground = true
    private var focused = false
    private val listener = AudioManager.OnAudioFocusChangeListener { change ->
        if (change < 0) silence()
    }

    private fun focus(): Boolean {
        if (!foreground) return false
        if (!focused) {
            focused = manager.requestAudioFocus(listener, AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        }
        return focused
    }

    private fun silence() {
        current?.play(false)
        if (focused) {
            focused = false
            manager.abandonAudioFocus(listener)
        }
    }

    init {
        channel.setMethodCallHandler { call, result ->
            val n = (call.arguments as? Number)?.toInt() ?: 0
            when (call.method) {
                "load" -> load(n)
                "remote" -> load(-1, call.arguments as ByteArray)
                "encoded" -> load(-1, call.arguments as ByteArray, true)
                "offset" -> current?.select(n)
                "play" -> if (n == 1 && focus()) current?.play(true) else silence()
                "jump" -> current?.jump(n)
                "scratch" -> if (focus()) {
                    val motion = call.arguments as List<*>
                    current?.scratch((motion[0] as Number).toInt(), (motion[1] as Number).toInt())
                }
                "release" -> current?.release()
                "close" -> stop()
                "state" -> {
                    val player = current
                    if (focused && player?.active() != true) silence()
                    result.success(listOf(player?.position() ?: 0, player?.playing() == true, player != null, failed))
                    return@setMethodCallHandler
                }
                else -> {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
            }
            wake()
            result.success(null)
        }
    }

    fun resume() { foreground = true }
    fun pause() {
        foreground = false
        silence()
    }
    @Synchronized fun stop() {
        silence()
        generation++
        wake()
        worker = null
        current = null
        failed = false
    }

    private val assets = context.assets

    private fun samples(song: Int): ShortArray {
        if (song == 1) return VinylTransport.demo(song)
        val seconds = when (song) {
            0 -> 45
            2 -> 205
            3 -> 125
            4 -> 42
            else -> error("Unknown recording")
        }
        val data = if (song == 0) VinylTransport.demo(0) else ShortArray(seconds * VinylTransport.RATE)
        val bytes = ByteArray(8192)
        val block = java.nio.ByteBuffer.wrap(bytes).order(java.nio.ByteOrder.LITTLE_ENDIAN).asShortBuffer()
        java.io.DataInputStream(assets.open("kyron_music/$song.pcm")).use { input ->
            var pos = 0
            while (pos < data.size) {
                val count = minOf(block.capacity(), data.size - pos)
                input.readFully(bytes, 0, count * 2)
                block.rewind()
                if (song == 0) {
                    for (i in pos until pos + count) {
                        data[i] = (data[i] + block.get()).coerceIn(-32768, 32767).toShort()
                    }
                } else block.get(data, pos, count)
                pos += count
            }
        }
        return data
    }

    private fun load(song: Int, pcm: ByteArray? = null, encoded: Boolean = false) {
        stop()
        val id = generation
        thread(name = "VinylPreview") {
            var track: AudioTrack? = null
            try {
                val transport = VinylTransport(if (pcm == null) samples(song) else if (encoded) {
                    ClipDecoder.decode(pcm) { id != generation }
                } else {
                    require(pcm.size == 60 * VinylTransport.RATE * 2)
                    val data = ShortArray(pcm.size / 2)
                    java.nio.ByteBuffer.wrap(pcm).order(java.nio.ByteOrder.LITTLE_ENDIAN)
                        .asShortBuffer().get(data)
                    data
                })
                if (id != generation) return@thread
                val rate = VinylTransport.RATE
                val mask = AudioFormat.CHANNEL_OUT_MONO
                val encoding = AudioFormat.ENCODING_PCM_16BIT
                val output = AudioTrack.Builder()
                    .setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_MEDIA).build())
                    .setAudioFormat(AudioFormat.Builder().setSampleRate(rate)
                        .setEncoding(encoding).setChannelMask(mask).build())
                    .setBufferSizeInBytes(maxOf(1920, AudioTrack.getMinBufferSize(rate, mask, encoding)))
                    .build()
                track = output
                val block = ShortArray(rate / 100)
                synchronized(this@VinylPreview) {
                    if (id != generation) return@thread
                    worker = Thread.currentThread()
                    current = transport
                }
                while (id == generation) {
                    if (!transport.active()) {
                        if (output.playState == AudioTrack.PLAYSTATE_PLAYING) {
                            output.pause()
                            output.flush()
                        }
                        java.util.concurrent.locks.LockSupport.park()
                        continue
                    }
                    if (output.playState != AudioTrack.PLAYSTATE_PLAYING) output.play()
                    transport.render(block)
                    check(output.write(block, 0, block.size) == block.size)
                }
            } catch (_: Exception) {
                synchronized(this@VinylPreview) {
                    if (id == generation) {
                        current = null
                        failed = true
                    }
                }
            } finally {
                track?.release()
            }
        }
    }
}

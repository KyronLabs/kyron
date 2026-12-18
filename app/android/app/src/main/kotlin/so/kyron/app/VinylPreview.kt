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
                "offset" -> current?.select(n)
                "play" -> if (n == 1 && focus()) current?.play(true) else silence()
                "seek" -> if (focus()) current?.seek(n)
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
        current = null
        failed = false
    }

    private fun load(song: Int) {
        stop()
        val id = generation
        thread(name = "VinylPreview") {
            var track: AudioTrack? = null
            try {
                val transport = VinylTransport(VinylTransport.demo(song))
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
                    current = transport
                }
                while (id == generation) {
                    if (!transport.active()) {
                        if (output.playState == AudioTrack.PLAYSTATE_PLAYING) {
                            output.pause()
                            output.flush()
                        }
                        Thread.sleep(12)
                        continue
                    }
                    if (output.playState != AudioTrack.PLAYSTATE_PLAYING) output.play()
                    transport.render(block)
                    check(output.write(block, 0, block.size) == block.size)
                }
            } catch (_: RuntimeException) {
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

package so.kyron.app

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

internal class VinylPreview(messenger: BinaryMessenger) {
    private val channel = MethodChannel(messenger, "so.kyron.app/vinyl")
    @Volatile private var current: VinylTransport? = null
    @Volatile private var generation = 0
    @Volatile private var failed = false

    init {
        channel.setMethodCallHandler { call, result ->
            val n = (call.arguments as? Number)?.toInt() ?: 0
            when (call.method) {
                "load" -> load(n)
                "offset" -> current?.select(n)
                "play" -> current?.play(n == 1)
                "seek" -> current?.seek(n)
                "release" -> current?.release()
                "close" -> stop()
                "state" -> {
                    val player = current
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

    fun pause() { current?.play(false) }
    @Synchronized fun stop() {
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

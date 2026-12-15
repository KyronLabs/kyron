package so.kyron.app

import com.google.mlkit.common.model.DownloadConditions
import com.google.mlkit.nl.languageid.LanguageIdentification
import com.google.mlkit.nl.translate.TranslateLanguage
import com.google.mlkit.nl.translate.Translation
import com.google.mlkit.nl.translate.TranslatorOptions
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

internal object PostTranslator {
    fun register(messenger: BinaryMessenger) {
        MethodChannel(messenger, "so.kyron.app/translation").setMethodCallHandler { call, result ->
            val text = call.argument<String>("text")
            val target = call.argument<String>("target")?.let { TranslateLanguage.fromLanguageTag(it) }
            if (call.method != "translate" || text.isNullOrBlank() || target == null) {
                result.success(null)
                return@setMethodCallHandler
            }
            val detector = LanguageIdentification.getClient()
            detector.identifyLanguage(text).addOnCompleteListener { detection ->
                detector.close()
                val source = if (detection.isSuccessful) {
                    TranslateLanguage.fromLanguageTag(detection.result)
                } else null
                when (source) {
                    null -> result.success(null)
                    target -> result.success("")
                    else -> {
                        val options = TranslatorOptions.Builder()
                            .setSourceLanguage(source)
                            .setTargetLanguage(target)
                            .build()
                        val translator = Translation.getClient(options)
                        val wifi = DownloadConditions.Builder().requireWifi().build()
                        translator.downloadModelIfNeeded(wifi)
                            .onSuccessTask { translator.translate(text) }
                            .addOnCompleteListener { task ->
                                translator.close()
                                result.success(if (task.isSuccessful) task.result else null)
                            }
                    }
                }
            }
        }
    }
}

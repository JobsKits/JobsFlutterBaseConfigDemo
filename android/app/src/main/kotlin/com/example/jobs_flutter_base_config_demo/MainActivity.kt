package com.example.jobs_flutter_base_config_demo

import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var nativeCallChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        nativeCallChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.jobs.demo/flutter_calls_native",
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                if (call.method != "processText") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val arguments = call.arguments as? Map<*, *>
                val implementation = arguments?.get("implementation")
                val text = arguments?.get("text") as? String
                if (text == null || text.toByteArray(Charsets.UTF_8).size > 4096) {
                    result.error("invalid_arguments", null, null)
                    return@setMethodCallHandler
                }

                when (implementation) {
                    "kotlin" -> result.success(processTextWithKotlin(text))
                    "java" -> result.success(JobsNativeTextJava.process(text))
                    else -> result.error("invalid_arguments", null, null)
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        nativeCallChannel?.setMethodCallHandler(null)
        nativeCallChannel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    private fun processTextWithKotlin(text: String): Map<String, Any> = mapOf(
        "language" to "Kotlin",
        "system" to "Android ${Build.VERSION.RELEASE}",
        "uppercase" to text.uppercase(Locale.ROOT),
        "utf8Bytes" to text.toByteArray(Charsets.UTF_8).size,
    )
}

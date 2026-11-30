package com.bahlaq.kalma_wa_bas

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channelName = "kalma/secure_screen"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecure" -> {
                        val enabled = call.arguments as? Boolean ?: false
                        if (enabled) {
                            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        } else {
                            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Stop OEM gallery apps from indexing any app-private media folders.
        writeNoMediaMarkers()
    }

    private fun writeNoMediaMarkers() {
        val roots = mutableListOf<File>()
        cacheDir?.let { roots.add(it) }
        filesDir?.let { roots.add(it) }
        externalCacheDir?.let { roots.add(it) }
        getExternalFilesDir(null)?.let { roots.add(it) }
        getExternalFilesDir(android.os.Environment.DIRECTORY_PICTURES)?.let { roots.add(it) }
        getExternalFilesDir(android.os.Environment.DIRECTORY_DCIM)?.let { roots.add(it) }

        for (root in roots) {
            try {
                if (!root.exists()) root.mkdirs()
                val marker = File(root, ".nomedia")
                if (!marker.exists()) {
                    marker.writeText("")
                }
            } catch (_: Exception) {
                // Best-effort only.
            }
        }
    }
}

package com.hihu.hihu_lomba

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
// Channel "hihu/icon" membaca dan mengganti ikon app (AppIcon.kt).
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hihu/widget").setMethodCallHandler { call, result ->
            if (call.method == "refresh") {
                TugasWidget.refreshAll(applicationContext)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hihu/icon").setMethodCallHandler { call, result ->
            when (call.method) {
                "current" -> result.success(AppIcon.current(applicationContext))
                "set" -> {
                    val key = call.argument<String>("key")
                    if (key == null || key !in AppIcon.KEYS) {
                        result.error("ikon", "Ikon tidak dikenal", null)
                    } else {
                        try {
                            AppIcon.set(applicationContext, key)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ikon", e.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}

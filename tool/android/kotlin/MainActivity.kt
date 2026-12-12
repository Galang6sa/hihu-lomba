package com.hihu.hihu_lomba

import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
// Channel "hihu/icon" membaca dan mengganti ikon app (AppIcon.kt).
// Channel "hihu/kalender" menulis jadwal ke kalender HP (KalenderHp.kt).
class MainActivity : FlutterActivity() {
    private var pendingCalendarPermission: MethodChannel.Result? = null
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "hihu/widget").setMethodCallHandler { call, result ->
            if (call.method == "refresh") {
                TugasWidget.refreshAll(applicationContext)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/icon").setMethodCallHandler { call, result ->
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
        MethodChannel(messenger, "hihu/kalender").setMethodCallHandler { call, result ->
            when (call.method) {
                "izin" -> {
                    if (KalenderHp.granted(this)) {
                        result.success(true)
                    } else if (pendingCalendarPermission != null) {
                        result.error("kalender", "Permintaan izin sedang berjalan", null)
                    } else {
                        pendingCalendarPermission = result
                        requestPermissions(KalenderHp.PERMISSIONS, CALENDAR_REQUEST)
                    }
                }
                "daftar" -> background(result) { KalenderHp.calendars(applicationContext) }
                "tambah" -> {
                    val calendarId = (call.argument<Number>("kalender"))?.toLong()
                    val events = call.argument<List<Map<String, Any?>>>("acara")
                    if (calendarId == null || events == null) {
                        result.error("kalender", "Data acara tidak lengkap", null)
                    } else {
                        background(result) { KalenderHp.add(applicationContext, calendarId, events) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    // Akses kalender di luar UI thread; hasilnya dikirim balik di UI thread.
    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("izin", "Izin kalender belum diberikan", null) }
            } catch (e: Exception) {
                main.post { result.error("kalender", e.message, null) }
            }
        }.start()
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == CALENDAR_REQUEST) {
            val ok = grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            pendingCalendarPermission?.success(ok)
            pendingCalendarPermission = null
        }
    }

    companion object {
        private const val CALENDAR_REQUEST = 4711
    }
}

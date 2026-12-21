package com.hihu.hihu_lomba

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.MediaStore
import androidx.core.content.FileProvider
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
// Channel "hihu/icon" membaca dan mengganti ikon app (AppIcon.kt).
// Channel "hihu/kalender" menulis jadwal ke kalender HP (KalenderHp.kt).
// Channel "hihu/kamera" memotret lewat app kamera bawaan (tanpa izin kamera).
// Channel "hihu/pdf" merender halaman PDF untuk pratinjau (Berkas.kt).
// Channel "hihu/foto" memilih foto dari galeri atau app lain (Foto.kt).
// Channel "hihu/sistem" membaca setelan HP untuk layar Cek notifikasi.
class MainActivity : FlutterActivity() {
    private var pendingCalendarPermission: MethodChannel.Result? = null
    private var pendingPhoto: MethodChannel.Result? = null
    private var photoFile: File? = null
    private var pendingPick: MethodChannel.Result? = null
    private var pickMax = 20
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
        MethodChannel(messenger, "hihu/kamera").setMethodCallHandler { call, result ->
            if (call.method != "ambil") {
                result.notImplemented()
            } else if (pendingPhoto != null) {
                result.error("kamera", "Kamera sedang terbuka", null)
            } else {
                try {
                    val dir = File(cacheDir, "kamera").apply { mkdirs() }
                    val file = File(dir, "foto-${System.currentTimeMillis()}.jpg")
                    val uri = FileProvider.getUriForFile(this, "$packageName.hihu_kamera", file)
                    val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                        .putExtra(MediaStore.EXTRA_OUTPUT, uri)
                        .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    photoFile = file
                    pendingPhoto = result
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, CAMERA_REQUEST)
                } catch (e: Exception) {
                    pendingPhoto = null
                    photoFile = null
                    result.error("kamera", "Tidak ada app kamera yang bisa dipakai", null)
                }
            }
        }
        MethodChannel(messenger, "hihu/foto").setMethodCallHandler { call, result ->
            val max = call.argument<Number>("maks")?.toInt() ?: 20
            val intent = when (call.method) {
                "galeri" -> Foto.galeriIntent(max)
                "appLain" -> Foto.appLainIntent(max)
                else -> null
            }
            if (intent == null) {
                result.notImplemented()
            } else if (pendingPick != null) {
                result.error("foto", "Pemilih foto sedang terbuka", null)
            } else {
                try {
                    pendingPick = result
                    pickMax = max
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, PHOTO_REQUEST)
                } catch (e: Exception) {
                    pendingPick = null
                    result.error("foto", "Tidak ada app untuk memilih foto", null)
                }
            }
        }
        MethodChannel(messenger, "hihu/sistem").setMethodCallHandler { call, result ->
            if (call.method == "baterai") {
                // true = app ini dikecualikan dari penghemat baterai (pengingat tidak ditunda).
                val power = getSystemService(Context.POWER_SERVICE) as PowerManager
                result.success(if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) power.isIgnoringBatteryOptimizations(packageName) else true)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/pdf").setMethodCallHandler { call, result ->
            val path = call.argument<String>("path")
            if (path == null) {
                result.error("pdf", "Berkas tidak ditemukan", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "jumlah" -> background(result, "pdf") { PdfHalaman.count(path) }
                "halaman" -> {
                    val index = call.argument<Number>("index")?.toInt() ?: 0
                    val width = call.argument<Number>("width")?.toInt() ?: 1200
                    background(result, "pdf") { PdfHalaman.render(path, index, width) }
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

    // Kerja berat di luar UI thread; hasilnya dikirim balik di UI thread.
    private fun background(result: MethodChannel.Result, code: String = "kalender", work: () -> Any?) {
        Thread {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("izin", "Izin kalender belum diberikan", null) }
            } catch (e: Exception) {
                main.post { result.error(code, if (code == "pdf") "PDF tidak bisa dibaca" else e.message, null) }
            }
        }.start()
    }

    @Deprecated("Dipakai untuk hasil kamera dan pemilih foto")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PHOTO_REQUEST) {
            val picked = pendingPick ?: return
            pendingPick = null
            if (resultCode != Activity.RESULT_OK) {
                picked.success(emptyList<Map<String, String>>())
                return
            }
            val uris = Foto.uris(data)
            val max = pickMax
            Thread {
                try {
                    val files = Foto.copy(applicationContext, uris, max)
                    main.post { picked.success(files) }
                } catch (e: Exception) {
                    main.post { picked.error("foto", "Foto tidak bisa dibaca", null) }
                }
            }.start()
            return
        }
        if (requestCode != CAMERA_REQUEST) return
        val result = pendingPhoto
        val file = photoFile
        pendingPhoto = null
        photoFile = null
        if (result == null) return
        if (resultCode == Activity.RESULT_OK && file != null && file.exists() && file.length() > 0) {
            result.success(file.absolutePath)
        } else {
            file?.delete()
            result.success(null)
        }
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
        private const val CAMERA_REQUEST = 4712
        private const val PHOTO_REQUEST = 4713
    }
}

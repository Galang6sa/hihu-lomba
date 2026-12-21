package com.hihu.hihu_lomba

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.OpenableColumns
import java.io.File

// Memilih foto untuk diunggah (channel "hihu/foto" di MainActivity).
// "galeri": Photo Picker bawaan Android 13+ (tanpa izin penyimpanan); HP yang
//           lebih lama memakai pemilih gambar sistem.
// "appLain": daftar app yang bisa memberi gambar (Google Photos, Galeri, Files).
// Hasilnya disalin ke cache app supaya Flutter bisa membacanya sebagai file biasa.
object Foto {
    fun galeriIntent(max: Int): Intent {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val intent = Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
            val limit = minOf(max, MediaStore.getPickImagesMaxLimit())
            if (limit > 1) intent.putExtra(MediaStore.EXTRA_PICK_IMAGES_MAX, limit)
            return intent
        }
        return contentIntent(max)
    }

    fun appLainIntent(max: Int): Intent = Intent.createChooser(contentIntent(max), "Ambil foto dari")

    private fun contentIntent(max: Int): Intent =
        Intent(Intent.ACTION_GET_CONTENT)
            .setType("image/*")
            .addCategory(Intent.CATEGORY_OPENABLE)
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, max > 1)

    fun uris(data: Intent?): List<Uri> {
        if (data == null) return emptyList()
        val clip = data.clipData
        if (clip != null) return (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        val single = data.data ?: return emptyList()
        return listOf(single)
    }

    fun copy(context: Context, uris: List<Uri>, max: Int): List<Map<String, String>> {
        val dir = File(context.cacheDir, "foto").apply { mkdirs() }
        val out = mutableListOf<Map<String, String>>()
        val stamp = System.currentTimeMillis()
        for ((i, uri) in uris.take(max).withIndex()) {
            val name = displayName(context, uri) ?: "foto-$stamp-$i.jpg"
            val file = File(dir, "$stamp-$i-${name.replace('/', '_')}")
            val input = context.contentResolver.openInputStream(uri) ?: continue
            input.use { src -> file.outputStream().use { dst -> src.copyTo(dst) } }
            if (file.length() > 0) out.add(mapOf("path" to file.absolutePath, "nama" to name))
        }
        return out
    }

    private fun displayName(context: Context, uri: Uri): String? =
        try {
            context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0) else null
            }
        } catch (e: Exception) {
            null
        }
}

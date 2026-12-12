package com.hihu.hihu_lomba

import android.graphics.Bitmap
import android.graphics.Color
import android.graphics.pdf.PdfRenderer
import android.os.ParcelFileDescriptor
import androidx.core.content.FileProvider
import java.io.ByteArrayOutputStream
import java.io.File

// Penyedia file untuk foto kamera (subkelas sendiri supaya tidak bentrok
// dengan FileProvider milik plugin lain di manifest).
class KameraProvider : FileProvider()

// Pratinjau PDF di dalam app memakai PdfRenderer bawaan Android.
object PdfHalaman {
    fun count(path: String): Int {
        ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
            PdfRenderer(fd).use { renderer -> return renderer.pageCount }
        }
    }

    fun render(path: String, index: Int, width: Int): ByteArray {
        ParcelFileDescriptor.open(File(path), ParcelFileDescriptor.MODE_READ_ONLY).use { fd ->
            PdfRenderer(fd).use { renderer ->
                if (index < 0 || index >= renderer.pageCount) throw IllegalArgumentException("Halaman tidak ada")
                renderer.openPage(index).use { page ->
                    val w = width.coerceIn(200, 2400)
                    val h = (w.toFloat() * page.height / page.width).toInt().coerceAtLeast(1)
                    val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
                    bitmap.eraseColor(Color.WHITE)
                    page.render(bitmap, null, null, PdfRenderer.Page.RENDER_MODE_FOR_DISPLAY)
                    val out = ByteArrayOutputStream()
                    bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
                    bitmap.recycle()
                    return out.toByteArray()
                }
            }
        }
    }
}

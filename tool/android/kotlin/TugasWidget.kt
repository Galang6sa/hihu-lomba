package com.hihu.hihu_lomba

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.io.File
import java.util.Calendar

// Widget layar utama "Tugasku": tahap terdekat, jumlah tugas lewat tenggat,
// dan tiga tugas terdekat milik pengguna. Datanya ditulis app ke
// files/widget_tugas.json (lib/services/widget_sync.dart). Label hari
// ("Besok", "Lewat 2 hari") dihitung di sini setiap kali widget digambar,
// jadi tetap benar setelah tengah malam walau app belum dibuka.
class TugasWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, build(context, rowsFor(appWidgetManager.getAppWidgetOptions(id))))
        }
    }

    // Ukuran widget diubah: jumlah baris tugas disesuaikan supaya tidak ada baris yang terpotong.
    override fun onAppWidgetOptionsChanged(context: Context, appWidgetManager: AppWidgetManager, appWidgetId: Int, newOptions: Bundle?) {
        appWidgetManager.updateAppWidget(appWidgetId, build(context, rowsFor(newOptions)))
    }

    private class Row(val title: String, val card: String, val due: Long?, val cardId: String?, val taskId: String?)

    companion object {
        private val rowIds = intArrayOf(R.id.hihu_task1, R.id.hihu_task2, R.id.hihu_task3)
        private val titles = intArrayOf(R.id.hihu_task1_title, R.id.hihu_task2_title, R.id.hihu_task3_title)
        private val infos = intArrayOf(R.id.hihu_task1_info, R.id.hihu_task2_info, R.id.hihu_task3_info)
        private val WHITE = 0xFFFFFFFF.toInt()
        private val LIME = 0xFFD2FC59.toInt()
        private val CORAL = 0xFFFF7B67.toInt()
        private val MONTHS = arrayOf("Jan", "Feb", "Mar", "Apr", "Mei", "Jun", "Jul", "Agu", "Sep", "Okt", "Nov", "Des")

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, TugasWidget::class.java))
            for (id in ids) {
                manager.updateAppWidget(id, build(context, rowsFor(manager.getAppWidgetOptions(id))))
            }
        }

        // Tinggi widget (dp, posisi tegak) -> berapa baris tugas yang muat utuh.
        // 2x2 (~180 dp) muat tahap + 1 tugas; 2x3 muat 2; lebih tinggi muat 3.
        private fun rowsFor(options: Bundle?): Int {
            val height = options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0) ?: 0
            return when {
                height <= 0 -> 3
                height < 210 -> 1
                height < 270 -> 2
                else -> 3
            }
        }

        private fun startOfDay(ms: Long): Long {
            val c = Calendar.getInstance()
            c.timeInMillis = ms
            c.set(Calendar.HOUR_OF_DAY, 0)
            c.set(Calendar.MINUTE, 0)
            c.set(Calendar.SECOND, 0)
            c.set(Calendar.MILLISECOND, 0)
            return c.timeInMillis
        }

        // Selisih hari kalender dari hari ini (negatif = sudah lewat).
        private fun daysFromToday(ms: Long): Int {
            val diff = startOfDay(ms) - startOfDay(System.currentTimeMillis())
            return Math.round(diff / 86_400_000.0).toInt()
        }

        private fun dateLabel(ms: Long): String {
            val c = Calendar.getInstance()
            c.timeInMillis = ms
            return "${c.get(Calendar.DAY_OF_MONTH)} ${MONTHS[c.get(Calendar.MONTH)]}"
        }

        private fun dueLabel(ms: Long): String {
            val d = daysFromToday(ms)
            return when {
                d < 0 -> "Lewat ${-d} hari"
                d == 0 -> "Hari ini"
                d == 1 -> "Besok"
                d < 7 -> "$d hari lagi"
                else -> dateLabel(ms)
            }
        }

        private fun stageLabel(ms: Long): String {
            val d = daysFromToday(ms)
            return when {
                d <= 0 -> "Hari ini"
                d == 1 -> "Besok"
                else -> "H-$d"
            }
        }

        private fun optLong(json: JSONObject, key: String): Long? =
            if (json.has(key) && !json.isNull(key)) json.optLong(key) else null

        private fun optText(json: JSONObject, key: String): String? =
            if (json.has(key) && !json.isNull(key)) json.optString(key).ifEmpty { null } else null

        // Membuka app langsung ke lomba (dan tugasnya) lewat link hihulomba://lomba.
        private fun openIntent(context: Context, cardId: String?, taskId: String?, request: Int): PendingIntent? {
            val intent: Intent = if (cardId == null) {
                context.packageManager.getLaunchIntentForPackage(context.packageName) ?: return null
            } else {
                var link = "hihulomba://lomba?id=" + Uri.encode(cardId)
                if (taskId != null) link += "&tugas=" + Uri.encode(taskId)
                Intent(Intent.ACTION_VIEW, Uri.parse(link))
                    .setClass(context, MainActivity::class.java)
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
            }
            return PendingIntent.getActivity(
                context, request, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
        }

        private fun build(context: Context, maxRows: Int): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.hihu_widget)
            var heading = "Tugasku"
            var empty = "Buka Hihu Lomba untuk memuat tugas"
            var late = 0
            var stage: Row? = null
            val rows = ArrayList<Row>()
            try {
                val file = File(context.filesDir, "widget_tugas.json")
                if (file.exists()) {
                    val json = JSONObject(file.readText())
                    heading = json.optString("judul", heading)
                    empty = json.optString("kosong", empty)
                    late = json.optInt("terlambat", 0)
                    val s = json.optJSONObject("tahap")
                    if (s != null) {
                        stage = Row(s.optString("judul"), s.optString("lomba"), optLong(s, "tenggat"), optText(s, "lombaId"), null)
                    }
                    val list = json.optJSONArray("tugas")
                    if (list != null) {
                        for (i in 0 until minOf(list.length(), 3)) {
                            val item = list.optJSONObject(i) ?: continue
                            rows.add(
                                Row(
                                    item.optString("judul"),
                                    item.optString("lomba"),
                                    optLong(item, "tenggat"),
                                    optText(item, "lombaId"),
                                    optText(item, "id"),
                                )
                            )
                        }
                    }
                }
            } catch (e: Exception) {
                // Data rusak: tampilkan keadaan kosong.
            }

            views.setTextViewText(R.id.hihu_widget_title, heading)
            if (late > 0) {
                views.setViewVisibility(R.id.hihu_widget_late, View.VISIBLE)
                views.setTextViewText(R.id.hihu_widget_late, "$late lewat")
            } else {
                views.setViewVisibility(R.id.hihu_widget_late, View.GONE)
            }

            val st = stage
            if (st?.due != null) {
                views.setViewVisibility(R.id.hihu_stage, View.VISIBLE)
                views.setTextViewText(R.id.hihu_stage_title, "${stageLabel(st.due)} · ${st.title}")
                views.setTextViewText(R.id.hihu_stage_info, "${st.card} · ${dateLabel(st.due)}")
                val open = openIntent(context, st.cardId, null, 10)
                if (open != null) views.setOnClickPendingIntent(R.id.hihu_stage, open)
            } else {
                views.setViewVisibility(R.id.hihu_stage, View.GONE)
            }

            // Tanpa tahap ada ruang untuk satu baris tugas lagi.
            val shown = minOf(3, if (st?.due != null) maxRows else maxRows + 1)
            for (i in 0 until 3) {
                if (i < rows.size && i < shown) {
                    val r = rows[i]
                    val overdue = r.due != null && daysFromToday(r.due) < 0
                    views.setViewVisibility(rowIds[i], View.VISIBLE)
                    views.setTextViewText(titles[i], r.title)
                    views.setTextColor(titles[i], if (overdue) CORAL else WHITE)
                    val info = listOfNotNull(r.due?.let { dueLabel(it) }, r.card.ifEmpty { null }).joinToString(" · ")
                    views.setTextViewText(infos[i], info)
                    views.setTextColor(infos[i], if (overdue) CORAL else LIME)
                    val open = openIntent(context, r.cardId, r.taskId, 20 + i)
                    if (open != null) views.setOnClickPendingIntent(rowIds[i], open)
                } else {
                    views.setViewVisibility(rowIds[i], View.GONE)
                }
            }
            views.setViewVisibility(R.id.hihu_widget_empty, if (rows.isEmpty()) View.VISIBLE else View.GONE)
            views.setTextViewText(R.id.hihu_widget_empty, empty)

            // Ketuk di luar baris: buka app biasa.
            val launch = openIntent(context, null, null, 0)
            if (launch != null) views.setOnClickPendingIntent(R.id.hihu_widget_root, launch)
            return views
        }
    }
}

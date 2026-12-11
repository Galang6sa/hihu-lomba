package com.hihu.hihu_lomba

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.view.View
import android.widget.RemoteViews
import org.json.JSONObject
import java.io.File

// Widget layar utama "Tugasku": tiga tugas terdekat milik pengguna.
// Datanya ditulis app ke files/widget_tugas.json (lib/services/widget_sync.dart).
class TugasWidget : AppWidgetProvider() {
    override fun onUpdate(context: Context, appWidgetManager: AppWidgetManager, appWidgetIds: IntArray) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, build(context))
        }
    }

    companion object {
        private val titles = intArrayOf(R.id.hihu_task1_title, R.id.hihu_task2_title, R.id.hihu_task3_title)
        private val infos = intArrayOf(R.id.hihu_task1_info, R.id.hihu_task2_info, R.id.hihu_task3_info)

        fun refreshAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, TugasWidget::class.java))
            for (id in ids) {
                manager.updateAppWidget(id, build(context))
            }
        }

        private fun build(context: Context): RemoteViews {
            val views = RemoteViews(context.packageName, R.layout.hihu_widget)
            var heading = "Tugasku"
            var empty = "Buka Hihu Lomba untuk memuat tugas"
            val rows = ArrayList<Pair<String, String>>()
            try {
                val file = File(context.filesDir, "widget_tugas.json")
                if (file.exists()) {
                    val json = JSONObject(file.readText())
                    heading = json.optString("judul", heading)
                    empty = json.optString("kosong", empty)
                    val list = json.optJSONArray("tugas")
                    if (list != null) {
                        for (i in 0 until minOf(list.length(), 3)) {
                            val item = list.optJSONObject(i) ?: continue
                            rows.add(Pair(item.optString("judul"), item.optString("info")))
                        }
                    }
                }
            } catch (e: Exception) {
                // Data rusak: tampilkan keadaan kosong.
            }

            views.setTextViewText(R.id.hihu_widget_title, heading)
            for (i in 0 until 3) {
                if (i < rows.size) {
                    views.setViewVisibility(titles[i], View.VISIBLE)
                    views.setViewVisibility(infos[i], View.VISIBLE)
                    views.setTextViewText(titles[i], rows[i].first)
                    views.setTextViewText(infos[i], rows[i].second)
                } else {
                    views.setViewVisibility(titles[i], View.GONE)
                    views.setViewVisibility(infos[i], View.GONE)
                }
            }
            views.setViewVisibility(R.id.hihu_widget_empty, if (rows.isEmpty()) View.VISIBLE else View.GONE)
            views.setTextViewText(R.id.hihu_widget_empty, empty)

            val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launch != null) {
                val pending = PendingIntent.getActivity(
                    context, 0, launch, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.hihu_widget_root, pending)
            }
            return views
        }
    }
}

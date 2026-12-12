package com.hihu.hihu_lomba

import android.Manifest
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.pm.PackageManager
import android.provider.CalendarContract
import java.util.TimeZone

// Menulis tahap dan tugas ke kalender HP (CalendarContract). Id acara yang
// sudah dibuat disimpan per kalender, jadi menambah ulang memperbarui acara
// yang sama, bukan menggandakannya.
object KalenderHp {
    val PERMISSIONS = arrayOf(Manifest.permission.READ_CALENDAR, Manifest.permission.WRITE_CALENDAR)
    private const val PREFS = "hihu_kalender"

    fun granted(context: Context): Boolean =
        PERMISSIONS.all { context.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }

    fun calendars(context: Context): List<Map<String, Any?>> {
        val out = mutableListOf<Map<String, Any?>>()
        val projection = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.CALENDAR_DISPLAY_NAME,
            CalendarContract.Calendars.ACCOUNT_NAME,
            CalendarContract.Calendars.CALENDAR_COLOR,
            CalendarContract.Calendars.IS_PRIMARY,
        )
        context.contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            projection,
            "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ? AND ${CalendarContract.Calendars.VISIBLE} = 1",
            arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString()),
            null,
        )?.use { c ->
            while (c.moveToNext()) {
                out.add(
                    mapOf(
                        "id" to c.getLong(0),
                        "nama" to (c.getString(1) ?: "Kalender"),
                        "akun" to c.getString(2),
                        "warna" to c.getInt(3),
                        "utama" to (c.getInt(4) == 1),
                    ),
                )
            }
        }
        return out
    }

    private fun alive(context: Context, eventId: Long): Boolean {
        val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, eventId)
        context.contentResolver.query(uri, arrayOf(CalendarContract.Events.DELETED), null, null, null)?.use { c ->
            return c.moveToFirst() && c.getInt(0) == 0
        }
        return false
    }

    fun add(context: Context, calendarId: Long, events: List<Map<String, Any?>>): Map<String, Int> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        var added = 0
        var updated = 0
        for (e in events) {
            val key = e["kunci"] as? String ?: continue
            val start = (e["mulai"] as? Number)?.toLong() ?: continue
            val end = (e["selesai"] as? Number)?.toLong() ?: continue
            val allDay = e["seharian"] == true
            val values = ContentValues().apply {
                put(CalendarContract.Events.CALENDAR_ID, calendarId)
                put(CalendarContract.Events.TITLE, e["judul"] as? String ?: "Hihu Lomba")
                put(CalendarContract.Events.DESCRIPTION, e["deskripsi"] as? String ?: "")
                put(CalendarContract.Events.DTSTART, start)
                put(CalendarContract.Events.DTEND, end)
                put(CalendarContract.Events.ALL_DAY, if (allDay) 1 else 0)
                put(CalendarContract.Events.EVENT_TIMEZONE, if (allDay) "UTC" else TimeZone.getDefault().id)
            }
            val prefKey = "$calendarId:$key"
            val existing = prefs.getLong(prefKey, -1L)
            if (existing > 0 && alive(context, existing)) {
                val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, existing)
                if (context.contentResolver.update(uri, values, null, null) > 0) {
                    updated++
                    continue
                }
            }
            val uri = context.contentResolver.insert(CalendarContract.Events.CONTENT_URI, values) ?: continue
            val id = uri.lastPathSegment?.toLongOrNull() ?: continue
            prefs.edit().putLong(prefKey, id).apply()
            val reminder = (e["pengingat"] as? Number)?.toInt()
            if (reminder != null && reminder >= 0) {
                context.contentResolver.insert(
                    CalendarContract.Reminders.CONTENT_URI,
                    ContentValues().apply {
                        put(CalendarContract.Reminders.EVENT_ID, id)
                        put(CalendarContract.Reminders.MINUTES, reminder)
                        put(CalendarContract.Reminders.METHOD, CalendarContract.Reminders.METHOD_ALERT)
                    },
                )
            }
            added++
        }
        return mapOf("ditambah" to added, "diperbarui" to updated)
    }
}

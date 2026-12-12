package com.hihu.hihu_lomba

import android.content.ComponentName
import android.content.Context
import android.content.pm.PackageManager

// Ikon app pilihan. Setiap ikon adalah <activity-alias> "Ikon<Nama>" yang
// dipasang tool/patch_android.py; tepat satu yang aktif. Pilihan terakhir
// disimpan di SharedPreferences karena status alias tidak bisa dibaca dengan
// andal di semua versi Android.
object AppIcon {
    val KEYS = listOf("semi", "heksa", "koko", "trio")
    private const val PREFS = "hihu_ikon"

    private fun component(context: Context, key: String): ComponentName {
        val base = MainActivity::class.java.name.substringBeforeLast('.')
        return ComponentName(context.packageName, "$base.Ikon${key.replaceFirstChar { it.uppercase() }}")
    }

    fun current(context: Context): String {
        val saved = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString("ikon", null)
        return saved ?: context.getString(R.string.hihu_icon_default)
    }

    fun set(context: Context, key: String) {
        require(key in KEYS) { "Ikon tidak dikenal: $key" }
        val pm = context.packageManager
        // Aktifkan yang baru dulu supaya app tidak pernah tanpa ikon launcher.
        pm.setComponentEnabledSetting(
            component(context, key),
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        for (other in KEYS) {
            if (other == key) continue
            pm.setComponentEnabledSetting(
                component(context, other),
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
                PackageManager.DONT_KILL_APP,
            )
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString("ikon", key).apply()
    }
}

#!/usr/bin/env python3
"""Menyesuaikan folder android/ hasil `flutter create` untuk Hihu Lomba.

Dijalankan oleh GitHub Actions setiap build (aman dijalankan berulang kali):
  * izin INTERNET untuk build release (template Flutter hanya memberi di debug)
  * menerima teks yang dibagikan dari WhatsApp/app lain (intent SEND text/*)
  * launchMode singleTask agar share masuk ke app yang sudah terbuka
  * nama app "Hihu Lomba"
  * <queries> untuk membuka link https (url_launcher di Android 11+)
  * minSdk minimal 24 (dibutuhkan beberapa plugin)
  * ikon app Hihu (adaptif + monokrom) dari assets/launcher, dan warna layar pembuka
  * compileSdk minimal 37 (dibutuhkan receive_sharing_intent)
  * pengingat deadline: izin notifikasi, jadwal bertahan setelah HP restart
    (receiver flutter_local_notifications), dan core library desugaring
  * link undangan hihulomba://gabung membuka app (app_links)
  * izin pasang alarm lewat app jam bawaan (SET_ALARM)
  * membuang izin baca galeri/media yang ikut terbawa open_filex (tidak dipakai)
  * mematikan lint rilis (lintVital): lint AGP crash saat menganalisis plugin
    firebase_core (NoSuchMethodError JavaDocParser), padahal tidak memeriksa kode app.
    Analisis kode Dart tetap jalan lewat `flutter analyze` di CI.
  * widget layar utama "Tugasku": kode Kotlin dan resource dari tool/android
    (MainActivity dengan channel hihu/widget + TugasWidget)
  * mirror Maven Central milik Google dipasang sebelum mavenCentral(), karena
    Maven Central kadang menolak runner GitHub (429 Too Many Requests)
  * ikon app bisa diganti dari Akun > Ikon app: ikon launcher dipindah dari
    MainActivity ke empat <activity-alias> (Semi, Heksa, Koko, Trio); yang
    aktif bawaan sama dengan IKON_APP di tool/mascot.py
"""
from __future__ import annotations

import pathlib
import re
import shutil
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "android/app/src/main/AndroidManifest.xml"
APP_LABEL = "Hihu Lomba"
MIN_SDK = 24
# Plugin receive_sharing_intent mewajibkan compile SDK 37 (template Flutter masih 36).
COMPILE_SDK = 37

SHARE_FILTER = """            <!-- Bagikan teks dari WhatsApp/app lain ke Hihu Lomba -->
            <intent-filter>
                <action android:name="android.intent.action.SEND" />
                <category android:name="android.intent.category.DEFAULT" />
                <data android:mimeType="text/*" />
            </intent-filter>
"""

PERMISSIONS = (
    "android.permission.RECEIVE_BOOT_COMPLETED",
    # Tambah ke kalender HP (pilih/semua); diminta saat tombolnya ditekan.
    "android.permission.READ_CALENDAR",
    "android.permission.WRITE_CALENDAR",
    "android.permission.POST_NOTIFICATIONS",
    "com.android.alarm.permission.SET_ALARM",
)

# Izin yang ikut dari plugin open_filex tetapi tidak dipakai: app ini hanya
# membuka berkas miliknya sendiri. Dibuang supaya tidak meminta akses galeri.
REMOVED_PERMISSIONS = (
    "android.permission.READ_MEDIA_IMAGES",
    "android.permission.READ_MEDIA_VIDEO",
    "android.permission.READ_MEDIA_AUDIO",
    "android.permission.READ_EXTERNAL_STORAGE",
)

LINK_FILTER = """            <!-- Link undangan: hihulomba://gabung?k=KODE -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="hihulomba" android:host="gabung" />
            </intent-filter>
            <!-- Link ditangani app_links, bukan navigator bawaan Flutter -->
            <meta-data android:name="flutter_deeplinking_enabled" android:value="false" />
"""

RECEIVERS = """        <!-- Pengingat deadline (flutter_local_notifications) -->
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON"/>
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
"""

CAMERA_PROVIDER = """        <!-- Foto dari kamera (tool/android/kotlin/Berkas.kt) -->
        <provider
            android:name=".KameraProvider"
            android:authorities="${applicationId}.hihu_kamera"
            android:exported="false"
            android:grantUriPermissions="true">
            <meta-data android:name="android.support.FILE_PROVIDER_PATHS" android:resource="@xml/hihu_kamera_paths" />
        </provider>
"""

DESUGAR_LIB = "com.android.tools:desugar_jdk_libs:2.1.4"

WIDGET_RECEIVER = """        <!-- Widget layar utama "Tugasku" (tool/android/kotlin/TugasWidget.kt) -->
        <receiver android:name=".TugasWidget" android:exported="false" android:label="@string/hihu_widget_label">
            <intent-filter>
                <action android:name="android.appwidget.action.APPWIDGET_UPDATE" />
            </intent-filter>
            <meta-data android:name="android.appwidget.provider" android:resource="@xml/hihu_widget_info" />
        </receiver>
"""
NATIVE_SRC = ROOT / "tool/android"
KOTLIN_DIR = ROOT / "android/app/src/main/kotlin/com/hihu/hihu_lomba"

ICON_KEYS = ("semi", "heksa", "koko", "trio")
LAUNCHER_FILTER = re.compile(
    r'\n?[ \t]*<intent-filter>\s*<action android:name="android\.intent\.action\.MAIN"\s*/>\s*'
    r'<category android:name="android\.intent\.category\.LAUNCHER"\s*/>\s*</intent-filter>'
)


def default_icon() -> str:
    """Ikon bawaan yang ditulis tool/mascot.py (IKON_APP)."""
    f = ROOT / "assets/launcher/res/values/hihu_icon.xml"
    if f.exists():
        m = re.search(r'name="hihu_icon_default"[^>]*>(\w+)<', f.read_text(encoding="utf-8"))
        if m and m.group(1) in ICON_KEYS:
            return m.group(1)
    return "semi"


def icon_aliases(default: str) -> str:
    out = ["        <!-- Ikon app pilihan (Akun > Ikon app). Satu yang aktif; diatur AppIcon.kt -->\n"]
    for key in ICON_KEYS:
        name = "Ikon" + key.capitalize()
        out.append(
            f'        <activity-alias\n'
            f'            android:name=".{name}"\n'
            f'            android:targetActivity=".MainActivity"\n'
            f'            android:enabled="{"true" if key == default else "false"}"\n'
            f'            android:exported="true"\n'
            f'            android:icon="@mipmap/ic_launcher_{key}"\n'
            f'            android:roundIcon="@mipmap/ic_launcher_{key}">\n'
            f'            <intent-filter>\n'
            f'                <action android:name="android.intent.action.MAIN" />\n'
            f'                <category android:name="android.intent.category.LAUNCHER" />\n'
            f'            </intent-filter>\n'
            f'        </activity-alias>\n'
        )
    return "".join(out)


HTTPS_QUERY = """        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
"""


def fail(message: str) -> None:
    print(f"patch_android: {message}", file=sys.stderr)
    sys.exit(1)


def insert_in_activity(text: str, activity_tag: str, block: str) -> str:
    """Menyisipkan [block] tepat sebelum </activity> milik MainActivity."""
    start = text.index(activity_tag) + len(activity_tag)
    close = text.index("</activity>", start)
    line_start = text.rfind("\n", 0, close) + 1
    # Sisipkan sebelum baris penutup bila baris itu hanya berisi spasi.
    end = line_start if text[line_start:close].strip() == "" and line_start > start else close
    return text[:end] + block + text[end:]


def patch_manifest() -> None:
    if not MANIFEST.exists():
        fail(f"{MANIFEST} tidak ditemukan. Jalankan `flutter create --platforms=android .` dulu.")
    text = MANIFEST.read_text(encoding="utf-8")

    if 'xmlns:tools=' not in text:
        text = re.sub(r"<manifest\b", '<manifest xmlns:tools="http://schemas.android.com/tools"', text, count=1)

    for permission in ("android.permission.INTERNET", *PERMISSIONS):
        if f'android:name="{permission}"' not in text:
            text = re.sub(
                r"(<manifest\b[^>]*>)",
                rf'\1\n    <uses-permission android:name="{permission}" />',
                text,
                count=1,
            )
    for permission in REMOVED_PERMISSIONS:
        if f'android:name="{permission}"' not in text:
            text = re.sub(
                r"(<manifest\b[^>]*>)",
                rf'\1\n    <uses-permission android:name="{permission}" tools:node="remove" />',
                text,
                count=1,
            )

    text = re.sub(r'android:label="[^"]*"', f'android:label="{APP_LABEL}"', text, count=1)

    activity = re.search(r'<activity\b[^>]*android:name="\.MainActivity"[^>]*>', text, re.S)
    if not activity:
        fail("tag <activity .MainActivity> tidak ditemukan di AndroidManifest.xml")
    tag = activity.group(0)
    if "android:launchMode=" in tag:
        new_tag = re.sub(r'android:launchMode="[^"]*"', 'android:launchMode="singleTask"', tag)
    else:
        new_tag = tag.replace("<activity", '<activity\n            android:launchMode="singleTask"', 1)
    text = text.replace(tag, new_tag, 1)

    if "android.intent.action.SEND" not in text:
        text = insert_in_activity(text, new_tag, SHARE_FILTER)

    if 'android:scheme="hihulomba"' not in text:
        text = insert_in_activity(text, new_tag, LINK_FILTER)

    if ".IkonSemi" not in text:
        # Pintu masuk launcher pindah ke alias supaya ikonnya bisa diganti.
        start = text.index(new_tag)
        close = text.index("</activity>", start)
        body = text[start:close]
        stripped = LAUNCHER_FILTER.sub("", body, count=1)
        if stripped == body:
            fail("intent-filter MAIN/LAUNCHER di MainActivity tidak ditemukan")
        text = text[:start] + stripped + text[close:]
        close = text.index("</activity>", start) + len("</activity>")
        line_end = text.find("\n", close)
        insert_at = line_end + 1 if line_end != -1 else close
        if text[close:line_end].strip():
            insert_at = close
        text = text[:insert_at] + icon_aliases(default_icon()) + text[insert_at:]

    if ".TugasWidget" not in text:
        close = text.index("</application>")
        line_start = text.rfind("\n", 0, close) + 1
        end = line_start if text[line_start:close].strip() == "" else close
        text = text[:end] + WIDGET_RECEIVER + text[end:]

    if ".KameraProvider" not in text:
        close = text.index("</application>")
        line_start = text.rfind("\n", 0, close) + 1
        end = line_start if text[line_start:close].strip() == "" else close
        text = text[:end] + CAMERA_PROVIDER + text[end:]

    if "ScheduledNotificationBootReceiver" not in text:
        close = text.index("</application>")
        line_start = text.rfind("\n", 0, close) + 1
        end = line_start if text[line_start:close].strip() == "" else close
        text = text[:end] + RECEIVERS + text[end:]

    if 'android:scheme="https"' not in text:
        if "<queries>" in text:
            text = text.replace("<queries>\n", "<queries>\n" + HTTPS_QUERY, 1)
        else:
            text = text.replace("</manifest>", "    <queries>\n" + HTTPS_QUERY + "    </queries>\n</manifest>", 1)

    MANIFEST.write_text(text, encoding="utf-8")
    print("patch_android: AndroidManifest.xml OK")


def patch_min_sdk() -> None:
    kts = ROOT / "android/app/build.gradle.kts"
    groovy = ROOT / "android/app/build.gradle"
    if kts.exists():
        text = kts.read_text(encoding="utf-8")
        text, n = re.subn(r"minSdk\s*=\s*flutter\.minSdkVersion\b", f"minSdk = maxOf({MIN_SDK}, flutter.minSdkVersion)", text)
        if n == 0 and "maxOf(" not in text:
            text, n = re.subn(r"minSdk\s*=\s*(\d+)", lambda m: f"minSdk = {max(MIN_SDK, int(m.group(1)))}", text)
        text = re.sub(r"compileSdk\s*=\s*flutter\.compileSdkVersion\b", f"compileSdk = maxOf({COMPILE_SDK}, flutter.compileSdkVersion)", text)
        text = re.sub(r"compileSdk\s*=\s*(\d+)", lambda m: f"compileSdk = {max(COMPILE_SDK, int(m.group(1)))}", text)
        # Core library desugaring (wajib untuk flutter_local_notifications).
        if "isCoreLibraryDesugaringEnabled" not in text:
            text, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        isCoreLibraryDesugaringEnabled = true", text, count=1)
            if n == 0:
                text, n = re.subn(r"(\n\s*defaultConfig\s*\{)",
                                  "\n    compileOptions {\n        isCoreLibraryDesugaringEnabled = true\n    }\n\\1", text, count=1)
                if n == 0:
                    fail("blok android { compileOptions/defaultConfig } tidak ditemukan di build.gradle.kts")
        if DESUGAR_LIB not in text:
            text = text.rstrip() + f'\n\ndependencies {{\n    coreLibraryDesugaring("{DESUGAR_LIB}")\n}}\n'
        kts.write_text(text, encoding="utf-8")
    elif groovy.exists():
        text = groovy.read_text(encoding="utf-8")
        text, n = re.subn(r"minSdkVersion\s+flutter\.minSdkVersion\b", f"minSdkVersion Math.max({MIN_SDK}, flutter.minSdkVersion)", text)
        if n == 0 and "Math.max(" not in text:
            text, n = re.subn(r"minSdkVersion\s+(\d+)", lambda m: f"minSdkVersion {max(MIN_SDK, int(m.group(1)))}", text)
        text = re.sub(r"compileSdk(?:Version)?\s+flutter\.compileSdkVersion\b", f"compileSdk Math.max({COMPILE_SDK}, flutter.compileSdkVersion)", text)
        text = re.sub(r"compileSdk(?:Version)?\s+(\d+)", lambda m: f"compileSdk {max(COMPILE_SDK, int(m.group(1)))}", text)
        if "coreLibraryDesugaringEnabled" not in text:
            text, n = re.subn(r"(compileOptions\s*\{)", r"\1\n        coreLibraryDesugaringEnabled true", text, count=1)
            if n == 0:
                text, n = re.subn(r"(\n\s*defaultConfig\s*\{)",
                                  "\n    compileOptions {\n        coreLibraryDesugaringEnabled true\n    }\n\\1", text, count=1)
                if n == 0:
                    fail("blok android { compileOptions/defaultConfig } tidak ditemukan di build.gradle")
        if DESUGAR_LIB not in text:
            text = text.rstrip() + f"\n\ndependencies {{\n    coreLibraryDesugaring '{DESUGAR_LIB}'\n}}\n"
        groovy.write_text(text, encoding="utf-8")
    else:
        fail("android/app/build.gradle(.kts) tidak ditemukan")
    print(f"patch_android: minSdk >= {MIN_SDK}, compileSdk >= {COMPILE_SDK}, desugaring OK")


LINT_MARKER = "Hihu: lint rilis dimatikan"
ROOT_LINT_KTS = f"""
// {LINT_MARKER} (lihat tool/patch_android.py)
subprojects {{
    tasks.matching {{ it.name.startsWith("lintVital") }}.configureEach {{ enabled = false }}
}}
"""
ROOT_LINT_GROOVY = f"""
// {LINT_MARKER} (lihat tool/patch_android.py)
subprojects {{
    tasks.matching {{ it.name.startsWith("lintVital") }}.configureEach {{ enabled = false }}
}}
"""


def patch_lint() -> None:
    """Lint rilis Android crash di plugin firebase_core; matikan untuk semua modul."""
    for path, block, app_lint in (
        (ROOT / "android/build.gradle.kts", ROOT_LINT_KTS, "lint {\n        checkReleaseBuilds = false\n    }"),
        (ROOT / "android/build.gradle", ROOT_LINT_GROOVY, "lint {\n        checkReleaseBuilds false\n    }"),
    ):
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        if LINT_MARKER not in text:
            path.write_text(text.rstrip() + "\n" + block, encoding="utf-8")
        app = ROOT / "android/app" / path.name
        if app.exists():
            app_text = app.read_text(encoding="utf-8")
            if "checkReleaseBuilds" not in app_text:
                app_text, n = re.subn(r"(\n\s*defaultConfig\s*\{)", "\n    " + app_lint.replace("\\", "\\\\") + "\n\\1", app_text, count=1)
                if n == 0:
                    fail(f"blok defaultConfig tidak ditemukan di {app}")
                app.write_text(app_text, encoding="utf-8")
        print("patch_android: lint rilis dimatikan OK")
        return
    fail("android/build.gradle(.kts) tidak ditemukan")


def install_native() -> None:
    """Menyalin kode Kotlin (MainActivity + widget) dan resource widget."""
    if not NATIVE_SRC.exists():
        fail(f"{NATIVE_SRC} tidak ditemukan")
    main = ROOT / "android/app/src/main"
    # MainActivity bawaan (Kotlin atau Java, di folder mana pun) diganti milik Hihu.
    for old in list(main.rglob("MainActivity.kt")) + list(main.rglob("MainActivity.java")):
        if old.parent != KOTLIN_DIR:
            old.unlink()
    KOTLIN_DIR.mkdir(parents=True, exist_ok=True)
    count = 0
    for src in (NATIVE_SRC / "kotlin").glob("*.kt"):
        shutil.copyfile(src, KOTLIN_DIR / src.name)
        count += 1
    for src in (NATIVE_SRC / "res").rglob("*"):
        if src.is_file():
            target = main / "res" / src.relative_to(NATIVE_SRC / "res")
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(src, target)
            count += 1
    print(f"patch_android: {count} file native (MainActivity, widget) OK")


MAVEN_MIRROR = "https://maven-central.storage-download.googleapis.com/maven2/"


def patch_maven_mirror() -> None:
    """Menambahkan mirror sebelum setiap mavenCentral() di settings dan build root."""
    changed = 0
    for name in ("settings.gradle.kts", "build.gradle.kts", "settings.gradle", "build.gradle"):
        path = ROOT / "android" / name
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        if MAVEN_MIRROR in text:
            continue
        if name.endswith(".kts"):
            repl = '\\1maven { url = uri("' + MAVEN_MIRROR + '") }\n\\1mavenCentral()'
        else:
            repl = "\\1maven { url '" + MAVEN_MIRROR + "' }\n\\1mavenCentral()"
        text, n = re.subn(r"^([ \t]*)mavenCentral\(\)", repl, text, flags=re.M)
        if n:
            path.write_text(text, encoding="utf-8")
            changed += n
    print(f"patch_android: mirror Maven Central di {changed} tempat OK")


LAUNCH_BACKGROUND = """<?xml version="1.0" encoding="utf-8"?>
<!-- Layar pembuka: warna kertas Hihu (dibuat oleh tool/patch_android.py). -->
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
    <item android:drawable="@color/hihu_paper" />
</layer-list>
"""


def install_launcher_assets() -> None:
    """Menyalin ikon launcher (dibuat oleh tool/mascot.py) ke android/app/src/main/res."""
    src = ROOT / "assets/launcher/res"
    dst = ROOT / "android/app/src/main/res"
    if not src.exists():
        # Jangan gagalkan build: app tetap jadi, hanya ikonnya bawaan Flutter.
        print(f"::warning::{src} belum ada (jalankan python3 tool/mascot.py). Ikon app memakai bawaan Flutter.")
        return
    count = 0
    for f in src.rglob("*"):
        if f.is_file():
            target = dst / f.relative_to(src)
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(f, target)
            count += 1
    for folder in ("drawable", "drawable-v21"):
        bg = dst / folder / "launch_background.xml"
        if bg.parent.exists():
            bg.write_text(LAUNCH_BACKGROUND, encoding="utf-8")
    print(f"patch_android: {count} file ikon disalin, layar pembuka OK")


if __name__ == "__main__":
    patch_manifest()
    patch_min_sdk()
    patch_lint()
    patch_maven_mirror()
    install_native()
    install_launcher_assets()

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

HTTPS_QUERY = """        <intent>
            <action android:name="android.intent.action.VIEW" />
            <data android:scheme="https" />
        </intent>
"""


def fail(message: str) -> None:
    print(f"patch_android: {message}", file=sys.stderr)
    sys.exit(1)


def patch_manifest() -> None:
    if not MANIFEST.exists():
        fail(f"{MANIFEST} tidak ditemukan. Jalankan `flutter create --platforms=android .` dulu.")
    text = MANIFEST.read_text(encoding="utf-8")

    if "android.permission.INTERNET" not in text:
        text = re.sub(
            r"(<manifest\b[^>]*>)",
            r'\1\n    <uses-permission android:name="android.permission.INTERNET" />',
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
        start = text.index(new_tag) + len(new_tag)
        close = text.index("</activity>", start)
        line_start = text.rfind("\n", 0, close) + 1
        # Sisipkan sebelum baris penutup bila baris itu hanya berisi spasi.
        end = line_start if text[line_start:close].strip() == "" and line_start > start else close
        text = text[:end] + SHARE_FILTER + text[end:]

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
        kts.write_text(text, encoding="utf-8")
    elif groovy.exists():
        text = groovy.read_text(encoding="utf-8")
        text, n = re.subn(r"minSdkVersion\s+flutter\.minSdkVersion\b", f"minSdkVersion Math.max({MIN_SDK}, flutter.minSdkVersion)", text)
        if n == 0 and "Math.max(" not in text:
            text, n = re.subn(r"minSdkVersion\s+(\d+)", lambda m: f"minSdkVersion {max(MIN_SDK, int(m.group(1)))}", text)
        text = re.sub(r"compileSdk(?:Version)?\s+flutter\.compileSdkVersion\b", f"compileSdk Math.max({COMPILE_SDK}, flutter.compileSdkVersion)", text)
        text = re.sub(r"compileSdk(?:Version)?\s+(\d+)", lambda m: f"compileSdk {max(COMPILE_SDK, int(m.group(1)))}", text)
        groovy.write_text(text, encoding="utf-8")
    else:
        fail("android/app/build.gradle(.kts) tidak ditemukan")
    print(f"patch_android: minSdk >= {MIN_SDK}, compileSdk >= {COMPILE_SDK} OK")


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
    install_launcher_assets()

#!/usr/bin/env bash
# Membuat keystore rilis Android SEKALI SAJA, lalu menampilkan nilai yang perlu
# disalin ke GitHub Secrets dan SHA-1 untuk Google Sign-In.
#
# Butuh `keytool` (ikut terpasang bersama Java/JDK atau Android Studio).
# Tidak punya Java di laptop? Buka repo ini di GitHub Codespaces
# (tombol Code > Codespaces > Create) lalu jalankan di terminalnya:
#   bash tool/buat_keystore.sh
#
# PENTING:
#  * Simpan file .jks dan password-nya di tempat aman (mis. Google Drive pribadi).
#    Kalau hilang, app yang sudah terpasang tidak bisa di-update lagi; semua
#    anggota harus uninstall lalu pasang ulang.
#  * Jangan pernah commit file .jks (sudah diabaikan oleh .gitignore).
set -euo pipefail

OUT="${1:-hihu-lomba-release.jks}"
ALIAS="hihu"

if ! command -v keytool >/dev/null 2>&1; then
  echo "keytool tidak ditemukan. Pasang JDK 17, atau jalankan di GitHub Codespaces." >&2
  exit 1
fi
if [ -e "$OUT" ]; then
  echo "$OUT sudah ada. Pakai yang lama, atau hapus dulu kalau memang mau membuat baru." >&2
  exit 1
fi

read -r -s -p "Buat password keystore (min. 8 karakter): " PASS; echo
read -r -s -p "Ulangi password: " PASS2; echo
if [ "$PASS" != "$PASS2" ] || [ "${#PASS}" -lt 8 ]; then
  echo "Password tidak sama atau kurang dari 8 karakter." >&2
  exit 1
fi

keytool -genkeypair -v -keystore "$OUT" -storetype PKCS12 \
  -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass "$PASS" -keypass "$PASS" \
  -dname "CN=Hihu Lomba, O=Hihu, C=ID" >/dev/null

echo
echo "Keystore dibuat: $OUT"
echo
echo "=== Isi di GitHub: Settings > Secrets and variables > Actions > Secrets ==="
echo "ANDROID_KEY_ALIAS         = $ALIAS"
echo "ANDROID_KEYSTORE_PASSWORD = (password yang barusan kamu buat)"
echo "ANDROID_KEY_PASSWORD      = (password yang sama)"
echo "ANDROID_KEYSTORE_BASE64   = isi file berikut:"
base64 < "$OUT" | tr -d '\n' > "$OUT.base64.txt"
echo "                            $OUT.base64.txt (buka, salin semua isinya, lalu hapus file .txt ini)"
echo
echo "=== Untuk Google Cloud Console > Credentials > OAuth client ID (Android) ==="
echo "Package name : com.hihu.hihu_lomba"
keytool -list -v -keystore "$OUT" -alias "$ALIAS" -storepass "$PASS" 2>/dev/null | grep -E 'SHA1:|SHA-1:' | sed -E 's/^[[:space:]]*SHA-?1:[[:space:]]*/SHA-1        : /'

# Desain baru, alur update.md, dan trio maskot

Dibuat dari commit 0995be8 sampai df6de76. Upload file ini ke akar repo; workflow
"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.

### `.gitignore`
```
# Konfigurasi berisi URL dan kunci project; jangan di-commit.
config.json

# Flutter / Dart
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.packages
build/
*.iml
.idea/
.vscode/

# Android
android/local.properties
android/key.properties
*.jks
*.keystore

# Lainnya
.DS_Store

# Keystore yang di-encode base64 untuk GitHub Secrets
*.base64.txt
dist/

# Python
__pycache__/
*.pyc
```

### `README.md`
````markdown
# Hihu Lomba

Aplikasi manajemen tim lomba: tujuan, tugas, timeline, dan keputusan tim di satu card lomba.
Android dulu (Flutter), web untuk pembimbing menyusul sebagai web terpisah. Keputusan produk dan teknis ada di [docs/keputusan.md](docs/keputusan.md).

Stack: **Flutter** (Android) · **Supabase** (Postgres, Auth, Storage) · **PowerSync** (database lokal + sinkron offline) · login **Google (Gmail pribadi)** · build dan rilis di **GitHub Actions**.

## Alur kerja: semuanya di GitHub

Kamu tidak wajib memasang Flutter di laptop.

```
edit kode (github.dev / Codespaces / laptop) ──push ke main──▶ GitHub Actions
   ├─ Build Android : analyze + test + build APK + tanda tangan + terbit di Releases
   ├─ Tes database  : migration + tes izin + "aturan sinkron == RLS" (Postgres sementara)
   └─ Deploy Supabase (manual) : tes dulu, lalu `supabase db push` ke project sungguhan
                                                    │
HP anggota ◀── banner "Versi baru tersedia" ◀── app mengecek rilis terbaru di GitHub
```

- **Update dari Claude**: upload satu file `update.md` ke akar repo (lihat bagian berikut). Itu saja.
- **Edit di browser**: buka repo lalu tekan `.` (titik) untuk github.dev, edit, commit ke `main`. Build jalan otomatis.
- **Butuh terminal** (mis. membuat keystore): Code > Codespaces > Create codespace.
- **Lihat hasil build**: tab **Actions**. APK ada di halaman run (Artifacts) dan, jika keystore sudah diatur, di **Releases**.
- **Update di HP**: app memeriksa rilis terbaru saat dibuka dan menampilkan banner **Unduh**. Memasang APK tetap disetujui manual oleh pemilik HP (aturan Android).

## Update lewat satu file `update.md`

Perubahan dari Claude dikirim sebagai satu file `update.md` berisi file-file lengkap.

1. Di halaman repo: **Add file > Upload files**, seret `update.md`, lalu **Commit changes** ke `main`.
2. Workflow **Terapkan update.md** menulis semua file, membuang `update.md`, menggambar ulang maskot dan ikon,
   lalu membuat commit dari **hihu-bot**.
3. Workflow itu lalu menjalankan **Build Android** (dan **Tes database** jika ada perubahan database).
   APK baru muncul di Releases seperti biasa.

Catatan:

- Terapkan update **berurutan** dan tunggu yang sebelumnya selesai.
- File di `.github/` tidak bisa diubah lewat `update.md` (aturan GitHub untuk bot). Jika ada perubahan workflow,
  Claude akan memberikannya terpisah untuk diubah manual.
- `update.md` juga bisa berisi file biner (base64) dan file yang dihapus. Formatnya dijelaskan di `tool/apply_update.py`.
- Membuat `update.md` sendiri dari commit tertentu: `python3 tool/make_update.py <commit-dasar>`.

## Trio maskot dan ikon app

App memakai tiga maskot: Semi (semanggi biru, tab Tim), Heksa (segi enam lime, tab Hari ini dan catatan), dan Koko
(kartu coral, tab Lomba dan isi card). Mereka kumpul di layar masuk dan saat card juara atau finalis.
Pembagiannya ada di [docs/desain.md](docs/desain.md).

Ikon app bisa diganti di `tool/mascot.py`: `IKON_APP = "semi"`, `"heksa"`, `"koko"`, atau `"trio"`, lalu commit.
Workflow **Terapkan update.md** menggambar ulang ikon dan pratinjaunya, lalu menjalankan build.

## Isi repo

| Folder / file | Isi |
| --- | --- |
| `.github/workflows/` | `android.yml` (build + rilis APK), `update.yml` (terapkan update.md), `database.yml` (tes DB), `deploy-supabase.yml` (deploy manual) |
| `tool/patch_android.py` | Menyesuaikan `android/` hasil `flutter create` (izin internet, terima share dari WA, nama app, minSdk) |
| `tool/buat_keystore.sh` | Membuat keystore rilis sekali saja + menampilkan SHA-1 untuk Google Sign-In |
| `tool/mascot.py` | Sumber trio maskot dan ikon app: menulis `lib/ui/mascot_data.dart`, `assets/launcher/`, dan `docs/gambar/` |
| `tool/apply_update.py`, `tool/make_update.py` | Menerapkan dan membuat `update.md` |
| `assets/` | Font Plus Jakarta Sans (OFL) dan ikon launcher Android |
| `docs/desain.md` | Warna, huruf, maskot, dan penerapan 30 Laws of UX |
| `supabase/migrations/` | Skema database, RLS, trigger, fungsi RPC, bucket file, publication PowerSync |
| `supabase/manual/powersync_role.sql` | Role database untuk PowerSync (berisi password, dijalankan manual, **tidak** lewat CI) |
| `supabase/tests/` | Tes izin akses di Postgres lokal + pembanding aturan sinkron vs RLS |
| `powersync/sync-config.yaml` | Aturan sinkron PowerSync (Sync Streams) |
| `lib/data/` | Skema lokal, koneksi Supabase/PowerSync, semua akses data (`repositories.dart`) |
| `lib/domain/` | Template per jenis lomba (kategori, tahapan, persyaratan, berkas), label, progres |
| `lib/ui/` | Design system (`theme.dart`, `kit.dart`, `mascot.dart`) dan layar: masuk, Hari ini, Lomba, Tim, Card, Simpan dari WA |
| `lib/update/` | Cek versi baru di GitHub Releases |
| `test/` | Tes logika (progres, template) |

Folder `android/` tidak disimpan di repo; dibuat ulang oleh workflow setiap build. Kalau suatu saat kamu
commit folder `android/` sendiri, workflow tetap memakainya dan hanya menjalankan `patch_android.py`.

## Yang sudah jalan di versi ini

- Tampilan baru: trio maskot, ikon app, mode gelap otomatis, tiga tab (Hari ini, Lomba, Tim) dengan tombol + (lihat [docs/desain.md](docs/desain.md))

- Login Google (Gmail pribadi), sesi tetap tersimpan dan tahan offline
- Buat tim, gabung dengan kode 6 karakter, keluar tim, ganti peran, keluarkan anggota
- **Tamu card**: orang luar tim yang ikut satu lomba saja. Bisa mengisi to-do, catatan, dan tahapan di card itu, bisa ditugaskan, tidak bisa melihat card lain atau mengundang orang
- **Pembimbing per card**: melihat card + memberi komentar/masukan
- Undangan tamu/pembimbing dari menu card: token sekali pakai, berlaku 7 hari, akses bisa dicabut
- Card dari template jenis lomba (karya tulis, hackathon, business plan, lainnya): kategori, tahapan, persyaratan administrasi, dan berkas wajib dibuat otomatis
- Status card dengan hasil wajib saat selesai, objektif, timeline tahapan (lolos/gugur)
- To-do per kategori: penugasan, tenggat, centang, hapus; persyaratan selesai saat link lampiran ditambahkan
- Catatan dan keputusan (tidak bisa diedit, bisa disematkan)
- **Simpan dari WhatsApp**: tahan pesan > Bagikan > Hihu Lomba > pilih card > simpan sebagai catatan/keputusan
- Beranda "Hari ini": tugasku, deadline terdekat, card yang di-pin; bagian "Lomba dari tim lain" di tab Tim
- Offline: semua di atas bisa dibaca dan ditulis tanpa sinyal (kecuali keanggotaan dan undangan); perubahan yang ditolak server dilaporkan ke pengguna
- Banner versi baru dari GitHub Releases

Belum ada (urutan berikutnya sesuai dokumen keputusan): pengingat lokal deadline, link undangan yang langsung membuka app,
push notification FCM, "Tambah ke kalender" dan "Pasang alarm", layar ajakan ketemu (tabelnya sudah ada),
unggah file ke Storage (aturan bucket sudah ada), Google Drive Picker, rekap prestasi, web pembimbing.

## Setup sekali jalan

Urutan: GitHub → Supabase → PowerSync → Google → keystore → isi Secrets/Variables → push.

### 1. Repo GitHub: publik atau privat?

| | Repo publik | Repo privat + repo rilis publik |
| --- | --- | --- |
| Menit build | Gratis tanpa batas (runner standar) | Kuota gratis bulanan akun Free (satu build ±10 menit) |
| Kode | Bisa dilihat siapa saja | Tertutup |
| Cek update di app | Langsung jalan | Jalan, lewat repo kedua yang publik (hanya berisi APK) |
| Setup tambahan | Tidak ada | Buat repo `hihu-lomba-rilis` (publik, centang "Add a README") + fine-grained token |

Untuk opsi privat: isi Variable `RELEASE_REPO` = `namamu/hihu-lomba-rilis` dan Secret `RELEASE_TOKEN` =
fine-grained token dengan akses hanya ke repo rilis itu, izin **Contents: Read and write**. Kalau token kedaluwarsa,
langkah "Terbitkan rilis" gagal dengan pesan jelas; buat token baru dan ganti secret-nya.

### 2. Supabase

1. Buat project baru di supabase.com (paket gratis, tanpa kartu).
2. Catat **Project URL**, **publishable key** (Project Settings > API Keys), **Project ID** (Project Settings > General),
   dan **password database** yang kamu buat.
3. Buat access token di supabase.com/dashboard/account/tokens.
4. Buka `supabase/manual/powersync_role.sql`, ganti password **di SQL Editor saja** (jangan di file repo), jalankan.
5. Migration dijalankan lewat workflow **Deploy Supabase** setelah langkah 6.

Jangan jalankan file di `supabase/tests/` pada project sungguhan; itu hanya untuk Postgres sementara.

### 3. PowerSync

1. Buat akun dan instance di powersync.com (paket gratis, tanpa kartu).
2. Sambungkan ke database Supabase memakai role `powersync_role` dan password dari langkah 2.4.
3. Pada bagian autentikasi klien, pilih **Use Supabase Auth**.
4. Tempel isi `powersync/sync-config.yaml` ke bagian sync config, validasi, lalu deploy.
   (Lakukan setelah migration diterapkan, karena aturannya membaca tabel.)
5. Catat URL instance.

### 4. Keystore rilis (sekali seumur app)

Di Codespaces atau laptop yang punya Java:

```bash
bash tool/buat_keystore.sh
```

Script menampilkan nilai untuk GitHub Secrets dan **SHA-1** untuk langkah 5. Simpan file `.jks` dan password-nya
di tempat aman di luar repo. Kalau hilang, app yang sudah terpasang tidak bisa di-update; semua anggota harus pasang ulang.

### 5. Login Google

Di Google Cloud Console (satu project untuk semua client):

1. Atur **OAuth consent screen**. Selama status *Testing*, hanya akun yang didaftarkan sebagai *test user* yang bisa login,
   jadi tambahkan Gmail semua anggota, tamu, dan pembimbing. App ini hanya meminta email dan profil (scope non-sensitif).
2. Buat OAuth client **Web application**. Client ID-nya menjadi `GOOGLE_WEB_CLIENT_ID`.
3. Buat OAuth client **Android**: package name `com.hihu.hihu_lomba`, SHA-1 dari langkah 4.
4. Di Supabase > Authentication > Providers > Google: aktifkan, isi Client IDs dengan client ID Web (paling depan)
   dan client ID Android, dipisah koma.

Masalah paling umum: SHA-1 belum didaftarkan (error-nya tidak jelas). Pakai **Gmail pribadi**; akun Google kampus
sering diblokir admin kampus untuk app pihak ketiga.

### 6. Isi Secrets dan Variables di GitHub

Settings > Secrets and variables > Actions.

| Jenis | Nama | Isi |
| --- | --- | --- |
| Variable | `SUPABASE_URL` | Project URL |
| Variable | `SUPABASE_KEY` | Publishable key (memang ikut tertanam di APK; keamanan dijaga RLS) |
| Variable | `POWERSYNC_URL` | URL instance PowerSync |
| Variable | `GOOGLE_WEB_CLIENT_ID` | Client ID Web dari langkah 5.2 |
| Variable | `SUPABASE_PROJECT_REF` | Project ID Supabase |
| Variable | `RELEASE_REPO` | Hanya untuk opsi repo privat |
| Secret | `ANDROID_KEYSTORE_BASE64` | Isi file `.base64.txt` dari langkah 4 |
| Secret | `ANDROID_KEYSTORE_PASSWORD` | Password keystore |
| Secret | `ANDROID_KEY_ALIAS` | `hihu` |
| Secret | `ANDROID_KEY_PASSWORD` | Password keystore (sama) |
| Secret | `SUPABASE_ACCESS_TOKEN` | Access token Supabase |
| Secret | `SUPABASE_DB_PASSWORD` | Password database Supabase |
| Secret | `RELEASE_TOKEN` | Hanya untuk opsi repo privat |

Lalu: Actions > **Deploy Supabase** > Run workflow (menerapkan migration), deploy sync config PowerSync,
dan Actions > **Build Android** > Run workflow.

### 7. Bagikan APK ke tim (tanpa Play Store)

Sejak 30 September 2026, HP Android bersertifikat di Indonesia hanya memasang app dari developer terdaftar.
Untuk tim kecil, pakai akun **limited distribution** gratis di Android Developer Console (maksimal 20 perangkat):

1. Daftarkan package name `com.hihu.hihu_lomba` dengan APK bertanda tangan dari Releases.
2. Setiap anggota mengotorisasi HP-nya lewat QR/link dari Developer Console, lalu memasang APK dari halaman Releases.
3. Versi berikutnya cukup lewat banner **Unduh** di app.

## Mengembangkan di laptop (opsional)

```bash
flutter create --org com.hihu --project-name hihu_lomba --platforms=android .
python3 tool/patch_android.py
flutter pub get && flutter test
cp config.example.json config.json   # isi keempat nilainya; file ini tidak di-commit
flutter run --dart-define-from-file=config.json
```

Build debug memakai SHA-1 debug laptopmu; daftarkan juga sebagai client Android kedua kalau mau login dari build debug
(`cd android && ./gradlew signingReport`).

## Tes database

```bash
bash supabase/tests/run_local.sh
```

Menjalankan semua migration dan tes izin (ketua, anggota, pembimbing, tamu, orang luar, mantan anggota) di Postgres sementara,
lalu membandingkan aturan sinkron PowerSync dengan RLS. Butuh Postgres 15+ dan Python 3 dengan PyYAML.
Hasil yang diharapkan: `SEMUA TES LULUS` dan `SINKRON == RLS`. Workflow **Tes database** menjalankan ini otomatis.

Setiap kali mengubah tabel atau izin: buat migration **baru** (jangan edit file yang sudah diterapkan ke Supabase),
ubah `lib/data/schema.dart` dan `powersync/sync-config.yaml` bersamaan, lalu jalankan tes ini.

## Aturan penting untuk pengembangan

- **Semua akses data lewat `lib/data/repositories.dart`.** Layar tidak boleh memanggil Supabase atau database langsung.
- **ID dibuat di HP** (`uuid()` di SQLite), supaya data yang dibuat offline bisa langsung dipakai.
- **Aksi keanggotaan dan undangan wajib online**, lewat fungsi RPC (`create_team`, `join_team_by_code`, `accept_invite`,
  `leave_team`, `remove_member`, `set_member_role`, `regenerate_join_code`) atau insert langsung ke `invites`.
- **Pelanggaran aturan di server** memakai kode error 23xxx atau 42501, supaya konektor PowerSync membuang perubahan itu
  dan mencatatnya di `rejected_changes`, alih-alih mencoba ulang selamanya.
- **Jangan commit rahasia**: `config.json`, file `.jks`, `.base64.txt`, password database. Semuanya sudah ada di `.gitignore`.
- **Kunci API AI (nanti) tidak boleh ada di app**; taruh di Supabase Edge Function.
- **Paket gratis**: Supabase dan PowerSync nonaktif setelah 1 minggu tanpa aktivitas; aktifkan lagi dari dashboard.
  Supabase gratis tidak punya backup otomatis: lakukan backup manual berkala (`supabase db dump`).
- `supabase_flutter` sengaja dikunci di 2.x. Versi 3 sudah rilis dengan perubahan besar; migrasinya diputuskan terpisah.
````

### `assets/fonts/OFL.txt`
```text
Copyright 2020 The Plus Jakarta Sans Project Authors (https://github.com/tokotype/PlusJakartaSans) PlusJakartaSans-Italic[wght].ttf: Copyright 2020 The Plus Jakarta Sans Project Authors (https://github.com/tokotype/PlusJakartaSans)

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
http://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded,
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

### `assets/fonts/PlusJakartaSans-Bold.ttf`
```base64
AAEAAAAQAQAABAAAR0RFRg0wB/0AAFh0AAAAjkdQT1N6tlPmAABZBAAAFbZHU1VC6lHzGAAAbrwAAAQyT1MvMmCdJNkAAAGIAAAA
YFNUQVTl78wUAABy8AAAAERjbWFwdeiWBwAABlwAAAK0Z2FzcAAAABAAAFhsAAAACGdseWZ6c6XbAAALVAAARUxoZWFkMAw4qwAA
AQwAAAA2aGhlYQgRAvkAAAFEAAAAJGhtdHhOmTvtAAAB6AAABHRsb2Nhk9alBgAACRgAAAI8bWF4cAEqAJwAAAFoAAAAIG5hbWU7
nmHUAABQoAAAAqhwb3N0F1FvPAAAU0gAAAUhcHJlcGgGjIUAAAkQAAAABwABAAAAAhItpOCO5F8PPPUIAwPoAAAAAN2xLBgAAAAA
50G2YP9X/xMEqQQQAAEABgACAAAAAAAAAAEAAAQO/yIAAATF/1f99ASpAAEAAAAAAAAAAAAAAAAAAAEdAAEAAAEdAFUABQBFAAQA
AQAAAAAAAAAAAAAAAAADAAEABAI/ArwABQAAAooCWAAAAEsCigJYAAABXgAoAUcAAAAAAAAAAAAAAACAAABnAAAAagAAAAAAAAAA
VE9LTwCgAA0iFQQO/yIAAAUQAWQgAAGTAAAAAAIgAukAAAAgAAMCgAA8AsgACwLIAAsCyAALAsgACwLIAAsCyAALAsgACwLIAAsD
3wALArMASAMGADIDBgAyAuQASALkABACUwBIAlMASAJTAEgCUwBIAlMASAJKAEgDKAAyAt0ASAEXAEgBFwBIARf/yQEX/9sBF//h
AYkAJwKnAEgCHwBIA30ASALlAEgC5QBIA24AMgNuADIDbgAyA24AMgNuADIDbgAyA24AMgTFADICiABIAooAQQNuADIClQBIAocA
JwIeAAsCzgBAAs4AQALOAEACzgBAAs4AQAK5AAsD/AALApUACwKUAAsClAALAjsADgJEACcCRAAnAkQAJwJEACcCRAAnAkQAJwJE
ACcDxwAnAqAAPQJgACcCYAAnAqAAJwKMACcCZAAnAmQAJwJkACcCZAAnAmQAJwGWABwCjAAnAlEAPQD8AD0A5AAxAOQAMQDk/68A
5P/BAOQALQDk/8cA/P/AAPz/wAJBAD0A/AA9A5wAPQJRAD0CUQA9AowAJwKMACcCjAAnAowAJwKMACcCjAARAowAJwQfACcCoAA9
AqAAPQKgACcBdgA9AgIAHAKBAEgBnQAWAlEAMgJRADICUQAyAlEAMgJRADICNgALA3MACwIuAAsCSgALAkoACwJKAAsB4QAOAyIA
HAP8ABwEHgAcAnAAHAKSABwBvQAnAecAJwLEADgBkwAdAlUAKQJjACACjgAkAmcAKAJaACsCLwAfAngAMwJaACoCWAAeAlgAIwJY
AC8CWAAiAlgAGQJYACoCWAAvAlgAMQJYAC8CWAAuAYsAHQEYABABVQAUAWAAEAGMAB4BYgAbAV4AGQE/AA8BeQAjAV4AGQGLAB0B
GAAQAVUAFAFgABABjAAeAWIAGwFeABkBPwAPAXkAIwFeABkAzf9XAzkAEANxABADuQAQATsAEAGaABQBqQAQATsAEAGaABQBqQAQ
ALIAAACyAAAB9AAAAM0AAAAAAAAAsgAAAXoAewFlAGcBegB7AY4AewMKAHsBcwB3AXMAdwJHADcCRwBAAXoAewD7ADUCkgB7AhwA
SgOTAD4B+gAQAfoAEAJYAFgCjwBYA9kAWAKXAFgBewBAAXsAJQGOACkBjgAzAaAAaQGgADMBZQBnAjAAZwIwAGcCMABnAWUAZwFl
AGcCogAtAqIALgGFAC0BhQAuAfIAYAE3AGADnwAyAxkATAI0AEkCFgAcA6oAVAKoAFQEJABKAhcAZAF0AIMCLgCDAYsAgwGLAIMC
YAAnAlIAJwKHACcDAgAZApcAJAKUAAsCUQA7ApQAUAKUAGkClABjApQAUAKUAGkClABoApQAYgKUAFAClABYApQAUAKUAGICUQAy
BBYASQK+AE8CvgCFAAAAewAAAH0AAAB7AAAAewAAAHsAAAB7AAAAewAAAHsAAAB7AAAAewAAAHsAAAB7AAAAewAAAHsAAAB7AAAA
ewAAAHsAAAB7AAAAewAAAHsAAAB7AhYAewF9AHsBfQB7Ah0AewF9AHsCDQB7AccAewF9AHsAAAACAAAAAwAAABQAAwABAAAAFAAE
AqAAAABEAEAABQAEAA0ALwA5AH4ArAD/AQIBMQFTAsYC2gLcAwEDBAMJAyMgAiAJIAsgFCAaIB4gIiAmIDMgOiBEIKwhIiGRIZMi
EiIV//8AAAANACAAMAA6AKAArgECATEBUgLGAtoC3AMAAwMDCAMjIAIgCSALIBMgGCAcICIgJiAyIDkgRCCsISIhkSGTIhIiFf//
AKoAAABQAAAAAAAA/wH/IAAA/lL+P/4+/gUAAAAA/fDgsuCs4KvgtgAAAADgoeCW4LTgoeBk4EHfwt9t32ze4N7bAAEAAABCAAAA
XgDmAP4AAAAAAZwAAAAAAAAAAAGWAZgAAAAAAAAAAAAAAZABlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACyAL0A3ADFAOwA/QDf
AN0AzADNAMQA8QC5AMgAuADGALoAuwD3APUA9gC/AN4AAQAKAAsADQAPABQAFQAWABcAHAAdAB4AHwAgACIAKgAsAC0ALgAvADAA
NQA2ADcAOAA6ANAAxwDRAPsAywEWADsAQwBEAEYASABNAE4ATwBQAFcAWQBaAFsAXABeAGYAaABpAGoAbABtAHIAcwB0AHUAeADO
AOgAzwD5ALMAvgDqAO4A6wDvAOkA4QEVAOIAfgDYAPoA4wEbAOUA+ACwALEBFwD8AOAAwQEcAK8AfwDZAKoAqQCrAMAABgACAAQA
CAAFAAcACQAMABMAEAARABIAGwAYABkAGgAOACEAJgAjACQAKAAlAPMAJwA0ADEAMgAzADkAKwBrAD8APAA9AEEAPgBAAEIARQBM
AEkASgBLAFYAUgBTAFQARwBdAGIAXwBgAGQAYQD0AGMAcQBuAG8AcAB2AGcAdwApAGUBCgEOAQABEgDWANcA0gDUANUA07gB/4Ww
BI0AAAAAIQA8AEgAVABgAGwAeACEAJAAtADoARwBKAFLAXYBjAGYAaQBsAG8AdACDAIjAi8COwJHAlMCXwJ2ApMCogLCAtsC5wMh
Ay0DOQNFA1EDkgOeA+oEEAQ3BHgEpATpBPoFHgUqBTYFQgVOBWMFggWfBbYFwgXYBhkGJAYvBjoGRQZQBlsGzwcIBzoHRQd+B9AI
DQgYCCMILgg5CF4IqwjRCOMI7wj6CQYJEgkdCSkJSwlnCYQJkAnNCfMJ/gowCjwKRwpSCl0KlgqhCwgLQQt6C7QLzQwPDE8Mdwyd
DKgMswy+DMkM3Az8DRcNPw1KDVUNbg2yDfwORg5xDpwO1g8IDzoPSQ91D6sPyRAFEEMQVRCwEO0RExEmEVIRiBGmEeISIBIyEo0S
yhL1EwMTLBNbE3UTqxPfE/AUOxRuFJoUqRTTFQMVHhVVFYkVmxXmFhoWKBY4FkgWWBZmFpAWwRbKFtMW3BbcFtwW3BbcFtwW3Bbn
FvwXDRcoFzgXSxdfF5cX0BfcF/IYDxgsGFsYahh5GIUYkRidGKkYwxjdGRAZQxlUGWUZehmdGcIZ5xn9GhIaKxpFGlUaZRp6Goga
/BtYG28b3Rw/HJAcuBzkHPIdBh0THScdXx2uHfoeOh5kHogelx6rHrce0B7oHvsfDh8iHz0fYx9zH4YfryAVIC4gSSBaIHIgiiCi
IK4guyDIINkg9iEcIUEhcSGdIckh1iHuIgEiFCI2IkIiZiJuInYifiKGIo4iliKeIqYABAA8AAACRALpAAMABwALAA8AABM1IRUB
NSEVJTUhFSU1IRU8Agj9+AII/fgCCP34AggCo0ZG/V1GRuFGRuFGRgAAAgALAAACvQLpAAcACwAAMwEzASMnIQcTMwMzCwEBsAEB
lDX+4DZd0nwmAun9F6CgARgBcwD//wALAAACvQP2AiYAAQAAAAcBBgCpAMr//wALAAACvQPyAiYAAQAAAAcBCAAhAM3//wALAAAC
vQPvAiYAAQAAAAcBBwAnAMr//wALAAACvQPTAiYAAQAAAAcBAAA4AMr//wALAAACvQP2AiYAAQAAAAcBBQA/AMr//wALAAACvQQQ
AiYAAQAAAAcBCQBtAMr//wALAAACvQPpAiYAAQAAAAcBCgAkAMoAAgALAAADxALpAA8AEwAAMwEhFSEVIRUhFSEHITUhBxMzESML
AQECuP6YAVT+rAFoAf4R/wA2XdllAul4v3jCeKCgARgBWQAAAwBIAAACjALpABEAGgAjAAAzESEyFhYVFAYHNR4CFRQGIyczMjY1
NCYjIzUzMjY1NCYjI0gBOkppOTc8N0AajX2ywDU/PzXAuSoyMiq5AukzXUIzWR0/FT5MKmt5eDsxMTx3MScnLgABADL/9ALgAvUA
IQAABSIuAjU0PgIzMhYWFwcmJiMiBgYVFBYWMzI2NxcOAgGmUIdlODdliFBQf1gTehVkR0ZrOztrRkdkFXoTWH8MOmiMU1ONZzk2
WTU5OElCdE5OdUJJODk1WTYA//8AMv8TAuAC9QImAAsAAAAHARQAxAAAAAIASAAAAsAC6QAKABUAADMRMzIWFhUUBgYjJzMyNjY1
NCYmIyNI83avYGCvdmtuTG8+Pm9MbgLpX6dubalfeD9xTU5wPgADABAAAALAAukAAwAOABkAABM1IRUBETMyFhYVFAYGIyczMjY2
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
OkgUKT8jiScmKwE7AQADITciITclDCZHLy1HMAoaEiMvLSU0Kz8kOTABLzkqSl83Dh4LKDshJiA0JzwiMjMbdHUcIS0XZCM+JRYX
ByQdHCH3ITQcGjMAAgA9//QCeQL1ABQAJAAABSImJzcVIxEzESc2NjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFgFmO2MdDXuDFBxg
P018SUh8Xi1GJydGLStFJydFDC8sGmkC9f6/GywxTIBQT4JLeCpKMDBJKypLLzBKKgAAAQAn//QCOgIsAB8AAAUiJiY1NDY2MzIW
FhcHJiYjIgYGFRQWFjMyNjcXDgIBQ1GBSkqBUTpkSRBzD0cuK0MmJkMrL0YPcxBIZAxLgVFRgEopRzEyKTIqSjAwSioyKjQuSSkA
//8AJ/8TAjoCLAImAEQAAAAGARRhAAACACf/9AJjAvUAFAAkAAAFIiYmNTQ2NjMyFhcHETMRIzUXBgYnMjY2NTQmJiMiBgYVFBYW
ATpPfEhIfU0+YRwUg3wOHGQtLUQnJ0QtLEYnJ0YMS4JPUIBMMSwbAUH9C2kaLC94KkowL0sqK0kwMEoqAAADACf/9AJmAxwAIwAz
ADcAAAUiLgI1NDY2MzIWFhcHLgQjIgYHJzYzMh4DFRQGBicyNjY1NCYmIyIGBhUUFhYDNSUVAUg7aVAtSn5QJDw2GRcCHTNFUCsa
MxsPSkRJe2BDI0uAVCxDJyVDLi1FJihFPgFUDClLaD1PfUkRIxspL1A/KhcICWsZMVl2iUlzl0x4KkktLUcqKUgtL0gpAcc8gzwA
AAEAJ//0Aj4CLAAnAAAFIiYmNTQ2NjMyHgIVFAYHITUhBzYmJiMiBgYXBhYWMzI2NxcOAgE/VH5GR3tMQGFEJAME/lwBWj4JGz0r
KUAhBAQjRS0tPxJqEERdDEyCT1J/SipKXzcOHgtkLy5IKilPODJNKiYgNCc8IgD//wAn//QCPgMtAiYASAAAAAYBBncA//8AJ//0
Aj4DJQImAEgAAAAGAQf1AP//ACf/9AI+AwoCJgBIAAAABgEABwD//wAn//QCPgMtAiYASAAAAAYBBQ0AAAEAHAAAAX0C9QAYAAAz
ESM1MzU0NjYzMhYXFSYmIyIGFRUzFSMRfGBgM1w/DB0KChEHLDB5eQGrdRI+Vy4DAnECAScpEnX+VQAAAgAn/yQCTwIsACMAMwAA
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
NCYjIgYHJz4CMzIWFhUUBgYHByEVNcU6Pxk5LCxFD3gNSGc8R2o8HTotqgE4Z9M/TDUcLzY3NSU7Vy80Xj8pTVIxuHMAAQAi//QC
JALpACIAAAUiJiYnNxYWMzI2NjU0JiYjIgYHJzchNSEVBzceAhUUBgYBHjppSw54EUYtJjgfHjgnEygQH7n+3wG7uwJAYDZEdgwt
UzkqMzUeOScnNx4ICEHcc2vjMwE5YUJIc0IAAgAZAAACQALpAAoADwAAITUhNQEzETMVIxUlJzMRFwFU/sUBM4xoaP6kGfEhpHIB
0/4tcqTlMQFoCwAAAQAq//QCIwLpACUAAAUiJiYnNxYWMzI2NjU0JiYjIgYHJxMhFSE3Ayc2NjMyFhYVFAYGASI4aUoNdxBGKyQ2
Hx82IyY6Dm84AYv+rTMpJhlNOkdoOkJ1DCxROCoyMiE7JyY7ISIgGQGeczv+yCAoJ0BuSEh0QgAAAgAv//QCKgLpABcAJwAABSIm
JjU0NjY3EzMDJz4CMzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYWASxJckIPKCbKpPUXDhseD0NoO0JySSE0Hx80ISA2Hx82DEFvRyRI
UjIBDv67GAsNBj9qQ0hxQXsfOiQlOCAgNyYkOh8AAAEAMQAAAiUC6QAGAAAzASE1IRUBWwE4/p4B9P7PAnZzc/2KAAMAL//0AikC
9QAdAC0APQAABSImJjU0NjcHJiY1NDY2MzIWFhUUBgcnFhYVFAYGJzI2NjU0JiYjIgYGFRQWFhMyNjY1NCYmIyIGBhUUFhYBK01y
PUpGCDI8O2ZBQmU7OTQHRko+ck4jNh4eNiMiNB4eNCIbKBcXKBsaKBgYKAw9aD5IZhghEWE8O1w0NFw7OWMTIxplST5nPXMdNSIj
Mx0dMyMiNR0BWhorHBwqGhoqHBwrGgAAAgAuAAACKQL1ABcAJwAAMxMXDgIjIiYmNTQ2NjMyFhYVFAYGBwMTMjY2NTQmJiMiBgYV
FBYWXvYWDRwdEEJoPEJzSUpxQg8oJsoqITQfHzUgITUfHzUBRhgLDgY+a0RIcEFAb0gjSVEz/vIBgR85JCY4ICA4JiQ5HwACAB3/
+QFuAagADwAbAAAXIiYmNTQ2NjMyFhYVFAYGJzI2NTQmIyIGFRQWxTJMKipMMTRMKipMMyUoKCYjJiYHNmJAQGE2NmFAP2I3VEc9
PUZFPj1HAAEAEAAAAL4BoQAFAAAzESM1MxFhUa4BU07+XwABABQAAAE0AagAGgAAMzU3PgI1NCYjIgYHJz4CMzIWFRQGBwczFRdw
HiAOHBMVIghRBys9IT9NKB5dp0h0HScbDBQZGBkbIS8aQTUlPiBgTwAAAQAQ//kBQQGhAB4AABciJic3FhYzMjY1NCYjIgYHJzcj
NSEVBzcyFhUUBgamNFYMUwkiGBwjIR4MGwoWaZ0BBm4EOEIpRgc7MBwZGSAbGR8GBSxyTUl5J0U2KUInAAIAHgAAAXMBoQAKAA8A
ADM1IzU3MxUzFSMVJyczNRfTta5lQkLQEYMYWU76+k5ZhiGzCAABABv/+QFGAaEAIwAAFyImJic3FhYzMjY1NCYjIgYHJzczFSM3
Byc2NjMyFhYVFAYGrSA+LAhTCSMTGiIhGxEfBkwh7MYkGBkOLCArPCAnRQcZLyEbGRYhGxoiDhQS600rrBUXFSM+KSlCJgACABn/
+QFFAaEAFQAhAAAXIiYmNTQ2NzczByc2NjMyFhYVFAYGJzI2NTQmIyIGFRQWsCxEJxgfdG+KDgsQCic8IiZDLBYiIhYYIiIHJT8n
Ij4nlq8VAgQjPCUpQSZVIBoaHh4aGiAAAAEADwAAAS8BogAGAAAzEyM1IRUDKKW+ASCfAVROTv6sAAADACP/+QFVAagAGwAnADMA
ABciJiY1NDY3ByYmNTQ2MzIWFRQGBycWFhUUBgYnMjY1NCYjIgYVFBY3MjY1NCYjIgYVFBa7L0QlKyoHHSRPPD1OIh8GKyslRTAa
IyIbGiAhGRUYGBUUGhoHJDohKTYPFwg4JDNCQzIhOwgXDzYpITokTh4XFx0dFxcetxsSExwbFBIbAAACABkAAAFFAagAFQAhAAAz
NxcGBiMiJiY1NDY2MzIWFhUUBgcHNzI2NTQmIyIGFRQWK4sNCw8LJj0iJ0QsLEMmEyJ1FRYiIhYYIiOwFQMDIzwlKUElJD8nHj0s
l+EgGRogIBoaHwACAB0BQQFuAvAADwAbAAATIiYmNTQ2NjMyFhYVFAYGJzI2NTQmIyIGFRQWxTJMKipMMTRMKipMMyUoKCYjJiYB
QTZiQEBhNjZhQD9iN1RHPT1GRT49RwAAAQAQAUgAvgLpAAUAABMRIzUzEWFRrgFIAVNO/l8AAQAUAUgBNALwABoAABM1Nz4CNTQm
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
MzczBzM3MwczFSMHMxUjByM3IwcTMzcjhy94mTd4mC+FL6UuhS94mTZ4mS+ELqQvUKU1pKRzvHOjo6Ojc7xzpKSkARe8AAABABD/
iAHrAsEAAwAAFwEzARABTI/+tHgDOfzHAAABABD/iAHrAsEAAwAABQEzAQFc/rSPAUx4Azn8xwABAFgA1gIBAUkAAwAANzUhFVgB
qdZzcwABAFgA1gI4AUkAAwAANzUhFVgB4NZzcwABAFgA1gOCAUkAAwAANzUhFVgDKtZzcwABAFj/jQI/AAAAAwAAFzUhFVgB53Nz
cwABAED/VgFXAukADQAAFyYmNTQ2NzMGBhUUFhfpVFVUVW5IR0hHqmLmgoLmYWvleXnmawAAAQAl/1YBOwLpAA0AABc2NjU0Jicz
FhYVFAYHJUdHR0duVFRUVKpr5nl55Wth5oKC5mIAAAEAKf9WAVsC6QAkAAAFIiY1NTQmIyM1MzI2NTU0NjMzFSMiBhcVFAYHFhYV
FQYWMzMVAS1UXRoaHx8aGl1ULi4VGAEfHR0fARgVLqpVTK8cH3MgG7pLVXMZF6woQRURQCeqFhtzAAEAM/9WAWUC6QAkAAAXNTMy
NjU1JjY3JiY3NTQmIyM1MzIWFRUUFjMzFSMiBhUVFAYjMy4VGAEfHR0fARgVLi5VXBsZHx8ZG1xVqnMbFqonQBEVQSisFxlzVUu6
GyBzHxyvTFUAAAEAaf9WAW0C6QAHAAAXESEVIxEzFWkBBICAqgOTc/1TcwABADP/VgE3AukABwAAFzUzESM1IREzgIABBKpzAq1z
/G0AAQBn/24A/wCMAAoAABc1NjY3IzUzFRQGZyEpBTuETZJBCCsejFZRZwAAAgBn/24BygCMAAoAFQAAFzU2NjcjNTMVFAYXNTY2
NyM1MxUUBmchKQU7hE1/IigGPIVNkkEIKx6MVlFnEEEIKx6MVlFnAAIAZwHXAcoC9QAKABUAAAE1NDY3FQYGBzMVITU0NjcVBgYH
MxUBMU1MIigGPP6xTUsiKAY8AddWUWcQQQgrHoxWUWcQQQgrHowAAgBnAcsBygLpAAoAFQAAATU2NjcjNTMVFAYFNTY2NyM1MxUU
BgExIigGPIVN/uohKQU7hE0By0EIKx6MVlFnEEEIKx6MVlFnAAABAGcB1wD/AvUACgAAEzU0NjcVBgYHMxVnTUsiKAY8AddWUWcQ
QQgrHowAAAEAZwHLAP8C6QAKAAATNTY2NyM1MxUUBmchKQU7hE0By0EIKx6MVlFnAAIALQBIAnQB0wAFAAsAADcnNzMHFzMnNzMH
F8aZmZGYmIyZmZGYmEjFxsbFxcbGxQAAAgAuAEgCdQHTAAUACwAAJTcnMxcHITcnMxcHAUuYmJCamv5TmJiQmppIxcbGxcXGxsUA
AAEALQBIAVcB0wAFAAA3JzczBxfGmZmRmJhIxcbGxQAAAQAuAEgBWAHTAAUAADc3JzMXBy6YmJCamkjFxsbFAAACAGABzgGRAukA
AwAHAAATAzMDMwMzA3ERdhBmEXYQAc4BG/7lARv+5QABAGABzgDWAukAAwAAEwMzA3ERdhABzgEb/uUAAgAy/yYDhgJ9AEUAVAAA
BSIuAjU0PgIzMh4CFRQGBiMiJiYnFw4CIyImJjU0NjYzMhYXBzUzFRQWMzI2NTQuAiMiDgIVFB4CMzI2NxcGAzI2NjU0JiciBgYV
FBYWAeRennZAQHaeXV6abzwtTzUiQy0CGAouPSE6Xzk4YT0xTg0KWxwYISApTnNLSXdXLzFYd0YvVyQuXpAiNB1AMiE2Hx812j5y
nV9enXE/QHKcXEFfMxs4LjIZIxM3YT08ZDwlHyJc/SQmN0BFdVcxMVh2R0h5WDAXF1g6ATogNyEzRAEeNiMiNyAAAAEATP/0AtwC
9QA/AAAFIiYmNTQ+Ajc3PgI1NCYjIgYVFBYWFwEjAS4CNTQ2NjMyFhYVFAYGBwcOAhUUFjMyPgI3NzMHDgMBNEVoOyU2NRJBIDUg
KyEgLRcgDwGLnf6zFy4eN1s2N1k1M0cgQxYxIjUuHCwiGAp1iYcPLD5VDDJbPTNLNSIKIxEjKx0hLS0iGTApEP5HAW0ZO0gsOlcv
MFQ2N001EigMJTMkKzETHSEOqtIZOjMhAAABAEn/nAGxAukACwAABREiJiY1NDY2MzMRASlDZTg4ZUOIZAGaN2JAQWI3/LMAAgAc
/58B7gL1ACUASwAABSImJzcWFjMyNjU0JiYnJyYmNTQ2NjMHIgYVFBYWFxcWFhUUBgYDNTI2NTQmJicnJiY1NDY2MzIWFwcmJiMi
BhUUFhYXFxYWFRQGBgEXW4YaYxhPMScvEiATXkhLNl89ASUqFCUZUEdMNmFAJy8TJRtQSEs2Xz1OfBtkD0grJSoTIBJdR0w2YWFX
Si8wNyIeERgRBRsUVzo0TixJKyMWIBcHFxVWPDNOLAEARismFiAYBxcUVzo0TixMRy8nLyEbEhkOBhsVVjwzTiwAAAMAVP/0A1YC
9QATACcARQAABSIuAjU0PgIzMh4CFRQOAicyPgI1NC4CIyIOAhUUHgI3IiYmNTQ2NjMyFhYXByYmIyIGFRQWMzI2NxcOAgHWUIxq
PDtqjFFPi2o8O2qLUD1pUC0tUGk9PmpQLS1QakI6Xzc3XjstSTIKWgotITE7OzEgLgpaCjJJDDxqjFBQimo7O2mLUFCMajxdLVBq
PjxqUC0tUGk9PmpQLVI3Xzw9XjYdMiAjGCFDNTVDIBgjIDIdAAAEAFQBDwJUAxAAEAAgAC4ANwAAASImJjU0NjYzMh4CFRQGBicy
NjY1NCYmIyIGBhUUFhYnETMyFhUUBgcXIycjFTUzMjY1NCYjIwFVR3VFRXVHNVxGKER0RzNUMjNTMzVUMjJWOncsOh0WOU8zFy8M
Dw8MLwEPRnVGSHREJ0ZeNUZ1RkcyVTM0VTIzVTM0VTEzAQ8rMB8mC2RcXJoQCwwPAAACAEoBKgOhAukABwAXAAATESM1IRUjETMR
MxcjNzMRIxEXByMnNxG3bQFHbI5rqDKhbG0trxCnJgEqAWBfX/6gAb/W1v5BAUoJ2NgJ/rYAAAIAZAGnAbMC9QAPABsAAAEiJiY1
NDY2MzIWFhUUBgYnMjY1NCYjIgYVFBYBCy5MLS1MLi9MLS1MLyAtLh8gLCwBpy1LLy5MLS1MLi9LLVosISEsLCEhLAABAIMBzgD5
AukAAwAAExEzA4N2EAHOARv+5QAAAgCDAc4BswLpAAMABwAAExEzAzMRMwODdhBVdQ8BzgEb/uUBG/7lAAEAg/9CAQgDTQADAAAX
ETMRg4W+BAv79QAAAgCD/0IBCANNAAMABwAAExEzEQMRMxGDhYWFAawBof5f/ZYBov5eAAIAJwAAAjoC6QAfACMAACUiJiY1NDY2
MzIWFhcHJiYjIgYGFRQWFjMyNjcXDgIHETMRAUNRgUpKgVE6ZEkQcw9HLitDJiZDKy9GD3MQSGRoVVlLgVFRgEopRzAzKTIqSjAv
SyoyKjQuSCpZAun9FwACACcACwIsAhAAIwAzAAA3JzcmJjU0NjcnNxc2NjMyFhc3FwcWFhUUBgcXBycGBiMiJic3MjY2NTQmJiMi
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
AAQALAC6AAMAAQQJAAUAOgCAAAMAAQQJAAYAKABYAAMAAQQJAA4ANgAiAAMAAQQJAQMADAAWAAMAAQQJAQkACAEkAAMAAQQJAQsA
DAAKAAMAAQQJAQwACgAAAFIAbwBtAGEAbgBJAHQAYQBsAGkAYwBXAGUAaQBnAGgAdABoAHQAdABwAHMAOgAvAC8AcwBjAHIAaQBw
AHQAcwAuAHMAaQBsAC4AbwByAGcALwBPAEYATABQAGwAdQBzAEoAYQBrAGEAcgB0AGEAUwBhAG4AcwAtAEIAbwBsAGQAVgBlAHIA
cwBpAG8AbgAgADIALgAwADcAMQA7AGcAZgB0AG8AbwBsAHMAWwAwAC4AOQAuADMAMABdAFAAbAB1AHMAIABKAGEAawBhAHIAdABh
ACAAUwBhAG4AcwAgAEIAbwBsAGQAMgAuADAANwAxADsAVABPAEsATwA7AFAAbAB1AHMASgBhAGsAYQByAHQAYQBTAGEAbgBzAC0A
QgBvAGwAZABCAG8AbABkAFAAbAB1AHMAIABKAGEAawBhAHIAdABhACAAUwBhAG4AcwBDAG8AcAB5AHIAaQBnAGgAdAAgADIAMAAy
ADAAIABUAGgAZQAgAFAAbAB1AHMAIABKAGEAawBhAHIAdABhACAAUwBhAG4AcwAgAFAAcgBvAGoAZQBjAHQAIABBAHUAdABoAG8A
cgBzACAAKABoAHQAdABwAHMAOgAvAC8AZwBpAHQAaAB1AGIALgBjAG8AbQAvAHQAbwBrAG8AdAB5AHAAZQAvAFAAbAB1AHMASgBh
AGsAYQByAHQAYQBTAGEAbgBzACkAAgAAAAAAAP9lACgAAAAAAAAAAAAAAAAAAAAAAAAAAAEdAAAAJADJAQIAxwBiAK0AYwCuAJAA
JQAmAGQAJwDpACgAZQDIAMoAywApACoAKwAsAMwAzQDOAM8ALQAuAC8AMAAxAGYAMgDQANEAZwDTAJEArwCwADMA7QA0ADUANgA3
ADgA1ADVAGgA1gA5ADoAOwA8AOsAPQBEAGkAawBsAGoAbgBtAKAARQBGAG8ARwDqAEgAcAByAHMAcQBJAEoASwBMANcAdAB2AHcB
AwB1AE0BBABOAE8AUABRAHgAUgB5AHsAfAB6AKEAfQCxAFMA7gBUAFUAVgCJAFcAWAB+AIAAgQB/AFkAWgBbAFwA7AC6AF0BBQEG
AQcAwADBAJ0AngATABQAFQAWABcAGAAZABoAGwAcAQgBCQEKAQsBDAENAQ4BDwEQAREBEgETARQBFQEWARcBGAEZARoBGwEcAR0B
HgEfASABIQEiASMBJAElALwA9AD1APYBJgEnASgBKQEqASsAAwEsAS0BLgEvATAAEQAPAB0AHgCrAAQAowAiAKIAwwExAIcADQAG
ABIAPwAQALIAswBCAAsADABeAGAAPgBAAMQAxQC0ALUAtgC3AKkAqgC+AL8ABQAKACMACQCIAIYAiwCKAIwAgwEyATMAXwDoAIQA
vQAHATQAhQCWATUADgDvAPAAuAAgACEAHwCTAGEApABBATYACAE3ATgBOQE6ATsBPAE9AT4BPwFAAUEBQgFDAUQBRQFGAUcBSAFJ
AUoBSwFMAU0AjgBDAI0A2ADdANkA2gDeBkFicmV2ZQlpLmxvY2xUUksHdW5pMDIzNwNmX2YFZl9mX2kFZl9mX2wHemVyby50ZgZv
bmUudGYGdHdvLnRmCHRocmVlLnRmB2ZvdXIudGYHZml2ZS50ZgZzaXgudGYIc2V2ZW4udGYIZWlnaHQudGYHbmluZS50Zgl6ZXJv
LmRub20Ib25lLmRub20IdHdvLmRub20KdGhyZWUuZG5vbQlmb3VyLmRub20JZml2ZS5kbm9tCHNpeC5kbm9tCnNldmVuLmRub20K
ZWlnaHQuZG5vbQluaW5lLmRub20JemVyby5udW1yCG9uZS5udW1yCHR3by5udW1yCnRocmVlLm51bXIJZm91ci5udW1yCWZpdmUu
bnVtcghzaXgubnVtcgpzZXZlbi5udW1yCmVpZ2h0Lm51bXIJbmluZS5udW1yB3VuaTIwODEHdW5pMjA4Mgd1bmkyMDgzB3VuaTAw
QjkHdW5pMDBCMgd1bmkwMEIzB3VuaTAwQTAHdW5pMjAwMgd1bmkyMDA5B3VuaTIwMEICQ1IWcGVyaW9kY2VudGVyZWQubG9jbENB
VAZtaW51dGUGc2Vjb25kBEV1cm8HdW5pMjIxNQd1bmkwMEI1B2Fycm93dXAJYXJyb3dkb3duB3VuaTAzMDgLdW5pMDMwODAzMDAL
dW5pMDMwODAzMDELdW5pMDMwODAzMDQHdW5pMDMwNwlncmF2ZWNvbWIJYWN1dGVjb21iB3VuaTAzMDIHdW5pMDMwNgd1bmkwMzBB
CXRpbGRlY29tYgt1bmkwMzAzMDMwOBN0aWxkZWNvbWJfYWN1dGVjb21iC3VuaTAzMDMwMzA0B3VuaTAzMDQLdW5pMDMwNDAzMDgL
dW5pMDMwNDAzMDALdW5pMDMwNDAzMDENaG9va2Fib3ZlY29tYgxkb3RiZWxvd2NvbWIHdW5pMDMyNwAAAAABAAH//wAPAAEAAABC
AAAADAAAAA4ABQAuACAAIAAYABgAAgABAHkAfQAAAAEABAABAUkAAgAKAAYAAQLFAAEBYwABAAQAAQGWAAIADAABACgAAQAqACoA
AQAsAEYAAQBIAFYAAQBYAGQAAQBmAGYAAQBoAGoAAQBsAHgAAQB5AH0AAgEAAQMAAwEFAQYAAwEKARMAAwAAAAEAAAAKACYAQAAC
REZMVAAObGF0bgAOAAQAAAAA//8AAgAAAAEAAmtlcm4AFG1hcmsADgAAAAEAAQAAAAEAAAACBNAABgAEAAAAAQAIAAEErAQAAAIE
NAAMAHED7gPoA+4D6APuA+gD7gPoA+4D6APuA+gD7gPoA+4D6APiA9wD1gPQA8oDxAPKA8QDvgO4A74DuAOyA6wDsgOsA7IDrAOy
A6wDsgOsA6YDoAOaA5QDjgOIA4IDfAOCA3wDggN8A4IDfAOCA3wDdgNwA2oDZAOCA14DWANSA0wDRgNMA0YDQAM6A0ADOgNAAzoD
QAM6A0ADOgNAAzoDQAM6AzQDLgNAAzoDKAMiAxwDFgMQAwoDBAL+AwQC/gMEAv4DBAL+AwQC/gL4AvIC7ALmAuAC2gLUAs4C1ALO
AsgCwgK8ArYCvAK2ArwCtgK8ArYCvAK2ArwCtgK8ArYCsAKqA9YCpAKeApgCngKYApICpAKMAoYCjAKGAowChgKMAoYCjAKGAoAC
egJ0Am4CaAJiAAACXAJWAlACVgJQAlYCUAJWAlACVgJQAlYCUAJKAkQCaAI+AmgCXAI4AjICLAJiAiwCYgImAiACJgIgAiYCIAIm
AiACJgIgAiYCIAImAiACGgKkAhoCpAIUAlwCDgIIAgIB/AIsAmICLAJiAiwCYgIsAmICLAJiAfYB8AHqAeQB3gHYBI4B0gSOAdIE
jgHSAcwBxgABAPQAAAABAPQCIAABAhgAZAABARcAAAABARcCIAABAboAAAABAboCIAABARsAAAABARsCIAABAS4AAAABALUCnAAB
AQEAAAABAQECIAABANQCIAABAVACIAABAUcAAAABAUcCIAABASkCIAABAc4AAAABAc4CIAABASAAAAABAH7/EAABAH4CIAABAHIA
AAABAHICIAABAH4AAAABASkAAAABAH4C6QABAUb/EAABAUYCIAABAMsAAAABAM4C6QABATMAAAABATMCIAABAU4DBgABAUMAAAAB
AUMCIAABAVAAAAABAeQAAAABAeQCIAABASMAAAABAScCIAABAR4AAAABAR4C6QABAUoAAAABAUoC6QABAUsAAAABAUsC6QABAf4A
AAABAf4C6QABAV0AAAABAV0C6QABAWcAAAABAWcC6QABAQ8AAAABAQ8C6QABAVIAAAABAT8C6QABAUkAAAABAUkC6QABAUQAAAAB
AUQC6QABAbcAAAABAbcC6QABAXIAAAABAXIC6QABAb8AAAABAb8C6QABASsAAAABAVQAAAABAVQC6QABANAAAAABAQAC6QABAIwA
AAABAIwC6QABAW8AAAABAW8C6QABAZQAAAABAZQC6QABASUAAAABASUC6QABAUAAAAABAUAC6QABAXkAAAABAXkC6QABAaYAAAAB
AaYC6QABAVoAAAABAVoC6QABAfAAAAABAfAC6QABAWQAAAABAWQC6QACAAgAAQAoAAAAKgAqACgALABGACkASABWAEQAWABkAFMA
ZgBmAGAAaABqAGEAbAB4AGQAEAAAAHIAAABsAAAAbAAAAHIAAABmAAAAYAAAAFoAAABaAAAAWgAAAFoAAABUAAAAcgAAAGYAAABO
AAAASAABAEIAAQC/AAAAAQDzAiAAAQEeAiAAAQEcAiAAAQFAAiAAAQC8AiAAAQElAiAAAQEtAiAAAQEsAiAAAgADAQABAwAAAQUB
BgAEAQoBEwAGAAIACAACC7YACgACCKwABAAACjoJCgAmAB0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAD/+QAA
AAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAD/9gAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAP/+AAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAD/
4v/iAAD/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAP/2AAAAAAAAAAAAAP/0AAAAAP/2AAAAAAAA
AAAAAAAA//YAAP/2/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAD/7AAA//b/
4gAA/+wAAAAAAAD/7AAA/+IAAP/2AAD/uv/O/+z/2AAA/+IAAAAAAAD/yf/Y/9j/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AEsAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAA/9gA
AAAAAAAAAAAAAAAAAAAAAAAAAP/+AAAAAAAAAAD/7AAAAAAAAAAAAAAANQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAA//kAAAAAAAAAAAAAAAAAAAAA/+L/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAA8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAA//YAAAAAAAAAAAAA//YAAAAAAAD/9v/s
AAD//gAAAAAAAAAAAAAAAAAAAAD/7AAA//v//gAAAAAAAAAAAAAAAAAAAAAAAAAAAEYAAAAAAAAAAAAAAAAAAAAAAAAASwAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABGAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAA8ADwAAAAtAAAAsgAAAAAAAAAAAAAAAAAAAAAAAABBAAAAAAAAAAAAAAAAAAD/+wAAAAAAAAAA//kAAAAAAAAAAAAAAAAA
AAAA/+oAAAAA//YAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAA
AAAAAAAAAAAAAP/2AAD/pP+6/87/4v+6/87/ugAAAAAAAAAA/+IAWP/i/7AAAAAA/+IAAP+m/9P/zgAA/9gAAAAAAAD/zgAA//b/
9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+6/8T/2P/i/8T/2P/OAAAAAAAA
AAD/7ABsAAD/xAAAAAD/4gAA/9H/2P/OAAD/2AAAAAAAAP/OAAAAAAAAAAD/7AAA/9gAAAAAAAD/7AAA/+IAbAAAAAD/pv/E/+L/
ugAA/8QAAAAAAAD/xwAAAAD/xAAAAAD//gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAWgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+z/9gAA/+IAAP/iAAAAAAAAAAAAAP/YAET/9v/2
AAAAAP/sAAAAAP/OAAAAAAAAAAAAAAAA/9gAAP/g/9j/4v/s/9j/9v/YAAAAAAAAAAAAAABa//b/zgAAAAD/9gAAAAAAAP/sAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7AAAAAAAAAAAAAAALQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2/+wAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2P/sAAD/9gAA
AAAAAAAAAAAAAAAAAAD/9gAA//H/+QAAAAD//gAAAAD/9gAAAAAAAAAZAF0AAAAAAAAAAP/2AAD/4gAAAAAAAAAAAAAAAAAAAAAA
AP/0/+r/9v/2/+L/2P/OAAAAAAAAAAAAAAA8AAD/2AAAAAAAAAAA//QAAP/sAAD/4AAAAAAAAP/iAAD/7P/gAAAAAAAAAAD/xAAA
AAAAAAAAAAAADwAA/+z/7AAAAAAAAP+wAAAAAAAA/7UAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/8kAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAACAA8AAQA0AAAA
NgA2ADQAOABFADUARwBNAEMATwBZAEoAWwBnAFUAaQBsAGIAcgBzAGYAdQB6AGgAfAB8AG4A1ADXAG8A3ADeAHMA4QDhAHYA6gDs
AHcA7wDvAHoAAgAyAAEACQAHAAsADAAEABUAFQAEABwAHAAYACIAKQAEACwALAAEAC4ALgAOAC8ALwARADAANAAKADYANgATADgA
OQAQADsAQgACAEMAQwALAEQATAABAE0ATQASAE4ATgABAE8ATwALAFAAUgAIAFMAVAANAFUAVgAIAFcAVwAXAFgAWAAIAFkAWQAL
AFoAWgAJAFsAXQAFAF4AZQABAGYAZgAFAGcAZwALAGgAaAABAGkAaQAFAGoAagAPAGwAbAAMAG0AcQADAHIAcgAcAHMAcwAVAHUA
dwAGAHgAeAAWAHkAfQASALgAuQAUALwAvAAUANIA0wAUANQA1AAaANUA1gAbANcA1wAaANwA3QAZAN4A3gAEAOEA4QAPAOoA6wAB
AOwA7AAOAO8A7wAQAAIAPQABAAgABwAJAAkACAAKAAoAHwALAAwAFAANAA4ABAAPABMACAAUABQAIQAVABUACwAWABsAAQAcABwA
HAAdAB0AGgAeAB4AFgAfACEAAQAiACgABAApACkACAAqACsAIgAsACwABAAtAC0ADQAuAC4AEQAvAC8AFQAwADQACgA2ADYAGwA4
ADkAEwA6ADoAGQBCAEIAAgBDAEMABQBEAEUAFwBHAEcABQBIAEwAAgBNAE0AIABPAE8AAwBQAFIADABTAFQAEABVAFYADABXAFgA
DwBZAFkAHQBbAF0AAwBeAGQABQBlAGUAAgBmAGcABQBpAGkACQBqAGoAEgBrAGsAHwBsAGwADgByAHIABgBzAHMAHgB1AHcABgB4
AHgAGAB5AHkAIAB6AHoADAB8AHwADADUANQAJADVANYAJQDXANcAJADcAN0AIwDeAN4ABADhAOEAEgDqAOoAFwDrAOsABQDsAOwA
EQDvAO8AEwABAKIABAAAAEwE6gTqBOoE6gTqBOoE6gTqBNwEzgTOBMgEwgS8BM4EzgTOBM4EzgTOBM4EtgS2BM4EwgSsBKYDXANW
AngCcgJyA1YCbAJsA1YDVgNWA1YDVgJaAmwCbAJsAmwCbAJsAmwDVgJsAmwCVATcAd4CWgHYAdIBzAGqAYwBhgGGAYYBcAFKAUQB
RAFEAYYBhgTOAT4CVAJsBKwCcgABAEwAAQACAAMABAAFAAYABwAIAAoADQAOABQAFQAeACIAIwAkACUAJgAnACgAKgArACwALQAu
AC8ANQA2ADcAOAA5AEIAQwBHAEgASQBKAEsATABNAF4AXwBgAGEAYgBjAGQAZQBmAGcAagBrAHQAeQCBAIIAhgCHAIkAuAC5ALwA
vgDAAMwAzgDQANIA0wDeAN8A4QDrAOwA7wABAC//swABAFcAZAAJAC7/wgAv/7oANf+mADb/pgA4/4EAOf+BAFcARgDs/8IA7/+B
AAUANf/MADb/zAA4/6YAOf+mAO//pgABAIH/3QAHAIT/8QCG/+wAuP/dALn/3QC8/90A0v/dANP/3QAIAIT/xACF/+wAhv/OALj/
wgC5/8IAvP/CANL/wgDT/8IAAQCJ//QAAQCE//YAAQCG//YAHQA7//YAPP/2AD3/9gA+//YAP//2AED/9gBB//YAQv/2AET/7ABF
/+wARv/sAEf/7ABI/+wASf/sAEr/7ABL/+wATP/sAE7/7ABe/+wAX//sAGD/7ABh/+wAYv/sAGP/7ABk/+wAZf/sAGj/7ADq/+wA
6//sAAEAdP/vAAQAvwAeAM0ARgDPAGQA0QAoAAEAdP/sAAEAdP/EADcAC//iAAz/4gAV/+IAIv/iACP/4gAk/+IAJf/iACb/4gAn
/+IAKP/iACn/4gAs/+IARP/sAEX/7ABG/+wAR//sAEj/7ABJ/+wASv/sAEv/7ABM/+wATf/vAE7/7ABTAFoAVABaAF7/7ABf/+wA
YP/sAGH/7ABi/+wAY//sAGT/7ABl/+wAaP/sAGr/7ABs/+IAbf/2AG7/9gBv//YAcP/2AHH/9gBy/+8Ac//nAHX/4gB2/+IAd//i
AHn/7wB6/+8Ae//vAHz/7wB9/+8A3v/iAOH/7ADq/+wA6//sAAEAdP/2AFIAAf/TAAL/0wAD/9MABP/TAAX/0wAG/9MAB//TAAj/
0wAJ/9MAC//sAAz/7AAV/+wAIv/sACP/7AAk/+wAJf/sACb/7AAn/+wAKP/sACn/7AAs/+wALv/+ADv/2AA8/9gAPf/YAD7/2AA/
/9gAQP/YAEH/2ABC/9gARP/OAEX/zgBG/84AR//OAEj/zgBJ/84ASv/OAEv/zgBM/84ATf/vAE7/zgBTAGcAVABnAFv/4gBc/+IA
Xf/iAF7/zgBf/84AYP/OAGH/zgBi/84AY//OAGT/zgBl/84AZv/iAGj/zgBp/+IAav/OAGz/9gBt/+IAbv/iAG//4gBw/+IAcf/i
AHL/7AB0/+wAeP/sAHn/7wB6/+8Ae//vAHz/7wB9/+8AuP/OALn/zgC8/84A0v/OANP/zgDe/+wA4f/OAOr/zgDr/84A7P/+AAEA
dP/OAAIANQAAAHT/7AABADf/7AABADX/ugABADX/9gABAHT/2AADADX/7AA3/+IAdP/sAAMANf/sADf/7AB0//YAAQA1/9MAAAAB
AAAACgCsAUAAAkRGTFQAiGxhdG4ADgBkAAhBWkUgAExDQVQgADRDUlQgAExLQVogAExNT0wgAH5ST00gAH5UQVQgAExUUksgAEwA
AP//AAkAAAABAAMABAAFAAcACAAJAAoAAP//AAkAAAABAAMABAAFAAYACAAJAAoAAP//AAgAAAACAAMABAAFAAgACQAKAAQAAAAA
//8ACAAAAAEAAwAEAAUACAAJAAoAC2NhbHQAjmNjbXAAhGNjbXAAeGRub20AcmZyYWMAaGxpZ2EAYmxvY2wAXGxvY2wAVm51bXIA
UHBudW0ASnRudW0ARAAAAAEADgAAAAEADQAAAAEABwAAAAEABQAAAAEABAAAAAEADwAAAAMACQAKAAsAAAABAAgAAAAEAAAAAQAD
AAMAAAADAAAAAQADAAAAAQAQABIChgIGAfgB0gG+AYIBdAFcAU4BOgFcAPIA5ADMAL4AegBAACYAAQAAAAEACAACAAoAAgDzAPIA
AQACAHQAyAAGAAAAAgAiAAoAAwABASAAAQASAAAAAQAAABEAAQABAMgAAwABAQgAAQASAAAAAQAAABEAAQABAHQABAAIAAEACAAB
ADYAAQAIAAUAJgAeABgAEgAMAH0AAgBaAHwAAgBQAHkAAgBNAHsAAwBNAFoAegADAE0AUAABAAEATQABAAAAAQAIAAEApAAKAAEA
AAABAAgAAQAG//YAAgABAIoAkwAAAAEAAAABAAgAAQA+//YABgAAAAIAJgAKAAMAAQASAAEALgAAAAEAAAAMAAIAAQCUAJ0AAAAD
AAEAHAABABIAAAABAAAADAACAAEAngCnAAAAAQABAKgAAQAAAAEACAABAAb/4gABAAEAxgABAAAAAQAIAAEAFAAUAAEAAAABAAgA
AQAGAB4AAgABAIAAiQAAAAEAAAABAAgAAQAWAAEABgAAAAEACAABAAgAAQAOAAEAAQDBAAIAFgAGAAEAHgABAAEAHgABAAAABgAB
AFoAAQABAFoAAQAAAAYAAQAAAAEACAABAAYABQABAAEAUAACAAAAAQAIAAEACgACABgAEgABAAIAfAB9AAIATQBaAAIATQBQAAEA
AAABAAgAAQB+AAEABgAAAAEACAACAHAAbABcADQAAgAAABAAAgAWAAYAAAABAAIAAgABAAEAAAACAAAAAQABAAEAAQAAAAIAAgAG
AQABAAABAQUBBgABAQoBCgABAQ4BDgABARIBEgABARMBEwACAAIAAgBQAFAAAQBXAFcAAQACAAAAAQACAFAAVwAEAAAAAQAIAAEA
WgADAEAAJgAMAAMAFAAOAAgBEAACAQUBDwACAQABEQACAQYAAwAUAA4ACAENAAIBDgELAAIBAAEMAAIBBgADABQADgAIAQMAAgEO
AQEAAgEFAQIAAgEGAAEAAwEAAQoBDgAAAAEAAQAIAAIAAAAUAAIAAAAkAAJ3Z2h0AQMAAGl0YWwBCwABABQABAADAAEAAgEMAAAA
AAABAAAAAQAAAAABCQK8AAA=
```

### `assets/fonts/PlusJakartaSans-ExtraBold.ttf`
```base64
AAEAAAAQAQAABAAAR0RFRg1ECAMAAFi0AAAAjkdQT1MxH3vgAABZRAAAFYBHU1VC6lHzGAAAbsQAAAQyT1MvMmECJQQAAAGIAAAA
YFNUQVTmU8wVAABy+AAAAERjbWFwdeiWBwAABlwAAAK0Z2FzcAAAABAAAFisAAAACGdseWZbV6sbAAALVAAARTpoZWFkL/84pwAA
AQwAAAA2aGhlYQgFAsgAAAFEAAAAJGhtdHhYGTriAAAB6AAABHRsb2NhkNeiBQAACRgAAAI8bWF4cAEqAJwAAAFoAAAAIG5hbWVD
CW8rAABQkAAAAvZwb3N0F1FvPAAAU4gAAAUhcHJlcGgGjIUAAAkQAAAABwABAAAAAhItWOYg2l8PPPUIAwPoAAAAAN2xLBgAAAAA
50G2YP9T/xAEoQQPAAAABgACAAAAAAAAAAEAAAQO/yIAAAS3/1P90QShAAEAAAAAAAAAAAAAAAAAAAEdAAEAAAEdAFUABQBFAAQA
AQAAAAAAAAAAAAAAAAADAAEABAJIAyAABQAAAooCWAAAAEsCigJYAAABXgAoAUgAAAAAAAAAAAAAAACAAABnAAAAagAAAAAAAAAA
VE9LTwDAAA0iFQQO/yIAAAUQAWQgAAGTAAAAAAIiAukAAAAgAAMCgAA8AtwACwLcAAsC3AALAtwACwLcAAsC3AALAtwACwLcAAsD
4QALArIAQgMEACwDBAAsAuMAQgLjAAwCTQBCAk0AQgJNAEICTQBCAk0AQgJLAEIDJAAsAtwAQgEfAEIBHwBCAR//wgEf/9IBH//f
AYwAIQKvAEICIwBCA5AAQgLmAEIC5gBCA24ALANuACwDbgAsA24ALANuACwDbgAsA24ALAS3ACwCiQBCAo8APANuACwCmwBCAocA
IQIoAAsC1AA5AtQAOQLUADkC1AA5AtQAOQLIAAsECAALAqoACwKgAAsCoAALAjcACwJHACECRwAhAkcAIQJHACECRwAhAkcAIQJH
ACEDwQAhAqEANwJjACECYwAhAqEAIQKLACECYwAhAmMAIQJjACECYwAhAmMAIQGaAB0CiAAhAlcANwEEADcA7gAsAO4ALADu/6kA
7v+5AO4ALADu/8YBBP+/AQT/vwJKADcBBAA3A6EANwJXADcCVwA3AosAIQKLACECiwAhAosAIQKLACECiwAJAosAIQQVACECoQA3
AqEANwKhACEBggA3AgMAFgKOAEIBpQASAlcALAJXACwCVwAsAlcALAJXACwCRgALA5AACwJGAAsCWgALAloACwJaAAsB7AALAyoA
HQQOAB0ELgAdAn4AHQKeAB0BugAhAeEAIQK8ADIBnQAZAlQAJQJkABsClgAgAmYAJAJcACUCNAAbAnkALwJcACUCWAAbAlgAHAJY
ACwCWAAdAlgAEwJYACYCWAApAlgAKwJYACoCWAApAX4AFgEYAA4BTgAOAVoACgGLABwBWgAXAVsAFgE9AAsBdQAfAVsAFgF+ABYB
GAAOAU4ADgFaAAoBiwAcAVoAFwFbABYBPQALAXUAHwFbABYAyv9TAzAADgNtAA4DrwAKAT8ADgGUAA4BpQAKAT8ADgGUAA4BpQAK
ALQAAAC0AAAB9AAAAM0AAAAAAAAAtAAAAZgAgQGCAG4BmACBAawAgQMoAIEBkAB9AZAAfQJjAD0CYwBGAZgAgQEDADQCugCBAjAA
UQO8AEYCFAAUAhQAFAJ6AFwCrABcA/YAXAKsAFwBlwBFAZcAKgGpADABqQA7AcEAbgHBADsBggBuAl4AbgJeAG4CXgBuAYIAbgGC
AG4CzgAyAs4AMwGiADIBogAzAhQAZQFNAGUDngAsAy0AUwJrAFECFwAWA7gAWwK2AFsERABSAigAagGNAIoCVACKAaoAigGqAIoC
YwAhAlQAIQKHACEC/wAWAp4AIQKgAAsCcABCAqYAWQKmAHICpgBoAqYAWQKmAHICpgByAqYAWQKmAFkCpgBaAqYAWQKmAGECVwAs
BC4AUALSAFgC0gCcAAAAgQAAAIEAAACBAAAAgQAAAIEAAACBAAAAgQAAAIEAAACBAAAAgQAAAIEAAACBAAAAgQAAAIEAAACBAAAA
gQAAAIEAAACBAAAAgQAAAIEAAACBAjcAgQGHAIEBhwCBAjEAgQF7AIECHACBAcwAgQF9AIEAAAACAAAAAwAAABQAAwABAAAAFAAE
AqAAAABEAEAABQAEAA0ALwA5AH4ArAD/AQIBMQFTAsYC2gLcAwEDBAMJAyMgAiAJIAsgFCAaIB4gIiAmIDMgOiBEIKwhIiGRIZMi
EiIV//8AAAANACAAMAA6AKAArgECATEBUgLGAtoC3AMAAwMDCAMjIAIgCSALIBMgGCAcICIgJiAyIDkgRCCsISIhkSGTIhIiFf//
AKoAAABQAAAAAAAA/wH/IAAA/lL+P/4+/gUAAAAA/fDgsuCs4KvgtgAAAADgoeCW4LTgoeBk4EHfwt9t32ze4N7bAAEAAABCAAAA
XgDmAP4AAAAAAZwAAAAAAAAAAAGWAZgAAAAAAAAAAAAAAZABlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACyAL0A3ADFAOwA/QDf
AN0AzADNAMQA8QC5AMgAuADGALoAuwD3APUA9gC/AN4AAQAKAAsADQAPABQAFQAWABcAHAAdAB4AHwAgACIAKgAsAC0ALgAvADAA
NQA2ADcAOAA6ANAAxwDRAPsAywEWADsAQwBEAEYASABNAE4ATwBQAFcAWQBaAFsAXABeAGYAaABpAGoAbABtAHIAcwB0AHUAeADO
AOgAzwD5ALMAvgDqAO4A6wDvAOkA4QEVAOIAfgDYAPoA4wEbAOUA+ACwALEBFwD8AOAAwQEcAK8AfwDZAKoAqQCrAMAABgACAAQA
CAAFAAcACQAMABMAEAARABIAGwAYABkAGgAOACEAJgAjACQAKAAlAPMAJwA0ADEAMgAzADkAKwBrAD8APAA9AEEAPgBAAEIARQBM
AEkASgBLAFYAUgBTAFQARwBdAGIAXwBgAGQAYQD0AGMAcQBuAG8AcAB2AGcAdwApAGUBCgEOAQABEgDWANcA0gDUANUA07gB/4Ww
BI0AAAAAIQA7AEcAUwBfAGsAdwCDAI8AsgDmARoBJgFJAXQBigGWAaIBrgG6Ac4CCgIhAi0COQJFAlECXQJ0ApECoALAAtkC5QMf
AysDNwNDA08DkAOcA+gEDgQ1BHYEogTnBPgFHAUoBTQFQAVMBWAFfwWdBbQFwAXWBhcGIgYtBjgGQwZOBlkGzAcFBzcHQgd7B80I
CggVCCAIKwg2CFsIqAjOCOAI7Aj3CQMJDwkaCSYJSAlkCYEJjQnKCfAJ+wotCjgKQwpOClkKkgqdCwMLPAt1C68LyAwKDEoMcgyY
DKMMrgy5DMQM1wz3DRINOg1FDVANaQ2sDfYOQA5rDpYO0A8CDzQPQw9vD6UPww//ED0QTxCqEOcRDREgEUwRghGgEdwSGhIsEocS
xBLvEv0TJhNVE28TpRPZE+oUNRRoFJQUoxTNFP0VGBVPFYMVlRXgFhQWIhYyFkIWUhZgFooWuxbEFs0W1hbWFtYW1hbWFtYW1hbh
FvYXBxciFzIXRRdZF5EXyhfWF+wYCRgmGFUYZBhzGH8YixiXGKMYvRjXGQkZOxlMGV0ZchmVGboZ3xn1GgoaIxo9Gk0aXRpyGoAa
9BtQG2cb1Bw2HIccrxzbHOkc/R0KHR4dVh2lHfEeMR5bHn8ejh6iHq4exx7fHvIfBR8ZHzQfWh9qH30fpiAMICUgQCBRIGkggSCZ
IKUgsiC/INAg7SETITghaCGUIcAhzSHlIfgiCyItIjkiXSJlIm0idSJ9IoUijSKVIp0ABAA8AAACRALpAAMABwALAA8AABM1IRUB
NSEVJTUhFSU1IRU8Agj9+AII/fgCCP34AggCo0ZG/V1GRuFGRuFGRgAAAgALAAAC0QLpAAcACwAAMxMzEyMnIQcTMwMzC/zO/Kky
/u8yXbtyKgLp/ReYmAEfAWAA//8ACwAAAtED+wImAAEAAAAHAQYAowDH//8ACwAAAtED9gImAAEAAAAHAQgAFgDM//8ACwAAAtED
8QImAAEAAAAHAQcAHwDH//8ACwAAAtED3QImAAEAAAAHAQAALwDH//8ACwAAAtED+wImAAEAAAAHAQUAPADH//8ACwAAAtEEDwIm
AAEAAAAHAQkAawDH//8ACwAAAtED8QImAAEAAAAHAQoAGwDHAAIACwAAA8sC6QAPABMAADMTIRUhFSEVIRUhByE1IwcTMxEjC/wC
xP6mAUb+ugFaAf4M8TJdxlwC6Yeph6uHmJgBHwFDAAADAEIAAAKRAukAEQAaACMAADMRITIWFhUUBgc1HgIVFAYjJzMyNjU0JiMj
NTMyNjU0JiMjQgE7TW46Nj47QBiSgqCyLzg4L7KrJCsrJKsC6TRhRTFZHkwXQEspbnqHNissNocpIiIpAAEALP/0AuMC9QAhAAAF
Ii4CNTQ+AjMyFhYXByYmIyIGBhUUFhYzMjY3Fw4CAaRQiWY5OGaJUVGBWhOJE19EQmQ3N2RCRF8TiRNagQw6aIxTU41nOTZaN0I2
Rz5tSUluPkc2QjdaNgD//wAs/xAC4wL1AiYACwAAAAcBFAC4AAAAAgBCAAACwgLpAAoAFQAAMxEzMhYWFRQGBiMnMzI2NjU0JiYj
I0LzebJiYrJ5WFxJajs7aklcAulgqGxsqWCHO2tISWo6AAMADAAAAsIC6QADAA4AGQAAEzUhFQERMzIWFhUUBgYjJzMyNjY1NCYm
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
AAMAHQAAA+IC9QAYABwANQAAMxEjNTM1NDY2MzIWFxUmJiMiBhUVMxUjESERMxEhESM1MzU0NjYzMhYXFSYmIyIGFRUzFSMReVxc
M2BEDR4KCg8IKivZ2QI9lv4nXFwzYEQNHgoKDwgqK9nZAaCCCEFaMAMCgAIBJSQIgv5gAiL93gGggghBWjADAoACASUkCIL+YAAD
AB0AAAP3AvUAGAAcADUAADMRIzUzNTQ2NjMyFhcVJiYjIgYVFTMVIxEhETMRIREjNTM1NDY2MzIWFxUmJiMiBhUVMxUjEXlcXDNg
RA0eCgoPCCor2dkCUpb+ElxcM2BEDR4KCg8IKivZ2QGggghBWjADAoACASUkCIL+YAL1/QsBoIIIQVowAwKAAgElJAiC/mAAAgAd
AAACUgL1ABgAHAAAMxEjNTM1NDY2MzIWFxUmJiMiBhUVMxUjETMRMxF5XFwzYEQNHgoKDwgqK9nZrZYBoIIIQVowAwKAAgElJAiC
/mACIv3eAAACAB0AAAJnAvUAGAAcAAAzESM1MzU0NjYzMhYXFSYmIyIGFRUzFSMRMxEzEXlcXDNgRA0eCgoPCCor2dnClgGggghB
WjADAoACASUkCIL+YAL1/QsAAAEAIQFhAYMC8wAnAAATIiY1NDY3NxUHBgYVFBYzMjY2NTU0JiMiBgcnNjYzMhYVFSM1NwYGqT9J
RUVwWxIVFhIXIxQfGhwpCFwRXz5KXmwcG0EBYTw0Mj8LElQRBA8SDxEVIhVkExsgFysyOk8/+zsFJiMAAgAhAWEBwALzAA8AHwAA
EyImJjU0NjYzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhbxOV45OV45OV44OF44GicVFicaGigWFigBYTRbOjpbNDRbOjpbNGgZLBwd
KxkZLBwcLBkAAAIAMv/0AooC9QAPAB8AAAUiJiY1NDY2MzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYWAV5Zh0xLh1lbh0tLh1kuQCIi
QS8uQCIiQQxgrnN0rGBgrXNzrWGMOm5NTW06Om1NTG47AAABABkAAAFFAukABQAAMxEjNSERqpEBLAJmg/0XAAABACUAAAIjAvUA
HAAAMzU3PgI1NCYjIgYHJz4CMzIWFhUUBgYHByEVKsg7PRc1KClAD4cMTGw7SnA+HDktqwE0eM49RzAXKS8vMCw6Vi80Xj8oTU8u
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
UScgEx8XCBYVVj01UC37TSckEh4YCBYUWTw1UC1NSTQlLBwXDhYOBhsVVj01UC0AAAMAW//0A10C9QATACcARQAABSIuAjU0PgIz
Mh4CFRQOAicyPgI1NC4CIyIOAhUUHgI3IiYmNTQ2NjMyFhYXByYmIyIGFRQWMzI2NxcOAgHdUIxqPDtqjFFPi2o8O2qLUDtnTiws
T2Y7PGhOLCxOaEA7YDc3XzwtSjMKYwkqHi42Ni4dKwljCjNKDDxqjFBQimo7O2mLUFCMajxkLE5oPDtnTiwsTmc7PGhOLEs3Xzw9
XjYdMyElFh4+MTE/HhYlITMdAAAEAFsBDwJbAxAAEAAgAC4ANwAAASImJjU0NjYzMh4CFRQGBicyNjY1NCYmIyIGBhUUFhYnETMy
FhUUBgcXIycjFTUzMjY1NCYjIwFcR3VFRXVHNVxGKER0RzJSMTJSMTNTMTFUP3ssOx8VN1QyDy0LDQ0LLQEPRnVHR3REJ0ZdNkZ1
RksxUzIzUzEyUzIzUzAuARArMSEmC2JbW50OCgsNAAACAFIBKgO6AukABwAXAAATESM1IRUjETMRMxcjNzMRIxEXByMnNxG9awFN
aYV3qDegd3gzsRKoKgEqAVdoaP6pAb/R0f5BAUEK1NQK/r8AAAIAagGhAb4C9QAPABsAAAEiJiY1NDY2MzIWFhUUBgYnMjY1NCYj
IgYVFBYBFC9NLi5NLy9NLi5NLx0pKR0dKSkBoS5NLy9NLi5NLy9NLmQpHR0pKR0dKQABAIoBuAEMAukAAwAAExEzA4qCEQG4ATH+
zwAAAgCKAbgB0wLpAAMABwAAExEzAzMRMwOKghFWghEBuAEx/s8BMf7PAAEAiv9CASADTQADAAAXETMRipa+BAv79QAAAgCK/0IB
IANNAAMABwAAExEzEQMRMxGKlpaWAawBof5f/ZYBov5eAAIAIQAAAkIC6QAfACMAACUiJiY1NDY2MzIWFhcHJiYjIgYGFRQWFjMy
NjcXDgIHETMRAUNSg01MhFI9aEoQgg5DLCc9IyM9Jy1CDoIPSmhsWlhLglFRgUoqSzM4KTAmRCwsRCYwKTkwTCtYAun9FwACACEA
BAIzAhYAIwAzAAA3JzcmJjU0NjcnNxc2NjMyFhc3FwcWFhUUBgcXBycGBiMiJic3MjY2NTQmJiMiBgYVFBYWdlVQDQ0NDVBVUBcy
GxwzFk9VTwwNDQxPVU8WMxwbMhdkFyQWFiQXFiUWFiUEVU8XMhwbMxZQVVANDQ0NUFVQFjMbHDIXT1VPDA0NDGkWJRYXJBYWJBcW
JRYAAAIAIf+cAlsDTQAtADEAAAUiJiYnNxYWMzI2NjU0JicnJiY1NDY2MzIWFhcHJiYjIgYGFRQWFxcWFhUUBgYHETMRAVFGe1kW
fxxjPCAuGiAikllaQXVMQ3JTFX4VVDYfMBoiIo9aWUR3gFoMM15AOT1GFCMYGiULMB1rS0JkOC5UOzk0OxQlGBonCy4daEtBZTlY
A7H8TwAAAwAW//QC3gL1ACAAJAAoAAAFIi4CNTQ+AjMyFhcHJiYjIgYGFRQWFjMyNjcXDgIBNSEVJTUhFQG7S31bMjFbfUxonR6M
E081NlUwMFQ3NU8TjBRUdf4VAbz+RAG8DDhnjVVWjGc3a1w1NTs/bkdIbz48NDU9WTEBDlpajFpaAAACACEAAAJ9AvUAFQAZAAAz
NTMRNDY2MzIWFhcHJiYjIgYVESEVATUhFSFkPnRRPGpIB4cHPikyNgE+/cMBvIIBd0xxPy5SNywrLDo2/omCAU5aWgADAAsAAAKV
AukACQANABEAACERAzMTIxMzAxEBNSEVBTUhFQED+LG0P7Ox9/7UAbz+RAG8AUUBpP7EATz+Xf66ARpaWoxaWgABAEL/xAIuAyUA
AwAAFwEzAUIBSqL+tjwDYfyfAAABAFkAAAJNAfQACwAAITUjNTM1MxUzFSMVARW8vH27u7x9u7t9vAAAAQByALwCNAE5AAMAADc1
IRVyAcK8fX0AAQBoAAACPgHWAAsAADMnNyc3FzcXBxcHJ8BYk5NZkpJZk5NYk1mTkliSkliSk1mTAAADAFkAAAJNAfQAAwAHAAsA
ADc1IRUFNTMVAzUzFVkB9P67lpaWvH19vHZ2AX52dgACAHIALgI0AaAAAwAHAAATNSEVBTUhFXIBwv4+AcIBI3199X19AAEAcgAE
Ak0CHwAHAAA3NSUVJTUFFXIBXv6iAdsEl5A0kZfElAAAAQBZAAQCNAIfAAcAACUlNSUVBTUFAjT+JQHb/qIBXgTDlMSXkTSQAAIA
WQAAAk0CUwALAA8AACU1IzUzNTMVMxUjFQU1IRUBFby8fbu7/scB9MOKfYmJfYrDfX0AAAEAWgC0AkwBbwAXAAAlIi4CIyIGByM2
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
AL4AAwABBAkABgAyAIwAAwABBAkADgA2AFYAAwABBAkAEAAiADQAAwABBAkAEQASACIAAwABBAkBAwAMABYAAwABBAkBCgASACIA
AwABBAkBCwAMAAoAAwABBAkBDAAKAAAAUgBvAG0AYQBuAEkAdABhAGwAaQBjAFcAZQBpAGcAaAB0AEUAeAB0AHIAYQBCAG8AbABk
AFAAbAB1AHMAIABKAGEAawBhAHIAdABhACAAUwBhAG4AcwBoAHQAdABwAHMAOgAvAC8AcwBjAHIAaQBwAHQAcwAuAHMAaQBsAC4A
bwByAGcALwBPAEYATABQAGwAdQBzAEoAYQBrAGEAcgB0AGEAUwBhAG4AcwAtAEUAeAB0AHIAYQBCAG8AbABkAFYAZQByAHMAaQBv
AG4AIAAyAC4AMAA3ADEAOwBnAGYAdABvAG8AbABzAFsAMAAuADkALgAzADAAXQAyAC4AMAA3ADEAOwBUAE8ASwBPADsAUABsAHUA
cwBKAGEAawBhAHIAdABhAFMAYQBuAHMALQBFAHgAdAByAGEAQgBvAGwAZABSAGUAZwB1AGwAYQByAFAAbAB1AHMAIABKAGEAawBh
AHIAdABhACAAUwBhAG4AcwAgAEUAeAB0AHIAYQBCAG8AbABkAEMAbwBwAHkAcgBpAGcAaAB0ACAAMgAwADIAMAAgAFQAaABlACAA
UABsAHUAcwAgAEoAYQBrAGEAcgB0AGEAIABTAGEAbgBzACAAUAByAG8AagBlAGMAdAAgAEEAdQB0AGgAbwByAHMAIAAoAGgAdAB0
AHAAcwA6AC8ALwBnAGkAdABoAHUAYgAuAGMAbwBtAC8AdABvAGsAbwB0AHkAcABlAC8AUABsAHUAcwBKAGEAawBhAHIAdABhAFMA
YQBuAHMAKQAAAAIAAAAAAAD/ZQAoAAAAAAAAAAAAAAAAAAAAAAAAAAABHQAAACQAyQECAMcAYgCtAGMArgCQACUAJgBkACcA6QAo
AGUAyADKAMsAKQAqACsALADMAM0AzgDPAC0ALgAvADAAMQBmADIA0ADRAGcA0wCRAK8AsAAzAO0ANAA1ADYANwA4ANQA1QBoANYA
OQA6ADsAPADrAD0ARABpAGsAbABqAG4AbQCgAEUARgBvAEcA6gBIAHAAcgBzAHEASQBKAEsATADXAHQAdgB3AQMAdQBNAQQATgBP
AFAAUQB4AFIAeQB7AHwAegChAH0AsQBTAO4AVABVAFYAiQBXAFgAfgCAAIEAfwBZAFoAWwBcAOwAugBdAQUBBgEHAMAAwQCdAJ4A
EwAUABUAFgAXABgAGQAaABsAHAEIAQkBCgELAQwBDQEOAQ8BEAERARIBEwEUARUBFgEXARgBGQEaARsBHAEdAR4BHwEgASEBIgEj
ASQBJQC8APQA9QD2ASYBJwEoASkBKgErAAMBLAEtAS4BLwEwABEADwAdAB4AqwAEAKMAIgCiAMMBMQCHAA0ABgASAD8AEACyALMA
QgALAAwAXgBgAD4AQADEAMUAtAC1ALYAtwCpAKoAvgC/AAUACgAjAAkAiACGAIsAigCMAIMBMgEzAF8A6ACEAL0ABwE0AIUAlgE1
AA4A7wDwALgAIAAhAB8AkwBhAKQAQQE2AAgBNwE4ATkBOgE7ATwBPQE+AT8BQAFBAUIBQwFEAUUBRgFHAUgBSQFKAUsBTAFNAI4A
QwCNANgA3QDZANoA3gZBYnJldmUJaS5sb2NsVFJLB3VuaTAyMzcDZl9mBWZfZl9pBWZfZl9sB3plcm8udGYGb25lLnRmBnR3by50
Zgh0aHJlZS50Zgdmb3VyLnRmB2ZpdmUudGYGc2l4LnRmCHNldmVuLnRmCGVpZ2h0LnRmB25pbmUudGYJemVyby5kbm9tCG9uZS5k
bm9tCHR3by5kbm9tCnRocmVlLmRub20JZm91ci5kbm9tCWZpdmUuZG5vbQhzaXguZG5vbQpzZXZlbi5kbm9tCmVpZ2h0LmRub20J
bmluZS5kbm9tCXplcm8ubnVtcghvbmUubnVtcgh0d28ubnVtcgp0aHJlZS5udW1yCWZvdXIubnVtcglmaXZlLm51bXIIc2l4Lm51
bXIKc2V2ZW4ubnVtcgplaWdodC5udW1yCW5pbmUubnVtcgd1bmkyMDgxB3VuaTIwODIHdW5pMjA4Mwd1bmkwMEI5B3VuaTAwQjIH
dW5pMDBCMwd1bmkwMEEwB3VuaTIwMDIHdW5pMjAwOQd1bmkyMDBCAkNSFnBlcmlvZGNlbnRlcmVkLmxvY2xDQVQGbWludXRlBnNl
Y29uZARFdXJvB3VuaTIyMTUHdW5pMDBCNQdhcnJvd3VwCWFycm93ZG93bgd1bmkwMzA4C3VuaTAzMDgwMzAwC3VuaTAzMDgwMzAx
C3VuaTAzMDgwMzA0B3VuaTAzMDcJZ3JhdmVjb21iCWFjdXRlY29tYgd1bmkwMzAyB3VuaTAzMDYHdW5pMDMwQQl0aWxkZWNvbWIL
dW5pMDMwMzAzMDgTdGlsZGVjb21iX2FjdXRlY29tYgt1bmkwMzAzMDMwNAd1bmkwMzA0C3VuaTAzMDQwMzA4C3VuaTAzMDQwMzAw
C3VuaTAzMDQwMzAxDWhvb2thYm92ZWNvbWIMZG90YmVsb3djb21iB3VuaTAzMjcAAAAAAQAB//8ADwABAAAAQgAAAAwAAAAOAAUA
LgAgACAAGAAYAAIAAQB5AH0AAAABAAQAAQFPAAIACgAGAAEC0AABAWgAAQAEAAEBmgACAAwAAQAoAAEAKgAqAAEALABGAAEASABW
AAEAWABkAAEAZgBmAAEAaABqAAEAbAB4AAEAeQB9AAIBAAEDAAMBBQEGAAMBCgETAAMAAAABAAAACgAmAEAAAkRGTFQADmxhdG4A
DgAEAAAAAP//AAIAAAABAAJrZXJuABRtYXJrAA4AAAABAAEAAAABAAAAAgSgAAYABAAAAAEACAABBHwD3AACBBAADABxA8oDxAPK
A8QDygPEA8oDxAPKA8QDygPEA8oDxAPKA8QDvgO4A7IDrAOmA6ADpgOgA5oDlAOaA5QDjgOIA44DiAOOA4gDjgOIA44DiAOCA3wD
dgNwA8oDxANqA2QDagNkA2oDZANqA2QDagNkA14DWANSA0wDagNGA0ADOgM0Ay4DNAMuAygDIgMoAyIDKAMiAygDIgMoAyIDKAMi
AygDIgMcAxYDKAMiAxADCgMEAv4C+ALyAuwC5gLsAuYC7ALmAuwC5gLsAuYC4ALaAtQCzgLIAsICvAK2ArwCtgKwAqoCpAKeAqQC
ngKkAp4CpAKeAqQCngKkAp4CpAKeApgCkgKMAv4ChgKAAoYCgAJ6Av4EZAJ0BGQCdARkAnQEZAJ0BGQCdAJuAmgCYgJcAlYCUAAA
AkoCRAI+AkQCPgJEAj4CRAI+AkQCPgJEAj4COAIyAlYCLAJWAkoCJgIgAhoCUAIaAlACFAIOAhQCDgIUAg4CFAIOAhQCDgIUAg4C
FAIOAggC/gIIAv4CAgJKBEwB/AH2AfACGgJQAhoCUAIaAlACGgJQAhoCUAHqAeQB3gM6AeoB5AHYAdIB2AHSAdgB0gHMAcYAAQD8
AAAAAQD8AiIAAQIoAGQAAQEtAiIAAQHIAiIAAQEjAAAAAQEjAiIAAQE3AAAAAQC5Ap4AAQECAAAAAQDXAiIAAQFRAiIAAQFGAAAA
AQFGAiIAAQEsAiIAAQHRAAAAAQHRAiIAAQElAAAAAQCC/xAAAQCCAiIAAQB3AAAAAQB3AiIAAQCCAAAAAQEsAAAAAQCCAukAAQFE
/xAAAQFEAiIAAQDNAAAAAQDRAukAAQEyAAAAAQFRAxAAAQFDAAAAAQFDAiIAAQFbAukAAQHhAAAAAQHhAiIAAQEkAAAAAQEnAiIA
AQEcAAAAAQEcAukAAQFQAAAAAQFQAukAAQFVAAAAAQFVAukAAQIEAAAAAQIEAukAAQFkAAAAAQFkAukAAQFqAAAAAQFqAukAAQEU
AAAAAQEUAukAAQFRAAAAAQE+AukAAQFOAAAAAQFOAukAAQFFAAAAAQFFAukAAQG3AAAAAQG3AukAAQFzAAAAAQFzAukAAQHIAAAA
AQHIAukAAQEtAAAAAQFYAAAAAQFYAukAAQDRAAAAAQEAAukAAQCQAAAAAQCQAukAAQGSAAAAAQGSAukAAQEmAAAAAQEmAukAAQE9
AAAAAQE9AukAAQF3AAAAAQF3AukAAQGkAAAAAQGkAukAAQFZAAAAAQFZAukAAQHxAAAAAQHxAukAAQFuAAAAAQFuAukAAgAIAAEA
KAAAACoAKgAoACwARgApAEgAVgBEAFgAZABTAGYAZgBgAGgAagBhAGwAeABkABAAAABmAAAAZgAAAGYAAABmAAAAYAAAAFoAAABU
AAAAVAAAAFQAAABUAAAATgAAAGYAAABgAAAATgAAAEgAAQBCAAEAzAAAAAEBAgIiAAEBKwIiAAEBUwIiAAEAywIiAAEBMgIiAAEB
PwIiAAIAAwEAAQMAAAEFAQYABAEKARMABgACAAgAAgu2AAoAAgisAAQAAAo6CQoAJgAdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
//YAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEYAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2
AAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAA/+IA
AAAAAAAAAAAAAAAAAAAA/+L/4gAA/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAD/9gAAAAAAAAAA
AAD/9gAAAAD/9gAAAAAAAAAAAAAAAP/2AAD/9v/sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAA
AAAAAAAAAAAA/+wAAP/2/+IAAP/sAAAAAAAA/+wAAP/iAAD/9gAA/7r/zv/s/9gAAP/iAAAAAAAA/8T/2P/Y/+IAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAABQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABQA
AAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+wAAAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAP/i//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+IAAAAAAAAAAP/2AAAAAAAA
AAAAAP/2AAAAAAAA//b/7AAAAAAAAAAAAAAAAAAAAAAAAAAA/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABQAAAAAAAAAAAA
AAAAAAAAAAAAAFoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAPABGAAAAMgAAAL4AAAAAAAAAAAAAAAAAAAAAAAAARgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AP/2AAAAAAAAAAAAAAAAAAAAAP/sAAAAAP/2AAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAD/9gAA/6b/uv/O/+L/uv/O/7oAAAAAAAAAAP/iAGT/4v+wAAAAAP/iAAD/nP/Y/84A
AP/YAAAAAAAA/84AAP/2//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uv/E
/9j/4v/E/9j/zgAAAAAAAAAA/+wAbgAA/8QAAAAA/+IAAP/Y/9j/zgAA/9gAAAAAAAD/zgAAAAAAAAAA/+wAAP/YAAAAAAAA/+wA
AP/iAIIAAAAA/6b/xP/i/7oAAP/EAAAAAAAA/8QAAAAA/8QAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACgAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAGQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/s//YAAP/iAAD/4gAA
AAAAAAAAAAD/2ABG//b/9gAAAAD/7AAAAAD/zgAAAAAAAAAAAAAAAP/YAAD/4v/Y/+L/7P/Y//b/2AAAAAAAAAAAAAAAZP/2/84A
AAAA//YAAAAAAAD/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/+wAAAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9v/sAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAA/9j/7AAA//YAAAAAAAAAAAAAAAAAAAAA//YAAP/2AAAAAAAAAAAAAAAA//YAAAAAAAAAHgBkAAAAAAAAAAD/9gAA/+IA
AAAAAAAAAAAAAAAAAAAAAAD/9v/s//b/9v/i/9j/zgAAAAAAAAAAAAAAPAAA/9gAAAAAAAAAAAAAAAD/7AAA/+IAAAAAAAD/4gAA
/+z/4gAAAAAAAAAA/8QAAAAAAAAAAAAAABQAAP/s/+wAAAAAAAD/sAAAAAAAAP+6AAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/EAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAA
AAAAAAAAAgAPAAEANAAAADYANgA0ADgARQA1AEcATQBDAE8AWQBKAFsAZwBVAGkAbABiAHIAcwBmAHUAegBoAHwAfABuANQA1wBv
ANwA3gBzAOEA4QB2AOoA7AB3AO8A7wB6AAIAMgABAAkABwALAAwABAAVABUABAAcABwAGAAiACkABAAsACwABAAuAC4ADgAvAC8A
EQAwADQACgA2ADYAEwA4ADkAEAA7AEIAAgBDAEMACwBEAEwAAQBNAE0AEgBOAE4AAQBPAE8ACwBQAFIACABTAFQADQBVAFYACABX
AFcAFwBYAFgACABZAFkACwBaAFoACQBbAF0ABQBeAGUAAQBmAGYABQBnAGcACwBoAGgAAQBpAGkABQBqAGoADwBsAGwADABtAHEA
AwByAHIAHABzAHMAFQB1AHcABgB4AHgAFgB5AH0AEgC4ALkAFAC8ALwAFADSANMAFADUANQAGgDVANYAGwDXANcAGgDcAN0AGQDe
AN4ABADhAOEADwDqAOsAAQDsAOwADgDvAO8AEAACAD0AAQAIAAcACQAJAAgACgAKAB8ACwAMABQADQAOAAQADwATAAgAFAAUACEA
FQAVAAsAFgAbAAEAHAAcABwAHQAdABoAHgAeABYAHwAhAAEAIgAoAAQAKQApAAgAKgArACIALAAsAAQALQAtAA0ALgAuABEALwAv
ABUAMAA0AAoANgA2ABsAOAA5ABMAOgA6ABkAQgBCAAIAQwBDAAUARABFABcARwBHAAUASABMAAIATQBNACAATwBPAAMAUABSAAwA
UwBUABAAVQBWAAwAVwBYAA8AWQBZAB0AWwBdAAMAXgBkAAUAZQBlAAIAZgBnAAUAaQBpAAkAagBqABIAawBrAB8AbABsAA4AcgBy
AAYAcwBzAB4AdQB3AAYAeAB4ABgAeQB5ACAAegB6AAwAfAB8AAwA1ADUACQA1QDWACUA1wDXACQA3ADdACMA3gDeAAQA4QDhABIA
6gDqABcA6wDrAAUA7ADsABEA7wDvABMAAQCiAAQAAABMBOQE5ATkBOQE5ATkBOQE5ATWBMgEyATCBLwEtgTIBMgEyATIBMgEyATI
BLAEsATIBLwEpgSgA1YDUAJyAmwCbANQAmYCZgNQA1ADUANQA1ACVAJmAmYCZgJmAmYCZgJmA1ACZgJmAmYE1gHeAlQB2AHSAcwB
qgGMAYYBhgGGAXABSgFEAUQBRAGGAYYEyAE+AmYCZgSmAmwAAQBMAAEAAgADAAQABQAGAAcACAAKAA0ADgAUABUAHgAiACMAJAAl
ACYAJwAoACoAKwAsAC0ALgAvADUANgA3ADgAOQBCAEMARwBIAEkASgBLAEwATQBeAF8AYABhAGIAYwBkAGUAZgBnAGoAawB0AHkA
gQCCAIYAhwCJALgAuQC8AL4AwADMAM4A0ADSANMA3gDfAOEA6wDsAO8AAQAv/7AAAQBXAGQACQAu/7oAL/+wADX/nAA2/5wAOP9q
ADn/agBXAEYA7P+6AO//agAFADX/xAA2/8QAOP+cADn/nADv/5wAAQCB/9gABwCE//YAhv/sALj/2AC5/9gAvP/YANL/2ADT/9gA
CACE/84Ahf/sAIb/zgC4/7oAuf+6ALz/ugDS/7oA0/+6AAEAif/2AAEAhP/2AAEAhv/2AB0AO//2ADz/9gA9//YAPv/2AD//9gBA
//YAQf/2AEL/9gBE/+wARf/sAEb/7ABH/+wASP/sAEn/7ABK/+wAS//sAEz/7ABO/+wAXv/sAF//7ABg/+wAYf/sAGL/7ABj/+wA
ZP/sAGX/7ABo/+wA6v/sAOv/7AAEAL8AHgDNAEYAzwBkANEAKAABAHT/7AABAHT/xAA3AAv/4gAM/+IAFf/iACL/4gAj/+IAJP/i
ACX/4gAm/+IAJ//iACj/4gAp/+IALP/iAET/7ABF/+wARv/sAEf/7ABI/+wASf/sAEr/7ABL/+wATP/sAE3/7ABO/+wAUwBkAFQA
ZABe/+wAX//sAGD/7ABh/+wAYv/sAGP/7ABk/+wAZf/sAGj/7ABq/+wAbP/iAG3/9gBu//YAb//2AHD/9gBx//YAcv/sAHP/4gB1
/+IAdv/iAHf/4gB5/+wAev/sAHv/7AB8/+wAff/sAN7/4gDh/+wA6v/sAOv/7AABAHT/9gBSAAH/2AAC/9gAA//YAAT/2AAF/9gA
Bv/YAAf/2AAI/9gACf/YAAv/7AAM/+wAFf/sACL/7AAj/+wAJP/sACX/7AAm/+wAJ//sACj/7AAp/+wALP/sAC4AAAA7/9gAPP/Y
AD3/2AA+/9gAP//YAED/2ABB/9gAQv/YAET/zgBF/84ARv/OAEf/zgBI/84ASf/OAEr/zgBL/84ATP/OAE3/7ABO/84AUwBuAFQA
bgBb/+IAXP/iAF3/4gBe/84AX//OAGD/zgBh/84AYv/OAGP/zgBk/84AZf/OAGb/4gBo/84Aaf/iAGr/zgBs//YAbf/iAG7/4gBv
/+IAcP/iAHH/4gBy/+wAdP/sAHj/7AB5/+wAev/sAHv/7AB8/+wAff/sALj/zgC5/84AvP/OANL/zgDT/84A3v/sAOH/zgDq/84A
6//OAOwAAAABAHT/zgACADUAAAB0/+wAAQA3/+wAAQA1/7oAAQA1//YAAQB0/9gAAwA1/+wAN//iAHT/7AADADX/7AA3/+wAdP/2
AAEANf/YAAEAAAAKAKwBQAACREZMVACIbGF0bgAOAGQACEFaRSAATENBVCAANENSVCAATEtBWiAATE1PTCAAflJPTSAAflRBVCAA
TFRSSyAATAAA//8ACQAAAAEAAwAEAAUABwAIAAkACgAA//8ACQAAAAEAAwAEAAUABgAIAAkACgAA//8ACAAAAAIAAwAEAAUACAAJ
AAoABAAAAAD//wAIAAAAAQADAAQABQAIAAkACgALY2FsdACOY2NtcACEY2NtcAB4ZG5vbQByZnJhYwBobGlnYQBibG9jbABcbG9j
bABWbnVtcgBQcG51bQBKdG51bQBEAAAAAQAOAAAAAQANAAAAAQAHAAAAAQAFAAAAAQAEAAAAAQAPAAAAAwAJAAoACwAAAAEACAAA
AAQAAAABAAMAAwAAAAMAAAABAAMAAAABABAAEgKGAgYB+AHSAb4BggF0AVwBTgE6AVwA8gDkAMwAvgB6AEAAJgABAAAAAQAIAAIA
CgACAPMA8gABAAIAdADIAAYAAAACACIACgADAAEBIAABABIAAAABAAAAEQABAAEAyAADAAEBCAABABIAAAABAAAAEQABAAEAdAAE
AAgAAQAIAAEANgABAAgABQAmAB4AGAASAAwAfQACAFoAfAACAFAAeQACAE0AewADAE0AWgB6AAMATQBQAAEAAQBNAAEAAAABAAgA
AQCkAAoAAQAAAAEACAABAAb/9gACAAEAigCTAAAAAQAAAAEACAABAD7/9gAGAAAAAgAmAAoAAwABABIAAQAuAAAAAQAAAAwAAgAB
AJQAnQAAAAMAAQAcAAEAEgAAAAEAAAAMAAIAAQCeAKcAAAABAAEAqAABAAAAAQAIAAEABv/iAAEAAQDGAAEAAAABAAgAAQAUABQA
AQAAAAEACAABAAYAHgACAAEAgACJAAAAAQAAAAEACAABABYAAQAGAAAAAQAIAAEACAABAA4AAQABAMEAAgAWAAYAAQAeAAEAAQAe
AAEAAAAGAAEAWgABAAEAWgABAAAABgABAAAAAQAIAAEABgAFAAEAAQBQAAIAAAABAAgAAQAKAAIAGAASAAEAAgB8AH0AAgBNAFoA
AgBNAFAAAQAAAAEACAABAH4AAQAGAAAAAQAIAAIAcABsAFwANAACAAAAEAACABYABgAAAAEAAgACAAEAAQAAAAIAAAABAAEAAQAB
AAAAAgACAAYBAAEAAAEBBQEGAAEBCgEKAAEBDgEOAAEBEgESAAEBEwETAAIAAgACAFAAUAABAFcAVwABAAIAAAABAAIAUABXAAQA
AAABAAgAAQBaAAMAQAAmAAwAAwAUAA4ACAEQAAIBBQEPAAIBAAERAAIBBgADABQADgAIAQ0AAgEOAQsAAgEAAQwAAgEGAAMAFAAO
AAgBAwACAQ4BAQACAQUBAgACAQYAAQADAQABCgEOAAAAAQABAAgAAgAAABQAAgAAACQAAndnaHQBAwAAaXRhbAELAAEAFAAEAAMA
AQACAQwAAAAAAAEAAAABAAAAAAEKAyAAAA==
```

### `assets/fonts/PlusJakartaSans-Medium.ttf`
```base64
AAEAAAAQAQAABAAAR0RFRg0HB/EAAFi4AAAAjkdQT1M6+IUcAABZSAAAFbBHU1VC6lHzGAAAbvgAAAQyT1MvMl/SJOEAAAGIAAAA
YFNUQVTlJ8wSAABzLAAAAERjbWFwdeiWBwAABlwAAAK0Z2FzcAAAABAAAFiwAAAACGdseWaGYzPRAAALVAAARVhoZWFkMCM4swAA
AQwAAAA2aGhlYQgpA1gAAAFEAAAAJGhtdHg7VD1gAAAB6AAABHRsb2NhmD+pdQAACRgAAAI8bWF4cAEqAJwAAAFoAAAAIG5hbWU/
GW3sAABQrAAAAt5wb3N0F1FvPAAAU4wAAAUhcHJlcGgGjIUAAAkQAAAABwABAAAAAhItJljqBl8PPPUIAwPoAAAAAN2xLBgAAAAA
50G2YP9f/xgEuQQTAAAABgACAAAAAAAAAAEAAAQO/yIAAATg/1/+OAS5AAEAAAAAAAAAAAAAAAAAAAEdAAEAAAEdAFUABQBFAAQA
AQAAAAAAAAAAAAAAAAADAAEABAIsAfQABQAAAooCWAAAAEsCigJYAAABXgAoAUQAAAAAAAAAAAAAAACAAABnAAAAagAAAAAAAAAA
VE9LTwDAAA0iFQQO/yIAAAUQAWQgAAGTAAAAAAIbAukAAAAgAAMCgAA8AqAACwKgAAsCoAALAqAACwKgAAsCoAALAqAACwKgAAsD
2wALArQAUwMLAD0DCwA9AuUAUwLlABgCXgBTAl4AUwJeAFMCXgBTAl4AUwJHAFMDMQA9At8AUwEIAFMBCABTAQj/1wEI/+wBCP/m
AYIAMgKWAFMCFwBTA1cAUwLiAFMC4gBTA24APQNuAD0DbgA9A24APQNuAD0DbgA9A24APQTgAD0ChQBTAoAASwNuAD0CiABTAoYA
MgIKAAsCwgBOAsIATgLCAE4CwgBOAsIATgKbAAsD5AALAmoACwJ7AAsCewALAkQAEwI/ADICPwAyAj8AMgI/ADICPwAyAj8AMgI/
ADID0gAyAp0ASAJbADICWwAyAp0AMgKOADICZgAyAmYAMgJmADICZgAyAmYAMgGNABoCkwAyAkQASADtAEgA0QA6ANEAOQDR/7sA
0f/QANEAMADR/8oA7f/BAO3/wQIuAEgA7QBIA5EASAJEAEgCRABIAo4AMgKOADICjgAyAo4AMgKOADICjgAhAo4AMgQzADICnQBI
Ap0ASAKdADIBXgBIAf8AJwJoAFMBjAAdAkQAPQJEAD0CRAA9AkQAPQJEAD0CFQALAzoACwH/AAsCKQALAikACwIpAAsBzAATAxEA
GgPXABoD/QAaAlQAGgJ6ABoBxAAyAfIAMgLUAEMBfgAlAlcAMAJiACkCfgArAmgAMAJXADYCJAAnAnUAPAJXADQCWAAkAlgAMgJY
ADYCWAAsAlgAJQJYADECWAA8AlgAPAJYADgCWAA5AaQAKgEXABMBYgAfAWsAHQGOACEBcQAjAWMAIAFCABgBgAAqAWMAIAGkACoB
FwATAWIAHwFrAB0BjgAhAXEAIwFjACABQgAYAYAAKgFjACAA0/9fA0sAEwN4ABMDzAAdATIAEwGlAB8BsAAdATIAEwGlAB8BsAAd
AK0AAACtAAAB9AAAAM0AAAAAAAAArQAAAT0AbgErAFgBPQBuAVEAbgLNAG4BOABrATgAawIPACoCDwAzAT0AbgDrADcCQQBuAfMA
PANAAC8BxwAHAccABwIUAE8CVQBPA58ATwJsAE8BQwA1AUMAGgFYABsBWAAjAV0AXgFdACMBKwBYAdMAWAHTAFgB0wBYASsAWAEr
AFgCSQAiAkkAIwFKACIBSgAjAa0AVwELAFcDoAA9AvIAPwHFADgCEwAnA40ARgKNAEYD4wA5AfQAVwFBAHUB4wB1AUwAdQFMAHUC
WwAyAk4AMgKGADIDBwAeAooAKQJ7AAsCFAAtAnAAPgJwAFcCcABaAnAAPgJwAFcCcABTAnAAcwJwAD4CcABTAnAAPgJwAGMCRAA9
A+YAOwKWAD4ClgBXAAAAbgAAAHAAAABuAAAAbgAAAG4AAABuAAAAbgAAAG4AAABuAAAAbgAAAG4AAABuAAAAbgAAAG4AAABuAAAA
bgAAAG4AAABuAAAAbgAAAG4AAABuAdUAbgFqAG4BagBuAfQAbgGAAG4B7wBuAb0AbgF+AG4AAAACAAAAAwAAABQAAwABAAAAFAAE
AqAAAABEAEAABQAEAA0ALwA5AH4ArAD/AQIBMQFTAsYC2gLcAwEDBAMJAyMgAiAJIAsgFCAaIB4gIiAmIDMgOiBEIKwhIiGRIZMi
EiIV//8AAAANACAAMAA6AKAArgECATEBUgLGAtoC3AMAAwMDCAMjIAIgCSALIBMgGCAcICIgJiAyIDkgRCCsISIhkSGTIhIiFf//
AKoAAABQAAAAAAAA/wH/IAAA/lL+P/4+/gUAAAAA/fDgsuCs4KvgtgAAAADgoeCW4LTgoeBk4EHfwt9t32ze4N7bAAEAAABCAAAA
XgDmAP4AAAAAAZwAAAAAAAAAAAGWAZgAAAAAAAAAAAAAAZABlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACyAL0A3ADFAOwA/QDf
AN0AzADNAMQA8QC5AMgAuADGALoAuwD3APUA9gC/AN4AAQAKAAsADQAPABQAFQAWABcAHAAdAB4AHwAgACIAKgAsAC0ALgAvADAA
NQA2ADcAOAA6ANAAxwDRAPsAywEWADsAQwBEAEYASABNAE4ATwBQAFcAWQBaAFsAXABeAGYAaABpAGoAbABtAHIAcwB0AHUAeADO
AOgAzwD5ALMAvgDqAO4A6wDvAOkA4QEVAOIAfgDYAPoA4wEbAOUA+ACwALEBFwD8AOAAwQEcAK8AfwDZAKoAqQCrAMAABgACAAQA
CAAFAAcACQAMABMAEAARABIAGwAYABkAGgAOACEAJgAjACQAKAAlAPMAJwA0ADEAMgAzADkAKwBrAD8APAA9AEEAPgBAAEIARQBM
AEkASgBLAFYAUgBTAFQARwBdAGIAXwBgAGQAYQD0AGMAcQBuAG8AcAB2AGcAdwApAGUBCgEOAQABEgDWANcA0gDUANUA07gB/4Ww
BI0AAAAAIQA8AEgAVABgAGwAeACEAJAAtADpAR0BKQFMAXcBjQGZAaUBsQG9AdECDQIkAjACPAJIAlQCYAJ3ApQCowLDAtwC6AMi
Ay4DOgNGA1IDkwOfA+oEEAQ3BHkEpQTqBPsFHwUrBTcFQwVPBWQFgwWgBbgFxAXaBhsGJwYyBj0GSAZTBl4G0gcLBz0HSAeBB9MI
EAgcCCcIMgg9CGIIrwjVCOcI8wj+CQoJFgkhCS0JTwlrCYgJlAnRCfcKAgo0CkAKSwpWCmEKmgqlCwwLRQt+C7gL0QwTDFMMfAyj
DK8MugzFDNAM4w0DDR4NRg1RDVwNdQ26DgYOUg5+DqoO5A8WD0gPVg+CD7gP1hASEFAQYhC9EPsRIREzEV8RlRGzEe8SLRI/EpoS
1xMCExATORNoE4MTuRPtE/4USRR8FKgUtxThFRAVLBVjFZcVqRX0FigWNhZGFlYWZhZ0Fp4WzxbYFuEW6hbqFuoW6hbqFuoW6hb1
FwoXGxc2F0YXWRdtF6UX3hfqGAAYHRg6GGkYeBiHGJMYnxirGLcY0RjrGR8ZUxlkGXUZihmtGdIZ9hoMGiEaOhpUGmQadBqHGpQb
CBtkG3sb6RxLHJwcxBzwHP0dDx0cHTAdaB23HgMeQx5tHpIeoR61HsEe2h7yHwUfGB8sH0cfbR98H48fuCAeIDcgUiBjIHsgkyCr
ILcgxCDRIOIg/iEkIUkheSGkIc8h3CH0IgciGiI8IkgibCJ0InwihCKMIpQinCKkIqwABAA8AAACRALpAAMABwALAA8AABM1IRUB
NSEVJTUhFSU1IRU8Agj9+AII/fgCCP34AggCo0ZG/V1GRuFGRuFGRgAAAgALAAAClQLpAAcACwAAMwEzASMnIQcTIQMzCwELdAEL
aT3+wj1cAQCOHALp/RevrwEJAZn//wALAAAClQPsAiYAAQAAAAcBBgC0AM///wALAAAClQPrAiYAAQAAAAcBCAA2AND//wALAAAC
lQPqAiYAAQAAAAcBBwA2AM///wALAAAClQO/AiYAAQAAAAcBAABKAM///wALAAAClQPsAiYAAQAAAAcBBQBEAM///wALAAAClQQT
AiYAAQAAAAcBCQBwAM///wALAAAClQPYAiYAAQAAAAcBCgA3AM8AAgALAAADtQLpAA8AEwAAMwEhFSEVIRUhFSEHITUhBxMzESML
AQsCn/59AW/+kQGDAf4b/uI9XP93Aula7FrvWq+vAQkBhgAAAwBTAAACgwLpABEAGgAjAAAzESEyFhYVFAYHJx4CFRQGIyczMjY1
NCYjIzUzMjY1NCYjI1MBOUNhNTk3ATA/IIRy2NxBTk5B3NU2QkI21QLpMFc8N1kZJRI7TStndlpGPDxHWD8xMzYAAAEAPf/0AtkC
9QAhAAAFIi4CNTQ+AjMyFhYXByYmIyIGBhUUFhYzMjY3Fw4CAapPhWM2NmKGT017VRJaGm5NTnlERHlOTW4aWhJVeww5aIxTVIxo
OTZWMSk+TUqEWFeESk0+KTFWNgD//wA9/xgC2QL1AiYACwAAAAcBFADdAAAAAgBTAAACvALpAAoAFQAAMxEzMhYWFRQGBiMnMzI2
NjU0JiYjI1P0cahcXKhxkpNTeUJDeVKTAulcp3FwqF1aRn9WV35FAAMAGAAAArwC6QADAA4AGQAAEzUhFQERMzIWFhUUBgYjJzMy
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
AicAIwAzAAAFIiYmJzcWFjMyNjY1NRcGBiMiJiY1NDY2MzIWFwc1MxEUBgYDMjY2NTQmJiMiBgYVFBYWAUk5YUUSVw5PPC5LLBEc
aT9MeEREd0w/Zx8OW0J1UjBNLi5NMDFQLS1P3CQ/KigmNSNFMXkSNzpHe0tMekc5Mhl4/fxGbj8BQzBRMjFSMDBRMjJRMAAAAQBI
AAACBwL1ABcAADMRMxEnNjYzMhYWFREjETQmJiMiBgYVEUhdERRZPDpbNV4hOiYlPCIC9f69CTM5NFw6/qMBPy0+IyM/LP7BAAIA
SAAAAKUC6QADAAcAADMRMxEDNTMVSF1dXQIb/eUCcXh4AAEAOgAAAJcCGwADAAAzETMROl0CG/3l//8AOQAAAQYDHgImAFEAAAAG
AQbMAP///7sAAAEWAxsCJgBRAAAABwEH/04AAP///9AAAAEBAvECJgBRAAAABwEA/2IAAP//ADAAAACgAvECJgBRAAAABgEEwgD/
///KAAAAlwMeAiYAUQAAAAcBBf9cAAAAAv/B/yQApQLpAA8AEwAAByImJzUWMzI2NREzERQGBhM1MxUUCRoIFBQpNl0wVCdd3AIC
VAMuLwJF/bs6TykDTXh4AAAB/8H/JAClAhsADwAAByImJzUWMzI2NREzERQGBhQJGggUFCk2XTBU3AICVAMuLwJF/bs6TykAAAEA
SAAAAiIC9QAOAAAzETMRJwEzBxMjAzcHNxVIXSYBHnfP3W7KOp0eAvX9+QkBJNn+vgEkA6RExwABAEgAAAClAvUAAwAAMxEzEUhd
AvX9CwABAEgAAANVAicAKQAAMxEzFSc2NjMyFhcHNjYzMhYWFREjETQmJiMiBgYVESMRNCYmIyIGBhURSFsNFFg3P2UTGhVkPThb
Nl4gNyUkOSFeIDclJDkhAhtuETM2RjkBP0E0XDr+owE/LT4jIz8s/sEBPy0+IyM/LP7BAAEASAAAAgcCJwAXAAAzETMVJzY2MzIW
FhURIxE0JiYjIgYGFRFIWw8UWTw6WzVeIDsmJjsiAhtpCTM5NFw6/qMBPy0+IyM/LP7BAP//AEgAAAIHAwoCJgBcAAAABgEKCQAA
AgAy//QCXQInAA8AHwAABSImJjU0NjYzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhYBSE5+Skl+T05+SUx9TDJRLy9RMjNRMDBRDEmA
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
TEc0WTdJdxlNFEwvLDUaJRBeRU00XWZTSCQzOy4kGSATBRkWUTYySyo6MyccJBUGGhVUOjBLKgEKODQrHCUXBhgWUTYySypLQyUt
MysjGB8QBhsVVDowSyoAAAMARv/0A0cC9QATACcARQAABSIuAjU0PgIzMh4CFRQOAicyPgI1NC4CIyIOAhUUHgI3IiYmNTQ2NjMy
FhYXByYmIyIGFRQWMzI2NxcOAgHHUIxqOztqi1FQi2o7O2qLUEFvVC8vVG9BQHBULy9UcEY6XTU1XDsrRzAKRws0JjdFRTckNQxH
CjBHDDtqjFBQimo8PGmLUFCMajtOL1RwQEBvVDAvVG9BQHBUL2E3Xzw9XjYdMR0gHCdMPT1MJR0gHTEdAAAEAEYBEAJHAxAAEAAg
AC4ANwAAASImJjU0NjYzMh4CFRQGBicyNjY1NCYmIyIGBhUUFhYnETMyFhUUBgcXIycjFTUzMjY1NCYjIwFHR3VFRXVHNV1GKEV0
RzZXNTVXNjdYNDRZMHEqOBkXPUY1JTEQEhIQMQEQRXVGR3RFKEZdNUZ1RT4zWTY2WDQ0WDY2WDQ8AQ4sLB0mC2heXpUTDg4SAAAC
ADkBKgNuAukABwAXAAATESM1IRUjETMRMxcjNzMRIxEXByMnNxGrcgE7caBUqCmkVFcjrAumHgEqAXFOTv6PAb/h4f5BAV0J4OAJ
/qMAAAIAVwGyAZwC9QAPABsAABMiJiY1NDY2MzIWFhUUBgYnMjY1NCYjIgYVFBb6LkorK0ouLkkrK0kvJTY2JSU0NAGyK0ktLkkr
K0kuLUkrSDInKTIyKScyAAABAHUB+QDSAukAAwAAEzUzB3VdDgH58PAAAAIAdQH5AXQC6QADAAcAABM1MwczNTMHdV0OU10NAfnw
8PDwAAEAdf9CANcDTQADAAAXETMRdWK+BAv79QAAAgB1/0IA1wNNAAMABwAAExEzEQMRMxF1YmJiAawBof5f/ZYBov5eAAIAMgAA
AikC6QAfACMAACUiJiY1NDY2MzIWFhcHJiYjIgYGFRQWFjMyNjcXDgIHETMRAUJPe0ZGe081XEYQUxNOMzFPLi5PMTNOE1MQRlxg
S1xKgFBQf0klQSopKzQxVzc2VzI0LCopQSZcAun9FwACADIAGAIdAgMAIwAzAAA3JzcmJjU0NjcnNxc2NjMyFhc3FwcWFhUUBgcX
BycGBiMiJic3MjY2NTQmJiMiBgYVFBYWbDpNEBMTEE06TRg4Hh45GE06TRASEhBNOk0YOB8cORluHzMfHzMfHzQfHzQYOkwYOR4e
OBlNOk0QEhIQTTpNGTcfHzgYTDpMDxMRETgeNB8gMx8fMyAfNB4AAAIAMv+cAkoDTQAtADEAAAUiJiYnNxYWMzI2NjU0JicnJiY1
NDY2MzIWFhcHJiYjIgYGFRQWFxcWFhUUBgYHETMRAVNHdlISVRtrSCxCJTUziVFWO2lDQ21MElQYYEEoPSE0NX1YWj9vdksMNVw5
I0hNHDMiLzcOKhlsRj1dNTBRNCM/QRszIylAESUbZEo9XjVYA7H8TwAAAwAe//QC1QL1ACAAJAAoAAAFIi4CNTQ+AjMyFhcHJiYj
IgYGFRQWFjMyNjcXDgIBNSEVJTUhFQHBRnlaMjFZeklgkx9YGGNBQWo+O2lEQmMYWBVQbv4cAcD+QAHADDlnjVRTjGg5ZVgkQEpM
hVhXh0tJPyM7VC4BEkdHl0dHAAACACkAAAJhAvUAFQAZAAAzNTMRNDY2MzIWFhcHJiYjIgYVESEVATUhFSlkO2tHPWJBB1kHTjlB
SQFO/esBdVUBvkRlOS9VOxc+QUlC/kJVAVdHRwADAAsAAAJwAukACQANABEAACERATMTIxMzAREDNSEVBTUhFQEN/v5v2CjXb/8A
7QF1/osBdQFVAZT+rQFT/mz+qwEuR0eYSEgAAAEALf/EAecDJQADAAAXATMBLQFQav6wPANh/J8AAAEAPgAAAjIB9AALAAAhNSM1
MzUzFTMVIxUBDc/PV87Oz1fOzlfPAAABAFcAzwIZASYAAwAANzUhFVcBws9XVwABAFoAAAIWAbwACwAAMyc3JzcXNxcHFwcnmD6g
nz6foD6goD2hPqGfPqCgPp+hPqEAAAMAPgAAAjIB9AADAAcACwAANzUhFQU1MxUDNTMVPgH0/tViYmLPV1fPa2sBiWtrAAIAVwBU
AhkBmQADAAcAABM1IRUFNSEVVwHC/j4BwgFBWFjtV1cAAQBTAB4B/QH9AAcAADc1JRUlNQUVUwFi/p4Bqh5jniOeY8RYAAABAHMA
HgIeAf0ABwAAJSU1JRUFNQUCHv5VAav+nQFjHsNYxGOeI54AAgA+AAACMgI9AAsADwAAJTUjNTM1MxUzFSMVBTUhFQENz89Xzs7+
2gH0nqRXpKRXpJ5YWAAAAQBTANICHgFqABcAACUiLgIjIgYHIzY2MzIeAjMyNjczBgYBmiEvJyUXGyQEUQZJOiEvJyUXGSAGUAZD
0hUbFSIfSUsVGxUfIkhMAAEAPgAoAjIBJgAFAAAlNSE1IRUB2/5jAfQop1f+AAEAYwGnAg4C6QAHAAATEzMTIyczB2OpWalqfymC
AacBQv6+9/cAAQA9/3QB/AIbABkAABcRMxEUFhYzMjY2NREzESM1FwYGIyImJzcVPV0hOicmOyFeWwwTWTomRBkWjAKn/rkoPCIi
QCwBP/3lbhEyNxoWHs4AAAUAO//0A6oC9QADABMAIwAzAEMAADMBMwETIiYmNTQ2NjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFgEi
JiY1NDY2MzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYWjwJgb/2gATdYNTVYNzZYNDRYNyIwHBwwIiAyHBwyAgo3WDU1WDc2WDQ0WDYh
MRsbMSEgMxwcMwLp/RcBbzVYNjZZNDRZNjZYNVIgNB0eMyEhNB0cNSD+MzVYNjZZNDRZNjZYNVIgNB0eMyEhNB0cNSAAAAIAPgAA
AlgCawAHAAsAADc1NzMXFQEzAxEzET7yL/n+0D9JWf949PR4ASP93gIb/eUAAgBXAAACcgJrAAcACwAAEwEnARUHIycTMxEjVwEq
QAEx+i7z4VhYAWz+3QEBInj09AF3/eYAAgBuAoABnwLxAAMABwAAEzUzFTM1MxVucFBxAoBxcXFxAAMAcAKAAaYDyAADAAcACwAA
EzUzFTM1MxUnJzMXdXFQcMZwflACgHFxcXGqnp4AAAMAbgKAAaMDyAADAAcACwAAEzczBwc1MxUzNTMV1lB9b8ZwUHEDKp6eqnFx
cXEAAAMAbgKAAZ8DkwADAAcACwAAEzUzFTM1MxUlNSEVbnBQcf7XASACgHFxcXHBUlIAAAEAbgKAAN4C8QADAAATNTMVbnACgHFx
AAEAbgKAATsDHgADAAATJzMX3W99UAKAnp4AAQBuAoABOwMeAAMAABM3MwduT35wAoCengABAG4CgAHIAxsABgAAEzczFyMnB253
a3hmR0cCgJubW1sAAQBuAoABxQMbAA8AAAEiJiY1MxQWMzI2NTMUBgYBGjlMJ1srJiYrWiZMAoApRysnKionLEYpAAACAG4CZQFT
A0QACwAXAAATIiY1NDYzMhYVFAYnMjY1NCYjIgYVFBbhL0RDMC9DQy8UHBwUFB0cAmU8MzM9PTMyPT4bFhcbGxcWGwAAAQBuAoAB
xQMKABcAAAEiLgIjIgYVIzQ2MzIeAjMyNjUzFAYBWRshGBgREBNLOy8bIhgXERIUSjwCgBIYEhkfQ0MSGBIdGz5IAAADAG4CgAHF
A6oAFwAbAB8AAAEiLgIjIgYVIzQ2MzIeAjMyNjUzFAYlNTMVMzUzFQFZGyEYGBEQE0s7LxsiGBcREhRKPP74cFBxAoASGBIZH0ND
EhgSHRs+SLlxcXFxAAACAG4CgAHFA8gAFwAbAAABIi4CIyIGFSM0NjMyHgIzMjY1MxQGJzczBwFZGyEYGBEQE0s7LxsiGBcREhRK
PJ9QfnACgBIYEhkfQ0MSGBIdGz5Iqp6eAAIAbgKAAcUDjgAXABsAAAEiLgIjIgYVIzQ2MzIeAjMyNjUzFAYnNSEVAVkbIRgYERAT
SzsvGyIYFxESFEo8/wEfAoASGBIZH0NDEhgSHRs+SLxSUgAAAQBuApQBjQLnAAMAABM1IRVuAR8ClFNTAAADAG4ClAGfA6oAAwAH
AAsAABM1IRUlNTMVMzUzFXYBIP7YcFBxApRTU6VxcXFxAAACAG4ClAGcA8gAAwAHAAATNSEVJyczF3wBIL9vfVAClFNTlp6eAAIA
bgKUAZwDyAADAAcAABM3MwcHNSEVzlB+cL4BHwMqnp6WU1MAAQBuAlgBOQMzABMAABMnNjY1NCYjIgYHJzY2MzIWFRQG2ykaFx0Y
DBcQDRMoEzhFNAJYNAocExIYBAc9Cwc5LiU9AAABAG7/NgDe/6YAAwAAFzUzFW5wynBwAAABAG7/GAFQAAoAFQAAFyImJzcWFjMy
NjU0Jic3MwcWFhUUBtkcPBMXDyYSFhouMhc9CzQ3Q+gTED0NDhURFhkGUi0KMiQtOP//AG4CgAGfAvEABgEAAAD//wBuAoABOwMe
AAYBBQAA//8AbgKAATsDHgAGAQYAAP//AG4CgAHIAxsABgEHAAD//wBuAmUBUwNEAAYBCQAA//8AbgKAAcUDCgAGAQoAAP//AG4C
lAGNAucABgEOAAD//wBu/xgBUAAKAAYBFAAAAAAADgCuAAMAAQQJAAAAxAFsAAMAAQQJAAEAMAE8AAMAAQQJAAIADgEuAAMAAQQJ
AAMAQgDsAAMAAQQJAAQAMAE8AAMAAQQJAAUAOgCyAAMAAQQJAAYALACGAAMAAQQJAA4ANgBQAAMAAQQJABAAIgAuAAMAAQQJABEA
DAAiAAMAAQQJAQMADAAWAAMAAQQJAQcADAAiAAMAAQQJAQsADAAKAAMAAQQJAQwACgAAAFIAbwBtAGEAbgBJAHQAYQBsAGkAYwBX
AGUAaQBnAGgAdABNAGUAZABpAHUAbQBQAGwAdQBzACAASgBhAGsAYQByAHQAYQAgAFMAYQBuAHMAaAB0AHQAcABzADoALwAvAHMA
YwByAGkAcAB0AHMALgBzAGkAbAAuAG8AcgBnAC8ATwBGAEwAUABsAHUAcwBKAGEAawBhAHIAdABhAFMAYQBuAHMALQBNAGUAZABp
AHUAbQBWAGUAcgBzAGkAbwBuACAAMgAuADAANwAxADsAZwBmAHQAbwBvAGwAcwBbADAALgA5AC4AMwAwAF0AMgAuADAANwAxADsA
VABPAEsATwA7AFAAbAB1AHMASgBhAGsAYQByAHQAYQBTAGEAbgBzAC0ATQBlAGQAaQB1AG0AUgBlAGcAdQBsAGEAcgBQAGwAdQBz
ACAASgBhAGsAYQByAHQAYQAgAFMAYQBuAHMAIABNAGUAZABpAHUAbQBDAG8AcAB5AHIAaQBnAGgAdAAgADIAMAAyADAAIABUAGgA
ZQAgAFAAbAB1AHMAIABKAGEAawBhAHIAdABhACAAUwBhAG4AcwAgAFAAcgBvAGoAZQBjAHQAIABBAHUAdABoAG8AcgBzACAAKABo
AHQAdABwAHMAOgAvAC8AZwBpAHQAaAB1AGIALgBjAG8AbQAvAHQAbwBrAG8AdAB5AHAAZQAvAFAAbAB1AHMASgBhAGsAYQByAHQA
YQBTAGEAbgBzACkAAAACAAAAAAAA/2UAKAAAAAAAAAAAAAAAAAAAAAAAAAAAAR0AAAAkAMkBAgDHAGIArQBjAK4AkAAlACYAZAAn
AOkAKABlAMgAygDLACkAKgArACwAzADNAM4AzwAtAC4ALwAwADEAZgAyANAA0QBnANMAkQCvALAAMwDtADQANQA2ADcAOADUANUA
aADWADkAOgA7ADwA6wA9AEQAaQBrAGwAagBuAG0AoABFAEYAbwBHAOoASABwAHIAcwBxAEkASgBLAEwA1wB0AHYAdwEDAHUATQEE
AE4ATwBQAFEAeABSAHkAewB8AHoAoQB9ALEAUwDuAFQAVQBWAIkAVwBYAH4AgACBAH8AWQBaAFsAXADsALoAXQEFAQYBBwDAAMEA
nQCeABMAFAAVABYAFwAYABkAGgAbABwBCAEJAQoBCwEMAQ0BDgEPARABEQESARMBFAEVARYBFwEYARkBGgEbARwBHQEeAR8BIAEh
ASIBIwEkASUAvAD0APUA9gEmAScBKAEpASoBKwADASwBLQEuAS8BMAARAA8AHQAeAKsABACjACIAogDDATEAhwANAAYAEgA/ABAA
sgCzAEIACwAMAF4AYAA+AEAAxADFALQAtQC2ALcAqQCqAL4AvwAFAAoAIwAJAIgAhgCLAIoAjACDATIBMwBfAOgAhAC9AAcBNACF
AJYBNQAOAO8A8AC4ACAAIQAfAJMAYQCkAEEBNgAIATcBOAE5AToBOwE8AT0BPgE/AUABQQFCAUMBRAFFAUYBRwFIAUkBSgFLAUwB
TQCOAEMAjQDYAN0A2QDaAN4GQWJyZXZlCWkubG9jbFRSSwd1bmkwMjM3A2ZfZgVmX2ZfaQVmX2ZfbAd6ZXJvLnRmBm9uZS50ZgZ0
d28udGYIdGhyZWUudGYHZm91ci50ZgdmaXZlLnRmBnNpeC50ZghzZXZlbi50ZghlaWdodC50ZgduaW5lLnRmCXplcm8uZG5vbQhv
bmUuZG5vbQh0d28uZG5vbQp0aHJlZS5kbm9tCWZvdXIuZG5vbQlmaXZlLmRub20Ic2l4LmRub20Kc2V2ZW4uZG5vbQplaWdodC5k
bm9tCW5pbmUuZG5vbQl6ZXJvLm51bXIIb25lLm51bXIIdHdvLm51bXIKdGhyZWUubnVtcglmb3VyLm51bXIJZml2ZS5udW1yCHNp
eC5udW1yCnNldmVuLm51bXIKZWlnaHQubnVtcgluaW5lLm51bXIHdW5pMjA4MQd1bmkyMDgyB3VuaTIwODMHdW5pMDBCOQd1bmkw
MEIyB3VuaTAwQjMHdW5pMDBBMAd1bmkyMDAyB3VuaTIwMDkHdW5pMjAwQgJDUhZwZXJpb2RjZW50ZXJlZC5sb2NsQ0FUBm1pbnV0
ZQZzZWNvbmQERXVybwd1bmkyMjE1B3VuaTAwQjUHYXJyb3d1cAlhcnJvd2Rvd24HdW5pMDMwOAt1bmkwMzA4MDMwMAt1bmkwMzA4
MDMwMQt1bmkwMzA4MDMwNAd1bmkwMzA3CWdyYXZlY29tYglhY3V0ZWNvbWIHdW5pMDMwMgd1bmkwMzA2B3VuaTAzMEEJdGlsZGVj
b21iC3VuaTAzMDMwMzA4E3RpbGRlY29tYl9hY3V0ZWNvbWILdW5pMDMwMzAzMDQHdW5pMDMwNAt1bmkwMzA0MDMwOAt1bmkwMzA0
MDMwMAt1bmkwMzA0MDMwMQ1ob29rYWJvdmVjb21iDGRvdGJlbG93Y29tYgd1bmkwMzI3AAAAAAEAAf//AA8AAQAAAEIAAAAMAAAA
DgAFAC4AIAAgABgAGAACAAEAeQB9AAAAAQAEAAEBPQACAAoABgABArAAAQFYAAEABAABAY0AAgAMAAEAKAABACoAKgABACwARgAB
AEgAVgABAFgAZAABAGYAZgABAGgAagABAGwAeAABAHkAfQACAQABAwADAQUBBgADAQoBEwADAAAAAQAAAAoAJgBAAAJERkxUAA5s
YXRuAA4ABAAAAAD//wACAAAAAQACa2VybgAUbWFyawAOAAAAAQABAAAAAQAAAAIEygAGAAQAAAABAAgAAQSmA/oAAgQuAAwAcQPo
A+ID6APiA+gD4gPoA+ID6APiA+gD4gPoA+ID6APiA9wD1gPQA8oDxAO+A8QDvgO4A7IDuAOyA6wDpgOsA6YDrAOmA6wDpgOsA6YD
oAOaA5QDjgOIA4IDfAN2A3wDdgN8A3YDfAN2A3wDdgNwA2oDZANeA3wDWANSA0wDRgNAA0YDQAM6AzQDOgM0AzoDNAM6AzQDOgM0
AzoDNAM6AzQDLgMoAzoDNAMiAxwDFgMQAwoDBAL+AvgC/gL4Av4C+AL+AvgC/gL4AvIC7ALmAuAC2gLUAs4CyALOAsgCwgK8ArYC
sAK2ArACtgKwArYCsAK2ArACtgKwArYCsAKqAqQCngKYApICjAKSAowChgKYAoACegKAAnoCgAJ6AoACegKAAnoCdAJuAmgCYgJc
ArwAAAJWAlACSgJQAkoCUAJKAlACSgJQAkoCUAJKAkQCPgJcAjgCXAJWAjICLAImArwCJgK8AiACGgIgAhoCIAIaAiACGgIgAhoC
IAIaAiACGgIUApgCFAKYAg4CVgIIAgIB/AH2AiYCvAImArwCJgK8AiYCvAImArwB8AHqAeQB3gIIAgIB2AHSAdgB0gHYAdIBzAHG
AAEA4wAAAAEA4wIbAAEB9wBkAAEBFAIbAAEBnQAAAAEBnQIbAAEBCwAAAAEBCwIbAAEBGwAAAAEArgKXAAEBAAAAAAEBAAIbAAEA
zQIbAAEBTwIbAAEBSAAAAAEBSAIbAAEBIgIbAAEByQAAAAEByQIbAAEBFwAAAAEAd/8QAAEAdwIbAAEAaAAAAAEAaAIbAAEAdwAA
AAEAdwLpAAEBSf8QAAEBSQIbAAEAxwAAAAEAyALpAAEBNAAAAAEBNAIbAAEBRwLzAAEBQgAAAAEBQgIbAAEBTwAAAAEBWQLpAAEB
6QAAAAEB6QIbAAEBIAAAAAEBJgIbAAEBIgAAAAEBIgLpAAEBPgAAAAEBPgLpAAEBNgAAAAEBNgLpAAEB8gAAAAEB8gLpAAEBTgAA
AAEBTgLpAAEBYQAAAAEBYQLpAAEBBQAAAAEBBQLpAAEBUwAAAAEBQgLpAAEBQAAAAAEBQALpAAEBQwAAAAEBQwLpAAEBtwAAAAEB
twLpAAEBcQAAAAEBcQLpAAEBrAAAAAEBrALpAAEBJwAAAAEBSwAAAAEBSwLpAAEAzQAAAAEA/wLpAAEAhAAAAAEAhALpAAEBcAAA
AAEBcALpAAEBmQAAAAEBmQLpAAEBJAAAAAEBJALpAAEBRQAAAAEBRQLpAAEBfAAAAAEBfALpAAEBqgAAAAEBqgLpAAEBWwAAAAEB
WwLpAAEB7gAAAAEB7gLpAAEBUAAAAAEBUALpAAIACAABACgAAAAqACoAKAAsAEYAKQBIAFYARABYAGQAUwBmAGYAYABoAGoAYQBs
AHgAZAAQAAAAcgAAAGwAAABsAAAAcgAAAGYAAABgAAAAWgAAAFoAAABaAAAAWgAAAFQAAAByAAAAZgAAAE4AAABIAAEAQgABAKYA
AAABANQCGwABAQQCGwABAP0CGwABARkCGwABAJ0CGwABAQwCGwABAQoCGwABAQYCGwACAAMBAAEDAAABBQEGAAQBCgETAAYAAgAI
AAILtgAKAAIIrAAEAAAKOgkKACYAHQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAP/+AAAAAAAAAAAAAAAAAAAA
AAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAhAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/5AAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAA//kAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAP/i/+IAAP/sAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAA//YAAAAAAAAAAAAA/+8AAAAA//YAAAAAAAAAAAAAAAD/9gAA//b/
7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAP/sAAD/9v/iAAD/7AAAAAAAAP/s
AAD/4gAA//YAAP+6/87/7P/YAAD/4gAAAAAAAP/T/9j/2P/iAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQQAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAFAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAAAAAA
AAAAAAAA//kAAAAAAAAAAP/sAAAAAAAAAAAAAAAmAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/
/gAAAAAAAAAAAAAAAAAAAAD/4v/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAD/9gAAAAAAAAAAAAD/9gAAAAAAAP/2/+wAAP/5AAAAAAAAAAAA
AAAAAAAAAP/sAAD/8f/5AAAAAAAAAAAAAAAAAAAAAAAAAAAAMgAAAAAAAAAAAAAAAAAAAAAAAAAtAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAKAAAACMA
AACZAAAAAAAAAAAAAAAAAAAAAAAAADcAAAAAAAAAAAAAAAAAAP/xAAAAAAAAAAD//gAAAAAAAAAAAAAAAAAAAAD/5QAAAAD/9gAA
//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAA//YA
AP+f/7r/zv/i/7r/zv+6AAAAAAAAAAD/4gA//+L/sAAAAAD/4gAA/7r/yf/OAAD/2AAAAAAAAP/OAAD/9v/2AAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/7r/xP/Y/+L/xP/Y/84AAAAAAAAAAP/sAGcAAP/EAAAA
AP/iAAD/wv/Y/84AAP/YAAAAAAAA/84AAAAAAAAAAP/sAAD/2AAAAAAAAP/sAAD/4gA/AAAAAP+m/8T/4v+6AAD/xAAAAAAAAP/M
AAAAAP/EAAAAAP/5AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAoAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAADAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABG
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7P/2AAD/4gAA/+IAAAAAAAAAAAAA/9gAP//2//YAAAAA/+wAAAAA/84A
AAAAAAAAAAAAAAD/2AAA/9v/2P/i/+z/2P/2/9gAAAAAAAAAAAAAAEb/9v/OAAAAAP/2AAAAAAAA/+wAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAP/sAAAAAAAAAAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//b/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/Y/+wAAP/2AAAAAAAAAAAAAAAAAAAA
AP/2AAD/5//qAAAAAP/5AAAAAP/2AAAAAAAAAA8ATgAAAAAAAAAA//YAAP/iAAAAAAAAAAAAAAAAAAAAAAAA/+//5f/2//b/4v/Y
/84AAAAAAAAAAAAAADwAAP/YAAAAAAAAAAD/2wAA/+wAAP/bAAAAAAAA/+IAAP/s/9sAAAAAAAAAAP/EAAAAAAAAAAAAAAAFAAD/
7P/sAAAAAAAA/7AAAAAAAAD/qwAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/0wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
/+IAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAIADwABADQAAAA2ADYANAA4AEUANQBH
AE0AQwBPAFkASgBbAGcAVQBpAGwAYgByAHMAZgB1AHoAaAB8AHwAbgDUANcAbwDcAN4AcwDhAOEAdgDqAOwAdwDvAO8AegACADIA
AQAJAAcACwAMAAQAFQAVAAQAHAAcABgAIgApAAQALAAsAAQALgAuAA4ALwAvABEAMAA0AAoANgA2ABMAOAA5ABAAOwBCAAIAQwBD
AAsARABMAAEATQBNABIATgBOAAEATwBPAAsAUABSAAgAUwBUAA0AVQBWAAgAVwBXABcAWABYAAgAWQBZAAsAWgBaAAkAWwBdAAUA
XgBlAAEAZgBmAAUAZwBnAAsAaABoAAEAaQBpAAUAagBqAA8AbABsAAwAbQBxAAMAcgByABwAcwBzABUAdQB3AAYAeAB4ABYAeQB9
ABIAuAC5ABQAvAC8ABQA0gDTABQA1ADUABoA1QDWABsA1wDXABoA3ADdABkA3gDeAAQA4QDhAA8A6gDrAAEA7ADsAA4A7wDvABAA
AgA9AAEACAAHAAkACQAIAAoACgAfAAsADAAUAA0ADgAEAA8AEwAIABQAFAAhABUAFQALABYAGwABABwAHAAcAB0AHQAaAB4AHgAW
AB8AIQABACIAKAAEACkAKQAIACoAKwAiACwALAAEAC0ALQANAC4ALgARAC8ALwAVADAANAAKADYANgAbADgAOQATADoAOgAZAEIA
QgACAEMAQwAFAEQARQAXAEcARwAFAEgATAACAE0ATQAgAE8ATwADAFAAUgAMAFMAVAAQAFUAVgAMAFcAWAAPAFkAWQAdAFsAXQAD
AF4AZAAFAGUAZQACAGYAZwAFAGkAaQAJAGoAagASAGsAawAfAGwAbAAOAHIAcgAGAHMAcwAeAHUAdwAGAHgAeAAYAHkAeQAgAHoA
egAMAHwAfAAMANQA1AAkANUA1gAlANcA1wAkANwA3QAjAN4A3gAEAOEA4QASAOoA6gAXAOsA6wAFAOwA7AARAO8A7wATAAEAogAE
AAAATATqBOoE6gTqBOoE6gTqBOoE3ATOBM4EyATCBLwEzgTOBM4EzgTOBM4EzgS2BLYEzgTCBKwEpgNcA1YCeAJyAnIDVgJsAmwD
VgNWA1YDVgNWAloCbAJsAmwCbAJsAmwCbANWAmwCbAJUBNwB3gJaAdgB0gHMAaoBjAGGAYYBhgFwAUoBRAFEAUQBhgGGBM4BPgJU
AmwErAJyAAEATAABAAIAAwAEAAUABgAHAAgACgANAA4AFAAVAB4AIgAjACQAJQAmACcAKAAqACsALAAtAC4ALwA1ADYANwA4ADkA
QgBDAEcASABJAEoASwBMAE0AXgBfAGAAYQBiAGMAZABlAGYAZwBqAGsAdAB5AIEAggCGAIcAiQC4ALkAvAC+AMAAzADOANAA0gDT
AN4A3wDhAOsA7ADvAAEAL/+4AAEAVwBkAAkALv/RAC//zgA1/7oANv+6ADj/rgA5/64AVwBGAOz/0QDv/64ABQA1/9sANv/bADj/
ugA5/7oA7/+6AAEAgf/nAAcAhP/nAIb/7AC4/+cAuf/nALz/5wDS/+cA0//nAAgAhP+wAIX/7ACG/84AuP/RALn/0QC8/9EA0v/R
ANP/0QABAIn/7wABAIT/9gABAIb/9gAdADv/9gA8//YAPf/2AD7/9gA///YAQP/2AEH/9gBC//YARP/sAEX/7ABG/+wAR//sAEj/
7ABJ/+wASv/sAEv/7ABM/+wATv/sAF7/7ABf/+wAYP/sAGH/7ABi/+wAY//sAGT/7ABl/+wAaP/sAOr/7ADr/+wAAQB0//QABAC/
AB4AzQBGAM8AZADRACgAAQB0/+wAAQB0/8QANwAL/+IADP/iABX/4gAi/+IAI//iACT/4gAl/+IAJv/iACf/4gAo/+IAKf/iACz/
4gBE/+wARf/sAEb/7ABH/+wASP/sAEn/7ABK/+wAS//sAEz/7ABN//QATv/sAFMARgBUAEYAXv/sAF//7ABg/+wAYf/sAGL/7ABj
/+wAZP/sAGX/7ABo/+wAav/sAGz/4gBt//YAbv/2AG//9gBw//YAcf/2AHL/9ABz//EAdf/iAHb/4gB3/+IAef/0AHr/9AB7//QA
fP/0AH3/9ADe/+IA4f/sAOr/7ADr/+wAAQB0//YAUgAB/8kAAv/JAAP/yQAE/8kABf/JAAb/yQAH/8kACP/JAAn/yQAL/+wADP/s
ABX/7AAi/+wAI//sACT/7AAl/+wAJv/sACf/7AAo/+wAKf/sACz/7AAu//kAO//YADz/2AA9/9gAPv/YAD//2ABA/9gAQf/YAEL/
2ABE/84ARf/OAEb/zgBH/84ASP/OAEn/zgBK/84AS//OAEz/zgBN//QATv/OAFMAWABUAFgAW//iAFz/4gBd/+IAXv/OAF//zgBg
/84AYf/OAGL/zgBj/84AZP/OAGX/zgBm/+IAaP/OAGn/4gBq/84AbP/2AG3/4gBu/+IAb//iAHD/4gBx/+IAcv/sAHT/7AB4/+wA
ef/0AHr/9AB7//QAfP/0AH3/9AC4/84Auf/OALz/zgDS/84A0//OAN7/7ADh/84A6v/OAOv/zgDs//kAAQB0/84AAgA1AAAAdP/s
AAEAN//sAAEANf+6AAEANf/2AAEAdP/YAAMANf/sADf/4gB0/+wAAwA1/+wAN//sAHT/9gABADX/yQABAAAACgCsAUAAAkRGTFQA
iGxhdG4ADgBkAAhBWkUgAExDQVQgADRDUlQgAExLQVogAExNT0wgAH5ST00gAH5UQVQgAExUUksgAEwAAP//AAkAAAABAAMABAAF
AAcACAAJAAoAAP//AAkAAAABAAMABAAFAAYACAAJAAoAAP//AAgAAAACAAMABAAFAAgACQAKAAQAAAAA//8ACAAAAAEAAwAEAAUA
CAAJAAoAC2NhbHQAjmNjbXAAhGNjbXAAeGRub20AcmZyYWMAaGxpZ2EAYmxvY2wAXGxvY2wAVm51bXIAUHBudW0ASnRudW0ARAAA
AAEADgAAAAEADQAAAAEABwAAAAEABQAAAAEABAAAAAEADwAAAAMACQAKAAsAAAABAAgAAAAEAAAAAQADAAMAAAADAAAAAQADAAAA
AQAQABIChgIGAfgB0gG+AYIBdAFcAU4BOgFcAPIA5ADMAL4AegBAACYAAQAAAAEACAACAAoAAgDzAPIAAQACAHQAyAAGAAAAAgAi
AAoAAwABASAAAQASAAAAAQAAABEAAQABAMgAAwABAQgAAQASAAAAAQAAABEAAQABAHQABAAIAAEACAABADYAAQAIAAUAJgAeABgA
EgAMAH0AAgBaAHwAAgBQAHkAAgBNAHsAAwBNAFoAegADAE0AUAABAAEATQABAAAAAQAIAAEApAAKAAEAAAABAAgAAQAG//YAAgAB
AIoAkwAAAAEAAAABAAgAAQA+//YABgAAAAIAJgAKAAMAAQASAAEALgAAAAEAAAAMAAIAAQCUAJ0AAAADAAEAHAABABIAAAABAAAA
DAACAAEAngCnAAAAAQABAKgAAQAAAAEACAABAAb/4gABAAEAxgABAAAAAQAIAAEAFAAUAAEAAAABAAgAAQAGAB4AAgABAIAAiQAA
AAEAAAABAAgAAQAWAAEABgAAAAEACAABAAgAAQAOAAEAAQDBAAIAFgAGAAEAHgABAAEAHgABAAAABgABAFoAAQABAFoAAQAAAAYA
AQAAAAEACAABAAYABQABAAEAUAACAAAAAQAIAAEACgACABgAEgABAAIAfAB9AAIATQBaAAIATQBQAAEAAAABAAgAAQB+AAEABgAA
AAEACAACAHAAbABcADQAAgAAABAAAgAWAAYAAAABAAIAAgABAAEAAAACAAAAAQABAAEAAQAAAAIAAgAGAQABAAABAQUBBgABAQoB
CgABAQ4BDgABARIBEgABARMBEwACAAIAAgBQAFAAAQBXAFcAAQACAAAAAQACAFAAVwAEAAAAAQAIAAEAWgADAEAAJgAMAAMAFAAO
AAgBEAACAQUBDwACAQABEQACAQYAAwAUAA4ACAENAAIBDgELAAIBAAEMAAIBBgADABQADgAIAQMAAgEOAQEAAgEFAQIAAgEGAAEA
AwEAAQoBDgAAAAEAAQAIAAIAAAAUAAIAAAAkAAJ3Z2h0AQMAAGl0YWwBCwABABQABAADAAEAAgEMAAAAAAABAAAAAQAAAAABBwH0
AAA=
```

### `assets/fonts/PlusJakartaSans-Regular.ttf`
```base64
AAEAAAAQAQAABAAAR0RFRgzyB+sAAFiQAAAAjkdQT1Mc2ojIAABZIAAAFYBHU1VC6lHzGAAAbqAAAAQyT1MvMl9sJNUAAAGIAAAA
YFNUQVTng8sNAABy1AAAAEhjbWFwdeiWBwAABlwAAAK0Z2FzcAAAABAAAFiIAAAACGdseWaMssoAAAALVAAARVpoZWFkMC84tgAA
AQwAAAA2aGhlYQg1A4EAAAFEAAAAJGhtdHgxjj3NAAAB6AAABHRsb2NhmYuqwQAACRgAAAI8bWF4cAEqAJwAAAFoAAAAIG5hbWU8
0WAIAABQsAAAArRwb3N0F1FvPAAAU2QAAAUhcHJlcGgGjIUAAAkQAAAABwABAAAAAhItZ4fSHF8PPPUIAwPoAAAAAN2xLBgAAAAA
50G2YP9j/xoEwQQUAAAABgACAAAAAAAAAAEAAAQO/yIAAATt/2P+VATBAAEAAAAAAAAAAAAAAAAAAAEdAAEAAAEdAFUABQBFAAQA
AQAAAAAAAAAAAAAAAAADAAEABAIjAZAABQAAAooCWAAAAEsCigJYAAABXgAoAUIAAAAAAAAAAAAAAACAAABnAAAAagAAAAAAAAAA
VE9LTwDAAA0iFQQO/yIAAAUQAWQgAAGTAAAAAAIYAukAAAAgAAMCgAA8AowACwKMAAsCjAALAowACwKMAAsCjAALAowACwKMAAsD
2QALArUAWAMNAEIDDQBCAuYAWALmABwCZABYAmQAWAJkAFgCZABYAmQAWAJFAFgDNQBCAuAAWAEAAFgBAABYAQD/3gEA//QBAP/o
AX8ANwKOAFgCEwBYA0QAWALgAFgC4ABYA24AQgNuAEIDbgBCA24AQgNuAEIDbgBCA24AQgTtAEICgwBYAnsAUANuAEICgQBYAoYA
NwIAAAsCvABVArwAVQK8AFUCvABVArwAVQKMAAsD2AALAlUACwJvAAsCbwALAkgAFgI8ADcCPAA3AjwANwI8ADcCPAA3AjwANwI8
ADcD1wA3ApsATQJYADcCWAA3ApsANwKPADcCZwA3AmcANwJnADcCZwA3AmcANwGJABkClgA3Aj0ATQDlAE0AxwA+AMcAPQDH/8EA
x//XAMcAMQDH/8sA5f/BAOX/wQIkAE0A5QBNA4wATQI9AE0CPQBNAo8ANwKPADcCjwA3Ao8ANwKPADcCjwApAo8ANwQ9ADcCmwBN
ApsATQKbADcBUgBNAf0ALAJbAFgBhAAhAj0AQgI9AEICPQBCAj0AQgI9AEICBQALAx0ACwHnAAsCGAALAhgACwIYAAsBwQAWAwgA
GQPFABkD7QAZAkYAGQJuABkBxwA3AfcANwLcAEgBcwApAlgANAJhAC4CdgAuAmgANAJVADwCHwArAnQAQAJVADkCWAAnAlgAOQJY
ADkCWAAxAlgAKwJYADUCWABCAlgAQQJYAD0CWAA+AbAAMQEWABUBaAAkAXEAIwGPACMBeQAnAWUAIwFEABwBhAAuAWUAIwGwADEB
FgAVAWgAJAFxACMBjwAjAXkAJwFlACMBRAAcAYQALgFlACMA1v9jA1QAFQN7ABUD1gAjAS4AFQGrACQBtAAjAS4AFQGrACQBtAAj
AKoAAACqAAAB9AAAAM0AAAAAAAAAqgAAAR4AZwEOAFABHgBnATIAZwKuAGcBGgBlARoAZQHzACMB8wAsAR4AZwDjADgCGABnAd8A
NQMWACcBrQACAa0AAgHyAEoCOABKA4IASgJWAEoBJwAwAScAFAE9ABQBPQAbATsAWAE7ABsBDgBQAaQAUAGkAFABpABQAQ4AUAEO
AFACHAAdAhwAHQEsAB0BLAAdAYsAUgD1AFIDoQBCAt4AOAGOADACEQAsA38APwJ/AD8DwwAwAeIAUQEnAG4BvQBuASwAbgEsAG4C
WAA3AkwANwKGADcDCQAhAoMALAJvAAsB9QAmAl4ANQJeAE4CXgBVAl4ANQJeAE4CXgBIAl4AfAJeADUCXgBRAl4ANQJeAGMCPQBC
A84ANAKCADUCggBAAAAAZwAAAGcAAABnAAAAZwAAAGcAAABnAAAAZwAAAGcAAABnAAAAZwAAAGcAAABnAAAAZwAAAGcAAABnAAAA
ZwAAAGcAAABnAAAAZwAAAGcAAABnAbQAZwFgAGcBYABnAeAAZwGCAGcB4ABnAbgAZwF+AGcAAAACAAAAAwAAABQAAwABAAAAFAAE
AqAAAABEAEAABQAEAA0ALwA5AH4ArAD/AQIBMQFTAsYC2gLcAwEDBAMJAyMgAiAJIAsgFCAaIB4gIiAmIDMgOiBEIKwhIiGRIZMi
EiIV//8AAAANACAAMAA6AKAArgECATEBUgLGAtoC3AMAAwMDCAMjIAIgCSALIBMgGCAcICIgJiAyIDkgRCCsISIhkSGTIhIiFf//
AKoAAABQAAAAAAAA/wH/IAAA/lL+P/4+/gUAAAAA/fDgsuCs4KvgtgAAAADgoeCW4LTgoeBk4EHfwt9t32ze4N7bAAEAAABCAAAA
XgDmAP4AAAAAAZwAAAAAAAAAAAGWAZgAAAAAAAAAAAAAAZABlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACyAL0A3ADFAOwA/QDf
AN0AzADNAMQA8QC5AMgAuADGALoAuwD3APUA9gC/AN4AAQAKAAsADQAPABQAFQAWABcAHAAdAB4AHwAgACIAKgAsAC0ALgAvADAA
NQA2ADcAOAA6ANAAxwDRAPsAywEWADsAQwBEAEYASABNAE4ATwBQAFcAWQBaAFsAXABeAGYAaABpAGoAbABtAHIAcwB0AHUAeADO
AOgAzwD5ALMAvgDqAO4A6wDvAOkA4QEVAOIAfgDYAPoA4wEbAOUA+ACwALEBFwD8AOAAwQEcAK8AfwDZAKoAqQCrAMAABgACAAQA
CAAFAAcACQAMABMAEAARABIAGwAYABkAGgAOACEAJgAjACQAKAAlAPMAJwA0ADEAMgAzADkAKwBrAD8APAA9AEEAPgBAAEIARQBM
AEkASgBLAFYAUgBTAFQARwBdAGIAXwBgAGQAYQD0AGMAcQBuAG8AcAB2AGcAdwApAGUBCgEOAQABEgDWANcA0gDUANUA07gB/4Ww
BI0AAAAAIQA8AEgAVABgAGwAeACEAJAAtQDqAR4BKgFNAXgBjwGbAacBswG/AdQCEAInAjMCPwJLAlcCYwJ6ApcCpgLGAt4C6gMk
AzADPANIA1QDlQOhA+0EEwQ6BH0EqQTuBP8FIwUvBTsFRwVTBWgFhwWkBbwFyAXeBh8GKwY2BkEGTAZXBmIG1wcQB0IHTQeGB9gI
FQghCCwINwhCCGcItAjaCOwI+AkDCQ8JGwkmCTIJVAlwCY0JmQnWCfwKBwo5CkUKUApbCmYKnwqqCxALSQuCC7wL1QwXDFcMgAyn
DLMMvgzJDNQM5w0GDSENSQ1UDV8NeA29DgkOVQ6BDq0O5w8ZD0sPWQ+FD7sP2RAVEFMQZRC/EP0RIxE1EWERlxG1EfESLxJBEpwS
2RMEExITOxNqE4UTuxPvFAAUSxR+FKoUuRTjFRMVLxVmFZoVrBX3FisWORZJFlkWaRZ3FqEW0hbbFuQW7RbtFu0W7RbtFu0W7Rb4
FwwXHRc4F0gXWxdvF6cX3xfrGAEYHhg7GGoYeRiIGJQYoBisGLgY0hjsGSAZVBllGXYZixmuGdIZ9hoMGiEaOhpUGmQadBqHGpQb
CBtkG3sb6RxLHJwcxBzwHP0dDx0cHTAdaB23HgMeQx5tHpIeoR61HsEe2h7yHwUfGB8sH0cfbR98H5AfuSAfIDkgVCBlIH0glSCt
ILkgxiDTIOQhACEmIUsheiGlIdAh3SH1IggiGyI9IkkibSJ1In0ihSKNIpUinSKlIq0ABAA8AAACRALpAAMABwALAA8AABM1IRUB
NSEVJTUhFSU1IRU8Agj9+AII/fgCCP34AggCo0ZG/V1GRuFGRuFGRgAAAgALAAACgQLpAAcACwAAMwEzASMnIQcTIQMzCwEQVgEQ
VED+s0FbAReXGALp/Re2tgEBAaz//wALAAACgQPnAiYAAQAAAAcBBgC5ANH//wALAAACgQPnAiYAAQAAAAcBCABBANH//wALAAAC
gQPnAiYAAQAAAAcBBwA9ANH//wALAAACgQO1AiYAAQAAAAcBAABTANH//wALAAACgQPnAiYAAQAAAAcBBQBHANH//wALAAACgQQU
AiYAAQAAAAcBCQBxANH//wALAAACgQPQAiYAAQAAAAcBCgBAANEAAgALAAADrQLpAA8AEwAAMwEhFSERIRUhESEVITUhBxMhESML
ARACkv5wAXz+hAGQ/iD+00FbAROAAulL/v1L/vtLtrYBAQGdAAADAFgAAAJ+AukAEQAaACMAADMRITIWFhUUBgcnHgIVFAYjJzMy
NjU0JiMjNTMyNjU0JiMjWAE5P10zOTUBLD8if23q6kdVVUfq4zxJSTzjAukvVDg6WRcYEDpNLGR1S0tCQU1IRjc4OwAAAQBC//QC
1gL1ACEAAAUiLgI1ND4CMzIWFhcHJiYjIgYGFRQWFjMyNjcXDgIBrE+EYTY2YYRPTHlTEkscc1BSgEhIgFJQcxxLElN5DDlnjFRU
jGg5NlUvIUFPTotdXIxNTkEhLlU2AP//AEL/GgLWAvUCJgALAAAABwEUAOkAAAACAFgAAAK6AukACgAVAAAzETMyFhYVFAYGIycz
MjY2NTQmJiMjWPVvpFpapG+lpVZ+RUZ+VaUC6VuncnGoXEtJhltbhUkAAwAcAAACugLpAAMADgAZAAATNSEVAxEzMhYWFRQGBiMn
MzI2NjU0JiYjIxwBLPD1b6RaWqRvpaVWfkVGflWlAVJGRv6uAulbp3JxqFxLSYZbW4VJAAABAFgAAAI4AukACwAAMxEhFSERIRUh
ESEVWAHg/nABfP6EAZAC6Uv+/Uv++0v//wBYAAACOAPnAiYADwAAAAcBBgC7ANH//wBYAAACOAPnAiYADwAAAAcBBwA/ANH//wBY
AAACOAO1AiYADwAAAAcBAABVANH//wBYAAACOAPnAiYADwAAAAcBBQBJANEAAQBYAAACJALpAAkAADMRIRUhESEVIRFYAcz+hAFe
/qIC6Uv+/Uv+sAAAAQBC//QC/gL1ACgAAAUiLgI1ND4CMzIWFhcHJiYjIgYGFRQWFjMyNjY1NRchNSEVFA4CAaxPhGE2NmGET0x5
UxJIHHRSUoBISIBSSXVEJP7aAVI0XHsMOWeMVFSMaDk2VS8jRE5Oi11cjE1Ab0gpJEY+SXtaMQAAAQBYAAACiALpAAsAADMRMxEh
ETMRIxEhEVhQAZBQUP5wAun+sQFP/RcBT/6xAAEAWAAAAKgC6QADAAAzETMRWFAC6f0X//8AWAAAARgD5wImABcAAAAHAQb/8wDR
////3gAAASMD5wImABcAAAAHAQf/dwDR////9AAAAQwDtQImABcAAAAHAQD/jQDR////6AAAAKgD5wImABcAAAAHAQX/gQDRAAEA
NwAAAScC6QAMAAAzNTMyNjURMxEUBgYjNyg4QFAxWj1QQzoCHP3kP1wyAAABAFgAAAKDAukADQAAMxEzEScBMwE3ASMDBxVYUBIB
d2T+0wQBO2D+fQLp/k0JAar+qjn+NAFvjuEAAQBYAAAB8gLpAAUAADMRMxEhFVhQAUoC6f1iSwAAAQBYAAAC7ALpAA8AADMRMwEj
ATMRIxEXASMBNxFYRgEYJwEXRlAa/u4E/u8ZAun+agGW/RcCfQr+cwGNCv2DAAEAWAAAAogC6QALAAAzETMBIxEzESMBMxFYRgG1
G1BG/ksbAun9jQJz/RcCd/2J//8AWAAAAogD0AImACAAAAAHAQoAagDRAAIAQv/0AywC9QATACcAAAUiLgI1ND4CMzIeAhUUDgIn
Mj4CNTQuAiMiDgIVFB4CAbdOh2Y6OmaHTk6HZjo6ZodOQWtOKytOa0FBa04rK05sDDlnjVRUjWc4OWeMVFSNZzlLMFZwQD9wVjAw
VnA/QHBWMAD//wBC//QDLAPnAiYAIgAAAAcBBgEqANH//wBC//QDLAPnAiYAIgAAAAcBBwCuANH//wBC//QDLAO1AiYAIgAAAAcB
AADEANH//wBC//QDLAPnAiYAIgAAAAcBBQC4ANEAAwBC//QDLAL1AAMAFwArAAAzATMBFyIuAjU0PgIzMh4CFRQOAicyPgI1NC4C
IyIOAhUUHgJSAmJo/Z79TodmOjpmh05Oh2Y6OmaHTkFrTisrTmtBQWtOKytObALp/RcMOWeNVFSNZzg5Z4xUVI1nOUswVnBAP3BW
MDBWcD9AcFYw//8AQv/0AywD0AImACIAAAAHAQoAsQDRAAIAQv/0BMEC9QAgADQAAAUiLgI1ND4CMzIWFhcHNSEVIREhFSERIRUh
NRcOAicyPgI1NC4CIyIOAhUUHgIBt06HZjo6ZodOQXVhIQ4B4P5wAXz+hAGQ/iAOIWF1QUFrTisrTmtBQWtOKytObAw5Z41UVI1n
OClLNBCsS/79S/77S6wQNEspSzBWcEA/cFYwMFZwP0BwVjAAAgBYAAACTALpAAwAFwAAMxEhMhYWFRQGBiMjEREzMjY2NTQmJiMj
WAEASW49PW1KsLQwSCgoSDC0Auk5Z0REZjn+3gFtJUUvL0QlAAIAUAAAAkQC6QAOABkAADMRMxUzMhYWFRQGBiMjFTUzMjY2NTQm
JiMjUFCwSW49PW1KsLQwSCgoSDC0AumROWdERGY5kdwlRS8vRCUAAAMAQv+mAywC9QATACcAKwAABSIuAjU0PgIzMh4CFRQOAicy
PgI1NC4CIyIOAhUUHgIFATMBAbdOh2Y6OmaHTk6HZjo6ZodOQWtOKytOa0FBa04rK05sARf+91sBCQw5Z41UVI1nODlnjFRUjWc5
SzBWcEA/cFYwMFZwP0BwVjCZAYT+fAAAAgBYAAACYALpAA8AGgAAMxEhMhYWFRQGBxMjAxcjEREzMjY2NTQmJiMjWAEASW49U0eu
XrY22rQwSCgoSDC0Auk5Z0RPcBf+0QFBH/7eAW0lRS8vRCUAAAEAN//0AkQC9QAtAAAFIiYmJzcWFjMyNjY1NCYnJyYmNTQ2NjMy
FhYXByYmIyIGBhUUFhcXFhYVFAYGAVNHdFARSBpuTDBJKDw4hk9VOmVAQ2tKEEYYZUQrQSQ6PHZYWj1tDDZbNxtMTx84JTc8ECgX
bEU7WzQxUDEcQkQeOCYuSRIjGmJKPFs0AAEACwAAAfUC6QAHAAAzESM1IRUjEdnOAerMAp5LS/1iAAABAFX/9AJnAukAFQAABSIm
JjURMxEUFhYzMjY2NREzERQGBgFeT3hCUC9TNzdTL1BCdwxCc0oB9v4KNlEtLVE2Afb+CkpzQv//AFX/9AJnA+cCJgAwAAAABwEG
ANEA0f//AFX/9AJnA+cCJgAwAAAABwEHAFUA0f//AFX/9AJnA7UCJgAwAAAABwEAAGsA0f//AFX/9AJnA+cCJgAwAAAABwEFAF8A
0QABAAsAAAKBAukABwAAIQEzEyMTMwEBHP7vU/AQ71T+7wLp/V4Cov0XAAABAAsAAAPNAukADwAAMwMzEyMTMxMjEzMDIwMzA+HW
UbkRvlW9ErpR1lW/Er8C6f1lApv9ZQKb/RcCnv1iAAEACwAAAkoC6QANAAAzEwMzEyMTMwMTIwMzAwvy6lrLG8pa6vNa0xvVAXwB
bf7CAT7+k/6EAUz+tAABAAsAAAJkAukACQAAIREBMxMjEzMBEQEQ/vtZ5CDjWf78AVoBj/6lAVv+cf6mAP//AAsAAAJkA+cCJgA4
AAAABwEGAKsA0QABABYAAAIyAukACQAAMzUBITUhFQEhFRYBqv5vAfr+VwGyNgJoSzb9mEsAAAEAN//0Ae8CJAAsAAAXIiYmNTQ2
Njc3FQcGBhUUFjMyNjY1NTQmIyIGByc+AjMyFhYVESM1Fw4C6DNQLiRMO9LAOjM5LTdSLkY4MUoSRA9BVC07WzNLCw47TwwnRCwq
RTAKI0QgCjYlJDIvUDGIMDwxJyUiOCEuUTX+kGsLHjEdAP//ADf/9AHvAxYCJgA7AAAABwEGAJkAAP//ADf/9AHvAxYCJgA7AAAA
BgEHHQD//wA3//QB7wLkAiYAOwAAAAYBADMA//8AN//0Ae8DFgImADsAAAAGAQUnAP//ADf/9AHvA0MCJgA7AAAABgEJUQD//wA3
//QB7wL/AiYAOwAAAAYBCiAAAAMAN//0A6ACJAA8AEgAUQAAFyImJjU0NjY3NzU0JiMiBgcnPgIzMhYXJzY2MzIeAhUUBgchHgIz
MjY3Fw4CIyImJzcVIzUXDgInMjY2NTUHBgYVFBYBITQmJiMiBgboM1AuJEw7wkY4MUoSRA9BVC1HZxMWIXFGOltAIgIC/loCNVQw
O1AZQBBCWzdBbCQPSwoPOk8pN1IusDozOQE4AVctTC0rTTMMJ0QsKkUwCiAcMDwxJyUiOCFDOAE4QitJWzAKGQ05VC44KiIkPSU4
Mw5tcRIeMRxEL1AxKB0KNiUkMgEDMEkqKEkAAAIATf/0AmQC9QAUACQAAAUiJic3FSMRMxEnNjYzMhYWFRQGBicyNjY1NCYmIyIG
BhUUFhYBXEVvHAxLSwwga0VMd0VFd1A2VTExVTY2VzMzVww/Ogt4AvX+qxUzPEl+UVB/SUs2XTo7XDY2XTo6XTYAAAEAN//0AiEC
JAAfAAAFIiYmNTQ2NjMyFhYXByYmIyIGBhUUFhYzMjY3Fw4CAUJPeEREeE8yWEQRRBRSNTVVMTFVNTVRFUQRRFgMSn9QUH5JJD0o
Iys2NV07Ol02Ni0lJz4kAP//ADf/GgIhAiQCJgBEAAAABgEUfwAAAgA3//QCTgL1ABQAJAAABSImJjU0NjYzMhYXBxEzESM1FwYG
JzI2NjU0JiYjIgYGFRQWFgE/S3hFRXdMRWwfDEtLDBxvQTZXMzNXNjVWMTFVDEl/UFF+STwzFQFV/Qt4Czo/SzZdOjpdNjZcOzpd
NgAAAwA3//QCWAMbACMAMwA3AAAFIi4CNTQ2NjMyFhYXBzYuAyMiBgcnNjMyHgMVFAYGJzI2NjU0JiYjIgYGFRQWFgM1JRUBTjxm
SypHe04jS0QXFAEfOVBeNB08HhBIQlCBYEEgSXlONlczMVY5OFcyNVgiASoMKktlO058RxIrJyw4ZFI8IQoLQxg1XnqMSHSQQks2
XDk3WTU1Wjg5WzUCDTttPAABADf/9AIwAiQAJwAABSImJjU0NjYzMh4CFRQGByE1IQc2JiYjIgYGFwYWFjMyNjcXDgIBQUt5RkR1
STpbQCICAv47AZokCStQMjJVMAUFM1kzO1AZQBBCWwxJgFFRfUgrSVswChkNRh43VzM0XUBAXzQ4KiIkPSUA//8AN//0AjADFgIm
AEgAAAAHAQYApwAA//8AN//0AjADFgImAEgAAAAGAQcrAP//ADf/9AIwAuQCJgBIAAAABgEAQQD//wA3//QCMAMWAiYASAAAAAYB
BTUAAAEAGQAAAWMC9QAYAAAzESM1MzU0NjYzMhYXFSYmIyIGFRUzFSMRhGtrMlIvChoIBxgFMECDgwHNSzA4TSgDAkQCAS45MEv+
MwAAAgA3/yQCSQIkACMAMwAABSImJic3FhYzMjY2NTUXBgYjIiYmNTQ2NjMyFhcHNTMRFAYGAzI2NjU0JiYjIgYGFRQWFgFLN11D
EkUQUkAxUjIMHG5BS3hFRXdMQWsfDEtBc1I0VDMzVDQ1VjExVdwiOyclJjgmSjZ3Czo/SHtLTHpIPDMVeP39RW0/AS81WTU1WTU1
WDY1WTUAAAEATQAAAfsC9QAXAAAzETMRJzY2MzIWFhURIxE0JiYjIgYGFRFNSxEUWzw5WzVLJD8oKEAlAvX+uwQ0PDRbOf6kAT8x
RCUlRTD+wQACAE0AAACYAukAAwAHAAAzETMRAzUzFU1LS0sCGP3oAntubgABAD4AAACJAhgAAwAAMxEzET5LAhj96P//AD0AAAD7
AxYCJgBRAAAABgEG1gD////BAAABBgMWAiYAUQAAAAcBB/9aAAD////XAAAA7wLkAiYAUQAAAAcBAP9wAAD//wAxAAAAlQLkAiYA
UQAAAAYBBMoA////ywAAAIkDFgImAFEAAAAHAQX/ZAAAAAL/wf8kAJgC6QAPABMAAAciJic1FjMyNjURMxEUBgYTNTMVFwcZCBUV
KTlLME80S9wCAkUDMjICSv22N0wnA1dubgAAAf/B/yQAmAIYAA8AAAciJic1FjMyNjURMxEUBgYXBxkIFRUpOUswT9wCAkUDMjIC
Sv22N0wnAAABAE0AAAIZAvUADgAAMxEzEScBMwcTIwMXBzcVTUsgAS1h0uVa1zCZGQL1/e4FATDX/r8BKQSePsUAAQBNAAAAmAL1
AAMAADMRMxFNSwL1/QsAAQBNAAADSgIkACkAADMRMxUnNjYzMhYXBzY2MzIWFhURIxE0JiYjIgYGFREjETQmJiMiBgYVEU1LDBZX
ND5kFRUUYzw2WzdLIzwnJj4kSyM8Jyc9JAIYZg8vNEY4AT5BNFs5/qQBPzFEJSVFMP7BAT8xRCUlRTD+wQABAE0AAAH7AiQAFwAA
MxEzFSc2NjMyFhYVESMRNCYmIyIGBhURTUsRFFs8OVs1SyM/KSlAJAIYaAQ0PDRbOf6kAT8xRCUlRTD+wQD//wBNAAAB+wL/AiYA
XAAAAAYBChkAAAIAN//0AlgCJAAPAB8AAAUiJiY1NDY2MzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYWAUhMfElIe05Oe0dKe0s2VzMz
VzY2VzQ0VwxJf1FQfklIflFSf0hLNl46Olw2Nlw6Ol42AP//ADf/9AJYAxYCJgBeAAAABwEGALsAAP//ADf/9AJYAxYCJgBeAAAA
BgEHPwD//wA3//QCWALkAiYAXgAAAAYBAFUA//8AN//0AlgDFgImAF4AAAAGAQVJAAADACn/9AJnAiQAAwATACMAADMBMwEXIiYm
NTQ2NjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFikB1Wn+K7ZMfElIe05Oe0dKe0s2VzMzVzY2VzQ0VwIY/egMSX9RUH5JSH5RUn9I
SzZeOjpcNjZcOjpeNv//ADf/9AJYAv8CJgBeAAAABgEKQgAAAwA3//QEBgIkAC0APQBGAAAFIiYmNTQ2NjMyFhYXBz4CMzIeAhUU
BgchHgIzMjY3Fw4CIyImJzMOAicyNjY1NCYmIyIGBhUUFhYlITQmJiMiBgYBSEx8SUh7TjdfSRUWFUVbNDpbQCICAv5aAjVUMDtQ
GUAQQls3UX8gFhZKXzY2VzMzVzY2VzQ0VwFMAVctTC0rTTMMSX9RUH5JJkQuAS9FJStJWzAKGQ05VC44KiIkPSVVRzBGJks2Xjo6
XDY2XDo6Xjb8MEkqKEkAAgBN/zgCZAIkABQAJAAAFxEzFSc2NjMyFhYVFAYGIyImJzcREzI2NjU0JiYjIgYGFRQWFk1LDCBrRUx3
RUV3TEVvHAzANlUxMVU2NlczM1fIAuB4FTM8SX5RUH9JPzoL/sABBzZdOjtcNjZdOjpdNgAAAgBN/zgCZALpABQAJAAAFxEzESc2
NjMyFhYVFAYGIyImJzcREzI2NjU0JiYjIgYGFRQWFk1LDCBrRUx3RUV3TEVvHAzANlUxMVU2NlczM1fIA7H+txUzPEl+UVB/ST86
C/7AAQc2XTo7XDY2XTo6XTYAAgA3/zgCTgIkABQAJAAABREXBgYjIiYmNTQ2NjMyFhcHNTMRATI2NjU0JiYjIgYGFRQWFgIDDBxv
RUt4RUV3TEVsHwxL/vU2VzMzVzY1VjExVcgBQAs6P0l/UFF+STwzFXj9IAEHNl06Ol02Nlw7Ol02AAABAE0AAAFHAh8ADgAAMxEz
FSc2NjMzFSMiBhURTUsKE003Ii86RgIYWA0mLEtIQv62AAEALP/0AcYCJAArAAAFIiYnNxYWMzI2NTQmJicnJiY1NDY2MzIWFwcm
JiMiBhUUFhYXFxYWFRQGBgEHTXQaPxdTMjBCICoQTUpCMFIyRG8XQBRLLi02HCUOWUFJMVYMTkMeMTovJhwhEgQWFUwyL0YmRz8e
LTMuIxsgEAQaE1A2LEYnAAEAWP9qAiQC9QAtAAAXETQ2NjMyFhYVFAYHJxYWFRQGBiMjNTMyNjU0JiMjNTMyNjY1NCYmIyIGBhUR
WDljPz9fNTw0BUpJOmpIOztHVVVHOzUnOyIhOygpQSWWArJDYTUwVTpAYBEUG2BHQWE1RlBBQVBGIjsmJjggJEIt/U4AAQAh//oB
TQKUABsAAAUiJjURIzUzMjY1NTMVMxUjERQWFjMyNjcVBgYBGkhOYxkiKEt2dhAnIQgWCAweBlROATFLLSItfEv+zxspGAIBQwMD
AAEAQv/0AfACGAAXAAAFIiYmNREzERQWFjMyNjY1ETMRIzUXBgYBCzhcNUsjPykpQCRLSxETXAw1Xz4BUv63K0EkJUUwAT/96GgE
NDwA//8AQv/0AfADFgImAG0AAAAHAQYAkgAA//8AQv/0AfADFgImAG0AAAAGAQcWAP//AEL/9AHwAuQCJgBtAAAABgEALAD//wBC
//QB8AMWAiYAbQAAAAYBBSAAAAEACwAAAfoCGAAHAAAzAzMTIxMzA9zRVLAbsVXTAhj+KgHW/egAAQALAAADEgIYAA8AADMDMxMj
EzMTIxMzAyMDMwPDuFWYHo9Ljx6ZVLhLixWLAhj+KwHV/isB1f3oAcv+NQABAAsAAAHcAhgADQAAMxMDMxcjNzMDEyMnMwcLvLtc
pjOlXLu7XKUzpgEMAQzx8f70/vTx8QABAAv/JAINAhgAFgAAFyImJzUWFjMyNjc3BwMzEyMTMwMOAlgQIRAKHxAxNBkiAuNRuhW5
U/UQMUrcBQZGAQUpOlBCAjj+KwHV/aQnRisA//8AC/8kAg0DFgImAHUAAAAGAQZ/AP//AAv/JAINAuQCJgB1AAAABgEAGQAAAQAW
AAABqwIYAAsAADM1ARchNSEVASchFRYBQw7+wAGC/r4OAVJBAakdS0H+Vx1LAAACABkAAALiAvUAGAAxAAAzESM1MzU0NjYzMhYX
FSYmIyIGFRUhFSERIREjNTM1NDY2MzIWFxUmJiMiBhUVMxUjEYRrazJSLwoaCAcYBTBAAS3+0wE0a2syUi8KGggHGAUwQIODAc1L
MDhNKAMCRAIBLjkwS/4zAc1LMDhNKAMCRAIBLjkwS/4zAAADABkAAAOHAvUAGAAcADUAADMRIzUzNTQ2NjMyFhcVJiYjIgYVFSEV
IREhETMRIREjNTM1NDY2MzIWFxUmJiMiBhUVIRUhEYRrazJSLwoaCAcYBTBAAS3+0wJtS/58a2syUi8KGggHGAUwQAEt/tMBzUsw
OE0oAwJEAgEuOTBL/jMCGP3oAc1LMDhNKAMCRAIBLjkwS/4zAAMAGQAAA6AC9QAYABwANQAAMxEjNTM1NDY2MzIWFxUmJiMiBhUV
IRUhESERMxEhESM1MzU0NjYzMhYXFSYmIyIGFRUhFSERhGtrMlIvChoIBxgFMEABLf7TAoZL/mNrazJSLwoaCAcYBTBAAS3+0wHN
SzA4TSgDAkQCAS45MEv+MwL1/QsBzUswOE0oAwJEAgEuOTBL/jMAAgAZAAACCAL1ABgAHAAAMxEjNTM1NDY2MzIWFxUmJiMiBhUV
IRUhETMRMxGEa2syUi8KGggHGAUwQAEt/tPuSwHNSzA4TSgDAkQCAS45MEv+MwIY/egAAAIAGQAAAiEC9QAYABwAADMRIzUzNTQ2
NjMyFhcVJiYjIgYVFSEVIREhETMRhGtrMlIvChoIBxgFMEABLf7TAQdLAc1LMDhNKAMCRAIBLjkwS/4zAvX9CwABADcBaQF6AvMA
JwAAEyImNTQ2NzcVBwYGFRQWMzI2NjU1NCYjIgYHJzY2MzIWFRUjNRcGBrc5R0A+h3giHiMaITMcLCMfMQs+EVgyQ1NGDhNHAWk7
MC8/Chc8FAYfFxYdHDEeYR0lIRofKzJJOv9GAyIpAAIANwFpAcAC8wAPAB8AABMiJiY1NDY2MzIWFhUUBgYnMjY2NTQmJiMiBgYV
FBYW/DZaNTVZNzdZNDVZNiI1ICA1IiI3Hx83AWkzWTk5WTMzWTk6WDNFIjokJTkiIjklJDoiAAACAEj/9AKUAvUADwAfAAAFIiYm
NTQ2NjMyFhYVFAYGJzI2NjU0JiYjIgYGFRQWFgFvWIVKSoRYWIRKSYRYQGA2NmBBQGA2NmEMYa1zc61gYK1zc65gS06LXV2LTU2L
XVyMTgAAAQApAAABBQLpAAUAADMRIzUzEbWM3AKjRv0XAAEANAAAAh4C9QAcAAAzNTc+AjU0JiMiBgcnPgIzMhYWFRQGBgcHIRU6
0D1NJk5BQ1sQSQ1EZj9DZDkjRje9AXEy5UNYSCpDSExEED1YMTZePSpOWjzQRgABAC7/9AIiAukAIgAABSImJic3FhYzMjY2NTQm
JiMiBgcnNyE1IRUHJx4CFRQGBgEmOmJJE0AXYj8yTiwtTjINHwoQyf6pAbG8CkNoO0ByDChKMx46QydKNTVKJgICI/9GRu0NAjtk
QkJrPwACAC4AAAJKAukACgAPAAAhNSE1ATMRMxUjFSUnIREXAan+hQF7Rltb/nwJAUcZsEEB+P4IQbDUHQGzBwABADT/9AIoAukA
JQAABSImJic3FhYzMjY2NTQmJiMiBgcnEyEVITcDJzY2MzIWFhUUBgYBLjpjShM9F2k9MU0sLUwwMVMTPzgBef6kHy0fI14xSG4/
QXEMKEozHjpDLk8xM04tLSAMAZRGG/7CDislQ29ERW9AAAACADz/9AIcAukAFwAnAAAFIiYmNTQ2NjcTMwEHPgIzMhYWFRQGBicy
NjY1NCYmIyIGBhUUFhYBLEZsPhMnHNJg/v0PDygxHEFoPT9sRS5IKilILy5JKSpIDD9vSChOTCYBF/6tCRkbDD1qRkNrPkYrTC8w
SisrSjAvTCsAAQArAAAB8gLpAAYAADMBITUhFQFPAVD+jAHH/rECo0ZG/V0AAwBA//QCNAL1AB0ALQA9AAAFIiYmNTQ2NxUmJjU0
NjYzMhYWFRQGBycWFhUUBgYnMjY2NTQmJiMiBgYVFBYWEzI2NjU0JiYjIgYGFRQWFgE6SHFBUUU1OjhfPD1eNzwxAUVRQXFIM0wr
K0wzM00qKk0zJTojIzolJTsjIzsMO2dBR3AWFRdbNDdWMzFXODhXFxUWcEdBZztGJ0cvL0cnJ0cvL0cnAYAfNyUlNh8fNiUlNx8A
AgA5AAACGQL1ABcAJwAAMwE3DgIjIiYmNTQ2NjMyFhYVFAYGBwMTMjY2NTQmJiMiBgYVFBYWkQEDDw8oMB1BaD0/bURGbD4TJh3S
OC9IKSpILi5IKilJAVMJGBwMPWtFRGo+P29IKE5MJv7pAWQrSy8wSysrSzAvSysAAAIAJ//0AjEC9QALABcAAAUiJjU0NjMyFhUU
BicyNjU0JiMiBhUUFgEtfoiHfn6Hh31XXl5YV15eDMi5ucfHubnIS6GVlaCglZWhAAABADkAAAIfAukACQAAMzUzESM1MxEzFTnK
jd/KRgJdRv1dRgABADkAAAIYAvUAHAAAMzU3PgI1NCYjIgYHJz4CMzIWFhUUBgYHByEVP8s9SyJLP0BZEEgNQ2M9QWM4I0Q0uQFn
MuVFWEcpQ0hMRBA9WDE2Xj0rT1k70EYAAQAx//QCFgLpACIAAAUiJiYnNxYWMzI2NjU0JiYjIgYHJzchNSEVByceAhUUBgYBITdg
RxJAF108MEsqK0svDR4LD8H+tgGltwlBZDk/bgwoSjMeOkMnSjU1SiYCAiP/RkbtDQI7ZEJCaz8AAgArAAACLwLpAAoADwAAITUh
NQEzETMVIxUlJyERFwGR/poBZUdYWP6RCgEzGLBBAfj+CEGw1B0BswcAAQA1//QCGALpACUAAAUiJiYnNxYWMzI2NjU0JiYjIgYH
JxMhFSE3Ayc2NjMyFhYVFAYGASY3YUcSPhVhPS5JKytJLS9PEUA2AW3+sB8qHiBbL0VqPT9uDChKMx43Ri5PMTNOLS0gDAGURhv+
wg4rJUNvREVvQAAAAgBC//QCGgLpABcAJwAABSImJjU0NjY3EzMDBz4CMzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYWAS1Eaj0TJhzO
X/0QDygwGz9mPD5rQy1GKChGLSxHKClGDD9vSChNTSYBF/6tCRkbDD1qRkNrPkYrTC8vSysrSjAvTCsAAAEAQQAAAhUC6QAGAAAz
ASE1IRUBZgFZ/oIB1P6nAqNGRv1dAAMAPf/0AhsC9QAdAC0APQAABSImJjU0NjcHJiY1NDY2MzIWFhUUBgcnFhYVFAYGJzI2NjU0
JiYjIgYGFRQWFhMyNjY1NCYmIyIGBhUUFhYBLERtPk1CATI4Nlw5Ols1OS8CQk0/bEQvSCgoSC8vSCgoSC8iNyEhNyIiOCEhOAw7
Z0FGcRYVF1s0N1YzMVc4N1gXFRZwR0FnO0YnRy8vRycnRy8vRycBgB83JSU2Hx82JSU3HwAAAgA+AAACFgL1ABcAJwAAMxM3DgIj
IiYmNTQ2NjMyFhYVFAYGBwMTMjY2NTQmJiMiBgYVFBYWk/4QDygvG0BmPD5rQ0VqPRMmHc03LUYoKUYsLUYoKEYBUwkYHAw9a0VE
aj4/b0gnTkwn/ukBZCtLLzBLKytLMC9LKwACADH/+QF/AagADwAbAAAXIiYmNTQ2NjMyFhYVFAYGJzI2NTQmIyIGFRQW2DJLKipL
MTNLKipLMiwzMy0rMjIHN2I/QGE2NmFAQGE3QlJERFFQRUNTAAEAFQAAAK0BoQAFAAAzESM1MxFlUJgBYz7+XwABACQAAAE+AagA
GgAAMzU3PgI1NCYjIgYHJz4CMzIWFRQGBwczFSdyHyUSIxsbKghAByk8ITxKLiBjuDZ4ICsiERwfIB8UITEaQjMoQSNpPgAAAQAj
//kBSQGhAB4AABciJic3FhYzMjY1NCYjIgYHJzcjNTMVBycWFhUUBga0M1ENPgssHCIrKiMKFwgQbK3+awE4RSdDBzcuFxwfKCIi
JgQEIn49On4ZAUU3J0AlAAIAIwAAAWgBoQAKAA8AADM1IzUTMxEzFSMVJyczNRfmw79KPDzUDJoTXTwBCP74PF1/Gs8GAAEAJ//5
AUoBoQAjAAAXIiYmJzcWFjMyNjU0JiMiBgcnNzMVIzcHJzY2MzIWFhUUBga3ITwqCT4LLBsgKiogFiYIOyHhxBwZFhEvHyk9IiZD
BxgtHxYcHSshIisUEg3nPR+vEBcVJD4oKEAlAAIAI//5AUIBoQAVACEAABciJiY1NDY3NzMHJzY2MzIWFhUUBgYnMjY1NCYjIgYV
FBazKkElFx11Vo0MDBwNJjwiJUEpHSkpHR4qKQckPychPyaYtgoLCCM7Jig/JEEqHyApKSAfKgAAAQAcAAABLgGiAAYAADMTIzUh
FQMzr8YBEqwBZD4+/pwAAAMALv/5AVUBqAAbACcAMwAAFyImJjU0NjcHJiY1NDYzMhYVFAYHJxYWFRQGBicyNjU0JiMiBhUUFjcy
NjU0JiMiBhUUFsEsQyQtKAQeIko4OEojHQQnLyVCLSEqKSIiKCkhGSAgGRkgIAcjOiMpOQ0SCzYgMEFAMSE1CxINOSojOiI9Jh4e
JiYeHibFIBcZHx8ZFiEAAAIAIwAAAUIBqAAVACEAADM3FwYGIyImJjU0NjYzMhYWFRQGBwc3MjY1NCYjIgYVFBZCjgwMGhAlPCIl
QSoqQCUYHHUaHSkpHR8pKrcLCgkjPCUoPiUkPigjPySY1SofICkpICApAAIAMQFBAX8C8AAPABsAABMiJiY1NDY2MzIWFhUUBgYn
MjY1NCYjIgYVFBbYMksqKksxM0sqKksyLDMzLSsyMgFBN2I/QGE2NmFAQGE3QlJERFFQRUNTAAABABUBSACtAukABQAAExEjNTMR
ZVCYAUgBYz7+XwABACQBSAE+AvAAGgAAEzU3PgI1NCYjIgYHJz4CMzIWFRQGBwczFSdyHyUSIxsbKghAByk8ITxKLiBjuAFINngg
KyIRHB8gHxQhMRpCMyhBI2k+AAABACMBQQFJAukAHgAAEyImJzcWFjMyNjU0JiMiBgcnNyM1MxUHJxYWFRQGBrQzUQ0+CywcIisq
IwoXCBBsrf5rAThFJ0MBQTcuFxwfKCIiJgQEIn49On4ZAUU3J0AlAAACACMBSAFoAukACgAPAAATNSM1EzMRMxUjFScnMzUX5sO/
Sjw81AyaEwFIXTwBCP74PF1/Gs8GAAEAJwFBAUoC6QAjAAATIiYmJzcWFjMyNjU0JiMiBgcnNzMVIzcHJzY2MzIWFhUUBga3ITwq
CT4LLBsgKiogFiYIOyHhxBwZFhEvHyk9IiZDAUEYLR8WHB0rISIrFBIN5z0frxAXFSQ+KChAJQAAAgAjAUEBQgLpABUAIQAAEyIm
JjU0Njc3MwcnNjYzMhYWFRQGBicyNjU0JiMiBhUUFrMqQSUXHXVWjQwMHA0mPCIlQSkdKSkdHiopAUEkPychPyaYtgoLCCM7Jig/
JEEqHyApKSAfKgABABwBSAEuAuoABgAAExMjNSEVAzOvxgESrAFIAWQ+Pv6cAAADAC4BQQFVAvAAGwAnADMAABMiJiY1NDY3ByYm
NTQ2MzIWFRQGBycWFhUUBgYnMjY1NCYjIgYVFBY3MjY1NCYjIgYVFBbBLEMkLSgEHiJKODhKIx0EJy8lQi0hKikiIigpIRkgIBkZ
ICABQSM6Iyk5DRILNiAwQUAxITULEg05KiM6Ij0mHh4mJh4eJsUgFxkfHxkWIQACACMBSAFCAvAAFQAhAAATNxcGBiMiJiY1NDY2
MzIWFhUUBgcHNzI2NTQmIyIGFRQWQo4MDBoQJTwiJUEqKkAlGBx1Gh0pKR0fKSoBSLcLCgkjPCUoPiUkPigjPySY1SofICkpICAp
AAH/YwAAAXMC6QADAAAjATMBnQG+Uv5CAun9F///ABUAAAMqAukAJgCfAAAAJwCoARYAAAAHAJYB7AAA//8AFQAAA1QC6QAmAJ8A
AAAnAKgBFgAAAAcAmAHsAAD//wAjAAADrwLpACYAoQAAACcAqAFxAAAABwCYAkcAAAABABUAAADFAgoABQAAMxEjNTMReGOwAcdD
/fYAAQAkAAABgQISABsAADM1Nz4CNTQmIyIGByc+AjMyFhYVFAYHBzMVKI8qMhYwJig4C0QJM0kqMUkpOC+A8jeaLTkrGCgrLSoT
Kz0hJkErMVIyiUIAAQAj//gBjAIKAB8AABciJiYnNxYWMzI2NTQmIyIHJzcjNSEVByceAhUUBgbVKUk0DEEOPCcvOzsvGRURiuIB
OIUDL0coL1MIHjclGiUrNjAvNQcjpkI/ohcBKEYuMU0tAP//ABUA3wDFAukCBwCsAAAA3///ACQA3wGBAvECBwCtAAAA3///ACMA
1wGMAukCBwCuAAAA3wABAGcAAAC3AG4AAwAAMzUzFWdQbm4AAQBQ/34AtABuAAoAABc1NjY1IzUzFRQGUB4cJlAygiMILiluVEFP
AAIAZwAAALcCGAADAAcAADM1MxUDNTMVZ1BQUG5uAapubgACAGf/fgDLAhgACgAOAAAXNTY2NyM1MxUUBgM1MxVnHiABK1AyHlCC
HggzKW5UQU8CIG5uAP//AGcAAAJHAG4AJgC4AAAAJwC4AMgAAAAHALgBkAAAAAIAZQAAALUC6QADAAcAADcDMwMHNTMVagVQBUtQ
1gIT/e3Wbm4AAgBl/y8AtQIYAAMABwAAFxMzEwM1MxVlBUYFUFDRAhP97QJ7bm4AAAIAIwAAAccC9QAgACQAADc1NDY2NzY2NTQm
JiMiBgcnPgIzMhYWFRQGBgcGBhUVBzUzFachMhsmPBw3JzhQC0cJPFw5PFszJjodITJNUNYKLUU5GSRJMRwyH0Y6DzdSLjJRMC1G
Ox0hRy8K1m5uAAACACz/IwHQAhgAIAAkAAAXIiYmNTQ2Njc2NjU1MxUUBgYHBgYVFBYWMzI2NxcOAgM1MxX2PFszJjodITJQIDMb
JT0dNic4UAtHCTxcNlDdMlIvLUY7HSFILgoKLUU4GiRIMhwyH0Y6DzdSLgKHbm4AAQBnANUAtwFDAAMAADc1MxVnUNVubgAAAQA4
AQQAqwF3AAsAABMiJjU0NjMyFhUUBnIZISEZGCEhAQQhGRghIRgZIQABAGcAZwGxAbEADwAAJSImJjU0NjYzMhYWFxQGBgEPMEws
K0wxLkgrAStJZyxMMC5JKytKLTBMLAAAAQA1AX8BqQLpAA4AABMnNyc3FzUzFTcXBxcHJ5g6Vn8WgEiAFn9WOlcBfypyK0QqiYkq
RCtyKnIAAAIAJwAAAu8C6QAbAB8AADM3IzUzNyM1MzczBzM3MwczFSMHMxUjByM3IwcTMzcjZzh4jD54jDhQONI4UDh4jD54jDhQ
ONI4TNI+0sNG10bDw8PDRtdGw8PDAQnXAAABAAL/iAGrAsAAAwAAFwEzAQIBUlf+rngDOPzIAAABAAL/iAGrAsEAAwAABQEzAQFU
/q5XAVJ4Azn8xwABAEoA6QGoAS8AAwAANzUhFUoBXulGRgABAEoA6QHuAS8AAwAANzUhFUoBpOlGRgABAEoA6QM4AS8AAwAANzUh
FUoC7ulGRgABAEr/ugIMAAAAAwAAFzUhFUoBwkZGRgABADD/dAETAukADQAAFyYmNTQ2NzMGBhUUFhfST1NTT0FIS0tIjFrif4Dh
WWTidHTiZQAAAQAU/3QA9wLpAA0AABc2NjU0JiczFhYVFAYHFEhLS0hBUFJSUIxl4nR04mRZ4YB/4loAAAEAFP90ASIC6QAkAAAF
IiY1NTQmIyM1MzI2NTU0NjMzFSMiBhcVFgYHFhYHFQYWMzMVAQBAUB8hHBwhH1BAIiIeIwECGBoYGgIBIx4ijE1AwSEoRighwkBN
RicgviE5FhM7IL8fKEYAAQAb/3QBKQLpACQAABc1MzI2JzUmNjcmJjc1NiYjIzUzMhYVFRQWMzMVIyIGFRUUBiMbIh4kAgEZGBkZ
AgIkHiIiQU8fIRwcIR9PQYxGKB+/IDsTFjkhviAnRk1AwiEoRighwUBNAAABAFj/dAEgAukABwAAFxEzFSMRMxVYyHh4jAN1Rv0X
RgAAAQAb/3QA4wLpAAcAABc1MxEjNTMRG3h4yIxGAulG/IsAAAEAUP+IALQAbgAKAAAXNTY2NyM1MxUUBlAeGwEmUDJ4IwgrIm5U
OkwAAAIAUP+IAUoAbgAKABUAABc1NjY3IzUzFRQGFzU2NjcjNTMVFAZQHhsBJlAyZB4bASZQMngjCCsiblQ6TAwjCCsiblQ6TAAC
AFACDwFKAvUACgAVAAATNTQ2NxUGBgczFSM1NDY3FQYGBzMV5jMxHhoCJuYzMR4aAiYCD1Q6TAwjCCsiblQ6TAwjCCsibgACAFAC
AwFKAukACgAVAAATNTY2NyM1MxUUBgc1NjY3IzUzFRQG5h4bASZQMsgeGwEmUDICAyMIKyJuVDpMDCMIKyJuVDpMAAABAFACDwC0
AvUACgAAEzU0NjcVBgYHMxVQMzEeGgImAg9UOkwMIwgrIm4AAAEAUAIDALQC6QAKAAATNTY2NyM1MxUUBlAeGwEmUDICAyMIKyJu
VDpMAAIAHQBPAf8BywAFAAsAADcnNzMHFzMnNzMHF7WYmFqYmJaYmFqYmE++vr6+vr6+vgAAAgAdAE8B/wHLAAUACwAAJTcnMxcH
ITcnMxcHAQ2YmFqYmP62mJhamJhPvr6+vr6+vr4AAAEAHQBPAQ8BywAFAAA3JzczBxe1mJhamJhPvr6+vgAAAQAdAE8BDwHLAAUA
ADc3JzMXBx2YmFqYmE++vr6+AAACAFICDwE4AukAAwAHAAATJzMHMyczB18NUAxfDVAMAg/a2traAAEAUgIPAKIC6QADAAATJzMH
Xw1QDAIP2toAAgBC/zEDgAJsAEUAVAAABSIuAjU0PgIzMh4CFRQGBiMiJiYnFw4CIyImJjU0NjYzMhYXBzUzERQWMzI2NTQuAiMi
DgIVFB4CMzI2NxcGAzI2NjU0JiMiBgYVFBYWAeJYl3I/QHGYV1qYbz0nSjQfOCcHEBAvOiI6XTY2XToxURgHQSEcKi8yWnxLSX1c
MzFbfk0tVCIgVYQnPCNMOiY9IiM8zz9yl1dXlnA/Q3OSUD9fNhcrHg0bJRM4YD09YDkoJAxO/uwlIkZGSHxcNDNcfEpIfV82ExM8
MAEVJkEpPk8lQCkoQSYAAAEAOP/0ArcC9QA/AAAFIiYmNTQ+Ajc3PgI1NCYjIgYVFBYWFwEjAS4CNTQ2NjMyFhYVFAYGBwcOAhUU
FjMyPgI3NzMHDgMBCDxeNiQ1NxM0HDclOCorNxspFgGaa/6SGDEiMFExMFAwMUYeMhs8KkY3JDgsJBBzW4YQLj5TDC5UODBKNyYM
IBErOSMqODgrHDYxF/5SAXoZPUksNE8tLE4yNU84Ex8RLz8sNjwYJzEYq8wZPTckAAABADD/nAEgAukACwAAFxEiJiY1NDY2MzMR
0C1IKytILVBkAgsrSiwtSSv8swAAAgAs/5cB2gL1ACUASwAABSImJzcWFjMyNjU0JiYnJyYmNTQ2NjMHIgYVFBYWFxcWFhUUBgYD
NTI2NTQmJicnJiY1NDY2MzIWFwcmJiMiBhUUFhYXFxYWFRQGBgESUnkbQRlXNTNGIC0SUk1GM1Y0AzA6HScQXkRNM1o7M0YgLRJS
TUYzVjRHdBhBFk8wMDodJxBeRE0zWmlSRh80PTMoHSMUBRgXTzQxSSkyNyofJhQFHBRUOS5JKgEPMjgtICcXBRgXTzQxSSlLQR8v
NjEmHCIRBRwUVDkuSSoAAAMAP//0A0AC9QATACcARQAABSIuAjU0PgIzMh4CFRQOAicyPgI1NC4CIyIOAhUUHgI3IiYmNTQ2NjMy
FhYXByYmIyIGFRQWMzI2NxcOAgHAUIxqOztqi1FQi2o7PGqLT0JyVjAwVnJCQnNWMDBWc0g6WzU1WzorRTAKPgw3KTpKSjonOA0+
CjBFDDtqjFBPi2o8PGqLT1GLajtGMFZzQkFyVjEwVnJCQnNWMGk3Xzw9XjYdMBweHSpQQUFRKB8eHDAdAAAEAD8BEAJAAxAAEAAg
AC4ANwAAASImJjU0NjYzMh4CFRQGBicyNjY1NCYmIyIGBhUUFhYnETMyFhUUBgcXIycjFTUzMjY1NCYjIwFAR3VFRXVHNV1GKEV0
RzdZNjZZNzhaNTVaKm0qNhcXP0E2LTMRFBQRMwEQRXVGR3RFKEZdNUZ1RTo0Wjg3WjU1Wjc3WjVAAQ4tKhsnC2pfX5MVDw8UAAAC
ADABKgNVAukABwAXAAATESM1IRUjETMRMxcjNzMRIxEXByMnNxGldQE1c6lIqCSlSU0eqgmlGgEqAXpFRf6GAb/m5v5BAWYI5OQI
/poAAAIAUQG4AZEC9QAPABsAABMiJiY1NDY2MzIWFhUUBgYnMjY1NCYjIgYVFBbxLUkqKkktLkgqKkgvKDo6KCg4OAG4KUgtLUgq
KkgtLUgpPjUrLDU1LCs1AAABAG4CDwC+AukAAwAAEzUzB25QDAIP2toAAAIAbgIPAVQC6QADAAcAABM1MwczNTMHblAMUlAMAg/a
2traAAEAbv9CAL4DTQADAAAXETMRblC+BAv79QAAAgBu/0IAvgNNAAMABwAAExEzEQMRMxFuUFBQAawBof5f/ZYBov5eAAIANwAA
AiEC6QAfACMAACUiJiY1NDY2MzIWFhcHJiYjIgYGFRQWFjMyNjcXDgIHETMRAUJPeEREeE8yWEQRRBRSNTVVMTFVNTVRFUQRRFhc
Rl1Kf1BQfkkkPSgjKzY1XTs6XTY2LSUnPiRdAun9FwACADcAHgIVAfwAIwAzAAA3JzcmJjU0NjcnNxc2NjMyFhc3FwcWFhUUBgcX
BycGBiMiJic3MjY2NTQmJiMiBgYVFBYWaDFMERQUEUwxTBk6Hx47GUwxTBEUFBFMMUwYOiAdOxpyIjgiIjgiIjkiIjkeMUwYOx8f
OhlMMUwRFBMSTDFMGTkgIDoYTDFMERQSEychOSIjOCIiOCMiOSEAAAIAN/+cAkQDTQAtADEAAAUiJiYnNxYWMzI2NjU0JicnJiY1
NDY2MzIWFhcHJiYjIgYGFRQWFxcWFhUUBgYHETMRAVNHdFARSBpuTDBJKDw4hk9VOmVAQ2tKEEYYZUQrQSQ6PHZYWj1tckYMNls3
G0xPHzglNzwQKBdsRTtbNDFQMRxCRB44Ji5JEiMaYko8WzRYA7H8TwAAAwAh//QC0gL1ACAAJAAoAAAFIi4CNTQ+AjMyFhcHJiYj
IgYGFRQWFjMyNjcXDgIBNSEVJTUhFQHDRXdaMjFZeUdekB9HGWpFRXFDP3BIR2oZRxVPbP4fAcH+PwHBDDlnjVRSjGg6Y1ceRE5Q
jV1cj1BOQx46Ui0BE0FBm0FBAAACACwAAAJXAvUAFQAZAAAzNTMRNDY2MzIWFhcHJiYjIgYVESEVATUhFSxkOWhEPWA+B0kHUz9G
TwFT/fkBXUYB1kFhNy9WPRBESE5F/ipGAVpBQQADAAsAAAJkAukACQANABEAACERATMTIxMzAREDNSEVBTUhFQEQ/vtZ5CDjWf78
1wFd/qMBXQFaAY/+pQFb/nH+pgE0QUGbQUEAAAEAJv/EAc8DJQADAAAXATMBJgFSV/6uPANh/J8AAAEANQAAAikB9AALAAAhNSM1
MzUzFTMVIxUBCtXVS9TU1UvU1EvVAAABAE4A1QIQASAAAwAANzUhFU4BwtVLSwABAFUAAAIJAbMACwAAMyc3JzcXNxcHFwcnijWl
pDWkpDWkpTWlNaWkNaSkNaSlNaUAAAMANQAAAikB9AADAAcACwAANzUhFQU1MxUDNTMVNQH0/t5QUFDVS0vVZ2cBjWdnAAIATgBg
AhABlgADAAcAABM1IRUFNSEVTgHC/j4BwgFLS0vrS0sAAQBIACcB4gHxAAcAADc1JRUlNQUVSAFk/pwBmidRox6jUcNEAAABAHwA
JwIWAfEABwAAJSU1JRUFNQUCFv5mAZr+nAFkJ8NEw1GjHqMAAgA1AAACKQI1AAsADwAAJTUjNTM1MxUzFSMVBTUhFQEK1dVL1NT+
4AH0ka1LrKxLrZFLSwAAAQBRANwCDgFoABcAACUiLgIjIgYHIzY2MzIeAjMyNjczBgYBkiEvJycYHSYFQwZGNiEvJycYGiIGQwZA
3BUcFSMgREUVHBUgI0NGAAEANQAoAikBIAAFAAAlNSE1IRUB3v5XAfQorUv4AAEAYwGpAfsC6QAHAAATEzMTIwMzA2OpRqlWhSGI
AakBQP7AAQP+/QABAEL/dAHwAhgAGQAAFxEzERQWFjMyNjY1ETMRIzUXBgYjIiYnNxVCSyM/KSlAJEtLCxVYOCpKGxGMAqT+tytB
JCVFMAE//ehmDy41HxsVzwAABQA0//QDmQL1AAMAEwAjADMAQwAAMwEzARMiJiY1NDY2MzIWFhUUBgYnMjY2NTQmJiMiBgYVFBYW
ASImJjU0NjYzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhaKAmJh/Z4MNlg1NVg2Nlg0NFg2IzUfHzUjIjcfHzcCAjZYNTVYNjZYNDRY
NiM1Hx81IyI3Hx83Aun9FwFvNVg2Nlk0NFk2Nlg1SCM5HyA4IyM4IB85I/49NVg2Nlk0NFk2Nlg1SCM5HyA4IyM4IB85IwAAAgA1
AAACTQJmAAcACwAAEzU3MxcVATcDETMRNfIr+/7WMztLAQVn+vpnASMB/dcCIv3eAAIAQAAAAlgCZgAHAAsAABMBJwEVByMnEzMR
I0ABITMBKvsr8uZLSwFh/twBASNn+voBbP3eAAIAZwKAAX8C5AADAAcAABM1MxUzNTMVZ2RQZAKAZGRkZAADAGcCgAGJA7YAAwAH
AAsAABM1MxUzNTMVJyczF3FkUGSwcmdXAoBkZGRkoJaWAAADAGcCgAGJA7YAAwAHAAsAABM3MwcHNTMVMzUzFctXZ3KwZFBkAyCW
lqBkZGRkAAADAGcCgAF/A4QAAwAHAAsAABM1MxUzNTMVJTUhFWdkUGT+7QEOAoBkZGRkvkZGAAABAGcCgADLAuQAAwAAEzUzFWdk
AoBkZAABAGcCgAElAxYAAwAAEyczF9lyZ1cCgJaWAAEAZwKAASUDFgADAAATNzMHZ1dncgKAlpYAAQBnAoABrAMWAAYAABM3Mxcj
JwdneFR5WEtKAoCWlltbAAEAZwKAAaIDFgAPAAABIiYmNTMUFjMyNjUzFAYGAQUzRiVILSkpLUckRgKAJkQsKy8vKyxEJgAAAgBn
AmwBQwNDAAsAFwAAEyImNTQ2MzIWFRQGJzI2NTQmIyIGFRQW1SxCQS0sQkIsFh4eFhUfHgJsOTIyOjoyMTo2HRgYHRwZGB0AAAEA
ZwKAAaUC/wAXAAABIi4CIyIGFSM0NjMyHgIzMjY1MxQGAUEaIBYXERAUPjUtGiAWFxESFT02AoATGRMaITw/ExkTHxw3RAAAAwBn
AoABpQOYABcAGwAfAAABIi4CIyIGFSM0NjMyHgIzMjY1MxQGJzUzFTM1MxUBQRogFhcREBQ+NS0aIBYXERIVPTb1ZFBkAoATGRMa
ITw/ExkTHxw3RLRkZGRkAAIAZwKAAaUDtgAXABsAAAEiLgIjIgYVIzQ2MzIeAjMyNjUzFAYnNzMHAUEaIBYXERAUPjUtGiAWFxES
FT02j1dncgKAExkTGiE8PxMZEx8cN0SglpYAAgBnAoABpQN6ABcAGwAAASIuAiMiBhUjNDYzMh4CMzI2NTMUBic1IRUBQRogFhcR
EBQ+NS0aIBYXERIVPTbwAQ4CgBMZExohPD8TGRMfHDdEtEZGAAABAGcClAF1AtoAAwAAEzUhFWcBDgKURkYAAAMAZwKUAX8DmAAD
AAcACwAAEzUhFSU1MxUzNTMVbAEO/u1kUGQClEZGoGRkZGQAAAIAZwKUAYYDtgADAAcAABM1IRUnJzMXeAEOrXJnVwKURkaMlpYA
AgBnApQBhgO2AAMABwAAEzczBwc1IRXIV2dyrQEOAyCWloxGRgABAGcCWAEgAyAAEwAAEyc2NjU0JiMiBgcnNjYzMhYVFAbKIRkY
HBcMFhIMFCUQMj4wAlgtCBwUERkECDMLBzUqIjkAAAEAZ/9CAMv/pgADAAAXNTMVZ2S+ZGQAAAEAZ/8aAT4ACgAVAAAXIiYnNxYW
MzI2NTQmJzczBxYWFRQGzx05EhUPJxMWGy40GDYNNDU/5hQRNQ4QFxIXGgZUMAsxJCo2//8AZwKAAX8C5AAGAQAAAP//AGcCgAEl
AxYABgEFAAD//wBnAoABJQMWAAYBBgAA//8AZwKAAawDFgAGAQcAAP//AGcCbAFDA0MABgEJAAD//wBnAoABpQL/AAYBCgAA//8A
ZwKUAXUC2gAGAQ4AAP//AGf/GgE+AAoABgEUAAAAAAAAAAsAigADAAEECQAAAMQBZgADAAEECQABACIBRAADAAEECQACAA4BNgAD
AAEECQADAEQA8gADAAEECQAEADIAwAADAAEECQAFADoAhgADAAEECQAGAC4AWAADAAEECQAOADYAIgADAAEECQEDAAwAFgADAAEE
CQELAAwACgADAAEECQEMAAoAAABSAG8AbQBhAG4ASQB0AGEAbABpAGMAVwBlAGkAZwBoAHQAaAB0AHQAcABzADoALwAvAHMAYwBy
AGkAcAB0AHMALgBzAGkAbAAuAG8AcgBnAC8ATwBGAEwAUABsAHUAcwBKAGEAawBhAHIAdABhAFMAYQBuAHMALQBSAGUAZwB1AGwA
YQByAFYAZQByAHMAaQBvAG4AIAAyAC4AMAA3ADEAOwBnAGYAdABvAG8AbABzAFsAMAAuADkALgAzADAAXQBQAGwAdQBzACAASgBh
AGsAYQByAHQAYQAgAFMAYQBuAHMAIABSAGUAZwB1AGwAYQByADIALgAwADcAMQA7AFQATwBLAE8AOwBQAGwAdQBzAEoAYQBrAGEA
cgB0AGEAUwBhAG4AcwAtAFIAZQBnAHUAbABhAHIAUgBlAGcAdQBsAGEAcgBQAGwAdQBzACAASgBhAGsAYQByAHQAYQAgAFMAYQBu
AHMAQwBvAHAAeQByAGkAZwBoAHQAIAAyADAAMgAwACAAVABoAGUAIABQAGwAdQBzACAASgBhAGsAYQByAHQAYQAgAFMAYQBuAHMA
IABQAHIAbwBqAGUAYwB0ACAAQQB1AHQAaABvAHIAcwAgACgAaAB0AHQAcABzADoALwAvAGcAaQB0AGgAdQBiAC4AYwBvAG0ALwB0
AG8AawBvAHQAeQBwAGUALwBQAGwAdQBzAEoAYQBrAGEAcgB0AGEAUwBhAG4AcwApAAIAAAAAAAD/ZQAoAAAAAAAAAAAAAAAAAAAA
AAAAAAABHQAAACQAyQECAMcAYgCtAGMArgCQACUAJgBkACcA6QAoAGUAyADKAMsAKQAqACsALADMAM0AzgDPAC0ALgAvADAAMQBm
ADIA0ADRAGcA0wCRAK8AsAAzAO0ANAA1ADYANwA4ANQA1QBoANYAOQA6ADsAPADrAD0ARABpAGsAbABqAG4AbQCgAEUARgBvAEcA
6gBIAHAAcgBzAHEASQBKAEsATADXAHQAdgB3AQMAdQBNAQQATgBPAFAAUQB4AFIAeQB7AHwAegChAH0AsQBTAO4AVABVAFYAiQBX
AFgAfgCAAIEAfwBZAFoAWwBcAOwAugBdAQUBBgEHAMAAwQCdAJ4AEwAUABUAFgAXABgAGQAaABsAHAEIAQkBCgELAQwBDQEOAQ8B
EAERARIBEwEUARUBFgEXARgBGQEaARsBHAEdAR4BHwEgASEBIgEjASQBJQC8APQA9QD2ASYBJwEoASkBKgErAAMBLAEtAS4BLwEw
ABEADwAdAB4AqwAEAKMAIgCiAMMBMQCHAA0ABgASAD8AEACyALMAQgALAAwAXgBgAD4AQADEAMUAtAC1ALYAtwCpAKoAvgC/AAUA
CgAjAAkAiACGAIsAigCMAIMBMgEzAF8A6ACEAL0ABwE0AIUAlgE1AA4A7wDwALgAIAAhAB8AkwBhAKQAQQE2AAgBNwE4ATkBOgE7
ATwBPQE+AT8BQAFBAUIBQwFEAUUBRgFHAUgBSQFKAUsBTAFNAI4AQwCNANgA3QDZANoA3gZBYnJldmUJaS5sb2NsVFJLB3VuaTAy
MzcDZl9mBWZfZl9pBWZfZl9sB3plcm8udGYGb25lLnRmBnR3by50Zgh0aHJlZS50Zgdmb3VyLnRmB2ZpdmUudGYGc2l4LnRmCHNl
dmVuLnRmCGVpZ2h0LnRmB25pbmUudGYJemVyby5kbm9tCG9uZS5kbm9tCHR3by5kbm9tCnRocmVlLmRub20JZm91ci5kbm9tCWZp
dmUuZG5vbQhzaXguZG5vbQpzZXZlbi5kbm9tCmVpZ2h0LmRub20JbmluZS5kbm9tCXplcm8ubnVtcghvbmUubnVtcgh0d28ubnVt
cgp0aHJlZS5udW1yCWZvdXIubnVtcglmaXZlLm51bXIIc2l4Lm51bXIKc2V2ZW4ubnVtcgplaWdodC5udW1yCW5pbmUubnVtcgd1
bmkyMDgxB3VuaTIwODIHdW5pMjA4Mwd1bmkwMEI5B3VuaTAwQjIHdW5pMDBCMwd1bmkwMEEwB3VuaTIwMDIHdW5pMjAwOQd1bmky
MDBCAkNSFnBlcmlvZGNlbnRlcmVkLmxvY2xDQVQGbWludXRlBnNlY29uZARFdXJvB3VuaTIyMTUHdW5pMDBCNQdhcnJvd3VwCWFy
cm93ZG93bgd1bmkwMzA4C3VuaTAzMDgwMzAwC3VuaTAzMDgwMzAxC3VuaTAzMDgwMzA0B3VuaTAzMDcJZ3JhdmVjb21iCWFjdXRl
Y29tYgd1bmkwMzAyB3VuaTAzMDYHdW5pMDMwQQl0aWxkZWNvbWILdW5pMDMwMzAzMDgTdGlsZGVjb21iX2FjdXRlY29tYgt1bmkw
MzAzMDMwNAd1bmkwMzA0C3VuaTAzMDQwMzA4C3VuaTAzMDQwMzAwC3VuaTAzMDQwMzAxDWhvb2thYm92ZWNvbWIMZG90YmVsb3dj
b21iB3VuaTAzMjcAAAAAAQAB//8ADwABAAAAQgAAAAwAAAAOAAUALgAgACAAGAAYAAIAAQB5AH0AAAABAAQAAQE3AAIACgAGAAEC
pQABAVIAAQAEAAEBiQACAAwAAQAoAAEAKgAqAAEALABGAAEASABWAAEAWABkAAEAZgBmAAEAaABqAAEAbAB4AAEAeQB9AAIBAAED
AAMBBQEGAAMBCgETAAMAAAABAAAACgAmAEAAAkRGTFQADmxhdG4ADgAEAAAAAP//AAIAAAABAAJrZXJuABRtYXJrAA4AAAABAAEA
AAABAAAAAgSgAAYABAAAAAEACAABBHwD0AACBAQADABxA74DuAO+A7gDvgO4A74DuAO+A7gDvgO4A74DuAO+A7gDsgOsA6YDoAOa
A5QDmgOUA44DiAOOA4gDggN8A4IDfAOCA3wDggN8A4IDfAN2A3ADagNkA14DWANSA0wDUgNMA1IDTANSA0wDUgNMA0YDQAM6AzQD
UgMuAygDIgNeA1gDXgNYAxwDFgMcAxYDHAMWAxwDFgMcAxYDHAMWAxwDFgMQAwoDHAMWAwQC/gL4AvIC7ALmAuAC2gLgAtoC4ALa
AuAC2gLgAtoDvgO4AtQCzgLIAsICvAK2ArwCtgKwAqoCpAKeAqQCngKkAp4CpAKeAqQCngKkAp4CpAKeApgCzgKSAowChgMKAoYD
CgL4AowCgAJ6AoACegKAAnoCgAJ6AoACegJ0Am4CaAJiAlwCVgAAAlACSgJEAkoCRAJKAkQCSgJEAkoCRAJKAkQCPgI4AlwCMgJc
AlACLAImAiACVgIgAlYCGgN8AhoDfAIaA3wCGgN8AhoDfAIaA3wCGgN8AhQCjAIUAowCDgJQBF4CCAICAjICIAJWAiACVgIgAlYC
IAJWAiACVgH8AfYB8AHqAeQB3gHYAdIB2AHSAdgB0gHMAcYAAQDbAAAAAQDbAhgAAQHmAGQAAQEMAhgAAQD0AAAAAQD0AhgAAQGP
AAAAAQGPAhgAAQEDAAAAAQEDAhgAAQCqApQAAQD/AAAAAQDKAhgAAQFOAhgAAQFIAhgAAQEfAhgAAQHGAAAAAQHGAhgAAQESAAAA
AQBz/xAAAQBzAhgAAQBjAAAAAQBjAhgAAQBzAAAAAQEfAAAAAQBzAukAAQFL/xAAAQFLAhgAAQDFAAAAAQDFAukAAQE0AAAAAQE0
AhgAAQFCAhgAAQFOAAAAAQFYAukAAQHsAhgAAQEeAAAAAQEmAhgAAQEkAAAAAQEkAukAAQE4AAAAAQE4AukAAQErAAAAAQErAukA
AQHsAAAAAQHsAukAAQFeAAAAAQFeAukAAQEAAAAAAQEAAukAAQFTAAAAAQFDAukAAQE7AAAAAQE7AukAAQFCAAAAAQFCAukAAQG3
AAAAAQG3AukAAQGiAAAAAQGiAukAAQElAAAAAQFHAAAAAQFHAukAAQDLAAAAAQD/AukAAQCAAAAAAQCAAukAAQFwAAAAAQFwAukA
AQGbAAAAAQGbAukAAQEjAAAAAQEjAukAAQFIAAAAAQFIAukAAQF+AAAAAQF+AukAAQGsAAAAAQGsAukAAQFbAAAAAQFbAukAAQHt
AAAAAQHtAukAAQFGAAAAAQFGAukAAgAIAAEAKAAAACoAKgAoACwARgApAEgAVgBEAFgAZABTAGYAZgBgAGgAagBhAGwAeABkABAA
AAByAAAAbAAAAGwAAAByAAAAZgAAAGAAAABaAAAAWgAAAFoAAABaAAAAVAAAAHIAAABmAAAATgAAAEgAAQBCAAEAmQAAAAEAxAIY
AAEA9wIYAAEA7gIYAAEBBgIYAAEAjQIYAAEA/wIYAAEA+AIYAAEA8wIYAAIAAwEAAQMAAAEFAQYABAEKARMABgACAAgAAgu2AAoA
AgisAAQAAAo6CQoAJgAdAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAD/9gAAAAAAAAAA/+IAAAAAAAAAAAAAAAAAAAAA/+L/4gAA/+wAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAD/9gAAAAAAAAAAAAD/7AAAAAD/9gAAAAAAAAAAAAAAAP/2AAD/9v/sAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAA/+wAAP/2/+IAAP/sAAAAAAAA/+wAAP/iAAD/
9gAA/7r/zv/s/9gAAP/iAAAAAAAA/9j/2P/Y/+IAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8AAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAD/
9gAAAAAAAAAA/+wAAAAAAAAAAAAAAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAP/i//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAA/+IAAAAAAAAAAP/2AAAAAAAAAAAAAP/2AAAAAAAA//b/7AAA//YAAAAAAAAAAAAAAAAAAAAA
/+wAAP/s//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAoAAAAAAAAAAAAAAAAAAAAAAAAAB4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAARgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAPAAeAAAAHgAAAIwAAAAA
AAAAAAAAAAAAAAAAAAAAMgAAAAAAAAAAAAAAAAAA/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAP/2AAD/9gAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAD/9gAA/5z/uv/O
/+L/uv/O/7oAAAAAAAAAAP/iADL/4v+wAAAAAP/iAAD/xP/E/84AAP/YAAAAAAAA/84AAP/2//YAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/uv/E/9j/4v/E/9j/zgAAAAAAAAAA/+wAZAAA/8QAAAAA/+IAAP+6
/9j/zgAA/9gAAAAAAAD/zgAAAAAAAAAA/+wAAP/YAAAAAAAA/+wAAP/iACgAAAAA/6b/xP/i/7oAAP/EAAAAAAAA/84AAAAA/8QA
AAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADwAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/s//YAAP/iAAD/4gAAAAAAAAAAAAD/2AA8//b/9gAAAAD/7AAAAAD/zgAAAAAAAAAA
AAAAAP/YAAD/2P/Y/+L/7P/Y//b/2AAAAAAAAAAAAAAAPP/2/84AAAAA//YAAAAAAAD/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAA/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9v/sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9j/7AAA//YAAAAAAAAAAAAAAAAAAAAA//YAAP/i
/+IAAAAA//YAAAAA//YAAAAAAAAACgBGAAAAAAAAAAD/9gAA/+IAAAAAAAAAAAAAAAAAAAAAAAD/7P/i//b/9v/i/9j/zgAAAAAA
AAAAAAAAPAAA/9gAAAAAAAAAAP/OAAD/7AAA/9gAAAAAAAD/4gAA/+z/2AAAAAAAAAAA/8QAAAAAAAAAAAAAAAAAAP/s/+wAAAAA
AAD/sAAAAAAAAP+mAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/4gAAAAAA
AAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/YAAAAAAAAAAAAAgAPAAEANAAAADYANgA0ADgARQA1AEcATQBDAE8A
WQBKAFsAZwBVAGkAbABiAHIAcwBmAHUAegBoAHwAfABuANQA1wBvANwA3gBzAOEA4QB2AOoA7AB3AO8A7wB6AAIAMgABAAkABwAL
AAwABAAVABUABAAcABwAGAAiACkABAAsACwABAAuAC4ADgAvAC8AEQAwADQACgA2ADYAEwA4ADkAEAA7AEIAAgBDAEMACwBEAEwA
AQBNAE0AEgBOAE4AAQBPAE8ACwBQAFIACABTAFQADQBVAFYACABXAFcAFwBYAFgACABZAFkACwBaAFoACQBbAF0ABQBeAGUAAQBm
AGYABQBnAGcACwBoAGgAAQBpAGkABQBqAGoADwBsAGwADABtAHEAAwByAHIAHABzAHMAFQB1AHcABgB4AHgAFgB5AH0AEgC4ALkA
FAC8ALwAFADSANMAFADUANQAGgDVANYAGwDXANcAGgDcAN0AGQDeAN4ABADhAOEADwDqAOsAAQDsAOwADgDvAO8AEAACAD0AAQAI
AAcACQAJAAgACgAKAB8ACwAMABQADQAOAAQADwATAAgAFAAUACEAFQAVAAsAFgAbAAEAHAAcABwAHQAdABoAHgAeABYAHwAhAAEA
IgAoAAQAKQApAAgAKgArACIALAAsAAQALQAtAA0ALgAuABEALwAvABUAMAA0AAoANgA2ABsAOAA5ABMAOgA6ABkAQgBCAAIAQwBD
AAUARABFABcARwBHAAUASABMAAIATQBNACAATwBPAAMAUABSAAwAUwBUABAAVQBWAAwAVwBYAA8AWQBZAB0AWwBdAAMAXgBkAAUA
ZQBlAAIAZgBnAAUAaQBpAAkAagBqABIAawBrAB8AbABsAA4AcgByAAYAcwBzAB4AdQB3AAYAeAB4ABgAeQB5ACAAegB6AAwAfAB8
AAwA1ADUACQA1QDWACUA1wDXACQA3ADdACMA3gDeAAQA4QDhABIA6gDqABcA6wDrAAUA7ADsABEA7wDvABMAAQCiAAQAAABMBOQE
5ATkBOQE5ATkBOQE5ATWBMgEyATCBLwEtgTIBMgEyATIBMgEyATIBLAEsATIBLwEpgSgA1YDUAJyAmwCbANQAmYCZgNQA1ADUANQ
A1ACVAJmAmYCZgJmAmYCZgJmA1ACZgJmA1AE1gHeAlQB2AHSAcwBqgGMAYYBhgGGAXABSgFEAUQBRAGGAYYEyAE+A1ACZgSmAmwA
AQBMAAEAAgADAAQABQAGAAcACAAKAA0ADgAUABUAHgAiACMAJAAlACYAJwAoACoAKwAsAC0ALgAvADUANgA3ADgAOQBCAEMARwBI
AEkASgBLAEwATQBeAF8AYABhAGIAYwBkAGUAZgBnAGoAawB0AHkAgQCCAIYAhwCJALgAuQC8AL4AwADMAM4A0ADSANMA3gDfAOEA
6wDsAO8AAQAv/7oAAQBXAGQACQAu/9gAL//YADX/xAA2/8QAOP/EADn/xABXAEYA7P/YAO//xAAFADX/4gA2/+IAOP/EADn/xADv
/8QAAQCB/+wABwCE/+IAhv/sALj/7AC5/+wAvP/sANL/7ADT/+wACACE/6YAhf/sAIb/zgC4/9gAuf/YALz/2ADS/9gA0//YAAEA
if/sAAEAhP/2AAEAhv/2AB0AO//2ADz/9gA9//YAPv/2AD//9gBA//YAQf/2AEL/9gBE/+wARf/sAEb/7ABH/+wASP/sAEn/7ABK
/+wAS//sAEz/7ABO/+wAXv/sAF//7ABg/+wAYf/sAGL/7ABj/+wAZP/sAGX/7ABo/+wA6v/sAOv/7AAEAL8AHgDNAEYAzwBkANEA
KAABAHT/7AABAHT/xAA3AAv/4gAM/+IAFf/iACL/4gAj/+IAJP/iACX/4gAm/+IAJ//iACj/4gAp/+IALP/iAET/7ABF/+wARv/s
AEf/7ABI/+wASf/sAEr/7ABL/+wATP/sAE3/9gBO/+wAUwA8AFQAPABe/+wAX//sAGD/7ABh/+wAYv/sAGP/7ABk/+wAZf/sAGj/
7ABq/+wAbP/iAG3/9gBu//YAb//2AHD/9gBx//YAcv/2AHP/9gB1/+IAdv/iAHf/4gB5//YAev/2AHv/9gB8//YAff/2AN7/4gDh
/+wA6v/sAOv/7AABAHT/9gBSAAH/xAAC/8QAA//EAAT/xAAF/8QABv/EAAf/xAAI/8QACf/EAAv/7AAM/+wAFf/sACL/7AAj/+wA
JP/sACX/7AAm/+wAJ//sACj/7AAp/+wALP/sAC7/9gA7/9gAPP/YAD3/2AA+/9gAP//YAED/2ABB/9gAQv/YAET/zgBF/84ARv/O
AEf/zgBI/84ASf/OAEr/zgBL/84ATP/OAE3/9gBO/84AUwBQAFQAUABb/+IAXP/iAF3/4gBe/84AX//OAGD/zgBh/84AYv/OAGP/
zgBk/84AZf/OAGb/4gBo/84Aaf/iAGr/zgBs//YAbf/iAG7/4gBv/+IAcP/iAHH/4gBy/+wAdP/sAHj/7AB5//YAev/2AHv/9gB8
//YAff/2ALj/zgC5/84AvP/OANL/zgDT/84A3v/sAOH/zgDq/84A6//OAOz/9gABAHT/zgACADUAAAB0/+wAAQA3/+wAAQA1/7oA
AQA1//YAAQB0/9gAAwA1/+wAN//iAHT/7AADADX/7AA3/+wAdP/2AAEANf/EAAEAAAAKAKwBQAACREZMVACIbGF0bgAOAGQACEFa
RSAATENBVCAANENSVCAATEtBWiAATE1PTCAAflJPTSAAflRBVCAATFRSSyAATAAA//8ACQAAAAEAAwAEAAUABwAIAAkACgAA//8A
CQAAAAEAAwAEAAUABgAIAAkACgAA//8ACAAAAAIAAwAEAAUACAAJAAoABAAAAAD//wAIAAAAAQADAAQABQAIAAkACgALY2FsdACO
Y2NtcACEY2NtcAB4ZG5vbQByZnJhYwBobGlnYQBibG9jbABcbG9jbABWbnVtcgBQcG51bQBKdG51bQBEAAAAAQAOAAAAAQANAAAA
AQAHAAAAAQAFAAAAAQAEAAAAAQAPAAAAAwAJAAoACwAAAAEACAAAAAQAAAABAAMAAwAAAAMAAAABAAMAAAABABAAEgKGAgYB+AHS
Ab4BggF0AVwBTgE6AVwA8gDkAMwAvgB6AEAAJgABAAAAAQAIAAIACgACAPMA8gABAAIAdADIAAYAAAACACIACgADAAEBIAABABIA
AAABAAAAEQABAAEAyAADAAEBCAABABIAAAABAAAAEQABAAEAdAAEAAgAAQAIAAEANgABAAgABQAmAB4AGAASAAwAfQACAFoAfAAC
AFAAeQACAE0AewADAE0AWgB6AAMATQBQAAEAAQBNAAEAAAABAAgAAQCkAAoAAQAAAAEACAABAAb/9gACAAEAigCTAAAAAQAAAAEA
CAABAD7/9gAGAAAAAgAmAAoAAwABABIAAQAuAAAAAQAAAAwAAgABAJQAnQAAAAMAAQAcAAEAEgAAAAEAAAAMAAIAAQCeAKcAAAAB
AAEAqAABAAAAAQAIAAEABv/iAAEAAQDGAAEAAAABAAgAAQAUABQAAQAAAAEACAABAAYAHgACAAEAgACJAAAAAQAAAAEACAABABYA
AQAGAAAAAQAIAAEACAABAA4AAQABAMEAAgAWAAYAAQAeAAEAAQAeAAEAAAAGAAEAWgABAAEAWgABAAAABgABAAAAAQAIAAEABgAF
AAEAAQBQAAIAAAABAAgAAQAKAAIAGAASAAEAAgB8AH0AAgBNAFoAAgBNAFAAAQAAAAEACAABAH4AAQAGAAAAAQAIAAIAcABsAFwA
NAACAAAAEAACABYABgAAAAEAAgACAAEAAQAAAAIAAAABAAEAAQABAAAAAgACAAYBAAEAAAEBBQEGAAEBCgEKAAEBDgEOAAEBEgES
AAEBEwETAAIAAgACAFAAUAABAFcAVwABAAIAAAABAAIAUABXAAQAAAABAAgAAQBaAAMAQAAmAAwAAwAUAA4ACAEQAAIBBQEPAAIB
AAERAAIBBgADABQADgAIAQ0AAgEOAQsAAgEAAQwAAgEGAAMAFAAOAAgBAwACAQ4BAQACAQUBAgACAQYAAQADAQABCgEOAAAAAQAB
AAgAAgAAABQAAgAAACQAAndnaHQBAwAAaXRhbAELAAEAFAAEAAMAAQACAQwAAAAAAAEAAAADAAAAAgACAZAAAAK8AAA=
```

### `assets/fonts/PlusJakartaSans-SemiBold.ttf`
```base64
AAEAAAAQAQAABAAAR0RFRg0cB/cAAFjIAAAAjkdQT1MlTYqzAABZWAAAFYxHU1VC6lHzGAAAbuQAAAQyT1MvMmA3JO0AAAGIAAAA
YFNUQVTli8wTAABzGAAAAERjbWFwdeiWBwAABlwAAAK0Z2FzcAAAABAAAFjAAAAACGdseWaXlKyyAAALVAAARVhoZWFkMBc4rwAA
AQwAAAA2aGhlYQgdAykAAAFEAAAAJGhtdHhFAzx5AAAB6AAABHRsb2NhlgKnNgAACRgAAAI8bWF4cAEqAJwAAAFoAAAAIG5hbWVA
qG9+AABQrAAAAu5wb3N0F1FvPAAAU5wAAAUhcHJlcGgGjIUAAAkQAAAABwABAAAAAhItG73wel8PPPUIAwPoAAAAAN2xLBgAAAAA
50G2YP9b/xUEsQQSAAAABgACAAAAAAAAAAEAAAQO/yIAAATS/1v+FwSxAAEAAAAAAAAAAAAAAAAAAAEdAAEAAAEdAFUABQBFAAQA
AQAAAAAAAAAAAAAAAAADAAEABAI2AlgABQAAAooCWAAAAEsCigJYAAABXgAoAUUAAAAAAAAAAAAAAACAAABnAAAAagAAAAAAAAAA
VE9LTwDAAA0iFQQO/yIAAAUQAWQgAAGTAAAAAAIdAukAAAAgAAMCgAA8ArQACwK0AAsCtAALArQACwK0AAsCtAALArQACwK0AAsD
3QALArQATQMJADcDCQA3AuUATQLlABQCWQBNAlkATQJZAE0CWQBNAlkATQJIAE0DLQA3At4ATQEQAE0BEABNARD/0AEQ/+MBEP/k
AYYALAKfAE0CGwBNA2oATQLjAE0C4wBNA24ANwNuADcDbgA3A24ANwNuADcDbgA3A24ANwTSADcChgBNAoUARgNuADcCjgBNAocA
LAIUAAsCyABHAsgARwLIAEcCyABHAsgARwKqAAsD8AALAoAACwKIAAsCiAALAkAAEQJCACwCQgAsAkIALAJCACwCQgAsAkIALAJC
ACwDzAAsAp4AQgJeACwCXgAsAp4ALAKNACwCZQAsAmUALAJlACwCZQAsAmUALAGSABsCjwAsAkoAQgD1AEIA2wA1ANsANQDb/7UA
2//IANsALwDb/8kA9f/AAPX/wAI3AEIA9QBCA5cAQgJKAEICSgBCAo0ALAKNACwCjQAsAo0ALAKNACwCjQAZAo0ALAQpACwCngBC
Ap4AQgKeACwBagBCAgAAIQJ1AE0BlQAaAkoANwJKADcCSgA3AkoANwJKADcCJgALA1cACwIXAAwCOQALAjkACwI5AAsB1wARAxkA
GwPqABsEDgAbAmIAGwKGABsBwQAsAewALALMAD0BiAAhAlYALQJjACUChgAnAmcALAJZADECKgAjAncAOAJZAC8CWAAhAlgAKwJY
ADMCWAAnAlgAHwJYAC4CWAA2AlgANgJYADQCWAA0AZcAJAEXABIBWwAZAWYAFwGNACABagAfAWAAHQFBABQBfQAnAWAAHQGXACQB
FwASAVsAGQFmABcBjQAgAWoAHwFgAB0BQQAUAX0AJwFgAB0A0P9bA0IAEgN0ABIDwwAXATcAEgGgABkBrQAXATcAEgGgABkBrQAX
AK8AAACvAAAB9AAAAM0AAAAAAAAArwAAAVsAdAFIAF8BWwB0AW8AdALrAHQBVQBxAVUAcQIrADACKwA5AVsAdADzADYCaQB0AggA
QwNpADcB4QALAeEACwI2AFMCcgBTA7wAUwKBAFMBXwA7AV8AHwFzACIBcwArAX4AYwF+ACsBSABfAgEAXwIBAF8CAQBfAUgAXwFI
AF8CdQAoAnUAKAFnACgBZwAoAdAAXAEhAFwDoAA3AwYARgH9AEECFAAhA5wATQKbAE0EBABBAgUAXgFaAHwCCQB8AWsAfAFrAHwC
XgAsAlAALAKHACwDBAAcApEAJwKIAAsCMwA0AoIARwKCAGACggBfAoIARwKCAGACggBdAoIAawKCAEcCggBWAoIARwKCAGICSgA3
A/4AQgKqAEcCqgBuAAAAdAAAAHkAAAB0AAAAdAAAAHQAAAB0AAAAdAAAAHQAAAB0AAAAdAAAAHQAAAB0AAAAdAAAAHQAAAB0AAAA
dAAAAHQAAAB0AAAAdAAAAHQAAAB0AfYAdAF0AHQBdAB0AgkAdAF/AHQB/gB0AcIAdAF+AHQAAAACAAAAAwAAABQAAwABAAAAFAAE
AqAAAABEAEAABQAEAA0ALwA5AH4ArAD/AQIBMQFTAsYC2gLcAwEDBAMJAyMgAiAJIAsgFCAaIB4gIiAmIDMgOiBEIKwhIiGRIZMi
EiIV//8AAAANACAAMAA6AKAArgECATEBUgLGAtoC3AMAAwMDCAMjIAIgCSALIBMgGCAcICIgJiAyIDkgRCCsISIhkSGTIhIiFf//
AKoAAABQAAAAAAAA/wH/IAAA/lL+P/4+/gUAAAAA/fDgsuCs4KvgtgAAAADgoeCW4LTgoeBk4EHfwt9t32ze4N7bAAEAAABCAAAA
XgDmAP4AAAAAAZwAAAAAAAAAAAGWAZgAAAAAAAAAAAAAAZABlAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACyAL0A3ADFAOwA/QDf
AN0AzADNAMQA8QC5AMgAuADGALoAuwD3APUA9gC/AN4AAQAKAAsADQAPABQAFQAWABcAHAAdAB4AHwAgACIAKgAsAC0ALgAvADAA
NQA2ADcAOAA6ANAAxwDRAPsAywEWADsAQwBEAEYASABNAE4ATwBQAFcAWQBaAFsAXABeAGYAaABpAGoAbABtAHIAcwB0AHUAeADO
AOgAzwD5ALMAvgDqAO4A6wDvAOkA4QEVAOIAfgDYAPoA4wEbAOUA+ACwALEBFwD8AOAAwQEcAK8AfwDZAKoAqQCrAMAABgACAAQA
CAAFAAcACQAMABMAEAARABIAGwAYABkAGgAOACEAJgAjACQAKAAlAPMAJwA0ADEAMgAzADkAKwBrAD8APAA9AEEAPgBAAEIARQBM
AEkASgBLAFYAUgBTAFQARwBdAGIAXwBgAGQAYQD0AGMAcQBuAG8AcAB2AGcAdwApAGUBCgEOAQABEgDWANcA0gDUANUA07gB/4Ww
BI0AAAAAIQA8AEgAVABgAGwAeACEAJAAswDnARsBJwFKAXUBiwGXAaMBrwG7Ac8CCwIiAi4COgJGAlICXgJ1ApICoQLBAtoC5gMg
AywDOANEA1ADkQOdA+gEDgQ1BHYEogTnBPgFHAUoBTQFQAVMBWEFgAWeBbUFwQXXBhgGIwYuBjkGRAZPBloGzgcHBzkHRAd9B88I
DAgYCCMILgg5CF4IqwjRCOMI7wj6CQYJEgkdCSkJSwlnCYQJkAnNCfMJ/gowCjwKRwpSCl0KlgqhCwcLQAt5C7MLzAwODE4Mdwye
DKkMtAy/DMoM3Qz8DRcNPw1KDVUNbg2zDf8OSw53DqMO3Q8PD0EPUA98D7IP0BAMEEoQXBC3EPQRGhEtEVkRjxGtEekSJxI5EpQS
0RL8EwoTMxNjE30TsxPnE/gUQxR2FKIUsRTbFQsVJhVdFZEVoxXuFiIWMBZAFlAWYBZuFpgWyRbSFtsW5BbkFuQW5BbkFuQW5Bbv
FwQXFRcwF0AXUxdnF58X2BfkF/oYFxg0GGMYchiBGI0YmRilGLEYyxjlGRgZSxlcGW0ZghmlGcoZ7hoEGhkaMhpMGlwabBqBGo8b
AxtfG3Yb5BxGHJccvxzrHPkdDR0aHS4dZh21HgEeQR5rHo8enh6yHr4e1x7vHwIfFR8pH0Qfah96H40ftiAcIDYgUSBiIHogkiCq
ILYgwyDQIOEg/iEkIUkheSGkIc8h3CH0IgciGiI8IkgibCJ0InwihCKMIpQinCKkIqwABAA8AAACRALpAAMABwALAA8AABM1IRUB
NSEVJTUhFSU1IRU8Agj9+AII/fgCCP34AggCo0ZG/V1GRuFGRuFGRgAAAgALAAACqQLpAAcACwAAMwEzASMnIQcTMwMzCwEGkgEG
fjn+0Tpc6YQhAun9F6enARABhgD//wALAAACqQPxAiYAAQAAAAcBBgCuAMz//wALAAACqQPvAiYAAQAAAAcBCAAsAM///wALAAAC
qQPsAiYAAQAAAAcBBwAuAMz//wALAAACqQPJAiYAAQAAAAcBAABBAMz//wALAAACqQPxAiYAAQAAAAcBBQBCAMz//wALAAACqQQS
AiYAAQAAAAcBCQBuAMz//wALAAACqQPhAiYAAQAAAAcBCgAuAMwAAgALAAADvALpAA8AEwAAMwEhFSEVIRUhFSEVITUhBxMzESML
AQYCq/6LAWH+nwF1/hb+8Tpc7W4C6WnWadhpp6cBEAFwAAMATQAAAogC6QARABoAIwAAMxEhMhYWFRQGBzUeAhUUBiMnMzI2NTQm
IyM1MzI2NTQmIyNNATpGZjY3OjNAHYl3xc47RkY7zscwOjowxwLpMVs+NlkaMhQ9TCppeGlBNjdBaDctLTIAAQA3//QC3QL1ACEA
AAUiLgI1ND4CMzIWFhcHJiYjIgYGFRQWFjMyNjcXDgIBqE+HYzg3ZIZQT31WE2oYaUpKcj8/ckpKaRhqE1Z9DDpnjFRTjWc5Nlcz
MjxLRnxTU31FSjwyMlg2AP//ADf/FQLdAvUCJgALAAAABwEUANEAAAACAE0AAAK+AukACgAVAAAzETMyFhYVFAYGIyczMjY2NTQm
JiMjTfR0q15eq3R+gE91QEF0T4AC6V2ob26pXmlCeFJSd0IAAwAUAAACvgLpAAMADgAZAAATNSEVAREzMhYWFRQGBiMnMzI2NjU0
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
AhwC9QAcAAAzNTc+AjU0JiMiBgcnPgIzMhYWFRQGBgcHIRU4xztEGz8yMkwPaAxHZjxFaDofPTCvAUhV2kFPOyE2Oz06HjtXMDVe
PilOVDXAZAABACf/9AIgAukAIgAABSImJic3FhYzMjY2NTQmJiMiBgcnNyE1IRUHJx4CFRQGBgEfOWZKD2UTTjIpPyMjPioRJQ4a
vP7RAbS6AUBiN0NzDCxQNiY1OiI+LCs+IAYFN+dkX+YmATljQUZxQQACAB8AAAI7AukACgAPAAAhNSE1ATMRMxUjFSUnIREXAWj+
twFEdWNj/p0TAQYfqGIB3/4hYqjfKwGBCgABAC7/9AIgAukAJQAABSImJic3FhYzMjY2NTQmJiMiBgcnEyEVITcDJzY2MzIWFhUU
BgYBJDhmSQ9kEVAxJzwjIzwnKEIOYDgBgf6tLSkkHFE2R2k7QnIMK043JjQ5JkIqKkEmJiAVAZpkMf7GGSomQW9GR3JCAAACADb/
9AIlAukAFwAnAAAFIiYmNTQ2NjcTMwMnPgIzMhYWFRQGBicyNjY1NCYmIyIGBhUUFhYBLUhvQBAnI8uN+BQOICMUQWc8QW9IJTsi
IjslJDsiIjsMQHBHJUpQLgER/rYNEBIIPmpFRm9AaSQ/KCg/IyM+KSg/JAAAAQA2AAACIALpAAYAADMBITUhFQFfAUP+lAHq/sEC
hWRk/XsAAwA0//QCJQL1AB0ALQA9AAAFIiYmNTQ2NwcmJjU0NjYzMhYWFRQGBycWFhUUBgYnMjY2NTQmJiMiBgYVFBYWEzI2NjU0
JiYjIgYGFRQWFgEsSnE9S0QFMjs5Yz8/Yjk6MgVETD9wSic7IiI7Jyc7ISE7Jx0tGhotHR0uGhouDD1nP0hpGB4UXzk5WjQzWjo5
XxQeGWhIP2c9ZCE6Jyc6ICA6Jyc6IQFnGzAeHy8bGy8fHjAbAAACADQAAAIjAvUAFwAnAAAzExcOAiMiJiY1NDY2MzIWFhUUBgYH
AxMyNjY1NCYmIyIGBhUUFhZw+BUOICMUQWg7QHBHSW9AECgjyy4lOyIjOiUkOyIiOwFKDQ8SCD1rREduQEBvRyVKUC/+7wF3JD4o
KT8jIz8pKD4kAAIAJP/5AXQBqAAPABsAABciJiY1NDY2MzIWFhUUBgYnMjY1NCYjIgYVFBbLMksqKksyM0wqKkwzKCsrKCYqKgc3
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
Si0pLxYiEl1GTDVeZFZJKTE5KCEVHBIFGRZUODNMK0EvJRkjFQcZFFU7MkwsAQVALykZIhgGFxZUODNMK0xFKSoxJx4VHBAFHBRV
OzJMLAAAAwBN//QDTwL1ABMAJwBFAAAFIi4CNTQ+AjMyHgIVFA4CJzI+AjU0LgIjIg4CFRQeAjciJiY1NDY2MzIWFhcHJiYjIgYV
FBYzMjY3Fw4CAc9QjGo8O2qMUU+Lajw8aotPPm1SLi5TbD4/blIuLlJuRDtdNjZdOyxHMgpRCjEjNEBANCIxC1EKMkcMPGqMUE+L
ajs7aotPUYtqPFUuUm4/PmxSLy5SbT4/blIuWjdfPD1eNh0xHyEZJEc5OUgjGyIeMh0AAAQATQEQAk4DEAAQACAALgA3AAABIiYm
NTQ2NjMyHgIVFAYGJzI2NjU0JiYjIgYGFRQWFicRMzIWFRQGBxcjJyMVNTMyNjU0JiMjAU5HdUVFdUc1XUYoRXRHNVU0NFY0NlYz
M1c0dCs4GxY7SjQeMA4QEA4wARBFdUZHdUQnRl41RnVFQjNWNTVXMzRWNTVWMzcBDywtHicLZl1dmBIMDREAAAIAQQEqA4gC6QAH
ABcAABMRIzUhFSMRMxEzFyM3MxEjERcHIyc3EbFwAUFul2CoLqNgYymuDaciASoBaVZW/pcBv9vb/kEBVAnc3An+rAAAAgBeAa0B
qAL1AA8AGwAAASImJjU0NjYzMhYWFRQGBicyNjU0JiMiBhUUFgEDL0osLEovLkssLEsvIzEyIiMwMAGtK0suLkosLEouLksrUS8j
JS8vJSMvAAEAfAHkAOUC6QADAAATETMDfGkOAeQBBf77AAACAHwB5AGUAukAAwAHAAATETMDMxEzA3xpDlRpDwHkAQX++wEF/vsA
AQB8/0IA7wNNAAMAABcRMxF8c74EC/v1AAACAHz/QgDvA00AAwAHAAATETMRAxEzEXxzc3MBrAGh/l/9lgGi/l4AAgAsAAACMgLp
AB8AIwAAJSImJjU0NjYzMhYWFwcmJiMiBgYVFBYWMzI2NxcOAgcRMxEBQ1F9SUh+UTdgRxFjEUswLkkqKkkuMUkSYxBHYGRQW0qB
UFF/SidELi0qMy5QNDNQLjMrLyxFJ1sC6f0XAAIALAARAiQCCQAjADMAADcnNyYmNTQ2Nyc3FzY2MzIWFzcXBxYWFRQGBxcHJwYG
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
AAMARgD0AAMAAQQJAAQANAFIAAMAAQQJAAUAOgC6AAMAAQQJAAYAMACKAAMAAQQJAA4ANgBUAAMAAQQJABAAIgAyAAMAAQQJABEA
EAAiAAMAAQQJAQMADAAWAAMAAQQJAQgAEAAiAAMAAQQJAQsADAAKAAMAAQQJAQwACgAAAFIAbwBtAGEAbgBJAHQAYQBsAGkAYwBX
AGUAaQBnAGgAdABTAGUAbQBpAEIAbwBsAGQAUABsAHUAcwAgAEoAYQBrAGEAcgB0AGEAIABTAGEAbgBzAGgAdAB0AHAAcwA6AC8A
LwBzAGMAcgBpAHAAdABzAC4AcwBpAGwALgBvAHIAZwAvAE8ARgBMAFAAbAB1AHMASgBhAGsAYQByAHQAYQBTAGEAbgBzAC0AUwBl
AG0AaQBCAG8AbABkAFYAZQByAHMAaQBvAG4AIAAyAC4AMAA3ADEAOwBnAGYAdABvAG8AbABzAFsAMAAuADkALgAzADAAXQAyAC4A
MAA3ADEAOwBUAE8ASwBPADsAUABsAHUAcwBKAGEAawBhAHIAdABhAFMAYQBuAHMALQBTAGUAbQBpAEIAbwBsAGQAUgBlAGcAdQBs
AGEAcgBQAGwAdQBzACAASgBhAGsAYQByAHQAYQAgAFMAYQBuAHMAIABTAGUAbQBpAEIAbwBsAGQAQwBvAHAAeQByAGkAZwBoAHQA
IAAyADAAMgAwACAAVABoAGUAIABQAGwAdQBzACAASgBhAGsAYQByAHQAYQAgAFMAYQBuAHMAIABQAHIAbwBqAGUAYwB0ACAAQQB1
AHQAaABvAHIAcwAgACgAaAB0AHQAcABzADoALwAvAGcAaQB0AGgAdQBiAC4AYwBvAG0ALwB0AG8AawBvAHQAeQBwAGUALwBQAGwA
dQBzAEoAYQBrAGEAcgB0AGEAUwBhAG4AcwApAAAAAgAAAAAAAP9lACgAAAAAAAAAAAAAAAAAAAAAAAAAAAEdAAAAJADJAQIAxwBi
AK0AYwCuAJAAJQAmAGQAJwDpACgAZQDIAMoAywApACoAKwAsAMwAzQDOAM8ALQAuAC8AMAAxAGYAMgDQANEAZwDTAJEArwCwADMA
7QA0ADUANgA3ADgA1ADVAGgA1gA5ADoAOwA8AOsAPQBEAGkAawBsAGoAbgBtAKAARQBGAG8ARwDqAEgAcAByAHMAcQBJAEoASwBM
ANcAdAB2AHcBAwB1AE0BBABOAE8AUABRAHgAUgB5AHsAfAB6AKEAfQCxAFMA7gBUAFUAVgCJAFcAWAB+AIAAgQB/AFkAWgBbAFwA
7AC6AF0BBQEGAQcAwADBAJ0AngATABQAFQAWABcAGAAZABoAGwAcAQgBCQEKAQsBDAENAQ4BDwEQAREBEgETARQBFQEWARcBGAEZ
ARoBGwEcAR0BHgEfASABIQEiASMBJAElALwA9AD1APYBJgEnASgBKQEqASsAAwEsAS0BLgEvATAAEQAPAB0AHgCrAAQAowAiAKIA
wwExAIcADQAGABIAPwAQALIAswBCAAsADABeAGAAPgBAAMQAxQC0ALUAtgC3AKkAqgC+AL8ABQAKACMACQCIAIYAiwCKAIwAgwEy
ATMAXwDoAIQAvQAHATQAhQCWATUADgDvAPAAuAAgACEAHwCTAGEApABBATYACAE3ATgBOQE6ATsBPAE9AT4BPwFAAUEBQgFDAUQB
RQFGAUcBSAFJAUoBSwFMAU0AjgBDAI0A2ADdANkA2gDeBkFicmV2ZQlpLmxvY2xUUksHdW5pMDIzNwNmX2YFZl9mX2kFZl9mX2wH
emVyby50ZgZvbmUudGYGdHdvLnRmCHRocmVlLnRmB2ZvdXIudGYHZml2ZS50ZgZzaXgudGYIc2V2ZW4udGYIZWlnaHQudGYHbmlu
ZS50Zgl6ZXJvLmRub20Ib25lLmRub20IdHdvLmRub20KdGhyZWUuZG5vbQlmb3VyLmRub20JZml2ZS5kbm9tCHNpeC5kbm9tCnNl
dmVuLmRub20KZWlnaHQuZG5vbQluaW5lLmRub20JemVyby5udW1yCG9uZS5udW1yCHR3by5udW1yCnRocmVlLm51bXIJZm91ci5u
dW1yCWZpdmUubnVtcghzaXgubnVtcgpzZXZlbi5udW1yCmVpZ2h0Lm51bXIJbmluZS5udW1yB3VuaTIwODEHdW5pMjA4Mgd1bmky
MDgzB3VuaTAwQjkHdW5pMDBCMgd1bmkwMEIzB3VuaTAwQTAHdW5pMjAwMgd1bmkyMDA5B3VuaTIwMEICQ1IWcGVyaW9kY2VudGVy
ZWQubG9jbENBVAZtaW51dGUGc2Vjb25kBEV1cm8HdW5pMjIxNQd1bmkwMEI1B2Fycm93dXAJYXJyb3dkb3duB3VuaTAzMDgLdW5p
MDMwODAzMDALdW5pMDMwODAzMDELdW5pMDMwODAzMDQHdW5pMDMwNwlncmF2ZWNvbWIJYWN1dGVjb21iB3VuaTAzMDIHdW5pMDMw
Ngd1bmkwMzBBCXRpbGRlY29tYgt1bmkwMzAzMDMwOBN0aWxkZWNvbWJfYWN1dGVjb21iC3VuaTAzMDMwMzA0B3VuaTAzMDQLdW5p
MDMwNDAzMDgLdW5pMDMwNDAzMDALdW5pMDMwNDAzMDENaG9va2Fib3ZlY29tYgxkb3RiZWxvd2NvbWIHdW5pMDMyNwAAAAABAAH/
/wAPAAEAAABCAAAADAAAAA4ABQAuACAAIAAYABgAAgABAHkAfQAAAAEABAABAUMAAgAKAAYAAQK7AAEBXQABAAQAAQGSAAIADAAB
ACgAAQAqACoAAQAsAEYAAQBIAFYAAQBYAGQAAQBmAGYAAQBoAGoAAQBsAHgAAQB5AH0AAgEAAQMAAwEFAQYAAwEKARMAAwAAAAEA
AAAKACYAQAACREZMVAAObGF0bgAOAAQAAAAA//8AAgAAAAEAAmtlcm4AFG1hcmsADgAAAAEAAQAAAAEAAAACBKYABgAEAAAAAQAI
AAEEggPcAAIEEAAMAHEDygPEA8oDxAPKA8QDygPEA8oDxAPKA8QDygPEA8oDxAO+A7gDygPEA7IDrAOyA6wDpgOgA6YDoAOaA5QD
mgOUA5oDlAOaA5QDmgOUA44DiAOCA3wDdgNwA2oDZANqA2QDagNkA2oDZANqA2QDXgNYA1IDTANqA0YDQAM6AzQDLgM0Ay4DKAMi
AygDIgMoAyIDKAMiAygDIgMoAyIDKAMiAxwDFgMoAyIDEAMKAwQC/gL4AvIC7ALmAuwC5gLsAuYC7ALmAuwC5gLgAtoC1ALOAsgC
wgMcAxYDHAMWArwCtgKwAqoCsAKqArACqgKwAqoCsAKqArACqgKwAqoCpAKeA8oDTAKYA5QCmAOUApIDTAKMAoYCjAKGAowChgKM
AoYCjAKGAoACegJ0Am4CaAJiAAACXAJWAlACVgJQAlYCUAJWAlACVgJQAlYCUAJKAkQCaAI+AmgCXAI4AjICLAJiAiwCYgImAiAC
JgIgAiYCIAImAiACJgIgAiYCIAImAiACGgNMAhoDTAIUAlwCDgIIAgIDiAIsAmICLAJiAiwCYgIsAmICLAJiAfwB9gHwAeoB5AHe
AdgB0gHYAdIB2AHSAcwBxgABAOwAAAABAOwCHQABAgcAZAABAR0CHQABAQwAAAABAQwCHQABAawAAAABAawCHQABARMAAAABARMC
HQABALICmQABAQEAAAABAQECHQABANECHQABAVACHQABAUcAAAABAUcCHQABASYCHQABAcwAAAABAcwCHQABARwAAAABAHv/EAAB
AHsCHQABAG0AAAABAG0CHQABAHsAAAABASYAAAABAHsC6QABAUj/EAABAUgCHQABAMkAAAABAMsC6QABATMAAAABATMCHQABAUoC
/QABAUMCHQABAecAAAABAecCHQABASEAAAABAScCHQABASAAAAABASAC6QABAUAAAAABAUAC6QABAfgAAAABAfgC6QABAVUAAAAB
AVUC6QABAWQAAAABAWQC6QABAQoAAAABAQoC6QABAVIAAAABAUEC6QABAUUAAAABAUUC6QABAUQAAAABAUQC6QABAbcAAAABAbcC
6QABAXIAAAABAXIC6QABAbUAAAABAbUC6QABASkAAAABAVAAAAABAVAC6QABAM4AAAABAQAC6QABAIgAAAABAIgC6QABAW8AAAAB
AW8C6QABAZcAAAABAZcC6QABASUAAAABASUC6QABAUMAAAABAUMC6QABAXsAAAABAXsC6QABAagAAAABAagC6QABAe8AAAABAe8C
6QABAVoAAAABAVoC6QACAAgAAQAoAAAAKgAqACgALABGACkASABWAEQAWABkAFMAZgBmAGAAaABqAGEAbAB4AGQAEAAAAGwAAABm
AAAAZgAAAGwAAABsAAAAYAAAAFoAAABaAAAAWgAAAFoAAABUAAAAbAAAAGwAAABOAAAASAABAEIAAQCzAAAAAQDjAh0AAQERAh0A
AQENAh0AAQEtAh0AAQCsAh0AAQEcAh0AAQEZAh0AAgADAQABAwAAAQUBBgAEAQoBEwAGAAIACAACC7YACgACCKwABAAACjoJCgAm
AB0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAD/+wAAAAAAAAAAAAAAAAAAAAAAAP/2AAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAALQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAP/2AAAAAP/7AAAAAAAAAAD/4gAAAAAAAAAAAAAAAAAAAAD/4v/iAAD/7AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAP/2AAAAAAAAAAAAAP/2AAAAAAAAAAAAAP/xAAAAAP/2AAAAAAAAAAAAAAAA//YAAP/2/+wAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAD/7AAA//b/4gAA/+wAAAAAAAD/7AAA/+IAAP/2AAD/uv/O/+z/2AAA
/+IAAAAAAAD/zv/Y/9j/4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAEYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACgAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAAAAAAAP/7AAAAAAAAAAD/7AAA
AAAAAAAAAAAALQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//sAAAAAAAAAAAAAAAAAAAAA/+L/
9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAD/4gAAAAAAAAAA//YAAAAAAAAAAAAA//YAAAAAAAD/9v/sAAD/+wAAAAAAAAAAAAAAAAAAAAD/7AAA//b/+wAAAAAA
AAAAAAAAAAAAAAAAAAAAADwAAAAAAAAAAAAAAAAAAAAAAAAAPAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABG
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA8ADIAAAAoAAAApQAAAAAAAAAAAAAAAAAAAAAA
AAA8AAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAA//sAAAAAAAAAAAAAAAAAAAAA/+cAAAAA//YAAP/2AAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAD/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/9gAAAAAAAAAAAAAAAP/2AAD/of+6/87/4v+6/87/ugAAAAAA
AAAA/+IAS//i/7AAAAAA/+IAAP+w/87/zgAA/9gAAAAAAAD/zgAA//b/9gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAP+6/8T/2P/i/8T/2P/OAAAAAAAAAAD/7ABpAAD/xAAAAAD/4gAA/8n/2P/OAAD/2AAAAAAA
AP/OAAAAAAAAAAD/7AAA/9gAAAAAAAD/7AAA/+IAVQAAAAD/pv/E/+L/ugAA/8QAAAAAAAD/yQAAAAD/xAAAAAD/+wAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAKAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA3AAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAUAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAA/+z/9gAA/+IAAP/iAAAAAAAAAAAAAP/YAEH/9v/2AAAAAP/sAAAAAP/OAAAAAAAAAAAAAAAA/9gAAP/d/9j/
4v/s/9j/9v/YAAAAAAAAAAAAAABQ//b/zgAAAAD/9gAAAAAAAP/sAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/7AAAAAAAAAAA
AAAAHgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA//YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAP/2/+wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2P/sAAD/9gAAAAAAAAAAAAAAAAAAAAD/9gAA/+z/8QAAAAD/+wAAAAD/
9gAAAAAAAAAUAFUAAAAAAAAAAP/2AAD/4gAAAAAAAAAAAAAAAAAAAAAAAP/x/+f/9v/2/+L/2P/OAAAAAAAAAAAAAAA8AAD/2AAA
AAAAAAAA/+cAAP/sAAD/3QAAAAAAAP/iAAD/7P/dAAAAAAAAAAD/xAAAAAAAAAAAAAAACgAA/+z/7AAAAAAAAP+wAAAAAAAA/7AA
AAAAAAAAAAAAAAAAAAAAAAAAAAAA/84AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAP/iAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAP/YAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD/2AAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAA/9gAAAAAAAAAAAACAA8AAQA0AAAANgA2ADQAOABFADUARwBNAEMATwBZAEoAWwBnAFUAaQBs
AGIAcgBzAGYAdQB6AGgAfAB8AG4A1ADXAG8A3ADeAHMA4QDhAHYA6gDsAHcA7wDvAHoAAgAyAAEACQAHAAsADAAEABUAFQAEABwA
HAAYACIAKQAEACwALAAEAC4ALgAOAC8ALwARADAANAAKADYANgATADgAOQAQADsAQgACAEMAQwALAEQATAABAE0ATQASAE4ATgAB
AE8ATwALAFAAUgAIAFMAVAANAFUAVgAIAFcAVwAXAFgAWAAIAFkAWQALAFoAWgAJAFsAXQAFAF4AZQABAGYAZgAFAGcAZwALAGgA
aAABAGkAaQAFAGoAagAPAGwAbAAMAG0AcQADAHIAcgAcAHMAcwAVAHUAdwAGAHgAeAAWAHkAfQASALgAuQAUALwAvAAUANIA0wAU
ANQA1AAaANUA1gAbANcA1wAaANwA3QAZAN4A3gAEAOEA4QAPAOoA6wABAOwA7AAOAO8A7wAQAAIAPQABAAgABwAJAAkACAAKAAoA
HwALAAwAFAANAA4ABAAPABMACAAUABQAIQAVABUACwAWABsAAQAcABwAHAAdAB0AGgAeAB4AFgAfACEAAQAiACgABAApACkACAAq
ACsAIgAsACwABAAtAC0ADQAuAC4AEQAvAC8AFQAwADQACgA2ADYAGwA4ADkAEwA6ADoAGQBCAEIAAgBDAEMABQBEAEUAFwBHAEcA
BQBIAEwAAgBNAE0AIABPAE8AAwBQAFIADABTAFQAEABVAFYADABXAFgADwBZAFkAHQBbAF0AAwBeAGQABQBlAGUAAgBmAGcABQBp
AGkACQBqAGoAEgBrAGsAHwBsAGwADgByAHIABgBzAHMAHgB1AHcABgB4AHgAGAB5AHkAIAB6AHoADAB8AHwADADUANQAJADVANYA
JQDXANcAJADcAN0AIwDeAN4ABADhAOEAEgDqAOoAFwDrAOsABQDsAOwAEQDvAO8AEwABAKIABAAAAEwE6gTqBOoE6gTqBOoE6gTq
BNwEzgTOBMgEwgS8BM4EzgTOBM4EzgTOBM4EtgS2BM4EwgSsBKYDXANWAngCcgJyA1YCbAJsA1YDVgNWA1YDVgJaAmwCbAJsAmwC
bAJsAmwDVgJsAmwCVATcAd4CWgHYAdIBzAGqAYwBhgGGAYYBcAFKAUQBRAFEAYYBhgTOAT4CVAJsBKwCcgABAEwAAQACAAMABAAF
AAYABwAIAAoADQAOABQAFQAeACIAIwAkACUAJgAnACgAKgArACwALQAuAC8ANQA2ADcAOAA5AEIAQwBHAEgASQBKAEsATABNAF4A
XwBgAGEAYgBjAGQAZQBmAGcAagBrAHQAeQCBAIIAhgCHAIkAuAC5ALwAvgDAAMwAzgDQANIA0wDeAN8A4QDrAOwA7wABAC//tQAB
AFcAZAAJAC7/yQAv/8QANf+wADb/sAA4/5cAOf+XAFcARgDs/8kA7/+XAAUANf/TADb/0wA4/7AAOf+wAO//sAABAIH/4gAHAIT/
7ACG/+wAuP/iALn/4gC8/+IA0v/iANP/4gAIAIT/ugCF/+wAhv/OALj/yQC5/8kAvP/JANL/yQDT/8kAAQCJ//EAAQCE//YAAQCG
//YAHQA7//YAPP/2AD3/9gA+//YAP//2AED/9gBB//YAQv/2AET/7ABF/+wARv/sAEf/7ABI/+wASf/sAEr/7ABL/+wATP/sAE7/
7ABe/+wAX//sAGD/7ABh/+wAYv/sAGP/7ABk/+wAZf/sAGj/7ADq/+wA6//sAAEAdP/xAAQAvwAeAM0ARgDPAGQA0QAoAAEAdP/s
AAEAdP/EADcAC//iAAz/4gAV/+IAIv/iACP/4gAk/+IAJf/iACb/4gAn/+IAKP/iACn/4gAs/+IARP/sAEX/7ABG/+wAR//sAEj/
7ABJ/+wASv/sAEv/7ABM/+wATf/xAE7/7ABTAFAAVABQAF7/7ABf/+wAYP/sAGH/7ABi/+wAY//sAGT/7ABl/+wAaP/sAGr/7ABs
/+IAbf/2AG7/9gBv//YAcP/2AHH/9gBy//EAc//sAHX/4gB2/+IAd//iAHn/8QB6//EAe//xAHz/8QB9//EA3v/iAOH/7ADq/+wA
6//sAAEAdP/2AFIAAf/OAAL/zgAD/84ABP/OAAX/zgAG/84AB//OAAj/zgAJ/84AC//sAAz/7AAV/+wAIv/sACP/7AAk/+wAJf/s
ACb/7AAn/+wAKP/sACn/7AAs/+wALv/7ADv/2AA8/9gAPf/YAD7/2AA//9gAQP/YAEH/2ABC/9gARP/OAEX/zgBG/84AR//OAEj/
zgBJ/84ASv/OAEv/zgBM/84ATf/xAE7/zgBTAF8AVABfAFv/4gBc/+IAXf/iAF7/zgBf/84AYP/OAGH/zgBi/84AY//OAGT/zgBl
/84AZv/iAGj/zgBp/+IAav/OAGz/9gBt/+IAbv/iAG//4gBw/+IAcf/iAHL/7AB0/+wAeP/sAHn/8QB6//EAe//xAHz/8QB9//EA
uP/OALn/zgC8/84A0v/OANP/zgDe/+wA4f/OAOr/zgDr/84A7P/7AAEAdP/OAAIANQAAAHT/7AABADf/7AABADX/ugABADX/9gAB
AHT/2AADADX/7AA3/+IAdP/sAAMANf/sADf/7AB0//YAAQA1/84AAQAAAAoArAFAAAJERkxUAIhsYXRuAA4AZAAIQVpFIABMQ0FU
IAA0Q1JUIABMS0FaIABMTU9MIAB+Uk9NIAB+VEFUIABMVFJLIABMAAD//wAJAAAAAQADAAQABQAHAAgACQAKAAD//wAJAAAAAQAD
AAQABQAGAAgACQAKAAD//wAIAAAAAgADAAQABQAIAAkACgAEAAAAAP//AAgAAAABAAMABAAFAAgACQAKAAtjYWx0AI5jY21wAIRj
Y21wAHhkbm9tAHJmcmFjAGhsaWdhAGJsb2NsAFxsb2NsAFZudW1yAFBwbnVtAEp0bnVtAEQAAAABAA4AAAABAA0AAAABAAcAAAAB
AAUAAAABAAQAAAABAA8AAAADAAkACgALAAAAAQAIAAAABAAAAAEAAwADAAAAAwAAAAEAAwAAAAEAEAASAoYCBgH4AdIBvgGCAXQB
XAFOAToBXADyAOQAzAC+AHoAQAAmAAEAAAABAAgAAgAKAAIA8wDyAAEAAgB0AMgABgAAAAIAIgAKAAMAAQEgAAEAEgAAAAEAAAAR
AAEAAQDIAAMAAQEIAAEAEgAAAAEAAAARAAEAAQB0AAQACAABAAgAAQA2AAEACAAFACYAHgAYABIADAB9AAIAWgB8AAIAUAB5AAIA
TQB7AAMATQBaAHoAAwBNAFAAAQABAE0AAQAAAAEACAABAKQACgABAAAAAQAIAAEABv/2AAIAAQCKAJMAAAABAAAAAQAIAAEAPv/2
AAYAAAACACYACgADAAEAEgABAC4AAAABAAAADAACAAEAlACdAAAAAwABABwAAQASAAAAAQAAAAwAAgABAJ4ApwAAAAEAAQCoAAEA
AAABAAgAAQAG/+IAAQABAMYAAQAAAAEACAABABQAFAABAAAAAQAIAAEABgAeAAIAAQCAAIkAAAABAAAAAQAIAAEAFgABAAYAAAAB
AAgAAQAIAAEADgABAAEAwQACABYABgABAB4AAQABAB4AAQAAAAYAAQBaAAEAAQBaAAEAAAAGAAEAAAABAAgAAQAGAAUAAQABAFAA
AgAAAAEACAABAAoAAgAYABIAAQACAHwAfQACAE0AWgACAE0AUAABAAAAAQAIAAEAfgABAAYAAAABAAgAAgBwAGwAXAA0AAIAAAAQ
AAIAFgAGAAAAAQACAAIAAQABAAAAAgAAAAEAAQABAAEAAAACAAIABgEAAQAAAQEFAQYAAQEKAQoAAQEOAQ4AAQESARIAAQETARMA
AgACAAIAUABQAAEAVwBXAAEAAgAAAAEAAgBQAFcABAAAAAEACAABAFoAAwBAACYADAADABQADgAIARAAAgEFAQ8AAgEAAREAAgEG
AAMAFAAOAAgBDQACAQ4BCwACAQABDAACAQYAAwAUAA4ACAEDAAIBDgEBAAIBBQECAAIBBgABAAMBAAEKAQ4AAAABAAEACAACAAAA
FAACAAAAJAACd2dodAEDAABpdGFsAQsAAQAUAAQAAwABAAIBDAAAAAAAAQAAAAEAAAAAAQgCWAAA
```

### `assets/launcher/res/mipmap-anydpi-v26/ic_launcher.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />
</adaptive-icon>
```

### `assets/launcher/res/values/hihu_colors.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#D2FC59</color>
    <color name="hihu_paper">#F3F3F7</color>
</resources>
```

### `docs/desain.md`
```markdown
# Desain Hihu Lomba

Pola desain mengikuti acuan [reven-eth](https://github.com/Galang6sa/reven-eth) (app Sinau). Polanya: datar tanpa bayangan, judul besar yang rapat, kartu "jangkar" gelap untuk ringkasan, nav mengambang berbentuk pil, dan maskot berpose di momen penting. Warna, ikon app, dan maskotnya berbeda dari acuan dan diambil dari referensi yang dilampirkan.

![Maskot](gambar/maskot.png)

## Warna

| Token | Nilai | Arti (sama di seluruh app) |
| --- | --- | --- |
| Tinta | `#17161B` | Teks, tombol utama, kartu jangkar, nav |
| Biru | `#3760F9` | Sedang berjalan, aktif, info |
| Lime | `#D2FC59` | Aksi utama, selesai, prestasi. Hanya satu elemen lime per layar |
| Lavender | `#DAD9FB` | Sekunder, pembimbing, persyaratan |
| Coral | `#FF7B67` | Mendesak, lewat tenggat, bahaya |
| Kertas | `#F3F3F7` | Latar halaman (kartu putih di atasnya) |

Setiap warna punya tiga tingkat: *strong* untuk blok penuh, *soft* untuk tile dan tag, dan *ink* untuk teks di atas *soft*. Semua pasangan teks sudah dicek kontrasnya (WCAG AA, minimal 4,5:1). Mode gelap mengikuti setelan HP, dan maskot otomatis berganti ke badan lime.

## Huruf, bentuk, gerak

- **Plus Jakarta Sans** (400 sampai 800), dibundel di app supaya tetap tampil saat offline. Lisensinya OFL, ada di `assets/fonts/OFL.txt`.
- **Judul layar** 40 pt ExtraBold dengan spasi huruf dirapatkan. **Isi** 16 pt.
- **Bentuk**: sudut kartu 28 dp, tombol berbentuk pil, tanpa bayangan. Kartu dibedakan dari latar lewat warna.
- **Gerak**:
  - Elemen yang ditekan mengecil sedikit.
  - Isi layar muncul bertahap, hanya saat layar baru dibuka.
  - Maskot berkedip dan melompat kecil saat diketuk.
  - Semua animasi mati jika "Hapus animasi" di HP aktif.
- **Ikon** memakai Material Rounded, di dalam tile berwarna. Gayanya mengikuti ikon flex: latar pastel dengan glyph senada.

## Trio maskot dan ikon app

Maskot memakai gaya bentuk dasar: badan satu bentuk geometris datar, tanpa tangan dan kaki, garis tepi, bayangan, pipi merah, atau kilau di mata.
Karakternya datang dari bentuk badan dan mata: mata putih besar dengan pupil yang menempel di tepi sesuai arah pandang
(atau mata titik tinta), dan ekspresi yang jelas (melirik, kelopak setengah turun, mata spiral saat panik).

Ada tiga maskot, masing-masing dengan 8 pose. Mereka satu geng, tetapi tidak selalu tampil bersama:
tiap bagian app punya "pemilik", dan mereka baru kumpul di momen besar.

![Trio maskot](gambar/maskot.png)

| Maskot | Sifat | Tampil di |
| --- | --- | --- |
| **Semi**, semanggi biru | Wajah tim, ramah, suka melirik. Empat lingkaran yang menyatu | Tab Tim: daftar tim, isi tim, keluar tim, ajakan membuat tim |
| **Heksa**, segi enam lime | Si kalem yang rapi mencatat | Tab Hari ini (kalimat ringkasan, semua tugas beres), catatan, simpan dari WhatsApp, keluar akun |
| **Koko**, kartu lomba coral | Si heboh: gampang panik, paling semangat merayakan. Kedua matanya menempel | Tab Lomba dan isi card (tahap, deadline, hasil), perubahan ditolak, error |

Tampil bersama (`MascotGroup`):

| Momen | Siapa |
| --- | --- |
| Layar masuk, belum punya tim | Heksa, Semi (melambai, di depan), Koko |
| Card juara | Heksa, Koko (bermahkota, di depan), Semi |
| Card finalis | Semi dan Koko |

Saat bersama, hanya maskot paling depan yang memakai hiasan (konfeti, tanda tanya), dan yang lain melirik ke arahnya,
supaya tetap rapi. Tiap maskot tetap bisa diketuk sendiri-sendiri, berkedip sendiri-sendiri, dan mengambang tidak serempak.

![Tampil bersama](gambar/trio.png)

Pose dan kapan munculnya:

| Pose | Muncul di |
| --- | --- |
| Normal | Keadaan biasa |
| Halo | Layar masuk, beranda |
| Senang | Semua tugas beres, perayaan |
| Mikir | Belum ada isi |
| Panik | Tenggat ≤ 2 hari, lewat tenggat, perubahan ditolak, error |
| Tidur | Tidak ada tugas |
| Juara | Card selesai dengan juara |
| Baca | Catatan kosong, tidak lolos |

Ikon app dipilih lewat `IKON_APP` di `tool/mascot.py`: satu maskot (`semi`, `heksa`, `koko`) atau `trio`.
Bawaannya Semi, karena satu wajah besar paling terbaca di ukuran ikon dan di launcher berbentuk bulat;
pada ikon trio, Heksa dan Koko terpotong di launcher bulat. Ikonnya adaptif dan punya versi monokrom untuk ikon bertema Android 13+.

![Pilihan ikon](gambar/opsi-ikon.png)

Bentuk maskot dan ikon berasal dari satu sumber, `tool/mascot.py`. Script ini menulis `lib/ui/mascot_data.dart` (ketiga maskot),
ikon launcher di `assets/launcher/`, dan gambar pratinjau di `docs/gambar/`. Workflow "Terapkan update.md" menjalankannya otomatis
setiap kali script itu berubah.

## 30 Laws of UX dan penerapannya

Daftar hukum mengikuti [lawsofux.com](https://lawsofux.com/).

| Hukum | Penerapan di app |
| --- | --- |
| Aesthetic-Usability Effect | Satu bahasa visual yang konsisten (warna, sudut, huruf, maskot), sehingga app terasa rapi dan dapat dipercaya. |
| Choice Overload | Tombol + hanya punya 3 pilihan. Filter lomba memakai 6 pil dengan angka. Pilihan yang jarang dipakai masuk menu "Lainnya". |
| Chunking | Ringkasan Hari ini satu kalimat. Kode tim ditulis "K7P Q2M". Undangan dijelaskan dalam 3 langkah bernomor. |
| Cognitive Bias | Hitung mundur dalam hari ("3 hari lagi"), bukan tanggal saja, untuk melawan bias optimis soal waktu. Isian bawaan dipilih yang aman. |
| Cognitive Load | Tugas selesai disembunyikan per kategori. Card arsip tersembunyi. Setiap tugas di beranda membawa nama lombanya. |
| Doherty Threshold | Semua tulisan disimpan ke HP dulu, jadi respons langsung. Spinner baru muncul setelah 400 ms. Animasi di bawah 400 ms. |
| Fitts's Law | Target sentuh minimal 48 dp. Nav dan aksi utama ada di bawah (zona jempol). Lingkaran centang besar di kiri tugas. Dialog dibuka sebagai sheet bawah. |
| Flow | "Simpan & tambah lagi" di sheet tugas. Centang dan batal tanpa dialog. Simpan dari WA langsung ke card. |
| Goal-Gradient Effect | Progres bersegmen (satu segmen per tugas) dan kalimat "Tinggal 2 lagi dari 8". |
| Hick's Law | Pilihan dibatasi dan diberi isian bawaan: kategori, penanggung jawab = aku, tenggat H-1 tahap. Card yang di-pin ada di atas daftar tujuan WA. |
| Jakob's Law | Pola yang sudah akrab: tab bawah, tombol kembali, centang bulat, catatan seperti chat, sheet yang bisa digeser tutup. |
| Law of Common Region | Info satu lomba ada dalam satu kartu. Objektif, timeline, dan orang masing-masing dalam satu wilayah. |
| Law of Proximity | Skala jarak tetap (4, 8, 12, 20, 28). Label diletakkan dekat dengan isinya, dan jarak antarbagian lebih besar. |
| Law of Prägnanz | Bentuk sederhana: maskot datar dari beberapa bentuk dasar, ikon dalam tile, tanpa bayangan dan garis berlebih. |
| Law of Similarity | Warna punya arti tetap: coral = mendesak, lime = selesai, biru = aktif, lavender = pembimbing/persyaratan. Keputusan selalu lime. |
| Law of Uniform Connectedness | Timeline tahap dan langkah status disambung garis, jadi urutannya terbaca sekilas. |
| Mental Model | Tim digambarkan sebagai map, card lomba sebagai map berisi tahap dan tugas, catatan sebagai percakapan, status sebagai langkah. |
| Miller's Law | Beranda menampilkan maksimal 5 tugas (sisanya lewat "Semua"), 8 deadline, dan 3 tab. |
| Occam's Razor | Tanpa AppBar. Gabung dengan kode atau token cukup satu kolom. Semua penambahan lewat satu tombol +. |
| Paradox of the Active User | Tanpa tur. Arahan muncul di layar kosong masing-masing, dan template mengisi card baru. |
| Pareto Principle | Beranda fokus ke yang paling sering dipakai: tugasku dan deadline. Tab Lomba bawaannya hanya menampilkan yang aktif. |
| Parkinson's Law | Tenggat bawaan tugas baru = H-1 tahap aktif. Tahap tanpa tanggal ditandai "Atur deadline". |
| Peak-End Rule | Perayaan dengan maskot saat semua tugas beres, saat juara, dan saat finalis. Tidak lolos ditutup dengan ajakan mencatat pelajaran. |
| Postel's Law | Kode tim menerima huruf kecil, spasi, dan tanda hubung. Link tanpa https diterima. Jam dan tanggal WA dirapikan. Hapus bisa dibatalkan. |
| Selective Attention | Hanya hal penting yang ditulis terang di kartu ringkasan. Tanda bahaya hanya muncul jika ada. Banner hanya jika ada yang perlu dilakukan. |
| Serial Position Effect | Ringkasan di posisi pertama layar, aksi utama di posisi terakhir (bawah). Lomba paling mendesak di urutan atas. |
| Tesler's Law | App yang menanggung kerumitan: template dari guidebook, persyaratan selesai otomatis saat dilampiri, kode vs token dibedakan oleh app. |
| Von Restorff Effect | Lime hanya untuk satu aksi utama per layar (tombol +, Card lomba baru, Tugas baru, Simpan). |
| Working Memory | Sheet selalu menampilkan konteks (judul tugas, nilai sekarang), jadi pengguna tidak perlu mengingat dari layar sebelumnya. |
| Zeigarnik Effect | Jumlah tugas terbuka tampil di tab To-do dan beranda. Tugas selesai dilipat. Tahap tanpa tanggal ditandai "Belum bertanggal". |
```

### `docs/keputusan.md`
```markdown
# Dokumen keputusan: app manajemen tim lomba

Dec 11, 2026 · @autoBPMN

## Konsep akhir

Aplikasi Android untuk tim mahasiswa yang ikut lomba, berpusat pada card lomba, untuk mengatasi miskom, progres yang tidak terlacak, dan keputusan yang hilang di grup WA. Dipakai sendiri dulu oleh tim 3–4 orang, lalu disiapkan menjadi produk berbayar per tim.

Jenis lomba yang dilayani: karya tulis/akademik, hackathon, dan IT/tech business product.

| Pain point tim | Jawaban di aplikasi |
| --- | --- |
| Miskom | Feed catatan dan keputusan per card, push notification saat ditugaskan atau dikomentari |
| Progres tidak terlacak | Posisi tahap, pecahan tugas selesai per tahap, tanda bahaya |
| Bingung yang dikerjakan | Beranda "Hari ini" lintas tim, tampilan "tugasku" |
| Jadwal nabrak | Ajakan ketemu: 2–4 pilihan waktu, anggota memilih |
| Bingung objektif | Bagian objektif di card: target, kriteria penilaian, ide utama |
| Bingung timeline | Timeline tahapan bertanggal, hitung mundur ke deadline terdekat |
| Diskusi tidak terdokumentasi | Catatan dan keputusan yang selalu ditambah, tidak diedit; pesan WA bisa disimpan ke card lewat menu Bagikan |

Prinsip produk:

- Setiap input di aplikasi harus lebih cepat daripada mengetik di grup WA.
- Tidak bersaing dengan chat WA; tugas aplikasi adalah menangkap hasil diskusi.
- Data milik tim, bukan milik individu.

## Keputusan teknis

Stack MVP: Flutter untuk Android, Supabase sebagai backend, PowerSync untuk sinkron offline, dan FCM untuk push. Semuanya bisa dipakai gratis tanpa kartu kredit.

| Aspek | Keputusan | Alasan |
| --- | --- | --- |
| Bentuk tampilan | App Android (Flutter) dulu, web dibangun paling akhir | Pain point tim adalah koordinasi singkat yang terjadi di HP |
| Pengguna iPhone | Pembimbing memakai web kecil terpisah, tanpa install | Tidak ada anggota tim yang memakai iPhone atau Mac |
| Web pembimbing | Web kecil terpisah (React + supabase-js, online saja), bukan Flutter web | Fiturnya sempit: baca card, komentar, review; RLS yang sama sudah menjaga aksesnya |
| Backend | Supabase: Postgres, Auth, Storage, Edge Functions | Data penuh relasi, gratis tanpa kartu, Postgres bisa dipindah |
| Sinkron dan offline | PowerSync (SQLite lokal yang tersinkron dengan Supabase), offline level 2 | Tim pernah butuh menulis saat tidak ada sinyal |
| Aksi offline | Boleh: centang/ubah status to-do, tambah to-do, tambah catatan/komentar. Harus online: hapus, ubah anggota/peran, undangan, upload file, edit teks panjang | Daftar pendek mengurangi bentrok dan bug |
| Bentrok data | Perubahan terakhir yang menang, per kolom, dengan label "diubah oleh siapa, kapan" | Tim kecil, bentrok jarang |
| Login | Google saja di MVP, dengan Gmail pribadi; OTP email ditambah bersama web pembimbing | Akun Google kampus sering diblokir admin kampus untuk app pihak ketiga |
| Gabung tim | Link undangan (kedaluwarsa 7 hari, bisa dicabut) + kode tim 6 karakter; pembimbing dan tamu lewat undangan sekali pakai per card | Mengurangi gesekan saat onboarding; undangan card tidak bisa diteruskan ke orang lain |
| Push notification | FCM (project Firebase hanya untuk pengiriman pesan) + Edge Function Supabase | FCM gratis tanpa kartu |
| Build dan rilis | GitHub Actions: setiap push ke main menjalankan analisis, tes, build APK, tanda tangan, lalu terbit di GitHub Releases; app menampilkan banner versi baru | Tidak perlu Flutter di laptop; menit build gratis untuk repo publik |
| Perubahan database | Migration, tes izin, dan cek "aturan sinkron sama dengan RLS" jalan otomatis di CI; penerapan ke Supabase lewat workflow manual | Perubahan izin tidak pernah masuk tanpa dites |
| Rahasia | Keystore, password database, dan token disimpan di GitHub Secrets; API key AI hanya di Edge Function | Repo tetap aman walau publik |
| Distribusi MVP | Akun limited distribution Android (gratis, maksimal 20 perangkat) | Indonesia sudah terkena aturan verifikasi developer Android sejak 30 September 2026 |
| Distribusi berbayar | Play Store (25 USD sekali bayar + closed test 12 tester selama 14 hari); iOS (99 USD per tahun) | Ditunda sampai fase produk |

Fondasi yang wajib sejak hari pertama:

1. ID dibuat di HP (UUID), bukan oleh server.
2. Setiap baris punya waktu dibuat dan waktu diubah.
3. Semua akses data lewat satu lapisan data, bukan langsung dari layar.
4. Catatan, komentar, dan keputusan disimpan sebagai entri baru, tidak diedit beramai-ramai.
5. Izin tabel eksplisit + Row Level Security (RLS) di setiap tabel.
6. Rutinitas backup manual, karena paket gratis Supabase tidak menyertakan backup otomatis.

Catatan paket gratis: project Supabase dan instance PowerSync sama-sama dinonaktifkan setelah 1 minggu tanpa aktivitas, jadi perlu diaktifkan lagi setelah masa sepi lomba.

## Model data dan hak akses

Tim adalah kelompok tetap; setiap card lomba punya peserta, pembimbing, dan tamu sendiri, karena pembimbing ditunjuk per lomba dan anggota sering berbeda dari satu lomba ke lomba lain.

Entitas inti:

- **Akun**: satu orang, bisa masuk ke banyak tim.
- **Tim** dan **keanggotaan**: peran per tim (ketua atau anggota), status (aktif atau keluar).
- **Card lomba**: milik satu tim, punya status, hasil, dan tahapan.
- **Peserta card**: label siapa yang ikut lomba itu, dipakai untuk filter dan penugasan, bukan pembatas akses.
- **Akses khusus card**: pembimbing (lihat dan komentar) atau tamu (orang luar tim yang ikut lomba ini; menulis hanya di card ini, bisa ditugaskan).
- **Isi card**: tahapan, kategori to-do, to-do, catatan/keputusan, file, ajakan ketemu.
- **Undangan**: link atau kode per tim untuk anggota; undangan sekali pakai per card untuk pembimbing atau tamu.

| Aksi | Ketua | Anggota | Tamu card | Pembimbing card |
| --- | --- | --- | --- | --- |
| Lihat card | Semua card tim | Semua card tim | Hanya card-nya | Hanya card bimbingannya |
| Buat dan edit to-do, catatan, tahapan | Ya | Ya | Ya, di card-nya | Tidak |
| Upload file | Ya | Ya | Ya, di card-nya | Tidak |
| Komentar dan masukan | Ya | Ya | Ya | Ya |
| Ditugaskan to-do | Ya | Ya | Ya, di card-nya | Tidak |
| Undang anggota baru | Ya | Ya, sebagai anggota | Tidak | Tidak |
| Undang tamu atau pembimbing ke card | Ya | Ya | Tidak | Tidak |
| Keluarkan anggota, ubah peran | Ya | Tidak | Tidak | Tidak |
| Arsipkan card | Ya | Ya | Ya, card-nya | Tidak |
| Hapus card permanen | Ya | Tidak | Tidak | Tidak |

| Kasus tepi | Penanganan | Fase |
| --- | --- | --- |
| Anggota keluar atau dikeluarkan | Status jadi "keluar", akses langsung dicabut, catatan dan file tetap ada dengan label mantan anggota | MVP |
| To-do milik orang yang keluar | Otomatis jadi "belum ditugaskan", ketua diberi tahu | MVP |
| Satu-satunya ketua mau keluar | Ditolak sampai ada ketua lain; tim boleh punya lebih dari satu ketua | MVP |
| Dikeluarkan saat HP offline | Perubahan offline ditolak server dan pengguna diberi tahu; data tim di HP terhapus saat sinkron berikutnya | MVP |
| Satu orang jadi anggota sekaligus pembimbing | Hak akses gabungan; label pembimbing hanya di card bimbingannya | MVP |
| Link undangan tim bocor | Kedaluwarsa 7 hari, bisa dicabut, peran default selalu anggota | MVP |
| Undangan card diteruskan ke orang lain | Undangan pembimbing dan tamu hanya bisa dipakai satu orang | MVP |
| Orang luar ikut satu lomba | Masuk sebagai tamu card: hanya melihat dan menulis di card itu, tidak melihat card lain | MVP |
| Akses tamu dicabut | To-do tamu yang belum selesai otomatis jadi "belum ditugaskan"; catatannya tetap ada | MVP |
| Card selesai | Diarsipkan jadi baca-saja; hapus permanen oleh ketua lewat tempat sampah 30 hari | MVP |
| Card dipindah ke tim lain | Diganti fitur duplikat card ke tim lain (sekaligus template) | Nanti |
| Akun dihapus | Nama jadi "Pengguna terhapus", data tim tetap; fitur hapus akun disiapkan sebelum masuk Play Store | Nanti |

Aturan teknis: tabel keanggotaan dan akses card adalah satu-satunya sumber kebenaran izin, dibaca oleh RLS Supabase dan aturan sinkron PowerSync. Keluar, arsip, dan hapus akun berupa perubahan status, bukan penghapusan baris. Jika nanti berbayar, unit langganannya adalah tim.

## Desain card lomba

Card harus menjawab lima pertanyaan dalam lima detik: tujuan kita apa, sekarang di tahap apa dan deadline berikutnya kapan, aku harus mengerjakan apa, sudah sejauh mana, dan apa yang sudah diputuskan.

| Bagian | Isi |
| --- | --- |
| Header | Nama lomba, penyelenggara, link guidebook, jenis lomba, status, hitung mundur ke deadline terdekat |
| Objektif | Target (lolos final, juara), kriteria penilaian dari guidebook, ide atau judul utama dalam satu kalimat |
| Timeline tahapan | Tahap bertanggal: pendaftaran, pengumpulan, pengumuman, final; tiap tahap bisa ditandai lolos atau gugur |
| To-do per kategori | Penanggung jawab, tenggat, tautan opsional ke tahap |
| Persyaratan | Dilebur ke kategori to-do "Administrasi" dengan slot lampiran; item beres saat file dilampirkan |
| Catatan dan keputusan | Feed catatan rapat, masukan pembimbing, dan keputusan yang bisa disematkan |
| Peserta, tamu, dan pembimbing | Siapa yang ikut, tamu dari luar tim, dan siapa yang membimbing lomba ini |
| Ajakan ketemu | 2–4 pilihan waktu, anggota memilih, waktu dengan suara terbanyak dipakai |

Sengaja tidak ada: chat di dalam card, Gantt chart, custom field, pelacak waktu, subtask bertingkat, dan membaca kalender HP.

**Status card**: Diincar → Persiapan daftar → Berjalan → Selesai. "Lolos tahap" dicatat di timeline, bukan di status. Saat selesai, hasil wajib diisi: juara (peringkat), finalis, tidak lolos, atau batal. Kolom hasil ini menjadi riwayat prestasi tim.

**Template per jenis lomba** membuat kategori to-do, tahapan, persyaratan administrasi, dan berkas wajib sekaligus. Isinya disusun dari pola guidebook lomba mahasiswa 2026; tanggal tahapan diisi dari guidebook lomba yang diikuti, dan semua isi bisa diubah per card.

| Jenis | Kategori to-do | Tahapan | Persyaratan dan berkas (selesai saat dilampirkan) |
| --- | --- | --- | --- |
| Karya tulis | Administrasi, Riset & data, Penulisan, Presentasi | Pendaftaran & abstrak → Pengumpulan full paper → Pengumuman finalis → Presentasi final | KTM atau surat mahasiswa aktif, surat orisinalitas bermaterai, surat delegasi/rekomendasi dosen, formulir, bukti bayar; abstrak, full paper, slide final |
| Hackathon | Administrasi, Produk & dev, Desain, Pitching | Pendaftaran & proposal ide → Penyisihan: prototype & video demo → Pengumuman finalis → Final: demo & pitching | KTM atau surat mahasiswa aktif, formulir, bukti bayar; proposal ide, link repo, link prototype, desain (Figma), video demo, pitch deck |
| Business plan | Administrasi, Riset pasar, Model bisnis, Pitching | Pendaftaran → Pengumpulan proposal → Pengumuman finalis → Pitching final | KTM atau surat mahasiswa aktif, surat orisinalitas bermaterai, formulir, bukti bayar; Business Model Canvas, proposal business plan, pitch deck, video pitching |
| Lainnya | Administrasi, Persiapan, Pelaksanaan | Pendaftaran → Pengumpulan karya → Final | KTM atau surat mahasiswa aktif, formulir |

Contoh guidebook acuan: [LKTI OLIVIA UNESA 2026](https://olivia.unesa.ac.id/wp-content/uploads/2026/04/7.-BUKU-PANDUAN-Scientific-Paper_FIX-13.04.2026.pdf), [KMIPN 2026](https://kmipn.poliupg.ac.id/storage/dokumen/djM2XEQphH9S2Qqkjh35Md7WhYyYGnRQKOWNwVCx.pdf), [NIC Pekan IT 2026](https://himtika.cs.unsika.ac.id/pekan-it/files/Guidebook%20NIC.pdf).

To-do bisa dilihat per kategori (default), per orang ("tugasku"), dan per tahap. Kategori hanya satu tingkat.

**Progres** tidak ditampilkan sebagai satu angka persen, melainkan tiga sinyal yang dihitung di HP sehingga tetap jalan offline:

1. Posisi: tahap sekarang dan sisa hari ke deadline tahap itu.
2. Pecahan: berapa tugas tahap ini yang sudah selesai dari totalnya.
3. Tanda bahaya: tugas lewat tenggat dan persyaratan tanpa lampiran; tidak muncul jika semuanya aman.

**Beranda** dibuka dengan "Hari ini": tugasku dan deadline terdekat dari semua tim dan card, ditambah card yang di-pin.

## Tampilan dan UX

Tampilan memakai pola acuan reven-eth: datar tanpa bayangan, judul besar, kartu ringkasan gelap, nav pil mengambang. Warna, ikon app, dan maskotnya baru. Rinciannya, termasuk penerapan 30 Laws of UX, ada di `docs/desain.md` di repo.

| Aspek | Keputusan |
| --- | --- |
| Warna | Tinta #17161B, biru #3760F9, lime #D2FC59, lavender #DAD9FB, plus coral untuk mendesak. Setiap warna punya arti tetap di seluruh app |
| Huruf | Plus Jakarta Sans, dibundel di app supaya tetap tampil saat offline |
| Maskot | Trio bergaya bentuk dasar datar (tanpa tangan, kaki, pipi merah, kilau, bayangan), masing-masing 8 pose. Semi (semanggi biru) di tab Tim, Heksa (segi enam lime) di tab Hari ini dan catatan, Koko (kartu lomba coral, mata menempel) di tab Lomba dan isi card. Tampil bersama hanya di layar masuk, belum punya tim, dan card juara/finalis |
| Ikon app | Semi mengintip dari bawah di atas lime (bisa diganti ke Heksa, Koko, atau trio lewat `IKON_APP`); adaptif, dengan versi monokrom |
| Navigasi | Tiga tab (Hari ini, Lomba, Tim) dan satu tombol + lime |
| Mode gelap | Mengikuti setelan HP |
| Gerak | Animasi singkat (di bawah 400 ms), mati jika "Hapus animasi" aktif |

## Fitur MVP vs nanti

MVP dibagi dua: inti (yang dibangun pertama) dan akhir (tepat setelah inti dipakai tim). Sisanya menunggu bukti kebutuhan.

| Fitur | Fase |
| --- | --- |
| Login Google, buat tim, undang lewat link atau kode | MVP inti |
| Card lomba: header, objektif, timeline, status dan hasil | MVP inti |
| Template per jenis lomba: kategori, tahapan, persyaratan, berkas | MVP inti |
| To-do per kategori, penugasan, tenggat, persyaratan dengan lampiran | MVP inti |
| Feed catatan dan keputusan | MVP inti |
| Simpan pesan WA ke card lewat menu Bagikan | MVP inti |
| Tamu card dan pembimbing per card, lewat undangan sekali pakai | MVP inti |
| Beranda "Hari ini" lintas tim, pin card, daftar lomba dari tim lain | MVP inti |
| Offline level 2 (PowerSync) | MVP inti |
| File: link (Drive atau URL lain) dan upload ke Supabase Storage maks. 20 MB, dengan kategori tetap | MVP inti |
| Build dan rilis otomatis di GitHub, banner versi baru di app | MVP inti |
| Pengingat lokal deadline (tanpa izin alarm tepat waktu) | MVP inti |
| Tombol "Tambah ke kalender" dan "Pasang alarm" (diserahkan ke app bawaan) | MVP akhir |
| Push FCM untuk 2–3 kejadian: ditugaskan, dikomentari, deadline dekat | MVP akhir |
| Ajakan ketemu (polling waktu) | MVP akhir |
| "Minta review" ke pembimbing pada to-do atau file | MVP akhir |
| Panduan penghemat baterai untuk HP Xiaomi, Oppo, Vivo, Realme | MVP akhir |
| File offline per file, dibersihkan saat card diarsipkan | MVP akhir |
| Recap lomba dari data + 3 pertanyaan evaluasi, dibagikan sebagai teks | Nanti |
| Web kecil untuk pembimbing + OTP email | Nanti |
| Google Drive Picker (scope drive.file) | Nanti |
| AI: impor guidebook menjadi tahapan dan persyaratan | Nanti |
| Widget layar utama "Tugasku hari ini" | Nanti |
| Duplikat card ke tim lain | Nanti |
| AI chat per card atas data tim | Fase berbayar |
| Play Store, iOS, hapus akun dari dalam app | Fase berbayar |

Aturan izin HP: izin diminta saat dibutuhkan dengan alasan yang jelas, dan aplikasi tetap berfungsi jika izin ditolak. Aturan Play Store diikuti sejak awal walaupun distribusi MVP belum lewat Play Store.

## Keputusan topik 5–9

Topik 5–9 memakai pilihan di bawah sampai data pemakaian membantahnya. Prinsipnya: MVP tidak menambah verifikasi Google, biaya bulanan, atau risiko bocornya karya tim.

| Topik | Keputusan | Ditunda | Dibahas ulang saat |
| --- | --- | --- | --- |
| 5. Google Drive | Link (Drive atau URL lain) + upload ke Supabase Storage maks. 20 MB per file; saat menempel link Drive, app mengingatkan untuk membuka akses ke tim | Drive Picker dengan scope drive.file (non-sensitif, file tetap di Drive pemiliknya). Scope Drive penuh tidak dipakai | Link sering tidak bisa dibuka anggota, atau kuota 1 GB mulai menipis |
| 5. Folder dokumen | Kategori tetap per file: Administrasi, Referensi & daftar pustaka, Data primer, Data sekunder, Lampiran, Dokumentasi | Folder buatan sendiri | Ada kategori yang terus kosong atau terus kurang |
| 6. AI | Tidak ada di MVP. Fitur AI pertama: impor guidebook (dokumen publik) menjadi tahapan, tanggal, dan persyaratan yang dikonfirmasi pengguna. API key hanya di Edge Function, kuota per tim | AI chat atas draf dan catatan tim, hanya dengan API berbayar: kuota gratis Gemini memakai isi prompt untuk mengembangkan produk Google dan bisa dibaca reviewer | Fitur inti sudah dipakai rutin |
| 7. Pembimbing | Lihat card dan memberi masukan/komentar. Berikutnya: "Minta review" pada to-do atau file, pembimbing menandai "sudah direview" | Persetujuan formal dan penilaian; web kecil terpisah untuk pembimbing iPhone | Pembimbing pertama mulai memakai |
| 8. Diferensiasi | Alat eksekusi lomba, bukan info lomba atau cari tim: template dari guidebook, checklist persyaratan, "Hari ini", simpan dari WA, tamu dan pembimbing per card, riwayat prestasi. Hipotesis harga: gratis untuk 1 tim; berbayar per tim untuk card aktif tanpa batas, AI, dan export recap | Penjualan ke kampus atau ormawa untuk rekap prestasi | Setelah dipakai satu musim lomba |
| 9. Recap | Disusun dari data saat card selesai (hasil, tahapan lolos/gugur, keputusan, berkas, anggota) + 3 pertanyaan evaluasi; dibagikan sebagai teks lewat menu Bagikan | Export PDF untuk LPJ atau SKPI; recap dengan AI | Card pertama selesai |

Sumber: [Scope Google Drive API](https://developers.google.com/workspace/drive/api/guides/api-specific-auth), [Ketentuan tambahan Gemini API](https://ai.google.dev/gemini-api/terms).

## Risiko utama

Risiko terbesar bukan teknis: tim kembali ke grup WA karena mengisi aplikasi terasa lebih lambat.

| Risiko | Dampak | Peredam |
| --- | --- | --- |
| Tim kembali ke WA | Aplikasi kosong, pain point tidak terjawab | Template per jenis lomba, input secepat mungkin, simpan dari WA, beranda "Hari ini" |
| RLS terlewat atau salah | Data tim terbuka untuk akun lain | Izin tabel eksplisit + RLS di setiap tabel, satu sumber kebenaran izin, tes akses per peran di CI |
| Aturan sinkron PowerSync tidak cocok dengan RLS | Data muncul di HP yang tidak berhak, atau hilang dari yang berhak | Keduanya membaca tabel keanggotaan dan akses card yang sama; dibandingkan otomatis di CI |
| Setup login Google di Android | Mentok di error SHA-1 | SHA-1 keystore rilis dicetak oleh script keystore; langkahnya dicatat di README |
| Login Google masih mode Testing | Setiap anggota, tamu, dan pembimbing baru harus didaftarkan manual sebagai test user; jumlahnya terbatas | Daftarkan saat membuat undangan; ajukan verifikasi dasar (scope non-sensitif) sebelum pengguna di luar lingkaran sendiri |
| Batas 20 perangkat di limited distribution | Tamu ikut memakai kuota perangkat | Pembimbing lewat web; hitung perangkat sebelum mengundang tamu |
| Keystore rilis hilang | App yang terpasang tidak bisa di-update; semua orang harus pasang ulang | Simpan file keystore dan password di dua tempat terpisah, di luar repo |
| Kode di repo publik | Mudah ditiru saat jadi produk berbayar | Repo kode privat + repo rilis publik, paling lambat sebelum fase berbayar |
| Notifikasi telat di HP Xiaomi, Oppo, Vivo, Realme | Pengingat tidak sampai | Panduan mematikan optimasi baterai; alarm penting diserahkan ke app Jam |
| Paket gratis nonaktif setelah 1 minggu tidak dipakai | Aplikasi tidak bisa sinkron setelah masa sepi | Aktifkan ulang Supabase dan PowerSync dari dashboard |
| Tidak ada backup otomatis | Data hilang permanen jika terjadi kesalahan | Backup manual berkala |
| Kuota file 1 GB | Upload gagal saat file menumpuk | Utamakan link Drive untuk file besar; pantau pemakaian |
| Solo developer + bantuan AI | Error build native dan masalah di HP tertentu sulit dilacak dari jauh | Kerjakan bertahap, CI menangkap error build lebih awal, tes di HP sendiri sesering mungkin |

## Pertanyaan terbuka

- [ ] Repo GitHub publik, atau repo kode privat + repo rilis publik?
- [ ] Angka batas file offline per HP, setelah melihat pemakaian nyata.
- [ ] Siapa yang mendaftarkan test user Google dan mengotorisasi perangkat setiap ada tamu baru?
- [ ] Apakah pembimbing butuh notifikasi email, karena tidak memasang app?
- [ ] Jenis lomba lain yang sering diikuti tim (mis. desain, debat, video) dan perlu template sendiri.
- [ ] Siapa yang membayar saat jadi produk: tim, atau kampus/ormawa untuk rekap prestasi?
```

### `lib/data/repositories.dart`
```dart
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import 'backend.dart';

/// Semua akses data lewat file ini, bukan langsung dari layar.
/// Kalau nanti cara sinkron berubah, cukup file ini yang disesuaikan.
///
/// Dua jenis aksi:
///  * Lewat database lokal (db.*): jalan offline, otomatis terkirim saat online.
///  * Lewat Supabase langsung (supabase.*): wajib online, mis. membuat tim,
///    bergabung, keluar, dan membuat undangan. Error-nya ditampilkan ke pengguna.

typedef Rows = List<Map<String, dynamic>>;

Stream<Rows> _watch(String sql, [List<Object?> params = const []]) => db
    .watch(sql, parameters: params)
    .map((rows) => rows.map((r) => Map<String, dynamic>.of(r)).toList());

/// Ringkasan card untuk daftar: peranku, progres tugas, dan tahap berikutnya.
/// ?1 = id pengguna. Kondisi tambahan di [where] boleh memakai ?2.
String _cardSummarySql(String where) => '''
  SELECT c.id, c.team_id, c.title, c.kind, c.status, c.result, c.result_rank, c.archived_at, c.updated_at,
         t.name AS team_name,
         CASE WHEN EXISTS (SELECT 1 FROM team_members m
                           WHERE m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif') THEN 'anggota'
              ELSE (SELECT a.role FROM card_access a WHERE a.card_id = c.id AND a.user_id = ?1)
         END AS my_role,
         (SELECT COUNT(*) FROM tasks x WHERE x.card_id = c.id AND x.deleted_at IS NULL) AS task_total,
         (SELECT COUNT(*) FROM tasks x
           WHERE x.card_id = c.id AND x.deleted_at IS NULL AND x.done_at IS NOT NULL) AS task_done,
         (SELECT s.title FROM card_stages s WHERE s.card_id = c.id AND s.outcome IS NULL
           ORDER BY s.position, s.due_at LIMIT 1) AS next_stage,
         (SELECT s.due_at FROM card_stages s WHERE s.card_id = c.id AND s.outcome IS NULL
           ORDER BY s.position, s.due_at LIMIT 1) AS next_due,
         EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?1) AS pinned
  FROM cards c
  LEFT JOIN teams t ON t.id = c.team_id
  WHERE c.deleted_at IS NULL AND ($where)
  ORDER BY c.archived_at IS NOT NULL, c.updated_at DESC
''';

String _requireUser() {
  final id = currentUserId;
  if (id == null) throw StateError('Belum login');
  return id;
}

// ---------------------------------------------------------------------------
// Tim
// ---------------------------------------------------------------------------

class TeamRepository {
  Stream<Rows> watchMyTeams() => _watch('''
    SELECT t.id, t.name, t.join_code, m.role
    FROM teams t
    JOIN team_members m ON m.team_id = t.id
    WHERE m.user_id = ? AND m.status = 'aktif'
    ORDER BY t.name COLLATE NOCASE
  ''', [currentUserId]);

  /// Tim milikku beserta jumlah lomba aktif, prestasi, dan nama anggota.
  Stream<Rows> watchMyTeamsSummary() => _watch('''
    SELECT t.id, t.name, t.join_code, m.role,
           (SELECT COUNT(*) FROM cards c
             WHERE c.team_id = t.id AND c.deleted_at IS NULL AND c.archived_at IS NULL
               AND c.status != 'selesai') AS active_cards,
           (SELECT COUNT(*) FROM cards c
             WHERE c.team_id = t.id AND c.deleted_at IS NULL AND c.result IN ('juara', 'finalis')) AS achievements,
           (SELECT group_concat(COALESCE(p.display_name, '?'), '|')
              FROM team_members x LEFT JOIN profiles p ON p.id = x.user_id
             WHERE x.team_id = t.id AND x.status = 'aktif') AS member_names
    FROM teams t
    JOIN team_members m ON m.team_id = t.id
    WHERE m.user_id = ? AND m.status = 'aktif'
    ORDER BY t.name COLLATE NOCASE
  ''', [currentUserId]);

  Stream<Rows> watchTeam(String teamId) => _watch(
      'SELECT id, name, join_code FROM teams WHERE id = ?', [teamId]);

  Stream<Rows> watchMembers(String teamId) => _watch('''
    SELECT m.user_id, m.role, m.status, p.display_name
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ?
    ORDER BY m.status, m.role DESC, p.display_name COLLATE NOCASE
  ''', [teamId]);

  Stream<String?> watchMyRole(String teamId) => _watch(
        "SELECT role FROM team_members WHERE team_id = ? AND user_id = ? AND status = 'aktif'",
        [teamId, currentUserId],
      ).map((rows) => rows.isEmpty ? null : rows.first['role'] as String?);

  // --- wajib online ---

  Future<String> createTeam(String name) async =>
      await supabase.rpc('create_team', params: {'p_name': name.trim()}) as String;

  Future<String> joinByCode(String code) async =>
      await supabase.rpc('join_team_by_code', params: {'p_code': normalizeJoinCode(code)}) as String;

  Future<void> acceptInvite(String token) =>
      supabase.rpc('accept_invite', params: {'p_token': normalizeToken(token)});

  /// Satu kolom untuk kode tim (6 karakter) maupun token undangan (panjang),
  /// jadi pengguna tidak perlu tahu bedanya. Mengembalikan id tim jika
  /// bergabung lewat kode; null jika lewat token (data muncul setelah sinkron).
  Future<String?> joinWithCodeOrToken(String input) async {
    final token = normalizeToken(input);
    if (token.length > 12) {
      await acceptInvite(token);
      return null;
    }
    return joinByCode(input);
  }

  Future<void> leaveTeam(String teamId) =>
      supabase.rpc('leave_team', params: {'p_team_id': teamId});

  Future<void> removeMember(String teamId, String userId) => supabase
      .rpc('remove_member', params: {'p_team_id': teamId, 'p_user_id': userId});

  Future<void> setMemberRole(String teamId, String userId, String role) =>
      supabase.rpc('set_member_role',
          params: {'p_team_id': teamId, 'p_user_id': userId, 'p_role': role});

  Future<String> regenerateJoinCode(String teamId) async =>
      await supabase.rpc('regenerate_join_code', params: {'p_team_id': teamId}) as String;
}

// ---------------------------------------------------------------------------
// Card lomba
// ---------------------------------------------------------------------------

class CardRepository {
  /// Semua card yang ada di HP ini (tim sendiri + card tempat aku tamu/pembimbing).
  Stream<Rows> watchAllCards() => _watch(_cardSummarySql('1 = 1'), [currentUserId]);

  Stream<Rows> watchTeamCards(String teamId) =>
      _watch(_cardSummarySql('c.team_id = ?2'), [currentUserId, teamId]);

  Stream<Map<String, dynamic>?> watchCard(String cardId) => _watch('''
    SELECT c.*, t.name AS team_name,
           EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?) AS pinned
    FROM cards c
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.id = ?
  ''', [currentUserId, cardId]).map((rows) => rows.isEmpty ? null : rows.first);

  /// Membuat card beserta kategori, tahapan, persyaratan, dan berkas dari
  /// template jenis lomba. Satu transaksi lokal: semua tersimpan sekaligus,
  /// lalu dikirim berurutan saat online.
  Future<String> createCard({
    required String teamId,
    required String title,
    required String kind,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    final template = templateFor(kind);
    return db.writeTransaction((tx) async {
      Future<String> newId() async => (await tx.get('SELECT uuid() AS id'))['id'] as String;

      final cardId = await newId();
      await tx.execute('''
        INSERT INTO cards (id, team_id, title, kind, status, created_by, updated_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, 'diincar', ?, ?, ?, ?)
      ''', [cardId, teamId, title.trim(), kind, userId, userId, now, now]);

      final categoryIds = <String, String>{};
      for (var i = 0; i < template.categories.length; i++) {
        final categoryId = await newId();
        categoryIds[template.categories[i]] = categoryId;
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at)
          VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [categoryId, cardId, teamId, template.categories[i], i, now, now]);
      }

      for (var i = 0; i < template.stages.length; i++) {
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, position, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?)
        ''', [cardId, teamId, template.stages[i], i, now, now]);
      }

      for (final task in template.tasks) {
        await tx.execute('''
          INSERT INTO tasks (id, card_id, team_id, category_id, title, requires_attachment,
                             created_by, updated_by, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, categoryIds[task.category], task.title, task.attachment ? 1 : 0,
          userId, userId, now, now,
        ]);
      }
      return cardId;
    });
  }

  Future<void> updateFields(String cardId, Map<String, Object?> fields) async {
    if (fields.isEmpty) return;
    final columns = fields.keys.map((k) => '$k = ?').join(', ');
    await db.execute(
      'UPDATE cards SET $columns, updated_by = ?, updated_at = ? WHERE id = ?',
      [...fields.values, currentUserId, nowIso(), cardId],
    );
  }

  /// Status "selesai" wajib disertai hasil (aturan yang sama ada di server).
  Future<void> setStatus(String cardId, String status, {String? result, int? rank}) async {
    if (status == 'selesai' && result == null) {
      throw ArgumentError('Card selesai wajib punya hasil');
    }
    await updateFields(cardId, {
      'status': status,
      'result': status == 'selesai' ? result : null,
      'result_rank': status == 'selesai' && result == 'juara' ? rank : null,
    });
  }

  /// Peranku di card ini: 'anggota' (anggota aktif tim), 'tamu', 'pembimbing', atau null.
  Stream<String?> watchMyRole(String cardId, String teamId) => _watch('''
    SELECT CASE
      WHEN EXISTS (SELECT 1 FROM team_members
                   WHERE team_id = ? AND user_id = ? AND status = 'aktif') THEN 'anggota'
      ELSE (SELECT role FROM card_access WHERE card_id = ? AND user_id = ?)
    END AS role
  ''', [teamId, currentUserId, cardId, currentUserId])
      .map((rows) => rows.isEmpty ? null : rows.first['role'] as String?);

  /// Pembimbing dan tamu card ini.
  Stream<Rows> watchCardPeople(String cardId) => _watch('''
    SELECT a.id, a.user_id, a.role, p.display_name
    FROM card_access a
    LEFT JOIN profiles p ON p.id = a.user_id
    WHERE a.card_id = ?
    ORDER BY a.role, p.display_name COLLATE NOCASE
  ''', [cardId]);

  /// Mencabut akses pembimbing/tamu (tugas tamu yang belum selesai dilepas oleh server).
  Future<void> removeCardAccess(String accessId) =>
      db.execute('DELETE FROM card_access WHERE id = ?', [accessId]);

  /// Undangan pribadi sekali pakai untuk satu card (wajib online).
  /// kind: 'pembimbing' atau 'tamu'. Mengembalikan token untuk dibagikan.
  Future<String> createCardInvite({
    required String teamId,
    required String cardId,
    required String kind,
  }) async {
    final row = await supabase
        .from('invites')
        .insert({'team_id': teamId, 'card_id': cardId, 'kind': kind})
        .select('token')
        .single();
    return row['token'] as String;
  }

  Future<void> setArchived(String cardId, bool archived) =>
      updateFields(cardId, {'archived_at': archived ? nowIso() : null});

  Future<void> setPinned(String cardId, String teamId, bool pinned) async {
    final userId = _requireUser();
    if (pinned) {
      await db.execute('''
        INSERT INTO card_pins (id, user_id, card_id, team_id, created_at)
        SELECT uuid(), ?, ?, ?, ?
        WHERE NOT EXISTS (SELECT 1 FROM card_pins WHERE user_id = ? AND card_id = ?)
      ''', [userId, cardId, teamId, nowIso(), userId, cardId]);
    } else {
      await db.execute(
          'DELETE FROM card_pins WHERE user_id = ? AND card_id = ?', [userId, cardId]);
    }
  }
}

// ---------------------------------------------------------------------------
// Tahapan, kategori, dan to-do
// ---------------------------------------------------------------------------

class TaskRepository {
  Stream<Rows> watchStages(String cardId) => _watch('''
    SELECT * FROM card_stages WHERE card_id = ?
    ORDER BY position, due_at
  ''', [cardId]);

  Stream<Rows> watchCategories(String cardId) => _watch(
      'SELECT id, name, position FROM task_categories WHERE card_id = ? ORDER BY position',
      [cardId]);

  Stream<Rows> watchTasks(String cardId) => _watch('''
    SELECT t.*, p.display_name AS assignee_name
    FROM tasks t
    LEFT JOIN profiles p ON p.id = t.assignee_id
    WHERE t.card_id = ? AND t.deleted_at IS NULL
    ORDER BY t.done_at IS NOT NULL, t.due_at IS NULL, t.due_at, t.created_at
  ''', [cardId]);

  /// Orang yang bisa ditugaskan di card ini: anggota aktif tim + tamu card.
  Stream<Rows> watchAssignable(String cardId, String teamId) => _watch('''
    SELECT m.user_id, p.display_name, 'anggota' AS kind
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ? AND m.status = 'aktif'
    UNION
    SELECT a.user_id, p.display_name, 'tamu' AS kind
    FROM card_access a
    LEFT JOIN profiles p ON p.id = a.user_id
    WHERE a.card_id = ? AND a.role = 'tamu'
    ORDER BY display_name COLLATE NOCASE
  ''', [teamId, cardId]);

  Future<void> softDelete(String taskId) => db.execute(
      'UPDATE tasks SET deleted_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [nowIso(), currentUserId, nowIso(), taskId]);

  /// Membatalkan hapus (tombol "Batal" di snackbar).
  Future<void> restore(String taskId) => db.execute(
      'UPDATE tasks SET deleted_at = NULL, updated_by = ?, updated_at = ? WHERE id = ?',
      [currentUserId, nowIso(), taskId]);

  Future<void> setDue(String taskId, DateTime? dueAt) => db.execute(
      'UPDATE tasks SET due_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [dueAt?.toUtc().toIso8601String(), currentUserId, nowIso(), taskId]);

  Future<void> setStageDue(String stageId, DateTime? dueAt) => db.execute(
      'UPDATE card_stages SET due_at = ?, updated_at = ? WHERE id = ?',
      [dueAt?.toUtc().toIso8601String(), nowIso(), stageId]);

  Future<void> addStage({
    required String cardId,
    required String teamId,
    required String title,
    DateTime? dueAt,
  }) async {
    final now = nowIso();
    await db.execute('''
      INSERT INTO card_stages (id, card_id, team_id, title, due_at, position, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?,
              (SELECT COALESCE(MAX(position), -1) + 1 FROM card_stages WHERE card_id = ?), ?, ?)
    ''', [cardId, teamId, title.trim(), dueAt?.toUtc().toIso8601String(), cardId, now, now]);
  }

  Future<void> setStageOutcome(String stageId, String? outcome) => db.execute(
      'UPDATE card_stages SET outcome = ?, updated_at = ? WHERE id = ?',
      [outcome, nowIso(), stageId]);

  Future<void> addTask({
    required String cardId,
    required String teamId,
    required String title,
    String? categoryId,
    String? stageId,
    String? assigneeId,
    DateTime? dueAt,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.execute('''
      INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, assignee_id, due_at,
                         requires_attachment, created_by, updated_by, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?)
    ''', [
      cardId, teamId, categoryId, stageId, title.trim(), assigneeId,
      dueAt?.toUtc().toIso8601String(), userId, userId, now, now,
    ]);
  }

  Future<void> setDone(String taskId, bool done) => db.execute(
      'UPDATE tasks SET done_at = ?, done_by = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [done ? nowIso() : null, done ? currentUserId : null, currentUserId, nowIso(), taskId]);

  Future<void> assign(String taskId, String? userId) => db.execute(
      'UPDATE tasks SET assignee_id = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [userId, currentUserId, nowIso(), taskId]);
}

// ---------------------------------------------------------------------------
// Catatan dan keputusan (selalu menambah, tidak diedit)
// ---------------------------------------------------------------------------

class NoteRepository {
  Stream<Rows> watchNotes(String cardId) => _watch('''
    SELECT n.*, p.display_name AS author_name
    FROM notes n
    LEFT JOIN profiles p ON p.id = n.author_id
    WHERE n.card_id = ? AND n.deleted_at IS NULL
    ORDER BY n.pinned_at IS NULL, n.pinned_at DESC, n.created_at DESC
  ''', [cardId]);

  Future<void> addNote({
    required String cardId,
    required String teamId,
    required String kind,
    required String body,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.execute('''
      INSERT INTO notes (id, card_id, team_id, kind, body, author_id, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
    ''', [cardId, teamId, kind, body.trim(), userId, now, now]);
  }

  Future<void> setPinned(String noteId, bool pinned) => db.execute(
      'UPDATE notes SET pinned_at = ?, updated_at = ? WHERE id = ?',
      [pinned ? nowIso() : null, nowIso(), noteId]);

  Future<void> softDelete(String noteId) => db.execute(
      'UPDATE notes SET deleted_at = ?, updated_at = ? WHERE id = ?', [nowIso(), nowIso(), noteId]);

  /// Membatalkan hapus (penulis atau ketua; aturan yang sama ada di server).
  Future<void> restore(String noteId) => db.execute(
      'UPDATE notes SET deleted_at = NULL, updated_at = ? WHERE id = ?', [nowIso(), noteId]);
}

// ---------------------------------------------------------------------------
// File (MVP: link; unggahan langsung menyusul)
// ---------------------------------------------------------------------------

class FileRepository {
  Stream<Rows> watchFiles(String cardId) => _watch('''
    SELECT * FROM files WHERE card_id = ? AND deleted_at IS NULL ORDER BY category, created_at DESC
  ''', [cardId]);

  /// Menautkan link (mis. Google Drive). Jika ditautkan ke persyaratan,
  /// to-do itu ikut selesai (server melakukan hal yang sama lewat trigger).
  Future<void> attachLink({
    required String cardId,
    required String teamId,
    required String title,
    required String url,
    String category = 'lampiran',
    String? taskId,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    url = normalizeUrl(url);
    await db.writeTransaction((tx) async {
      await tx.execute('''
        INSERT INTO files (id, card_id, team_id, task_id, category, title, kind, url, uploaded_by, created_at, updated_at)
        VALUES (uuid(), ?, ?, ?, ?, ?, 'link', ?, ?, ?, ?)
      ''', [cardId, teamId, taskId, category, title.trim(), url.trim(), userId, now, now]);
      if (taskId != null) {
        await tx.execute('''
          UPDATE tasks SET done_at = ?, done_by = ?, updated_at = ?
          WHERE id = ? AND requires_attachment = 1 AND done_at IS NULL
        ''', [now, userId, now, taskId]);
      }
    });
  }
}

// ---------------------------------------------------------------------------
// Beranda "Hari ini" (lintas tim dan card)
// ---------------------------------------------------------------------------

class TodayRepository {
  /// Tugas terbuka milikku dari semua card aktif.
  Stream<Rows> watchMyOpenTasks() => _watch('''
    SELECT t.id, t.title, t.due_at, t.card_id, t.team_id, t.requires_attachment,
           c.title AS card_title, tm.name AS team_name
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    LEFT JOIN teams tm ON tm.id = c.team_id
    WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ORDER BY t.due_at IS NULL, t.due_at, t.created_at
  ''', [currentUserId]);

  /// Tahapan yang belum ada hasilnya, berurutan dari deadline terdekat.
  Stream<Rows> watchUpcomingStages() => _watch('''
    SELECT s.id, s.title, s.due_at, s.card_id, c.title AS card_title
    FROM card_stages s
    JOIN cards c ON c.id = s.card_id
    WHERE s.outcome IS NULL AND s.due_at IS NOT NULL
      AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ORDER BY s.due_at
    LIMIT 20
  ''');

  Stream<Rows> watchPinnedCards() => _watch(
      _cardSummarySql(
          'c.archived_at IS NULL AND EXISTS (SELECT 1 FROM card_pins q WHERE q.card_id = c.id AND q.user_id = ?1)'),
      [currentUserId]);

  /// Nama tampilan pengguna yang sedang login (untuk sapaan).
  Stream<String?> watchMyName() => _watch('SELECT display_name FROM profiles WHERE id = ?', [currentUserId])
      .map((rows) => rows.isEmpty ? null : rows.first['display_name'] as String?);
}

// ---------------------------------------------------------------------------
// Tujuan "bagikan dari WA": card aktif yang bisa kutulisi
// ---------------------------------------------------------------------------

class ShareTargetRepository {
  Stream<Rows> watchWritableCards() => _watch('''
    SELECT c.id, c.team_id, c.title, c.kind, t.name AS team_name,
           EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?) AS pinned
    FROM cards c
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.archived_at IS NULL AND c.deleted_at IS NULL
      AND (
        EXISTS (SELECT 1 FROM team_members m
                WHERE m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif')
        OR EXISTS (SELECT 1 FROM card_access a
                   WHERE a.card_id = c.id AND a.user_id = ? AND a.role = 'tamu')
      )
    ORDER BY pinned DESC, c.updated_at DESC
  ''', [currentUserId, currentUserId, currentUserId]);
}

// ---------------------------------------------------------------------------
// Perubahan yang ditolak server
// ---------------------------------------------------------------------------

class RejectedChangesRepository {
  Stream<Rows> watch() =>
      _watch('SELECT * FROM rejected_changes ORDER BY created_at DESC');

  Future<void> clear() => db.execute('DELETE FROM rejected_changes');
}

final teamRepo = TeamRepository();
final cardRepo = CardRepository();
final taskRepo = TaskRepository();
final noteRepo = NoteRepository();
final fileRepo = FileRepository();
final todayRepo = TodayRepository();
final rejectedRepo = RejectedChangesRepository();
final shareTargetRepo = ShareTargetRepository();
```

### `lib/domain/progress.dart`
```dart
import 'labels.dart';

/// Progres card ditampilkan sebagai tiga sinyal, bukan satu angka persen:
///   1. posisi: tahap sekarang dan sisa hari ke deadline-nya
///   2. pecahan: tugas selesai / total tugas tahap itu
///   3. tanda bahaya: tugas lewat tenggat dan persyaratan tanpa lampiran
/// Dihitung dari data lokal, jadi tetap jalan saat offline.
class CardProgress {
  const CardProgress({
    required this.stageId,
    required this.stageTitle,
    required this.stageDue,
    required this.doneInStage,
    required this.totalInStage,
    required this.overdueCount,
    required this.missingRequirements,
  });

  /// Null jika card belum punya tahap atau semua tahap sudah ada hasilnya.
  final String? stageId;
  final String? stageTitle;
  final DateTime? stageDue;
  final int doneInStage;
  final int totalInStage;
  final int overdueCount;
  final int missingRequirements;

  bool get hasWarnings => overdueCount > 0 || missingRequirements > 0;
}

CardProgress computeProgress({
  required List<Map<String, dynamic>> stages,
  required List<Map<String, dynamic>> tasks,
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final liveTasks = tasks.where((t) => t['deleted_at'] == null).toList();

  final ordered = [...stages]..sort((a, b) {
      final byPosition = ((a['position'] as int?) ?? 0).compareTo((b['position'] as int?) ?? 0);
      if (byPosition != 0) return byPosition;
      final ad = parseTime(a['due_at']);
      final bd = parseTime(b['due_at']);
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return ad.compareTo(bd);
    });

  Map<String, dynamic>? found;
  for (final s in ordered) {
    if (s['outcome'] == null) {
      found = s;
      break;
    }
  }
  final stage = found;

  // Tanpa tahap aktif, pecahan dihitung dari semua tugas card.
  final stageTasks = stage == null
      ? liveTasks
      : liveTasks.where((t) => t['stage_id'] == stage['id']).toList();

  bool isDone(Map<String, dynamic> t) => t['done_at'] != null;

  final overdue = liveTasks.where((t) {
    if (isDone(t)) return false;
    final due = parseTime(t['due_at']);
    return due != null && due.isBefore(current);
  }).length;

  final missing = liveTasks
      .where((t) => !isDone(t) && (t['requires_attachment'] as int? ?? 0) == 1)
      .length;

  return CardProgress(
    stageId: stage?['id'] as String?,
    stageTitle: stage?['title'] as String?,
    stageDue: stage == null ? null : parseTime(stage['due_at']),
    doneInStage: stageTasks.where(isDone).length,
    totalInStage: stageTasks.length,
    overdueCount: overdue,
    missingRequirements: missing,
  );
}
```

### `lib/domain/text_clean.dart`
```dart
/// Merapikan teks yang disalin atau dibagikan dari WhatsApp (Postel's Law:
/// terima format apa pun, simpan versi yang bersih).
///
/// Contoh awalan yang dibuang, nama pengirim tetap disimpan:
///   [11/12/26 19.02] Raka: ...        (salin beberapa pesan)
///   [11/12/2026, 7:02 PM] Raka: ...
///   11/12/26 19.02 - Raka: ...         (ekspor chat)
final RegExp _waStamp = RegExp(
  r'^\[?\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4},?\s+\d{1,2}[.:]\d{2}(?:[.:]\d{2})?(?:\s?[APap]\.?[Mm]\.?)?\]?\s*(?:-\s+)?',
  multiLine: true,
);

bool hasWhatsAppStamps(String text) => _waStamp.hasMatch(text);

String cleanWhatsApp(String text) => text
    .replaceAll(_waStamp, '')
    .replaceAll('\u200e', '') // tanda arah teks tak terlihat dari WA
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// Postel's Law: terima isian yang longgar, kirim yang rapi.
/// Kode tim: huruf kecil, spasi, dan tanda hubung diterima ("abc-123" -> "ABC123").
String normalizeJoinCode(String raw) => raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// Token undangan: buang spasi/baris baru yang ikut tersalin dari WA.
String normalizeToken(String raw) => raw.replaceAll(RegExp(r'\s+'), '');

/// Link: tambahkan https:// jika lupa ditulis.
String normalizeUrl(String raw) {
  final url = raw.trim();
  if (url.isEmpty) return url;
  return RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(url) ? url : 'https://$url';
}
```

### `lib/ui/app.dart`
```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/google_auth.dart';
import '../data/backend.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

class HihuApp extends StatelessWidget {
  const HihuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hihu Lomba',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: ThemeMode.system,
      home: const AuthGate(),
    );
  }
}

/// Ditampilkan jika config.json belum diisi saat build.
class ConfigMissingApp extends StatelessWidget {
  const ConfigMissingApp({super.key, required this.missing});

  final List<String> missing;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      home: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              child: EmptyState(
                pose: Pose.panik,
                who: Cast.koko,
                title: 'Konfigurasi belum diisi',
                message: 'Belum ada: ${missing.join(', ')}.\n\n'
                    'Isi Variables di GitHub (lihat README), lalu jalankan ulang workflow Build Android.',
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final Stream<AuthState> _authChanges = supabase.auth.onAuthStateChange;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _authChanges,
      builder: (context, _) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: supabase.auth.currentSession == null
              ? const LoginScreen(key: ValueKey('login'))
              : const HomeShell(key: ValueKey('home')),
        );
      },
    );
  }
}

/// Layar masuk: satu janji yang jelas, tiga manfaat, satu tombol.
/// (Paradox of the Active User: tanpa tur panjang; arahan muncul di layar
/// kosong masing-masing saat dibutuhkan.)
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;

  Future<void> _login() async {
    setState(() => _busy = true);
    try {
      await signInWithGoogle();
    } catch (e) {
      if (mounted) showMessage(context, 'Login gagal: ${errorMessage(e)}');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final tt = context.tt;
    return Scaffold(
      body: GridBackground(
        child: SafeArea(
          child: AppearScope(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(hPage, 12, hPage, hPage),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(color: hc.ink, borderRadius: BorderRadius.circular(99)),
                          child: Text('hihu', style: tt.labelLarge?.copyWith(color: Brand.lime, fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 8),
                        Text('Lomba', style: tt.labelLarge),
                      ]),
                      const SizedBox(height: 20),
                      const Appear(
                        index: 0,
                        child: Align(
                          alignment: Alignment.centerLeft,
                          // Trio menyambut: Semi melambai, Heksa dan Koko meliriknya.
                          child: MascotGroup([(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)], size: 150),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Appear(
                        index: 1,
                        child: Text('Lomba tim,\njadi rapi.', style: tt.displayLarge?.copyWith(fontSize: 44, height: 1.05)),
                      ),
                      const SizedBox(height: 10),
                      Appear(
                        index: 2,
                        child: Text(
                          'Tujuan, tugas, timeline, dan keputusan tim ada di satu card lomba. '
                          'Tidak lagi tenggelam di grup chat.',
                          style: tt.bodyLarge?.copyWith(color: hc.ink2),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Appear(index: 3, child: _Benefit(Icons.task_alt_rounded, Tone.lime, 'Jelas siapa pegang tugas apa')),
                      const SizedBox(height: 10),
                      const Appear(index: 4, child: _Benefit(Icons.timer_rounded, Tone.blue, 'Deadline tiap tahap selalu kelihatan')),
                      const SizedBox(height: 10),
                      const Appear(index: 5, child: _Benefit(Icons.gavel_rounded, Tone.lavender, 'Keputusan rapat tercatat, tidak hilang')),
                      const SizedBox(height: 32),
                      PillButton(
                        label: 'Masuk dengan Google',
                        icon: Icons.arrow_forward_rounded,
                        large: true,
                        expand: true,
                        busy: _busy,
                        onPressed: _login,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Pakai Gmail pribadi. Akun Google kampus sering diblokir admin kampus.',
                        textAlign: TextAlign.center,
                        style: tt.bodySmall?.copyWith(color: hc.ink3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Benefit extends StatelessWidget {
  const _Benefit(this.icon, this.tone, this.text);

  final IconData icon;
  final Tone tone;
  final String text;

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      padding: const EdgeInsets.all(10),
      radius: 20,
      child: Row(children: [
        IconTile(icon, tone: tone, size: 40),
        const SizedBox(width: 12),
        Expanded(child: Text(text, style: context.tt.titleSmall)),
      ]),
    );
  }
}
```

### `lib/ui/card_screen.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/progress.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Card lomba: Ringkasan, To-do, dan Catatan dalam tab berbentuk pil.
///
/// Peran menentukan apa yang bisa dilakukan:
///  * anggota tim  : semuanya, termasuk mengundang pembimbing/tamu
///  * tamu         : menulis di card ini (to-do, catatan, tahap), tanpa mengundang
///  * pembimbing   : membaca + komentar/masukan
class CardScreen extends StatelessWidget {
  const CardScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context) {
    return Live<Map<String, dynamic>?>(
      stream: () => cardRepo.watchCard(cardId),
      builder: (context, card) {
        if (card == null) {
          return Scaffold(
            body: SafeArea(
              child: Column(children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(hPage),
                    child: CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: EmptyState(
                      pose: Pose.mikir,
                      who: Cast.koko,
                      title: 'Card belum ada di HP ini',
                      message: 'Tunggu sinkron sebentar, atau card sudah dihapus.',
                    ),
                  ),
                ),
              ]),
            ),
          );
        }
        final teamId = card['team_id'] as String;
        return Live<String?>(
          stream: () => cardRepo.watchMyRole(cardId, teamId),
          builder: (context, role) => _CardView(card: card, role: role),
        );
      },
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.card, required this.role});

  final Map<String, dynamic> card;

  /// 'anggota', 'tamu', 'pembimbing', atau null (akses sudah dicabut).
  final String? role;

  String get _cardId => card['id'] as String;
  String get _teamId => card['team_id'] as String;
  bool get _archived => card['archived_at'] != null;
  bool get _isMember => role == 'anggota';
  bool get _canWrite => (_isMember || role == 'tamu') && !_archived;

  Future<void> _more(BuildContext context) async {
    final guidebook = card['guidebook_url'] as String?;
    final choice = await showOptionsSheet<String>(
      context,
      title: card['title'] as String? ?? 'Card',
      options: [
        if (guidebook != null && guidebook.isNotEmpty)
          const SheetOption('guidebook', 'Buka guidebook', Icons.open_in_new_rounded, tone: Tone.blue),
        if (_isMember && !_archived) ...[
          const SheetOption('invite_pembimbing', 'Undang pembimbing', Icons.school_rounded,
              subtitle: 'Bisa membaca dan memberi masukan', tone: Tone.lavender),
          const SheetOption('invite_tamu', 'Undang tamu', Icons.person_add_alt_1_rounded,
              subtitle: 'Orang luar tim yang ikut lomba ini saja', tone: Tone.lavender),
        ],
        if (_isMember || role == 'tamu')
          SheetOption(
            'archive',
            _archived ? 'Pulihkan dari arsip' : 'Arsipkan card',
            _archived ? Icons.unarchive_rounded : Icons.inventory_2_rounded,
            subtitle: _archived ? null : 'Jadi baca-saja, bisa dipulihkan kapan saja',
          ),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'guidebook':
        await _openUrl(context, guidebook!);
      case 'invite_pembimbing':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'pembimbing');
      case 'invite_tamu':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'tamu');
      case 'archive':
        await runAction(
          context,
          () => cardRepo.setArchived(_cardId, !_archived),
          success: _archived ? 'Card dipulihkan' : 'Card diarsipkan',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pinned = asInt(card['pinned']) == 1;
    final kind = kindVisual(card['kind'] as String?);
    final status = card['status'] as String?;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
              child: Row(children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                ),
                const Spacer(),
                CircleIconButton(
                  icon: pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  tooltip: pinned ? 'Lepas pin dari Hari ini' : 'Pin ke Hari ini',
                  background: pinned ? Brand.lime : null,
                  foreground: pinned ? Brand.ink : null,
                  onPressed: () async {
                    final ok = await runAction(context, () => cardRepo.setPinned(_cardId, _teamId, !pinned));
                    if (ok && context.mounted) {
                      showMessage(context, pinned ? 'Dilepas dari Hari ini' : 'Di-pin ke Hari ini');
                    }
                  },
                ),
                const SizedBox(width: 8),
                CircleIconButton(icon: Icons.more_horiz_rounded, tooltip: 'Lainnya', onPressed: () => _more(context)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 0),
              child: Text(card['title'] as String? ?? '', style: context.tt.displaySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(height: 8),
            PillRow(children: [
              Tag(cardKindLabels[card['kind']] ?? 'Lomba', tone: kind.tone, icon: kind.icon),
              Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone, icon: statusVisual(status).icon),
              if (card['team_name'] != null) Tag(card['team_name'] as String, icon: Icons.groups_rounded),
            ]),
            if (_archived || role == 'pembimbing' || role == null || role == 'tamu')
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 12, hPage, 0),
                child: _RoleNote(
                  archived: _archived,
                  role: role,
                  onRestore: _archived && (_isMember || role == 'tamu')
                      ? () => runAction(context, () => cardRepo.setArchived(_cardId, false), success: 'Card dipulihkan')
                      : null,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(color: hc.ink, borderRadius: BorderRadius.circular(99)),
                  labelColor: hc.paper,
                  unselectedLabelColor: hc.ink2,
                  labelStyle: context.tt.labelLarge,
                  unselectedLabelStyle: context.tt.labelLarge,
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  tabs: [
                    const Tab(height: 42, text: 'Ringkasan'),
                    Tab(
                      height: 42,
                      child: Live<Rows>(
                        stream: () => taskRepo.watchTasks(_cardId),
                        builder: (context, tasks) {
                          final open = tasks.where((t) => t['done_at'] == null).length;
                          return Text(open == 0 ? 'To-do' : 'To-do · $open');
                        },
                      ),
                    ),
                    const Tab(height: 42, text: 'Catatan'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(children: [
                _SummaryTab(card: card, readOnly: !_canWrite, canManagePeople: _isMember && !_archived),
                _TasksTab(cardId: _cardId, teamId: _teamId, readOnly: !_canWrite),
                _NotesTab(
                  cardId: _cardId,
                  teamId: _teamId,
                  readOnly: _archived || role == null,
                  advisorMode: role == 'pembimbing',
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

class _RoleNote extends StatelessWidget {
  const _RoleNote({required this.archived, required this.role, this.onRestore});

  final bool archived;
  final String? role;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Tone tone, String text) = archived
        ? (Icons.inventory_2_rounded, Tone.neutral, 'Card ini diarsipkan dan hanya bisa dibaca.')
        : role == 'pembimbing'
            ? (Icons.school_rounded, Tone.lavender, 'Kamu pembimbing lomba ini: bisa membaca dan memberi masukan di Catatan.')
            : role == 'tamu'
                ? (Icons.person_add_alt_1_rounded, Tone.lavender, 'Kamu tamu di lomba ini: bisa mengisi card ini saja.')
                : (Icons.lock_clock_rounded, Tone.coral, 'Aksesmu ke card ini sudah tidak aktif.');
    final t = context.hc.tone(tone);
    return FlatCard(
      color: t.soft,
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      child: Row(children: [
        Icon(icon, size: 20, color: t.ink),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: context.tt.bodyMedium?.copyWith(color: t.ink))),
        if (onRestore != null) PillButton(label: 'Pulihkan', kind: PillKind.primary, onPressed: onRestore),
      ]),
    );
  }
}

Future<void> _openUrl(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(normalizeUrl(url)), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showMessage(context, 'Link tidak bisa dibuka');
}

/// Membuat undangan sekali pakai untuk satu card lalu menampilkan tokennya.
Future<void> inviteToCard(BuildContext context, {required String teamId, required String cardId, required String kind}) async {
  String? token;
  final ok = await runAction(
    context,
    () async => token = await cardRepo.createCardInvite(teamId: teamId, cardId: cardId, kind: kind),
  );
  if (!ok || token == null || !context.mounted) return;
  final who = kind == 'pembimbing' ? 'pembimbing' : 'tamu';
  await showHihuSheet<void>(
    context,
    builder: (sheetContext) {
      final hc = sheetContext.hc;
      Widget step(int n, String text) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hc.ink, shape: BoxShape.circle),
                child: Text('$n', style: sheetContext.tt.labelMedium?.copyWith(color: hc.paper)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: sheetContext.tt.bodyMedium))),
            ]),
          );
      return SheetBody(
        title: 'Undangan $who siap',
        children: [
          FlatCard(
            color: hc.anchor,
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              token!,
              style: sheetContext.tt.bodyMedium?.copyWith(color: Brand.lime, letterSpacing: 0.5, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          step(1, 'Salin token ini dan kirim ke $who lewat WA.'),
          step(2, 'Dia masuk Hihu Lomba dengan Gmail-nya, lalu buka Tim > Gabung.'),
          step(3, 'Tempel token. Berlaku 7 hari dan hanya untuk satu orang.'),
        ],
        actions: [
          PillButton(
            label: 'Salin token',
            icon: Icons.content_copy_rounded,
            kind: PillKind.accent,
            large: true,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: token!));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              if (context.mounted) showMessage(context, 'Token disalin');
            },
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Ringkasan
// ---------------------------------------------------------------------------

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.card, required this.readOnly, required this.canManagePeople});

  final Map<String, dynamic> card;
  final bool readOnly;
  final bool canManagePeople;

  String get _cardId => card['id'] as String;

  Future<void> _editField(BuildContext context, String column, String title, String hint) async {
    final value = await askText(
      context,
      title: title,
      hint: hint,
      initial: card[column] as String?,
      maxLines: column == 'guidebook_url' ? 1 : 5,
      capitalization: column == 'guidebook_url' ? TextCapitalization.none : TextCapitalization.sentences,
      keyboardType: column == 'guidebook_url' ? TextInputType.url : null,
    );
    if (value == null || !context.mounted) return;
    final clean = column == 'guidebook_url' ? normalizeUrl(value) : value;
    await runAction(context, () => cardRepo.updateFields(_cardId, {column: clean}));
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (status != 'selesai') {
      await runAction(context, () => cardRepo.setStatus(_cardId, status));
      return;
    }
    final result = await showOptionsSheet<String>(
      context,
      title: 'Bagaimana hasilnya?',
      message: 'Hasil ini masuk ke riwayat prestasi tim.',
      options: [
        for (final e in cardResultLabels.entries)
          SheetOption(e.key, e.value, resultVisual(e.key).icon, tone: resultVisual(e.key).tone),
      ],
    );
    if (result == null || !context.mounted) return;
    int? rank;
    if (result == 'juara') {
      final pick = await showOptionsSheet<String>(
        context,
        title: 'Juara berapa?',
        options: const [
          SheetOption('1', 'Juara 1', Icons.emoji_events_rounded, tone: Tone.lime),
          SheetOption('2', 'Juara 2', Icons.emoji_events_rounded, tone: Tone.blue),
          SheetOption('3', 'Juara 3', Icons.emoji_events_rounded, tone: Tone.lavender),
          SheetOption('lain', 'Peringkat lain', Icons.military_tech_rounded),
        ],
      );
      if (pick == null || !context.mounted) return;
      if (pick == 'lain') {
        final text = await askText(context, title: 'Peringkat berapa?', hint: 'Angka, mis. 4', keyboardType: TextInputType.number);
        if (!context.mounted) return;
        rank = int.tryParse((text ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
      } else {
        rank = int.tryParse(pick);
      }
    }
    final ok = await runAction(context, () => cardRepo.setStatus(_cardId, 'selesai', result: result, rank: rank));
    if (!ok || !context.mounted) return;
    // Akhir yang berkesan (Peak-End Rule), juga saat tidak lolos.
    switch (result) {
      case 'juara':
        await showCelebration(context,
            title: rank == null ? 'Juara!' : 'Juara $rank!',
            message: 'Tercatat di prestasi tim. Bangga!',
            group: [(Cast.heksa, Pose.senang), (Cast.koko, Pose.juara), (Cast.semi, Pose.senang)]);
      case 'finalis':
        await showCelebration(context,
            title: 'Finalis!',
            message: 'Langkah besar. Tercatat di prestasi tim.',
            group: [(Cast.semi, Pose.senang), (Cast.koko, Pose.senang)]);
      case 'tidak_lolos':
        showMessage(context, 'Tercatat. Tulis pelajarannya di Catatan supaya lomba berikutnya lebih kuat.');
      default:
        showMessage(context, 'Card ditandai selesai.');
    }
  }

  Future<void> _addStage(BuildContext context) async {
    final title = await askText(context, title: 'Tahap baru', hint: 'Mis. Pengumpulan abstrak', confirm: 'Lanjut');
    if (title == null || !context.mounted) return;
    final due = await pickDeadline(context, help: 'Deadline "$title" (boleh dilewati)');
    if (!context.mounted) return;
    await runAction(
      context,
      () => taskRepo.addStage(cardId: _cardId, teamId: card['team_id'] as String, title: title, dueAt: due),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = card['status'] as String? ?? 'diincar';
    return AppearScope(
      child: Live<Rows>(
        stream: () => taskRepo.watchStages(_cardId),
        builder: (context, stages) => Live<Rows>(
          stream: () => taskRepo.watchTasks(_cardId),
          builder: (context, tasks) {
            final progress = computeProgress(stages: stages, tasks: tasks);
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 40),
              children: [
                Appear(
                  index: 0,
                  child: _ProgressHero(card: card, progress: progress, tasks: tasks, readOnly: readOnly),
                ),
                const SectionTitle('Status'),
                Appear(
                  index: 1,
                  child: _StatusStepper(
                    status: status,
                    onChange: readOnly ? null : (s) => _changeStatus(context, s),
                  ),
                ),
                const SectionTitle('Objektif'),
                Appear(
                  index: 2,
                  child: FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(children: [
                      _FieldRow(card: card, column: 'target', label: 'Target', hint: 'Mis. lolos final, juara 1',
                          icon: Icons.flag_rounded, tone: Tone.lime, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'main_idea', label: 'Ide atau judul utama', hint: 'Satu kalimat',
                          icon: Icons.lightbulb_rounded, tone: Tone.lavender, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'criteria', label: 'Kriteria penilaian', hint: 'Salin dari guidebook',
                          icon: Icons.checklist_rounded, tone: Tone.blue, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'organizer', label: 'Penyelenggara', hint: 'Mis. BEM Universitas X',
                          icon: Icons.apartment_rounded, tone: Tone.neutral, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'guidebook_url', label: 'Link guidebook', hint: 'Tempel link PDF/Drive',
                          icon: Icons.link_rounded, tone: Tone.coral, onEdit: readOnly ? null : _editField, last: true),
                    ]),
                  ),
                ),
                SectionTitle(
                  'Timeline',
                  count: stages.isEmpty ? null : stages.length,
                  action: readOnly ? null : '+ Tahap',
                  onAction: readOnly ? null : () => _addStage(context),
                ),
                Appear(
                  index: 3,
                  child: stages.isEmpty
                      ? const EmptyState(
                          compact: true,
                          pose: Pose.mikir,
                          who: Cast.koko,
                          title: 'Belum ada tahap',
                          message: 'Tambahkan tahap dari guidebook lomba, lengkap dengan deadline-nya.',
                        )
                      : FlatCard(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                          child: Column(children: [
                            for (var i = 0; i < stages.length; i++)
                              _StageRow(
                                stage: stages[i],
                                first: i == 0,
                                last: i == stages.length - 1,
                                current: stages[i]['id'] == progress.stageId,
                                readOnly: readOnly,
                              ),
                          ]),
                        ),
                ),
                _PeopleSection(cardId: _cardId, teamId: card['team_id'] as String, canManage: canManagePeople),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Pilih deadline (dianggap akhir hari, 23.59 waktu HP).
Future<DateTime?> pickDeadline(BuildContext context, {String? help, DateTime? initial}) async {
  final now = DateTime.now();
  final first = now.subtract(const Duration(days: 365));
  final last = now.add(const Duration(days: 730));
  var start = initial ?? now;
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;
  final date = await showDatePicker(
    context: context,
    helpText: help ?? 'Pilih deadline',
    initialDate: start,
    firstDate: first,
    lastDate: last,
  );
  return date == null ? null : DateTime(date.year, date.month, date.day, 23, 59);
}

/// Kartu jangkar: tahap sekarang, hitung mundur besar, progres bersegmen,
/// dan tanda bahaya hanya jika ada (Selective Attention).
class _ProgressHero extends StatelessWidget {
  const _ProgressHero({required this.card, required this.progress, required this.tasks, required this.readOnly});

  final Map<String, dynamic> card;
  final CardProgress progress;
  final Rows tasks;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final total = tasks.length;
    final done = tasks.where((t) => t['done_at'] != null).length;
    final finished = card['status'] == 'selesai' && card['result'] != null;
    final due = progress.stageDue;

    if (finished) {
      final result = card['result'] as String?;
      final pose = result == 'juara' ? Pose.juara : (result == 'finalis' ? Pose.senang : Pose.baca);
      return _AnchorBox(
        pose: pose,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hasil lomba', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
          const SizedBox(height: 4),
          Text(resultText(result, card['result_rank']), style: context.tt.displayMedium?.copyWith(color: Brand.lime)),
          const SizedBox(height: 6),
          Text(
            result == 'juara' || result == 'finalis'
                ? 'Tercatat di prestasi tim.'
                : 'Pelajarannya bisa dicatat di tab Catatan.',
            style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
          ),
        ]),
      );
    }

    final pose = poseFor(
      overdue: progress.overdueCount,
      due: due,
      done: done,
      total: total,
      hasStage: progress.stageTitle != null,
    );
    return _AnchorBox(
      pose: pose,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tahap sekarang', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
        const SizedBox(height: 4),
        Text(
          progress.stageTitle ?? 'Belum ada tahap aktif',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.tt.titleLarge?.copyWith(color: hc.onAnchor),
        ),
        const SizedBox(height: 10),
        if (due != null)
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(countdownParts(due).$1, style: context.tt.displayMedium?.copyWith(color: due.isBefore(DateTime.now()) ? hc.tone(Tone.coral).strong : Brand.lime, height: 1)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                '${countdownParts(due).$2}  ·  ${formatDate(due)}',
                style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted),
              ),
            ),
          ])
        else if (progress.stageId != null && !readOnly)
          PillButton(
            label: 'Atur deadline tahap ini',
            icon: Icons.event_rounded,
            kind: PillKind.onAnchor,
            onPressed: () async {
              final picked = await pickDeadline(context, help: 'Deadline "${progress.stageTitle}"');
              if (picked != null && context.mounted) {
                await runAction(context, () => taskRepo.setStageDue(progress.stageId!, picked));
              }
            },
          ),
        const SizedBox(height: 16),
        ProgressSegments(done: done, total: total, fill: Brand.lime, track: hc.onAnchor.withValues(alpha: 0.16)),
        const SizedBox(height: 8),
        Text(progressLine(done, total), style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted)),
        if (progress.hasWarnings) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (progress.overdueCount > 0)
              Tag('${progress.overdueCount} lewat tenggat', tone: Tone.coral, icon: Icons.warning_rounded, strong: true),
            if (progress.missingRequirements > 0)
              Tag('${progress.missingRequirements} persyaratan belum dilampiri', tone: Tone.lavender, icon: Icons.attach_file_rounded, strong: true),
          ]),
        ],
      ]),
    );
  }
}

class _AnchorBox extends StatelessWidget {
  const _AnchorBox({required this.child, required this.pose});

  final Widget child;
  final Pose pose;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(hRadius),
      child: Container(
        color: context.hc.anchor,
        child: Stack(children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 20), child: child),
          Positioned(right: -18, top: -6, child: Mascot(pose, who: Cast.koko, size: 104, onDark: true)),
        ]),
      ),
    );
  }
}

/// Status sebagai langkah yang tersambung garis (Law of Uniform Connectedness):
/// posisi sekarang dan arah selanjutnya terlihat sekaligus.
class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.status, required this.onChange});

  final String status;
  final ValueChanged<String>? onChange;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final keys = cardStatusLabels.keys.toList();
    final found = keys.indexOf(status);
    final current = found < 0 ? 0 : found;
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < keys.length; i++)
          Expanded(
            child: Pressable(
              onTap: onChange == null || i == current ? null : () => onChange!(keys[i]),
              semanticLabel: 'Ubah status ke ${cardStatusLabels[keys[i]]}',
              child: Column(children: [
                Row(children: [
                  Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i <= current ? Brand.lime : hc.line))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: i < current ? Brand.lime : (i == current ? hc.ink : hc.card),
                      shape: BoxShape.circle,
                      border: Border.all(color: i <= current ? Colors.transparent : hc.line, width: 2),
                    ),
                    child: i < current
                        ? const Icon(Icons.check_rounded, size: 18, color: Brand.ink)
                        : i == current
                            ? Icon(statusVisual(keys[i]).icon, size: 16, color: hc.paper)
                            : null,
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == keys.length - 1 ? Colors.transparent : (i < current ? Brand.lime : hc.line),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  cardStatusLabels[keys[i]] ?? '',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: context.tt.labelMedium?.copyWith(
                    color: i == current ? hc.ink : hc.ink3,
                    fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

typedef _EditField = Future<void> Function(BuildContext context, String column, String title, String hint);

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.card,
    required this.column,
    required this.label,
    required this.hint,
    required this.icon,
    required this.tone,
    required this.onEdit,
    this.last = false,
  });

  final Map<String, dynamic> card;
  final String column;
  final String label;
  final String hint;
  final IconData icon;
  final Tone tone;
  final _EditField? onEdit;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final value = (card[column] as String?)?.trim() ?? '';
    final empty = value.isEmpty;
    final isLink = column == 'guidebook_url' && !empty;
    return Column(children: [
      Pressable(
        onTap: onEdit == null ? (isLink ? () => _openUrl(context, value) : null) : () => onEdit!(context, column, label, hint),
        scale: 0.985,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(icon, tone: tone, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
                const SizedBox(height: 2),
                Text(
                  empty ? (onEdit == null ? '-' : hint) : value,
                  maxLines: column == 'guidebook_url' ? 1 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodyLarge?.copyWith(
                    color: empty ? hc.ink3 : (isLink ? hc.tone(Tone.blue).ink : hc.ink),
                    fontStyle: empty ? FontStyle.italic : null,
                  ),
                ),
              ]),
            ),
            if (isLink)
              CircleIconButton(
                icon: Icons.open_in_new_rounded,
                tooltip: 'Buka guidebook',
                size: 40,
                background: hc.muted,
                onPressed: () => _openUrl(context, value),
              )
            else if (onEdit != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Icon(empty ? Icons.add_rounded : Icons.edit_rounded, size: 18, color: hc.ink3),
              ),
          ]),
        ),
      ),
      if (!last) Divider(height: 1, indent: 48, color: hc.line),
    ]);
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.first,
    required this.last,
    required this.current,
    required this.readOnly,
  });

  final Map<String, dynamic> stage;
  final bool first;
  final bool last;
  final bool current;
  final bool readOnly;

  Future<void> _actions(BuildContext context) async {
    final id = stage['id'] as String;
    final title = stage['title'] as String? ?? 'Tahap';
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      message: due == null ? 'Belum bertanggal' : '${formatDate(due)} · ${relativeDays(due)}',
      options: [
        SheetOption('date', due == null ? 'Atur deadline' : 'Ubah deadline', Icons.event_rounded, tone: Tone.blue),
        if (outcome != 'lolos') const SheetOption('lolos', 'Tandai lolos', Icons.check_circle_rounded, tone: Tone.lime),
        if (outcome != 'gugur') const SheetOption('gugur', 'Tandai gugur', Icons.cancel_rounded, tone: Tone.coral),
        if (outcome != null) const SheetOption('reset', 'Belum ada hasil', Icons.radio_button_unchecked_rounded),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'date':
        final picked = await pickDeadline(context, help: 'Deadline "$title"', initial: due);
        if (picked != null && context.mounted) await runAction(context, () => taskRepo.setStageDue(id, picked));
      case 'lolos':
        final ok = await runAction(context, () => taskRepo.setStageOutcome(id, 'lolos'));
        if (ok && context.mounted) {
          HapticFeedback.mediumImpact();
          showMessage(context, 'Lolos! Lanjut ke tahap berikutnya.');
        }
      case 'gugur':
        await runAction(context, () => taskRepo.setStageOutcome(id, 'gugur'),
            success: 'Tercatat. Jangan lupa tandai hasil akhir card ini.');
      case 'reset':
        await runAction(context, () => taskRepo.setStageOutcome(id, null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    final Color dotColor;
    final Widget? dotIcon;
    if (outcome == 'lolos') {
      dotColor = Brand.lime;
      dotIcon = const Icon(Icons.check_rounded, size: 14, color: Brand.ink);
    } else if (outcome == 'gugur') {
      dotColor = hc.tone(Tone.coral).strong;
      dotIcon = const Icon(Icons.close_rounded, size: 14, color: Brand.ink);
    } else if (current) {
      dotColor = Brand.blue;
      dotIcon = null;
    } else {
      dotColor = hc.muted;
      dotIcon = null;
    }
    return Pressable(
      onTap: readOnly ? null : () => _actions(context),
      scale: 0.985,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 24,
            child: Column(children: [
              Container(width: 2, height: 4, color: first ? Colors.transparent : hc.line),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: current ? Border.all(color: hc.tone(Tone.blue).soft, width: 4) : null,
                ),
                child: dotIcon,
              ),
              Expanded(child: Container(width: 2, color: last ? Colors.transparent : hc.line)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3, bottom: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  stage['title'] as String? ?? '',
                  style: context.tt.titleSmall?.copyWith(color: outcome == null || current ? hc.ink : hc.ink2),
                ),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  if (due != null)
                    Tag('${formatDate(due)} · ${relativeDays(due)}', tone: outcome == null ? dueTone(due) : Tone.neutral)
                  else if (!readOnly)
                    const Tag('Atur deadline', tone: Tone.blue, icon: Icons.event_rounded)
                  else
                    const Tag('Belum bertanggal'),
                  if (outcome != null)
                    Tag(stageOutcomeLabels[outcome] ?? outcome, tone: outcome == 'lolos' ? Tone.lime : Tone.coral, strong: true),
                  if (current && outcome == null) const Tag('Sekarang', tone: Tone.blue, strong: true),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Pembimbing dan tamu, dengan tombol undang yang langsung terlihat.
class _PeopleSection extends StatelessWidget {
  const _PeopleSection({required this.cardId, required this.teamId, required this.canManage});

  final String cardId;
  final String teamId;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => cardRepo.watchCardPeople(cardId),
      builder: (context, people) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle('Pembimbing & tamu', count: people.isEmpty ? null : people.length),
          if (people.isEmpty)
            Text(
              canManage
                  ? 'Pembimbing bisa membaca dan memberi masukan. Tamu adalah orang luar tim yang ikut lomba ini saja.'
                  : 'Belum ada pembimbing atau tamu.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
            )
          else
            FlatCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(children: [
                for (final p in people)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Avatar(p['display_name'] as String?, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(p['display_name'] as String? ?? 'Pengguna',
                            style: context.tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Tag(p['role'] == 'pembimbing' ? 'Pembimbing' : 'Tamu', tone: Tone.lavender),
                      if (canManage)
                        CircleIconButton(
                          icon: Icons.person_remove_rounded,
                          tooltip: 'Cabut akses',
                          size: 40,
                          background: Colors.transparent,
                          onPressed: () async {
                            final ok = await confirmDialog(
                              context,
                              title: 'Cabut akses ${p['display_name'] ?? ''}?',
                              message: 'Dia tidak bisa membuka card ini lagi. Tugas tamu yang belum selesai menjadi belum ditugaskan.',
                              confirm: 'Cabut akses',
                            );
                            if (ok && context.mounted) {
                              await runAction(context, () => cardRepo.removeCardAccess(p['id'] as String));
                            }
                          },
                        ),
                    ]),
                  ),
              ]),
            ),
          if (canManage) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              PillButton(
                label: 'Undang pembimbing',
                icon: Icons.school_rounded,
                kind: PillKind.soft,
                onPressed: () => inviteToCard(context, teamId: teamId, cardId: cardId, kind: 'pembimbing'),
              ),
              PillButton(
                label: 'Undang tamu',
                icon: Icons.person_add_alt_1_rounded,
                kind: PillKind.soft,
                onPressed: () => inviteToCard(context, teamId: teamId, cardId: cardId, kind: 'tamu'),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// To-do per kategori
// ---------------------------------------------------------------------------

enum _TaskFilter { semua, punyaku, tanpaPj }

class _TasksTab extends StatefulWidget {
  const _TasksTab({required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  _TaskFilter _filter = _TaskFilter.semua;

  /// Kategori yang tugas selesainya sedang dibuka (bawaannya tersembunyi:
  /// yang belum selesai lebih diingat dan diperhatikan, Zeigarnik Effect).
  final Set<String> _showDone = {};

  bool _passes(Map<String, dynamic> t) => switch (_filter) {
        _TaskFilter.semua => true,
        _TaskFilter.punyaku => t['assignee_id'] == currentUserId,
        _TaskFilter.tanpaPj => t['assignee_id'] == null,
      };

  Future<void> _toggle(Map<String, dynamic> t, bool done, int openInCard) async {
    final id = t['id'] as String;
    final ok = await runAction(context, () => taskRepo.setDone(id, done));
    if (!ok || !mounted || !done) return;
    if (openInCard == 1) {
      await showCelebration(context,
          title: 'Semua tugas beres!', message: 'Card ini tidak punya tugas terbuka lagi.', who: Cast.koko);
    } else {
      showMessage(context, 'Tugas selesai', actionLabel: 'Batal', onAction: () => taskRepo.setDone(id, false));
    }
  }

  Future<void> _actions(Map<String, dynamic> t, Rows members) async {
    final id = t['id'] as String;
    final title = t['title'] as String? ?? 'Tugas';
    final needs = asInt(t['requires_attachment']) == 1 && t['done_at'] == null;
    final due = parseTime(t['due_at']);
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      options: [
        if (needs) const SheetOption('attach', 'Lampirkan link', Icons.attach_file_rounded, subtitle: 'Persyaratan langsung selesai', tone: Tone.lavender),
        SheetOption('assign', 'Penanggung jawab', Icons.person_rounded, subtitle: t['assignee_name'] as String? ?? 'Belum ada', tone: Tone.blue),
        SheetOption('due', 'Tenggat', Icons.schedule_rounded, subtitle: due == null ? 'Belum ada' : '${formatDate(due)} · ${relativeDays(due)}', tone: Tone.lime),
        const SheetOption('delete', 'Hapus tugas', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'attach':
        await attachLinkFlow(context, cardId: widget.cardId, teamId: widget.teamId, taskId: id, title: title);
      case 'assign':
        final pickedUser = await showOptionsSheet<String>(
          context,
          title: 'Siapa yang pegang?',
          options: [
            for (final m in members)
              SheetOption(
                m['user_id'] as String,
                _personLabel(m),
                Icons.person_rounded,
                tone: toneFor(m['display_name'] as String?),
              ),
            const SheetOption('', 'Belum ada penanggung jawab', Icons.person_off_rounded),
          ],
        );
        if (pickedUser == null || !mounted) return;
        await runAction(context, () => taskRepo.assign(id, pickedUser.isEmpty ? null : pickedUser));
      case 'due':
        final pickedDue = await pickDeadline(context, help: 'Tenggat "$title"', initial: due);
        if (pickedDue != null && mounted) await runAction(context, () => taskRepo.setDue(id, pickedDue));
      case 'delete':
        // Hapus langsung dengan opsi batal: lebih cepat dan tetap aman (Postel's Law).
        final deleted = await runAction(context, () => taskRepo.softDelete(id));
        if (deleted && mounted) {
          showMessage(context, 'Tugas dihapus', actionLabel: 'Batal', onAction: () => taskRepo.restore(id));
        }
    }
  }

  Future<void> _add(Rows categories, Rows members, Rows stages, {String? categoryId}) async {
    await showHihuSheet<void>(
      context,
      builder: (_) => _NewTaskSheet(
        cardId: widget.cardId,
        teamId: widget.teamId,
        categories: categories,
        members: members,
        stages: stages,
        categoryId: categoryId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => taskRepo.watchCategories(widget.cardId),
      builder: (context, categories) => Live<Rows>(
        stream: () => taskRepo.watchAssignable(widget.cardId, widget.teamId),
        builder: (context, members) => Live<Rows>(
          stream: () => taskRepo.watchStages(widget.cardId),
          builder: (context, stages) => Live<Rows>(
            stream: () => taskRepo.watchTasks(widget.cardId),
            builder: (context, tasks) {
              final done = tasks.where((t) => t['done_at'] != null).length;
              final openInCard = tasks.length - done;
              final groups = <String?, List<Map<String, dynamic>>>{};
              for (final t in tasks) {
                groups.putIfAbsent(t['category_id'] as String?, () => []).add(t);
              }
              int openCount(_TaskFilter f) => tasks.where((t) {
                    if (t['done_at'] != null) return false;
                    return switch (f) {
                      _TaskFilter.semua => true,
                      _TaskFilter.punyaku => t['assignee_id'] == currentUserId,
                      _TaskFilter.tanpaPj => t['assignee_id'] == null,
                    };
                  }).length;

              final sections = <Widget>[];
              for (var i = 0; i < categories.length; i++) {
                final c = categories[i];
                sections.add(_category(
                  context,
                  key: c['id'] as String,
                  name: c['name'] as String? ?? 'Kategori',
                  visual: categoryVisual(c['name'] as String? ?? '', i),
                  tasks: groups[c['id']] ?? const [],
                  members: members,
                  openInCard: openInCard,
                  onAdd: widget.readOnly ? null : () => _add(categories, members, stages, categoryId: c['id'] as String),
                ));
              }
              final loose = groups[null] ?? const <Map<String, dynamic>>[];
              if (loose.isNotEmpty) {
                sections.add(_category(
                  context,
                  key: '_',
                  name: 'Tanpa kategori',
                  visual: const Visual(Icons.category_rounded, Tone.neutral),
                  tasks: loose,
                  members: members,
                  openInCard: openInCard,
                  onAdd: null,
                ));
              }

              return Stack(children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 110),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Row(children: [
                        Expanded(child: ProgressSegments(done: done, total: tasks.length)),
                        const SizedBox(width: 12),
                        Text(progressLine(done, tasks.length), style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
                      ]),
                    ),
                    const SizedBox(height: 14),
                    PillRow(children: [
                      for (final f in _TaskFilter.values)
                        ChoicePill(
                          label: switch (f) {
                            _TaskFilter.semua => 'Semua',
                            _TaskFilter.punyaku => 'Tugasku',
                            _TaskFilter.tanpaPj => 'Belum ada PJ',
                          },
                          count: openCount(f),
                          selected: _filter == f,
                          onTap: () => setState(() => _filter = f),
                        ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections),
                    ),
                  ],
                ),
                if (!widget.readOnly)
                  Positioned(
                    right: hPage,
                    bottom: 16,
                    child: SafeArea(
                      top: false,
                      child: PillButton(
                        label: 'Tugas baru',
                        icon: Icons.add_rounded,
                        kind: PillKind.accent,
                        large: true,
                        onPressed: () => _add(categories, members, stages),
                      ),
                    ),
                  ),
              ]);
            },
          ),
        ),
      ),
    );
  }

  Widget _category(
    BuildContext context, {
    required String key,
    required String name,
    required Visual visual,
    required List<Map<String, dynamic>> tasks,
    required Rows members,
    required int openInCard,
    required VoidCallback? onAdd,
  }) {
    final hc = context.hc;
    final visible = tasks.where(_passes).toList();
    final open = visible.where((t) => t['done_at'] == null).toList();
    final closed = visible.where((t) => t['done_at'] != null).toList();
    final doneAll = tasks.where((t) => t['done_at'] != null).length;
    final showDone = _showDone.contains(key);
    if (_filter != _TaskFilter.semua && open.isEmpty && closed.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: context.tt.titleMedium)),
          Text('$doneAll/${tasks.length}', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
        ]),
        const SizedBox(height: 10),
        FlatCard(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (open.isEmpty && closed.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                child: Text('Belum ada tugas.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
              ),
            for (var i = 0; i < open.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 52, color: hc.line),
              _row(open[i], members, openInCard),
            ],
            if (closed.isNotEmpty) ...[
              if (open.isNotEmpty) Divider(height: 1, indent: 52, color: hc.line),
              Pressable(
                onTap: () => setState(() => showDone ? _showDone.remove(key) : _showDone.add(key)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                  child: Row(children: [
                    Icon(showDone ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20, color: hc.ink3),
                    const SizedBox(width: 10),
                    Text('${closed.length} selesai', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
                  ]),
                ),
              ),
              if (showDone)
                for (final t in closed) _row(t, members, openInCard),
            ],
            if (onAdd != null) ...[
              Divider(height: 1, indent: 12, color: hc.line),
              Pressable(
                onTap: onAdd,
                semanticLabel: 'Tambah tugas di $name',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                  child: Row(children: [
                    Icon(Icons.add_rounded, size: 20, color: hc.tone(Tone.blue).ink),
                    const SizedBox(width: 10),
                    Text('Tambah di $name', style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.blue).ink)),
                  ]),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _row(Map<String, dynamic> t, Rows members, int openInCard) {
    final hc = context.hc;
    final done = t['done_at'] != null;
    final needs = asInt(t['requires_attachment']) == 1;
    final due = parseTime(t['due_at']);
    final assignee = t['assignee_name'] as String?;
    return TaskRow(
      title: t['title'] as String? ?? '',
      done: done,
      needsAttachment: needs,
      onToggle: widget.readOnly ? null : (v) => _toggle(t, v, openInCard),
      onAttach: widget.readOnly
          ? null
          : () => attachLinkFlow(
                context,
                cardId: widget.cardId,
                teamId: widget.teamId,
                taskId: t['id'] as String,
                title: t['title'] as String? ?? '',
              ),
      onTap: widget.readOnly ? null : () => _actions(t, members),
      meta: [
        if (t['assignee_id'] != null)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Avatar(assignee, size: 20),
            const SizedBox(width: 6),
            Text(
              t['assignee_id'] == currentUserId ? 'Kamu' : (assignee ?? 'Pengguna'),
              style: context.tt.labelMedium?.copyWith(color: hc.ink2),
            ),
          ])
        else
          const Tag('Belum ada PJ'),
        if (due != null) dueTag(due, done: done),
        if (needs && !done) const Tag('Perlu lampiran', tone: Tone.lavender, icon: Icons.attach_file_rounded),
        if (needs && done) const Tag('Terlampir', tone: Tone.lime, icon: Icons.check_rounded),
      ],
    );
  }
}

/// Tambah tugas dengan isian bawaan yang masuk akal (Tesler's Law): kategori
/// dari tempat tombol ditekan, penanggung jawab = aku, tenggat = H-1 tahap
/// (Parkinson's Law: pekerjaan punya batas waktu sejak awal).
class _NewTaskSheet extends StatefulWidget {
  const _NewTaskSheet({
    required this.cardId,
    required this.teamId,
    required this.categories,
    required this.members,
    required this.stages,
    this.categoryId,
  });

  final String cardId;
  final String teamId;
  final Rows categories;
  final Rows members;
  final Rows stages;
  final String? categoryId;

  @override
  State<_NewTaskSheet> createState() => _NewTaskSheetState();
}

enum _DueChoice { none, today, tomorrow, threeDays, beforeStage, custom }

class _NewTaskSheetState extends State<_NewTaskSheet> {
  final _title = TextEditingController();
  final _focus = FocusNode();
  String? _categoryId;
  String? _assigneeId;
  _DueChoice _due = _DueChoice.none;
  DateTime? _custom;
  DateTime? _stageDue;
  int _added = 0;

  @override
  void initState() {
    super.initState();
    final cats = widget.categories;
    if (widget.categoryId != null) {
      _categoryId = widget.categoryId;
    } else if (cats.isNotEmpty) {
      // Bawaan: kategori kedua (setelah Administrasi, yang berisi persyaratan).
      _categoryId = (cats.length > 1 && cats.first['name'] == adminCategory ? cats[1] : cats.first)['id'] as String;
    }
    if (widget.members.any((m) => m['user_id'] == currentUserId)) _assigneeId = currentUserId;

    final progress = computeProgress(stages: widget.stages, tasks: const []);
    final stageDue = progress.stageDue;
    if (stageDue != null && stageDue.difference(DateTime.now()).inHours > 36) {
      _stageDue = stageDue.subtract(const Duration(days: 1));
      _due = _DueChoice.beforeStage;
    }
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  DateTime? get _dueAt {
    final now = DateTime.now();
    DateTime endOf(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59);
    return switch (_due) {
      _DueChoice.none => null,
      _DueChoice.today => endOf(now),
      _DueChoice.tomorrow => endOf(now.add(const Duration(days: 1))),
      _DueChoice.threeDays => endOf(now.add(const Duration(days: 3))),
      _DueChoice.beforeStage => _stageDue,
      _DueChoice.custom => _custom,
    };
  }

  Future<void> _save({required bool again}) async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final ok = await runAction(
      context,
      () => taskRepo.addTask(
        cardId: widget.cardId,
        teamId: widget.teamId,
        title: title,
        categoryId: _categoryId,
        assigneeId: _assigneeId,
        dueAt: _dueAt,
      ),
    );
    if (!ok || !mounted) return;
    if (again) {
      // Tetap di sheet untuk tugas berikutnya; pilihan lain dipertahankan (Flow).
      setState(() => _added++);
      _title.clear();
      _focus.requestFocus();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickCustom() async {
    final picked = await pickDeadline(context, help: 'Tenggat tugas', initial: _custom);
    if (picked != null && mounted) {
      setState(() {
        _custom = picked;
        _due = _DueChoice.custom;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTitle = _title.text.trim().isNotEmpty;
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(text, style: context.tt.titleSmall),
        );
    return SheetBody(
      title: 'Tugas baru',
      message: _added == 0 ? null : '$_added tugas ditambahkan. Lanjut yang berikutnya?',
      children: [
        TextField(
          controller: _title,
          focusNode: _focus,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: 'Apa yang harus dikerjakan?'),
          onSubmitted: (_) => _save(again: true),
        ),
        if (widget.categories.isNotEmpty) ...[
          label('Kategori'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in widget.categories)
              ChoicePill(
                label: c['name'] as String? ?? '',
                selected: _categoryId == c['id'],
                onTap: () => setState(() => _categoryId = c['id'] as String),
              ),
          ]),
        ],
        label('Penanggung jawab'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in widget.members)
            ChoicePill(
              label: m['user_id'] == currentUserId ? 'Aku' : _personLabel(m),
              selected: _assigneeId == m['user_id'],
              onTap: () => setState(() => _assigneeId = m['user_id'] as String),
            ),
          ChoicePill(label: 'Belum ada', selected: _assigneeId == null, onTap: () => setState(() => _assigneeId = null)),
        ]),
        label('Tenggat'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (_stageDue != null)
            ChoicePill(
              label: 'H-1 tahap (${formatDate(_stageDue)})',
              selected: _due == _DueChoice.beforeStage,
              onTap: () => setState(() => _due = _DueChoice.beforeStage),
            ),
          ChoicePill(label: 'Hari ini', selected: _due == _DueChoice.today, onTap: () => setState(() => _due = _DueChoice.today)),
          ChoicePill(label: 'Besok', selected: _due == _DueChoice.tomorrow, onTap: () => setState(() => _due = _DueChoice.tomorrow)),
          ChoicePill(label: '3 hari', selected: _due == _DueChoice.threeDays, onTap: () => setState(() => _due = _DueChoice.threeDays)),
          ChoicePill(
            label: _due == _DueChoice.custom && _custom != null ? formatDate(_custom) : 'Pilih tanggal',
            icon: Icons.event_rounded,
            selected: _due == _DueChoice.custom,
            onTap: _pickCustom,
          ),
          ChoicePill(label: 'Tanpa tenggat', selected: _due == _DueChoice.none, onTap: () => setState(() => _due = _DueChoice.none)),
        ]),
      ],
      actions: [
        PillButton(
          label: 'Simpan',
          large: true,
          expand: true,
          onPressed: hasTitle ? () => _save(again: false) : null,
        ),
        PillButton(
          label: 'Simpan & tambah lagi',
          kind: PillKind.soft,
          large: true,
          expand: true,
          onPressed: hasTitle ? () => _save(again: true) : null,
        ),
      ],
    );
  }
}

String _personLabel(Map<String, dynamic> person) {
  final name = person['display_name'] as String? ?? 'Pengguna';
  return person['kind'] == 'tamu' ? '$name (tamu)' : name;
}

// ---------------------------------------------------------------------------
// Catatan dan keputusan
// ---------------------------------------------------------------------------

/// Catatan seperti percakapan (pola yang sudah akrab, Jakob's Law), dengan
/// warna per jenis: keputusan selalu lime (Law of Similarity).
class _NotesTab extends StatefulWidget {
  const _NotesTab({
    required this.cardId,
    required this.teamId,
    required this.readOnly,
    required this.advisorMode,
  });

  final String cardId;
  final String teamId;
  final bool readOnly;

  /// Pembimbing hanya menulis komentar/masukan dan tidak menyematkan.
  final bool advisorMode;

  @override
  State<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<_NotesTab> {
  final _body = TextEditingController();
  late String _kind = _kinds.first;

  List<String> get _kinds => widget.advisorMode ? const ['masukan', 'komentar'] : const ['catatan', 'keputusan'];

  @override
  void initState() {
    super.initState();
    _body.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: widget.cardId, teamId: widget.teamId, kind: _kind, body: body),
    );
    if (ok && mounted) {
      _body.clear();
      if (_kind == 'keputusan') showMessage(context, 'Keputusan tercatat. Sematkan jika penting untuk semua.');
      setState(() => _kind = _kinds.first);
    }
  }

  Future<void> _noteActions(Map<String, dynamic> note) async {
    final pinned = note['pinned_at'] != null;
    final mine = note['author_id'] == currentUserId;
    final id = note['id'] as String;
    final choice = await showOptionsSheet<String>(
      context,
      title: noteKindLabels[note['kind']] ?? 'Catatan',
      options: [
        const SheetOption('copy', 'Salin teks', Icons.content_copy_rounded),
        if (!widget.advisorMode && !widget.readOnly)
          SheetOption('pin', pinned ? 'Lepas sematan' : 'Sematkan di atas', Icons.push_pin_rounded, tone: Tone.lime),
        if (mine && !widget.readOnly) const SheetOption('delete', 'Hapus catatanku', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: note['body'] as String? ?? ''));
        if (mounted) showMessage(context, 'Teks disalin');
      case 'pin':
        await runAction(context, () => noteRepo.setPinned(id, !pinned));
      case 'delete':
        final ok = await runAction(context, () => noteRepo.softDelete(id));
        if (ok && mounted) showMessage(context, 'Catatan dihapus', actionLabel: 'Batal', onAction: () => noteRepo.restore(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Column(
      children: [
        Expanded(
          child: Live<Rows>(
            stream: () => noteRepo.watchNotes(widget.cardId),
            builder: (context, notes) {
              if (notes.isEmpty) {
                return ListView(children: const [
                  EmptyState(
                    pose: Pose.baca,
                    who: Cast.heksa,
                    title: 'Belum ada catatan',
                    message: 'Hasil rapat dan keputusan tim tinggal di sini, tidak tenggelam di grup chat. '
                        'Pesan WA juga bisa disimpan lewat menu Bagikan.',
                  ),
                ]);
              }
              final pinned = notes.where((n) => n['pinned_at'] != null).toList();
              final rest = notes.where((n) => n['pinned_at'] == null).toList();
              return ListView(
                padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 16),
                children: [
                  if (pinned.isNotEmpty) ...[
                    Row(children: [
                      Icon(Icons.push_pin_rounded, size: 16, color: hc.ink3),
                      const SizedBox(width: 6),
                      Text('Disematkan', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
                    ]),
                    const SizedBox(height: 8),
                    for (final n in pinned) _NoteBubble(note: n, onMore: () => _noteActions(n)),
                    const SizedBox(height: 14),
                  ],
                  for (final n in rest) _NoteBubble(note: n, onMore: () => _noteActions(n)),
                ],
              );
            },
          ),
        ),
        if (!widget.readOnly)
          Container(
            decoration: BoxDecoration(color: hc.paper, border: Border(top: BorderSide(color: hc.line))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 10, 12, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Wrap(spacing: 8, children: [
                    for (final kind in _kinds)
                      ChoicePill(
                        label: noteKindLabels[kind] ?? kind,
                        icon: noteVisual(kind).icon,
                        selected: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: TextField(
                        controller: _body,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        style: context.tt.bodyLarge,
                        decoration: fieldDecoration(
                          context,
                          hint: switch (_kind) {
                            'keputusan' => 'Apa yang diputuskan?',
                            'masukan' => 'Masukan untuk tim...',
                            'komentar' => 'Tulis komentar...',
                            _ => 'Tulis catatan...',
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.send_rounded,
                      tooltip: 'Kirim',
                      size: 52,
                      background: _body.text.trim().isEmpty ? hc.muted : hc.ink,
                      foreground: _body.text.trim().isEmpty ? hc.ink3 : hc.paper,
                      onPressed: _body.text.trim().isEmpty ? null : _send,
                    ),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteBubble extends StatelessWidget {
  const _NoteBubble({required this.note, required this.onMore});

  final Map<String, dynamic> note;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = note['kind'] as String?;
    final visual = noteVisual(kind);
    final mine = note['author_id'] == currentUserId;
    final bg = kind == 'catatan' || kind == null ? hc.card : hc.tone(visual.tone).soft;
    final author = mine ? 'Kamu' : (note['author_name'] as String? ?? 'Pengguna terhapus');
    return Padding(
      padding: EdgeInsets.only(bottom: 10, left: mine ? 36 : 0, right: mine ? 0 : 36),
      child: FlatCard(
        color: bg,
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
        onLongPress: onMore,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(note['author_name'] as String?, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$author · ${formatDate(parseTime(note['created_at']), withTime: true)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.labelMedium?.copyWith(color: hc.ink3),
              ),
            ),
            CircleIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'Aksi catatan',
              size: 36,
              background: Colors.transparent,
              foreground: hc.ink3,
              onPressed: onMore,
            ),
          ]),
          if (kind != 'catatan' && kind != null) ...[
            const SizedBox(height: 6),
            Tag(noteKindLabels[kind] ?? kind, tone: visual.tone, icon: visual.icon, strong: kind == 'keputusan'),
          ],
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(note['body'] as String? ?? '', style: context.tt.bodyLarge?.copyWith(color: hc.ink)),
          ),
        ]),
      ),
    );
  }
}
```

### `lib/ui/cards_screen.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Tab "Lomba": semua card dari semua tim dalam satu daftar.
/// Bawaannya hanya yang aktif (Pareto: itu yang dibuka setiap hari); yang lain
/// lewat filter yang sedikit pilihannya (Hick's Law).
class CardsScreen extends StatefulWidget {
  const CardsScreen({super.key});

  @override
  State<CardsScreen> createState() => _CardsScreenState();
}

enum _Filter { aktif, berjalan, persiapan, diincar, selesai, arsip }

const _filterLabels = {
  _Filter.aktif: 'Aktif',
  _Filter.berjalan: 'Berjalan',
  _Filter.persiapan: 'Persiapan',
  _Filter.diincar: 'Diincar',
  _Filter.selesai: 'Selesai',
  _Filter.arsip: 'Arsip',
};

bool _matches(Map<String, dynamic> c, _Filter f) {
  final archived = c['archived_at'] != null;
  final status = c['status'] as String?;
  return switch (f) {
    _Filter.aktif => !archived && status != 'selesai',
    _Filter.arsip => archived,
    _Filter.berjalan => !archived && status == 'berjalan',
    _Filter.persiapan => !archived && status == 'persiapan',
    _Filter.diincar => !archived && status == 'diincar',
    _Filter.selesai => !archived && status == 'selesai',
  };
}

/// Urutan status di filter "Aktif": yang paling mendesak dulu.
const _statusOrder = ['berjalan', 'persiapan', 'diincar'];

class _CardsScreenState extends State<CardsScreen> {
  _Filter _filter = _Filter.aktif;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: cardRepo.watchAllCards,
          builder: (context, all) {
            final active = all.where((c) => _matches(c, _Filter.aktif)).length;
            final teams = all.map((c) => c['team_id']).toSet().length;
            final list = all.where((c) => _matches(c, _filter)).toList();
            final children = <Widget>[];
            if (_filter == _Filter.aktif) {
              // Dikelompokkan per status, berjalan di atas.
              for (final status in _statusOrder) {
                final group = list.where((c) => c['status'] == status).toList()
                  ..sort((a, b) => _dueKey(a).compareTo(_dueKey(b)));
                if (group.isEmpty) continue;
                children.add(SectionTitle(cardStatusLabels[status] ?? status, count: group.length, top: 18));
                for (final c in group) {
                  children.add(Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Appear(index: children.length, child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String))),
                  ));
                }
              }
            } else {
              children.add(const SizedBox(height: 14));
              for (final c in list) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(index: children.length, child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String))),
                ));
              }
            }

            return ListView(
              padding: const EdgeInsets.only(top: 8, bottom: hNavClearance),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: hPage),
                  child: Appear(
                    index: 0,
                    child: ScreenTitle(
                      'Lomba',
                      subtitle: all.isEmpty ? 'Belum ada lomba' : '$active aktif dari $teams tim',
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                if (all.isNotEmpty)
                  PillRow(children: [
                    for (final f in _Filter.values)
                      ChoicePill(
                        label: _filterLabels[f]!,
                        count: all.where((c) => _matches(c, f)).length,
                        selected: _filter == f,
                        onTap: () => setState(() => _filter = f),
                      ),
                  ]),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: hPage),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (all.isEmpty)
                        EmptyState(
                          pose: Pose.mikir,
                          who: Cast.koko,
                          title: 'Belum ada lomba',
                          message: 'Tambahkan lomba yang sedang diincar. Tahap, tugas, dan persyaratannya dibuat otomatis.',
                          action: PillButton(
                            label: 'Card lomba baru',
                            icon: Icons.add_rounded,
                            kind: PillKind.accent,
                            onPressed: () => startNewCard(context),
                          ),
                        )
                      else if (list.isEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: EmptyState(
                            compact: true,
                            pose: _filter == _Filter.selesai ? Pose.juara : Pose.tidur,
                            who: Cast.koko,
                            title: 'Kosong',
                            message: 'Belum ada lomba dengan status "${_filterLabels[_filter]}".',
                          ),
                        )
                      else
                        ...children,
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Tahap bertanggal paling dekat di atas; tanpa tanggal di bawah.
  String _dueKey(Map<String, dynamic> c) => (c['next_due'] as String?) ?? '9999';
}
```

### `lib/ui/flows.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/templates.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Alur yang bisa dimulai dari beberapa layar (tombol +, layar kosong, dll.).

Future<void> openCard(BuildContext context, String cardId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId)));

Future<void> openTeam(BuildContext context, String teamId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));

/// Tombol + di nav: hanya tiga pilihan (Hick's Law).
Future<void> showAddMenu(BuildContext context) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: 'Tambah',
    options: const [
      SheetOption('card', 'Card lomba baru', Icons.emoji_events_rounded,
          subtitle: 'Tahap, tugas, dan persyaratan dibuat dari template', tone: Tone.lime),
      SheetOption('team', 'Buat tim', Icons.group_add_rounded, subtitle: 'Kamu jadi ketuanya', tone: Tone.blue),
      SheetOption('join', 'Gabung tim atau lomba', Icons.key_rounded,
          subtitle: 'Pakai kode tim atau token undangan', tone: Tone.lavender),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'card':
      await startNewCard(context);
    case 'team':
      await createTeamFlow(context);
    case 'join':
      await joinFlow(context);
  }
}

Future<void> createTeamFlow(BuildContext context) async {
  final name = await askText(
    context,
    title: 'Buat tim',
    message: 'Nama tim yang dikenal anggota, mis. "Tim Riset Kampus". Kode untuk mengundang dibuat otomatis.',
    hint: 'Nama tim',
    confirm: 'Buat tim',
    capitalization: TextCapitalization.words,
  );
  if (name == null || !context.mounted) return;
  String? teamId;
  final ok = await runAction(context, () async => teamId = await teamRepo.createTeam(name));
  if (ok && teamId != null && context.mounted) await openTeam(context, teamId!);
}

/// Satu kolom untuk kode tim maupun token undangan (Tesler's Law: app yang
/// membedakan, bukan pengguna).
Future<void> joinFlow(BuildContext context) async {
  final input = await askText(
    context,
    title: 'Gabung',
    message: 'Tempel kode tim (6 huruf/angka) dari ketua, atau token undangan untuk satu lomba.',
    hint: 'Mis. K7PQ2M',
    confirm: 'Gabung',
    capitalization: TextCapitalization.characters,
  );
  if (input == null || !context.mounted) return;
  String? teamId;
  final ok = await runAction(context, () async => teamId = await teamRepo.joinWithCodeOrToken(input));
  if (!ok || !context.mounted) return;
  if (teamId != null) {
    await openTeam(context, teamId!);
  } else {
    showMessage(context, 'Undangan diterima. Lombanya muncul setelah sinkron.');
  }
}

/// Mulai card baru. Tanpa [teamId]: pilih tim dulu (langsung jika hanya satu).
Future<void> startNewCard(BuildContext context, {String? teamId}) async {
  var target = teamId;
  if (target == null) {
    final teams = await teamRepo.watchMyTeams().first;
    if (!context.mounted) return;
    if (teams.isEmpty) {
      final create = await confirmDialog(
        context,
        title: 'Buat tim dulu',
        message: 'Card lomba selalu milik satu tim, supaya tugas dan catatannya bisa dibagi.',
        confirm: 'Buat tim',
        danger: false,
        pose: Pose.mikir,
        who: Cast.semi,
      );
      if (create && context.mounted) await createTeamFlow(context);
      return;
    }
    if (teams.length == 1) {
      target = teams.first['id'] as String;
    } else {
      target = await showOptionsSheet<String>(
        context,
        title: 'Untuk tim mana?',
        options: [
          for (final t in teams)
            SheetOption(t['id'] as String, t['name'] as String? ?? 'Tim', Icons.groups_rounded,
                tone: toneFor(t['name'] as String?)),
        ],
      );
    }
  }
  if (target == null || !context.mounted) return;
  final cardId = await showHihuSheet<String>(context, builder: (_) => NewCardSheet(teamId: target!));
  if (cardId != null && context.mounted) await openCard(context, cardId);
}

/// Sheet card baru: nama + jenis. Template mengisi sisanya (Tesler's Law), dan
/// isinya ditampilkan sebelum dibuat supaya tidak ada kejutan.
class NewCardSheet extends StatefulWidget {
  const NewCardSheet({super.key, required this.teamId});

  final String teamId;

  @override
  State<NewCardSheet> createState() => _NewCardSheetState();
}

class _NewCardSheetState extends State<NewCardSheet> {
  final _title = TextEditingController();
  String _kind = 'karya_tulis';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _busy = true);
    String? id;
    final ok = await runAction(context, () async {
      id = await cardRepo.createCard(teamId: widget.teamId, title: title, kind: _kind);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final template = templateFor(_kind);
    final requirements = template.tasks.where((t) => t.category == adminCategory).length;
    return SheetBody(
      title: 'Card lomba baru',
      children: [
        TextField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: 'Nama lomba, mis. LKTI OLIVIA 2027'),
          onSubmitted: (_) => _create(),
        ),
        const SizedBox(height: 18),
        Text('Jenis lomba', style: context.tt.titleSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final e in cardKindLabels.entries)
              _KindChoice(
                label: e.value,
                visual: kindVisual(e.key),
                selected: _kind == e.key,
                onTap: () => setState(() => _kind = e.key),
              ),
          ],
        ),
        const SizedBox(height: 18),
        FlatCard(
          color: hc.tone(Tone.lime).soft,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Otomatis dibuat: ${template.stages.length} tahap, ${template.tasks.length} tugas, '
              '$requirements persyaratan',
              style: context.tt.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final s in template.stages) Tag(s, tone: Tone.lime, strong: true),
            ]),
            const SizedBox(height: 8),
            Text('Semuanya bisa diubah nanti.', style: context.tt.bodySmall),
          ]),
        ),
      ],
      actions: [
        PillButton(
          label: 'Buat card',
          icon: Icons.add_rounded,
          kind: PillKind.accent,
          large: true,
          expand: true,
          busy: _busy,
          onPressed: _title.text.trim().isEmpty ? null : _create,
        ),
      ],
    );
  }
}

class _KindChoice extends StatelessWidget {
  const _KindChoice({required this.label, required this.visual, required this.selected, required this.onTap});

  final String label;
  final Visual visual;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 36, strong: selected),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: context.tt.titleSmall, maxLines: 2)),
        ]),
      ),
    );
  }
}

/// Melampirkan link ke persyaratan; persyaratannya langsung selesai.
Future<void> attachLinkFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  required String taskId,
  required String title,
}) async {
  final url = await askText(
    context,
    title: 'Lampirkan link',
    message: '"$title". Tempel link Google Drive atau lainnya. Pastikan aksesnya dibuka untuk tim.',
    hint: 'drive.google.com/...',
    confirm: 'Lampirkan',
    capitalization: TextCapitalization.none,
    keyboardType: TextInputType.url,
  );
  if (url == null || !context.mounted) return;
  await runAction(
    context,
    () => fileRepo.attachLink(
      cardId: cardId,
      teamId: teamId,
      title: title,
      url: url,
      category: 'administrasi',
      taskId: taskId,
    ),
    success: 'Terlampir. Persyaratan ditandai selesai.',
  );
}
```

### `lib/ui/home_shell.dart`
```dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../update/update_check.dart';
import 'cards_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'share_intake.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import 'widgets.dart';

/// Kerangka utama: tiga tab + tombol tambah, di nav mengambang bawah
/// (jangkauan jempol, Fitts's Law). Pola tab bawah dipakai karena sudah akrab
/// dari app lain (Jakob's Law).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

enum _Tab { today, cards, teams }

class _HomeShellState extends State<HomeShell> {
  _Tab _tab = _Tab.today;
  AvailableUpdate? _update;

  @override
  void initState() {
    super.initState();
    checkForUpdate().then((update) {
      if (mounted && update != null) setState(() => _update = update);
    });
  }

  Future<void> _openUpdate(AvailableUpdate update) async {
    final ok = await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka link unduhan');
  }

  @override
  Widget build(BuildContext context) {
    return ShareIntake(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _tab.index,
                children: [
                  TodayScreen(
                    update: _update,
                    onUpdate: _openUpdate,
                    onDismissUpdate: () => setState(() => _update = null),
                    onProfile: () => showProfileSheet(context),
                  ),
                  const CardsScreen(),
                  const TeamsScreen(),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FloatingNav(current: _tab, onSelect: (t) => setState(() => _tab = t)),
                      const SizedBox(width: 10),
                      // Satu-satunya elemen lime di bar: aksi utama mudah ditemukan (Von Restorff).
                      CircleIconButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Tambah',
                        size: 64,
                        background: Brand.lime,
                        foreground: Brand.ink,
                        onPressed: () => showAddMenu(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.current, required this.onSelect});

  final _Tab current;
  final ValueChanged<_Tab> onSelect;

  static const _items = [
    (_Tab.today, 'Hari ini', Icons.today_rounded),
    (_Tab.cards, 'Lomba', Icons.emoji_events_rounded),
    (_Tab.teams, 'Tim', Icons.groups_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    // Layar sempit atau huruf diperbesar: label disembunyikan supaya bar tidak meluber.
    final compact = MediaQuery.sizeOf(context).width < 370 || MediaQuery.textScalerOf(context).scale(14) > 16;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in _items) ...[
            if (item.$1 != _Tab.today) const SizedBox(width: 4),
            _NavItem(
              label: item.$2,
              icon: item.$3,
              selected: item.$1 == current,
              showLabel: !compact,
              onTap: () => onSelect(item.$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final fg = selected ? hc.anchor : hc.onAnchorMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        haptic: true,
        scale: 0.92,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 52,
          padding: EdgeInsets.symmetric(horizontal: selected ? 18 : 15),
          decoration: BoxDecoration(
            color: selected ? hc.onAnchor : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 22, color: fg),
            // Label hanya pada tab aktif: posisi jelas tanpa memenuhi bar.
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: selected && showLabel
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(label, style: context.tt.labelLarge?.copyWith(color: fg)),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Profil: siapa yang login, status kiriman, dan keluar.
Future<void> showProfileSheet(BuildContext context) async {
  final pending = await pendingUploadCount();
  if (!context.mounted) return;
  final email = supabase.auth.currentUser?.email ?? '';
  final action = await showHihuSheet<String>(
    context,
    builder: (sheetContext) => Live<String?>(
      stream: todayRepo.watchMyName,
      builder: (context, name) => SheetBody(
        leading: Avatar(name ?? email, size: 72),
        title: name ?? 'Akunku',
        message: email,
        children: [
          FlatCard(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              IconTile(
                pending > 0 ? Icons.sync_rounded : Icons.cloud_done_rounded,
                tone: pending > 0 ? Tone.blue : Tone.lime,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  pending > 0
                      ? '$pending perubahan menunggu dikirim. Akan terkirim otomatis saat online.'
                      : 'Semua perubahanmu sudah terkirim.',
                  style: context.tt.bodyMedium,
                ),
              ),
            ]),
          ),
        ],
        actions: [
          PillButton(
            label: 'Keluar dari akun',
            icon: Icons.logout_rounded,
            kind: PillKind.danger,
            large: true,
            expand: true,
            onPressed: () => Navigator.pop(sheetContext, 'logout'),
          ),
        ],
      ),
    ),
  );
  if (action != 'logout' || !context.mounted) return;
  final ok = await confirmDialog(
    context,
    title: 'Keluar dari akun?',
    message: pending > 0
        ? '$pending perubahan belum terkirim dan akan HILANG jika kamu keluar sekarang. '
            'Sambungkan internet dulu supaya terkirim.'
        : 'Data di HP ini dihapus. Data tim tetap aman di server.',
    confirm: pending > 0 ? 'Tetap keluar' : 'Keluar',
    pose: pending > 0 ? Pose.panik : Pose.tidur,
    who: Cast.heksa,
  );
  if (ok) await signOut();
}
```

### `lib/ui/kit.dart`
```dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mascot.dart';
import 'theme.dart';

/// Komponen dasar Hihu Lomba. Desain datar ala acuan: tanpa bayangan,
/// sudut membulat besar, umpan balik tekan berupa skala (bukan riak).

const double hGap = 12;
const double hPage = 20;
const double hRadius = 28;

/// Jarak bawah list supaya isi tidak tertutup nav mengambang.
const double hNavClearance = 128;

// ---------------------------------------------------------------------------
// Interaksi
// ---------------------------------------------------------------------------

/// Elemen yang bisa ditekan: sedikit mengecil saat ditekan, seperti tombol fisik.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.haptic = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                widget.onLongPress!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animasi masuk (hanya saat layar baru dibuka, menghormati "kurangi animasi")
// ---------------------------------------------------------------------------

/// Menandai awal sebuah layar. Elemen [Appear] di dalamnya hanya dianimasikan
/// dalam 700 ms pertama, jadi list yang digulir tetap ringan.
class AppearScope extends StatefulWidget {
  const AppearScope({super.key, required this.child});

  final Widget child;

  @override
  State<AppearScope> createState() => _AppearScopeState();
}

class _AppearScopeState extends State<AppearScope> {
  final DateTime _start = DateTime.now();

  @override
  Widget build(BuildContext context) => _AppearStart(start: _start, child: widget.child);
}

class _AppearStart extends InheritedWidget {
  const _AppearStart({required this.start, required super.child});

  final DateTime start;

  @override
  bool updateShouldNotify(_AppearStart oldWidget) => oldWidget.start != start;
}

class Appear extends StatefulWidget {
  const Appear({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final scope = context.dependOnInheritedWidgetOfExactType<_AppearStart>();
    final reduced = MediaQuery.disableAnimationsOf(context);
    final fresh = scope != null && DateTime.now().difference(scope.start).inMilliseconds < 700;
    if (reduced || !fresh) {
      _c.value = 1;
    } else {
      Future<void>.delayed(Duration(milliseconds: 40 * math.min(math.max(widget.index, 0), 8)), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final v = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: child),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Permukaan
// ---------------------------------------------------------------------------

/// Kartu datar. Warna teks & ikon di dalamnya otomatis menyesuaikan latar.
class FlatCard extends StatelessWidget {
  const FlatCard({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(18),
    this.radius = hRadius,
    this.border = false,
    this.semanticLabel,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool border;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = color ?? hc.card;
    final fg = color == null ? hc.ink : onColor(bg);
    Widget box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: hc.line) : null,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: fg),
        child: IconTheme.merge(data: IconThemeData(color: fg), child: child),
      ),
    );
    if (onTap != null || onLongPress != null) {
      box = Pressable(onTap: onTap, onLongPress: onLongPress, semanticLabel: semanticLabel, child: box);
    }
    return box;
  }
}

/// Warna teks sekunder di dalam konteks saat ini (mis. di dalam kartu berwarna).
Color mutedText(BuildContext context, [double alpha = 0.66]) {
  final base = DefaultTextStyle.of(context).style.color ?? context.hc.ink;
  return base.withValues(alpha: alpha);
}

// ---------------------------------------------------------------------------
// Tombol
// ---------------------------------------------------------------------------

enum PillKind { primary, accent, soft, ghost, danger, onAnchor }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = PillKind.primary,
    this.large = false,
    this.busy = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillKind kind;
  final bool large;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final (Color bg, Color fg) = switch (kind) {
      PillKind.primary => (hc.ink, hc.paper),
      PillKind.accent => (Brand.lime, Brand.ink),
      PillKind.soft => (hc.muted, hc.ink),
      PillKind.ghost => (Colors.transparent, hc.ink),
      PillKind.danger => (hc.tone(Tone.coral).soft, hc.tone(Tone.coral).ink),
      PillKind.onAnchor => (hc.onAnchor.withValues(alpha: 0.12), hc.onAnchor),
    };
    final enabled = onPressed != null && !busy;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.tt.labelLarge?.copyWith(color: fg, fontSize: large ? 16 : 14),
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
        else if (icon != null)
          Icon(icon, size: 20, color: fg),
        if (busy || icon != null) const SizedBox(width: 8),
        // Flexible hanya saat lebar pasti terbatas (expand); di Row bebas
        // Flexible tanpa batas lebar membuat layout error.
        if (expand) Flexible(child: text) else text,
      ],
    );
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        haptic: true,
        scale: 0.95,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 58 : 48, minWidth: 48),
          padding: EdgeInsets.symmetric(horizontal: large ? 24 : 20, vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
          alignment: expand ? Alignment.center : null,
          child: content,
        ),
      ),
    );
  }
}

/// Tombol ikon bulat 48 dp (target sentuh nyaman) dengan tooltip dan lencana angka.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
    this.badge = 0,
    this.size = 48,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final int badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = background ?? hc.card;
    final fg = foreground ?? onColor(bg == Colors.transparent ? hc.paper : bg);
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: tooltip,
        scale: 0.92,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: size * 0.46, color: fg),
            ),
            if (badge > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: hc.tone(Tone.coral).strong,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: hc.paper, width: 2),
                  ),
                  child: Text(badge > 99 ? '99+' : '$badge', style: context.tt.labelSmall?.copyWith(color: Brand.ink)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Label, chip, judul
// ---------------------------------------------------------------------------

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.tone = Tone.neutral, this.icon, this.strong = false});

  final String text;
  final Tone tone;
  final IconData? icon;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    final bg = strong ? t.strong : t.soft;
    final fg = strong ? t.onStrong : t.ink;
    return Container(
      padding: EdgeInsets.fromLTRB(icon == null ? 10 : 8, 4, 10, 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.tt.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pil pilihan (filter, jenis catatan, tenggat cepat).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = selected ? hc.ink : hc.card;
    final fg = selected ? hc.paper : hc.ink;
    return Pressable(
      onTap: onTap,
      haptic: true,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? hc.ink : hc.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
            Text(label, style: context.tt.labelLarge?.copyWith(color: fg)),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text('$count', style: context.tt.labelMedium?.copyWith(color: fg.withValues(alpha: 0.6))),
            ],
          ],
        ),
      ),
    );
  }
}

/// Deretan pil yang bisa digeser ke samping.
class PillRow extends StatelessWidget {
  const PillRow({super.key, required this.children, this.padding = const EdgeInsets.symmetric(horizontal: hPage)});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          children[i],
        ],
      ]),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.subtitle, this.trailing = const []});

  final String title;
  final String? subtitle;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.tt.displayLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: context.tt.bodyMedium?.copyWith(color: context.hc.ink3)),
              ],
            ],
          ),
        ),
        for (final w in trailing) ...[const SizedBox(width: 8), w],
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.count, this.action, this.onAction, this.top = 24});

  final String text;
  final int? count;
  final String? action;
  final VoidCallback? onAction;
  final double top;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Row(
        children: [
          Flexible(child: Text(text, style: context.tt.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
          if (count != null) ...[
            const SizedBox(width: 8),
            Container(
              constraints: const BoxConstraints(minWidth: 26),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: hc.ink, borderRadius: BorderRadius.circular(99)),
              child: Text('$count', textAlign: TextAlign.center, style: context.tt.labelMedium?.copyWith(color: hc.paper)),
            ),
          ],
          const Spacer(),
          if (action != null && onAction != null)
            Pressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                child: Text(action!, style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.blue).ink)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tile ikon berwarna (gaya ikon flex: latar pastel + glyph gelap senada).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tone = Tone.neutral, this.size = 44, this.strong = false});

  final IconData icon;
  final Tone tone;
  final double size;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: strong ? t.strong : t.soft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: strong ? t.onStrong : t.ink),
    );
  }
}

// ---------------------------------------------------------------------------
// Progres
// ---------------------------------------------------------------------------

/// Progres bersegmen (Goal-Gradient): tiap segmen satu tugas, jadi sisa
/// pekerjaan terlihat makin sedikit. Lebih dari 12 tugas: bilah biasa.
class ProgressSegments extends StatelessWidget {
  const ProgressSegments({
    super.key,
    required this.done,
    required this.total,
    this.fill,
    this.track,
    this.height = 8,
  });

  final int done;
  final int total;
  final Color? fill;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final f = fill ?? Brand.blue;
    final tr = track ?? hc.muted;
    if (total <= 0) {
      return Container(height: height, decoration: BoxDecoration(color: tr, borderRadius: BorderRadius.circular(99)));
    }
    if (total > 12) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Stack(children: [
          Container(height: height, color: tr),
          FractionallySizedBox(
            widthFactor: (done / total).clamp(0.0, 1.0).toDouble(),
            child: Container(height: height, color: f),
          ),
        ]),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: Duration(milliseconds: 220 + i * 30),
              height: height,
              decoration: BoxDecoration(color: i < done ? f : tr, borderRadius: BorderRadius.circular(99)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kalimat penyemangat sesuai sisa pekerjaan.
String progressLine(int done, int total) {
  if (total == 0) return 'Belum ada tugas';
  final left = total - done;
  if (left == 0) return 'Semua $total tugas beres';
  if (left <= 2) return 'Tinggal $left lagi dari $total';
  return '$done dari $total tugas selesai';
}

// ---------------------------------------------------------------------------
// Orang
// ---------------------------------------------------------------------------

String initials(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first.characters.first;
  final second = parts.length > 1 ? parts[1].characters.first : '';
  return (first + second).toUpperCase();
}

Tone toneFor(String? seed) {
  const tones = [Tone.lavender, Tone.lime, Tone.blue, Tone.coral];
  final s = seed ?? '';
  var h = 0;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return tones[h % tones.length];
}

class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 40, this.ring});

  final String? name;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(toneFor(name));
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.strong,
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: Text(
        initials(name),
        style: context.tt.labelLarge?.copyWith(color: t.onStrong, fontSize: size * 0.36, height: 1),
      ),
    );
  }
}

/// Tumpukan avatar (maks 4, sisanya "+n").
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.names, {super.key, this.size = 30, this.ring});

  final List<String> names;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final shown = names.take(4).toList();
    final extra = names.length - shown.length;
    final step = size * 0.68;
    final count = shown.length + (extra > 0 ? 1 : 0);
    if (count == 0) return const SizedBox.shrink();
    return SizedBox(
      height: size,
      width: step * (count - 1) + size,
      child: Stack(children: [
        for (var i = 0; i < shown.length; i++)
          Positioned(left: i * step, child: Avatar(shown[i], size: size, ring: ring ?? context.hc.card)),
        if (extra > 0)
          Positioned(
            left: shown.length * step,
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.hc.ink,
                shape: BoxShape.circle,
                border: Border.all(color: ring ?? context.hc.card, width: 2),
              ),
              child: Text('+$extra', style: context.tt.labelSmall?.copyWith(color: context.hc.paper)),
            ),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Kosong, rayakan, cap prestasi
// ---------------------------------------------------------------------------

/// Keadaan kosong yang memberi arah (bukan sekadar "tidak ada data").
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.pose,
    this.who = Cast.semi,
    this.group,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
    this.animateMascot = true,
  });

  final Pose pose;

  /// Maskot yang tampil (lihat pembagian di mascot.dart).
  final Cast who;

  /// Jika diisi, beberapa maskot tampil bersama (hanya pada versi tidak ringkas).
  final List<(Cast, Pose)>? group;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;
  final bool animateMascot;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    if (compact) {
      return FlatCard(
        color: hc.card,
        padding: const EdgeInsets.fromLTRB(14, 12, 18, 12),
        child: Row(children: [
          Mascot(pose, who: who, size: 64, animate: animateMascot),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleMedium),
              const SizedBox(height: 2),
              Text(message, style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
              if (action != null) ...[const SizedBox(height: 10), action!],
            ]),
          ),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (group != null)
            MascotGroup(group!, size: 140, animate: animateMascot)
          else
            Mascot(pose, who: who, size: 148, animate: animateMascot),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: context.tt.titleLarge),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// Cap prestasi bergerigi (ala perangko).
class Stamp extends StatelessWidget {
  const Stamp({super.key, required this.label, required this.caption, required this.icon, this.tone = Tone.lime, this.width = 120});

  final String label;
  final String caption;
  final IconData icon;
  final Tone tone;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: _StampPainter(color: t.soft),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: width - 44,
                width: double.infinity,
                decoration: BoxDecoration(color: t.strong, borderRadius: BorderRadius.circular(6)),
                child: Icon(icon, size: (width - 44) * 0.5, color: t.onStrong),
              ),
              const SizedBox(height: 8),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelLarge?.copyWith(color: t.ink, fontWeight: FontWeight.w800)),
              Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelSmall?.copyWith(color: t.ink.withValues(alpha: 0.75))),
            ],
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 4.0;
    const gap = 11.0;
    final body = Path()..addRect(Offset.zero & size);
    final holes = Path();
    for (var x = gap / 2; x < size.width; x += gap) {
      holes.addOval(Rect.fromCircle(center: Offset(x, 0), radius: r));
      holes.addOval(Rect.fromCircle(center: Offset(x, size.height), radius: r));
    }
    for (var y = gap / 2; y < size.height; y += gap) {
      holes.addOval(Rect.fromCircle(center: Offset(0, y), radius: r));
      holes.addOval(Rect.fromCircle(center: Offset(size.width, y), radius: r));
    }
    canvas.drawPath(Path.combine(PathOperation.difference, body, holes), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) => oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Isian teks
// ---------------------------------------------------------------------------

InputDecoration fieldDecoration(BuildContext context, {String? hint, String? label, Widget? prefixIcon}) {
  final hc = context.hc;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: width == 0 ? BorderSide.none : BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    labelText: label,
    prefixIcon: prefixIcon,
    filled: true,
    fillColor: hc.card,
    hintStyle: context.tt.bodyLarge?.copyWith(color: hc.ink3),
    labelStyle: context.tt.bodyMedium?.copyWith(color: hc.ink3),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: border(hc.line, 0),
    enabledBorder: border(hc.line, 1),
    focusedBorder: border(Brand.blue, 2),
  );
}

// ---------------------------------------------------------------------------
// Sheet dan pesan
// ---------------------------------------------------------------------------

/// Semua dialog app memakai sheet bawah: dekat jempol (Fitts) dan bisa digeser tutup.
Future<T?> showHihuSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: builder(sheetContext),
    ),
  );
}

/// Kerangka isi sheet: judul, keterangan opsional, isi, lalu tombol di bawah.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.title, this.message, this.children = const [], this.actions = const [], this.leading});

  final String title;
  final String? message;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, hPage),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading != null) ...[Center(child: leading!), const SizedBox(height: 12)],
          Text(title, style: context.tt.displaySmall),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, style: context.tt.bodyLarge?.copyWith(color: context.hc.ink2)),
          ],
          if (children.isNotEmpty) const SizedBox(height: 18),
          ...children,
          if (actions.isNotEmpty) const SizedBox(height: 22),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            actions[i],
          ],
        ],
      ),
    );
  }
}

class SheetOption<T> {
  const SheetOption(this.value, this.label, this.icon, {this.subtitle, this.tone = Tone.neutral, this.danger = false});

  final T value;
  final String label;
  final IconData icon;
  final String? subtitle;
  final Tone tone;
  final bool danger;
}

/// Daftar pilihan aksi. Mengembalikan nilai pilihan, atau null jika ditutup.
Future<T?> showOptionsSheet<T>(BuildContext context, {required String title, String? message, required List<SheetOption<T>> options}) {
  return showHihuSheet<T>(
    context,
    builder: (sheetContext) => SheetBody(
      title: title,
      message: message,
      children: [
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              radius: 20,
              onTap: () => Navigator.pop(sheetContext, o.value),
              child: Row(children: [
                IconTile(o.icon, tone: o.danger ? Tone.coral : o.tone, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      o.label,
                      style: sheetContext.tt.titleMedium?.copyWith(
                        color: o.danger ? sheetContext.hc.tone(Tone.coral).ink : null,
                      ),
                    ),
                    if (o.subtitle != null)
                      Text(o.subtitle!, style: sheetContext.tt.bodyMedium?.copyWith(color: sheetContext.hc.ink3)),
                  ]),
                ),
              ]),
            ),
          ),
      ],
    ),
  );
}

void showMessage(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: Duration(milliseconds: onAction == null ? 2600 : 4500),
      action: onAction == null ? null : SnackBarAction(label: actionLabel ?? 'Batal', onPressed: onAction),
    ));
}

/// Perayaan singkat untuk momen puncak (Peak-End Rule): maskot, judul, satu tombol.
/// Momen besar tim memakai [group] (duo/trio); momen pribadi cukup satu maskot.
Future<void> showCelebration(
  BuildContext context, {
  required String title,
  required String message,
  Pose pose = Pose.senang,
  Cast who = Cast.semi,
  List<(Cast, Pose)>? group,
}) {
  HapticFeedback.heavyImpact();
  final mascot = group != null
      ? MascotGroup(group, size: 130, onDark: true)
      : Mascot(pose, who: who, size: 170, onDark: true);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, _, __) => Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Material(
          color: Colors.transparent,
          child: FlatCard(
            color: dialogContext.hc.anchor,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                mascot,
                const SizedBox(height: 12),
                Text(title, textAlign: TextAlign.center, style: dialogContext.tt.displaySmall?.copyWith(color: dialogContext.hc.onAnchor)),
                const SizedBox(height: 6),
                Text(message, textAlign: TextAlign.center, style: dialogContext.tt.bodyLarge?.copyWith(color: dialogContext.hc.onAnchorMuted)),
                const SizedBox(height: 20),
                PillButton(label: 'Mantap', kind: PillKind.accent, expand: true, onPressed: () => Navigator.pop(dialogContext)),
              ],
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (dialogContext, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween<double>(begin: 0.85, end: 1).animate(curved), child: child),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Memuat
// ---------------------------------------------------------------------------

/// Indikator yang baru muncul setelah 400 ms (Doherty Threshold): data lokal
/// biasanya sudah siap lebih cepat, jadi layar tidak berkedip spinner.
class DelayedSpinner extends StatefulWidget {
  const DelayedSpinner({super.key});

  @override
  State<DelayedSpinner> createState() => _DelayedSpinnerState();
}

class _DelayedSpinnerState extends State<DelayedSpinner> {
  bool _show = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox(height: 48);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: context.hc.ink3),
        ),
      ),
    );
  }
}

/// Latar kertas bergaris kotak halus (dipakai di layar masuk).
class GridBackground extends StatelessWidget {
  const GridBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: _GridPainter(context.hc.line.withValues(alpha: 0.7)), child: child);
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const step = 28.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var x = 0.0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (var y = 0.0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => oldDelegate.color != color;
}

/// Lingkaran centang besar (target sentuh 48 dp, lingkaran 26 dp).
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.checked, required this.onChanged, this.semanticLabel});

  final bool checked;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Semantics(
      checked: checked,
      label: semanticLabel,
      child: Pressable(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onChanged!(!checked);
              },
        scale: 0.85,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: checked ? Brand.lime : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: checked ? Brand.lime : hc.ink3, width: 2),
              ),
              child: checked ? const Icon(Icons.check_rounded, size: 18, color: Brand.ink) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Titik status kecil (mis. di samping tanggal).
class Dot extends StatelessWidget {
  const Dot(this.color, {super.key, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Membatasi angka hari untuk ditampilkan besar ("3", "hari lagi").
(String, String) countdownParts(DateTime due, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final days = DateUtils.dateOnly(due).difference(today).inDays;
  if (days == 0) return ('Hari', 'ini');
  if (days == 1) return ('Besok', '');
  if (days > 1) return ('$days', 'hari lagi');
  return ('${math.min(-days, 999)}', 'hari lewat');
}
```

### `lib/ui/mascot.dart`
```dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

part 'mascot_data.dart';

/// Pose maskot. Bentuk tiap maskot (Cast) berasal dari tool/mascot.py,
/// sumber yang sama dengan ikon app dan gambar pratinjau di docs/gambar.
///
/// Siapa tampil di mana:
/// * Semi: tab Tim, anggota, undangan. Wajah tim.
/// * Heksa: tab Hari ini, catatan, simpan dari WhatsApp.
/// * Koko: tab Lomba, isi card (tahap, deadline, hasil), dan error.
/// * Bersama ([MascotGroup]): layar masuk, belum punya tim, card juara/finalis.
enum Pose { normal, halo, senang, mikir, panik, tidur, juara, baca }

class _Layer {
  const _Layer(this.role, this.d, {this.stroke = 0, this.alpha = 1, this.prop = false});

  final String role;
  final String d;
  final double stroke;
  final double alpha;

  /// Hiasan (konfeti, tanda tanya, zz). Disembunyikan saat props = false.
  final bool prop;
}

class _Eyes {
  const _Eyes(this.style, this.dx, this.dy);

  /// 'open', 'lid' (atas terpotong datar), 'wide', 'happy', 'closed', atau
  /// 'none' (wajah digambar lewat lapisan biasa).
  final String style;

  /// Arah pandang sebagai vektor satuan; (0, 0) = lurus ke depan.
  final double dx;
  final double dy;
}

class _EyeSpot {
  const _EyeSpot(this.x, this.y, this.r);

  final double x;
  final double y;
  final double r;
}

class _PoseData {
  const _PoseData({required this.eyes, required this.tilt, required this.layers});

  final _Eyes eyes;
  final double tilt;
  final List<_Layer> layers;
}

class _CastData {
  const _CastData({
    required this.name,
    required this.eyeMode,
    required this.eyeSpots,
    required this.pupilRatio,
    required this.lidCut,
    required this.arcHalf,
    required this.arcLift,
    required this.arcStroke,
    required this.variants,
    required this.poses,
  });

  final String name;

  /// 'sclera' (mata putih + pupil) atau 'dot' (mata titik tinta).
  final String eyeMode;
  final List<_EyeSpot> eyeSpots;
  final double pupilRatio;
  final double lidCut;
  final double arcHalf;
  final double arcLift;
  final double arcStroke;
  final Map<String, Map<String, int>> variants;
  final Map<Pose, _PoseData> poses;
}

/// Nama maskot untuk teks dan pembaca layar.
extension CastName on Cast {
  String get label => _cast[this]!.name;
}

final Map<String, Path> _pathCache = {};

/// Parser kecil untuk path dari tool/mascot.py: M, L, C, Q, Z, dan E (elips).
Path _parsePath(String d) => _pathCache.putIfAbsent(d, () {
      final path = Path();
      final t = d.split(' ');
      var i = 0;
      double n() => double.parse(t[i++]);
      while (i < t.length) {
        final cmd = t[i++];
        switch (cmd) {
          case 'M':
            path.moveTo(n(), n());
          case 'L':
            path.lineTo(n(), n());
          case 'C':
            path.cubicTo(n(), n(), n(), n(), n(), n());
          case 'Q':
            path.quadraticBezierTo(n(), n(), n(), n());
          case 'Z':
            path.close();
          case 'E':
            final cx = n();
            final cy = n();
            final rx = n();
            final ry = n();
            path.addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));
        }
      }
      return path;
    });

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.who,
    required this.pose,
    required this.variant,
    required this.blink,
    required this.lift,
    required this.stretch,
    required this.look,
    required this.props,
  });

  final Cast who;
  final Pose pose;
  final String variant;
  final double blink;
  final double lift;
  final double stretch;
  final Offset? look;
  final bool props;

  _CastData get _data => _cast[who]!;

  Color _color(String role) => Color(_data.variants[variant]?[role] ?? 0xFF000000);

  @override
  void paint(Canvas canvas, Size size) {
    final data = _data.poses[pose]!;
    final s = size.shortestSide / 300;
    canvas.save();
    canvas.translate((size.width - 300 * s) / 2, (size.height - 300 * s) / 2);
    canvas.scale(s);

    canvas.translate(150, 262 - lift);
    canvas.rotate(data.tilt * math.pi / 180);
    canvas.scale(1 / stretch, stretch);
    canvas.translate(-150, -262);

    // Lapisan bernama 'eyes' menandai urutan mata (di atas badan, di bawah aksesori).
    for (final l in data.layers) {
      if (l.role == 'eyes') {
        _drawEyes(canvas, data.eyes);
      } else if (props || !l.prop) {
        _drawLayer(canvas, l);
      }
    }
    canvas.restore();
  }

  void _drawLayer(Canvas canvas, _Layer l) {
    final paint = Paint()
      ..isAntiAlias = true
      ..color = _color(l.role).withValues(alpha: l.alpha);
    if (l.stroke > 0) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = l.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(_parsePath(l.d), paint);
  }

  void _drawEyes(Canvas canvas, _Eyes e) {
    if (e.style == 'none') return;
    final cast = _data;
    final white = Paint()..color = _color('eyeWhite');
    final ink = Paint()..color = _color('pupil');
    // Arah pandang dari luar (mis. melirik teman dalam MascotGroup) hanya untuk mata terbuka.
    final dir = (look != null && (e.style == 'open' || e.style == 'lid')) ? look! : Offset(e.dx, e.dy);
    final open = 1 - 0.92 * blink;
    for (final spot in cast.eyeSpots) {
      final c = Offset(spot.x, spot.y);
      final r = spot.r;
      if (e.style == 'happy' || e.style == 'closed') {
        final half = r * cast.arcHalf;
        final lift = half * cast.arcLift * 2;
        final p = Path();
        if (e.style == 'happy') {
          p
            ..moveTo(c.dx - half, c.dy + lift / 2)
            ..cubicTo(c.dx - half * 0.6, c.dy - lift, c.dx + half * 0.6, c.dy - lift, c.dx + half, c.dy + lift / 2);
        } else {
          p
            ..moveTo(c.dx - half, c.dy)
            ..cubicTo(c.dx - half * 0.6, c.dy + lift, c.dx + half * 0.6, c.dy + lift, c.dx + half, c.dy);
        }
        canvas.drawPath(
          p,
          Paint()
            ..color = _color('eyeStroke')
            ..style = PaintingStyle.stroke
            ..strokeWidth = cast.arcStroke
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.save();
      if (e.style == 'lid') {
        // Kelopak setengah turun: bagian atas mata terpotong datar.
        canvas.clipRect(Rect.fromLTRB(c.dx - r * 2, c.dy - r * cast.lidCut, c.dx + r * 2, c.dy + r * 3));
      }
      if (e.style == 'wide') {
        // Kaget: mata putih membesar, pupil mengecil di tengah.
        final rw = r * (cast.eyeMode == 'sclera' ? 1.12 : 1.75);
        final oval = Rect.fromCenter(center: c, width: rw * 2, height: rw * 2 * open);
        canvas.drawOval(oval, white);
        canvas.clipPath(Path()..addOval(oval));
        canvas.drawCircle(c, rw * 0.28, ink);
      } else if (cast.eyeMode == 'sclera') {
        // Mata putih; pupil menempel di tepi sesuai arah pandang.
        final oval = Rect.fromCenter(center: c, width: r * 2, height: r * 2 * open);
        canvas.drawOval(oval, white);
        canvas.clipPath(Path()..addOval(oval));
        final pr = r * cast.pupilRatio;
        canvas.drawCircle(c + dir * (r - pr), pr, ink);
      } else {
        // Mata titik tinta.
        canvas.drawOval(
          Rect.fromCenter(center: c + dir * (r * 0.35), width: r * 2, height: r * 2.3 * open),
          ink,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.who != who ||
      old.pose != pose ||
      old.variant != variant ||
      old.blink != blink ||
      old.lift != lift ||
      old.stretch != stretch ||
      old.look != look ||
      old.props != props;
}

/// Satu maskot. Berkedip sesekali, dan melompat kecil saat diketuk.
/// Varian warna otomatis mengikuti latar terang atau gelap.
class Mascot extends StatefulWidget {
  const Mascot(
    this.pose, {
    super.key,
    this.who = Cast.semi,
    this.size = 96,
    this.onDark,
    this.animate = true,
    this.look,
    this.props = true,
    this.phase = 0,
    this.semanticLabel,
  });

  final Pose pose;
  final Cast who;
  final double size;

  /// null = ikut tema (mode gelap memakai varian 'gelap').
  final bool? onDark;
  final bool animate;

  /// Arah pandang pengganti (vektor satuan), untuk melirik maskot lain.
  final Offset? look;

  /// false = tanpa hiasan (konfeti, tanda tanya, zz).
  final bool props;

  /// Awal gerak mengambang (0..1), supaya beberapa maskot tidak bergerak serempak.
  final double phase;
  final String? semanticLabel;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800), value: widget.phase);
  late final AnimationController _blink =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 140));
  late final AnimationController _hop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  final _random = math.Random();
  Timer? _blinkTimer;
  bool _reduced = false;

  bool get _alive => widget.animate && !_reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate || oldWidget.size != widget.size) _sync();
  }

  void _sync() {
    if (_alive) {
      // Mengambang pelan hanya untuk maskot besar, supaya list tetap tenang.
      if (widget.size >= 110 && !_idle.isAnimating) _idle.repeat();
      if (widget.size < 110 && _idle.isAnimating) _idle.stop();
      _blinkTimer ??= _scheduleBlink();
    } else {
      _idle.stop();
      _blinkTimer?.cancel();
      _blinkTimer = null;
    }
  }

  Timer _scheduleBlink() => Timer(Duration(milliseconds: 2400 + _random.nextInt(3200)), () async {
        if (!mounted) return;
        await _blink.forward();
        if (!mounted) return;
        await _blink.reverse();
        if (!mounted) return;
        _blinkTimer = _alive ? _scheduleBlink() : null;
      });

  void _onTap() {
    if (!_alive) return;
    HapticFeedback.selectionClick();
    _hop.forward(from: 0);
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idle.dispose();
    _blink.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.onDark ?? Theme.of(context).brightness == Brightness.dark;
    final variant = dark ? 'gelap' : 'terang';
    return Semantics(
      image: true,
      label: widget.semanticLabel ?? '${widget.who.label}, maskot Hihu Lomba',
      child: GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_idle, _blink, _hop]),
            builder: (context, _) {
              final hop = math.sin(math.pi * _hop.value);
              final bob = _idle.isAnimating ? 3 * math.sin(2 * math.pi * _idle.value) : 0.0;
              return CustomPaint(
                size: Size.square(widget.size),
                painter: _MascotPainter(
                  who: widget.who,
                  pose: widget.pose,
                  variant: variant,
                  blink: _blink.value,
                  lift: bob + 26 * hop,
                  stretch: 1 + 0.06 * hop,
                  look: widget.look,
                  props: widget.props,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Dua atau tiga maskot tampil bersama, berdiri berdempetan.
///
/// Urutan kiri ke kanan. Pada trio, yang di tengah paling besar dan paling depan;
/// pada duo, yang kanan. Hanya yang paling depan memakai hiasan; yang lain
/// melirik ke arahnya. Tiap maskot tetap bisa diketuk sendiri-sendiri.
class MascotGroup extends StatelessWidget {
  const MascotGroup(this.members, {super.key, this.size = 150, this.onDark, this.animate = true, this.semanticLabel});

  final List<(Cast, Pose)> members;

  /// Tinggi kelompok (= ukuran maskot paling depan).
  final double size;
  final bool? onDark;
  final bool animate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final n = members.length;
    final front = n.isOdd ? n ~/ 2 : n - 1;
    final sizes = [for (var i = 0; i < n; i++) (i == front || n < 3) ? size : size * _groupSide];
    final lefts = <double>[];
    var x = 0.0;
    for (final s in sizes) {
      lefts.add(x);
      x += s * (1 - _groupOverlap);
    }
    final width = lefts.last + sizes.last;
    final order = [for (var i = 0; i < n; i++) if (i != front) i, front];
    return Semantics(
      image: true,
      label: semanticLabel ?? '${members.map((m) => m.$1.label).join(', ')}, maskot Hihu Lomba',
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: size,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final i in order)
              Positioned(
                left: lefts[i],
                bottom: 0,
                child: Mascot(
                  members[i].$2,
                  who: members[i].$1,
                  size: sizes[i],
                  onDark: onDark,
                  animate: animate,
                  props: i == front,
                  look: i == front ? null : Offset(i < front ? 0.925 : -0.925, -0.381),
                  phase: i / n,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}
```

### `lib/ui/mascot_data.dart`
```dart
// DIBUAT OTOMATIS oleh tool/mascot.py. Jangan diedit manual:
// ubah bentuknya di tool/mascot.py lalu jalankan ulang.

part of 'mascot.dart';

/// Trio maskot Hihu Lomba.
enum Cast {
  /// Semanggi biru, wajah tim: empat lingkaran menyatu. Ramah, mata beda ukuran, suka melirik.
  semi,
  /// Segi enam lime, si kalem: rapi mencatat dan mengurus tugas harian. Mata titik.
  heksa,
  /// Kartu lomba coral, si heboh: gampang panik, paling semangat merayakan. Matanya menempel.
  koko,
}

const _cast = <Cast, _CastData>{
  Cast.semi: _CastData(
    name: 'Semi',
    eyeMode: 'sclera',
    eyeSpots: [_EyeSpot(121.0, 152.0, 25.0), _EyeSpot(172.0, 146.0, 30.0)],
    pupilRatio: 0.48,
    lidCut: 0.12,
    arcHalf: 0.72,
    arcLift: 0.5,
    arcStroke: 8.0,
    variants: {
      'terang': {
        'body': 0xFF3760F9,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFF3760F9,
        'drop': 0xFF3760F9,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFF17161B,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
      'gelap': {
        'body': 0xFF4A6DFF,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFFDAD9FB,
        'drop': 0xFF8FA6FF,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFFDAD9FB,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
    },
    poses: {
      Pose.normal: _PoseData(
        eyes: _Eyes('open', 0.707, -0.707),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 118 52 52 E 196 118 52 52 E 104 208 52 52 E 196 208 52 52 E 150 163 66 60'),
          _Layer('eyes', ''),
        ],
      ),
      Pose.halo: _PoseData(
        eyes: _Eyes('open', 0.581, 0.814),
        tilt: -8.0,
        layers: [
          _Layer('body', 'E 104 118 52 52 E 196 118 52 52 E 104 208 52 52 E 196 208 52 52 E 150 163 66 60'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 135 192 L 161 192 C 161 205.3 135 205.3 135 192 Z'),
          _Layer('mark', 'M 250.1 46.7 C 255.6 48.7 258.8 54.3 257.8 60.1 M 254.2 35.4 C 265.2 39.4 271.7 50.7 269.6 62.2', stroke: 6.0, prop: true),
        ],
      ),
      Pose.senang: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 112.2 52 54.1 E 196 112.2 52 54.1 E 104 205.8 52 54.1 E 196 205.8 52 54.1 E 150 159 66 62.4'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 126 194 L 168 194 C 168 213.9 126 213.9 126 194 Z'),
          _Layer('c1', 'E 40 70 7 7', prop: true),
          _Layer('c2', 'M 246.7 43.5 L 265.8 54.5 C 267.5 55.5 269.6 54.9 270.6 53.2 C 271.5 51.6 271 49.4 269.3 48.5 L 250.2 37.5 C 248.5 36.5 246.4 37.1 245.4 38.8 C 244.5 40.4 245 42.6 246.7 43.5 Z', prop: true),
          _Layer('c1', 'M 272.6 110.3 L 277.1 128.1 L 259.8 123.5 Z', prop: true),
          _Layer('c3', 'M 25.4 148.5 L 39.1 136.9 C 40.6 135.7 40.8 133.4 39.6 132 C 38.3 130.5 36.1 130.3 34.6 131.5 L 20.9 143.1 C 19.4 144.3 19.2 146.6 20.4 148 C 21.7 149.5 23.9 149.7 25.4 148.5 Z', prop: true),
          _Layer('c2', 'E 64 30 5 5', prop: true),
        ],
      ),
      Pose.mikir: _PoseData(
        eyes: _Eyes('open', -0.625, -0.781),
        tilt: -6.0,
        layers: [
          _Layer('body', 'E 104 118 52 52 E 196 118 52 52 E 104 208 52 52 E 196 208 52 52 E 150 163 66 60'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 152 200 L 168 196', stroke: 6.0),
          _Layer('mark', 'M 239 46 C 239 30 262 28 262 44 C 262 54 250 54 250 65', stroke: 7.0, prop: true),
          _Layer('mark', 'E 250 78 5 5', prop: true),
        ],
      ),
      Pose.panik: _PoseData(
        eyes: _Eyes('none', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 118 52 52 E 196 118 52 52 E 104 208 52 52 E 196 208 52 52 E 150 163 66 60'),
          _Layer('eyeWhite', 'E 121 152 27 27 E 172 146 32 32'),
          _Layer('pupil', 'E 124 150 6.5 6.5'),
          _Layer('pupil', 'M 172 144 L 172.6 143.7 L 173.4 143.6 L 174.3 143.7 L 175.1 144.2 L 175.9 145 L 176.4 146 L 176.7 147.3 L 176.6 148.6 L 176 150 L 175 151.3 L 173.7 152.3 L 172 152.9 L 170.1 153 L 168.1 152.7 L 166.3 151.7 L 164.6 150.3 L 163.4 148.3 L 162.7 146 L 162.6 143.5 L 163.2 140.9 L 164.5 138.5 L 166.5 136.5 L 169.1 135 L 172 134.2 L 175.2 134.2 L 178.3 135.1 L 181.2 136.8 L 183.6 139.3 L 185.3 142.4 L 186.2 146 L 186.1 149.8 L 185 153.5 L 182.9 156.9 L 179.9 159.7 L 176.2 161.7 L 172 162.7 L 167.6 162.5 L 163.3 161.1 L 159.4 158.6 L 156.2 155.1 L 153.9 150.8 L 152.9 146 L 153.1 140.9 L 154.7 136 L 157.6 131.6 L 161.6 128 L 166.5 125.6 L 172 124.4 L 177.7 124.8 L 183.2 126.6 L 188.1 129.9 L 192.1 134.4 L 194.8 139.9 L 196 146', stroke: 4.5),
          _Layer('mouth', 'M 131 200 Q 133.8 196 136.7 200 Q 139.5 204 142.3 200 Q 145.2 196 148 200 Q 150.8 204 153.7 200 Q 156.5 196 159.3 200 Q 162.2 204 165 200', stroke: 6.0),
          _Layer('drop', 'M 246 54.4 C 250.4 64.3 257 70.9 257 77 C 257 83.5 252.1 87.4 246 87.4 C 239.9 87.4 235 83.5 235 77 C 235 70.9 241.6 64.3 246 54.4 Z', prop: true),
        ],
      ),
      Pose.tidur: _PoseData(
        eyes: _Eyes('closed', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 123.8 52 49.9 E 196 123.8 52 49.9 E 104 210.2 52 49.9 E 196 210.2 52 49.9 E 150 167 66 57.6'),
          _Layer('eyes', ''),
          _Layer('mouth', 'E 150 198 6 7'),
          _Layer('mark', 'M 224 62 L 240 62 L 224 78 L 240 78', stroke: 5.0, prop: true),
          _Layer('mark', 'M 249 25 L 271 25 L 249 47 L 271 47', stroke: 6.0, prop: true),
        ],
      ),
      Pose.juara: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 112.2 52 54.1 E 196 112.2 52 54.1 E 104 205.8 52 54.1 E 196 205.8 52 54.1 E 150 159 66 62.4'),
          _Layer('trophy', 'M 80.3 83.1 L 72.1 54.5 L 92.2 64.7 L 98.8 27.9 L 123.9 55.6 L 135.5 36.3 L 143.7 64.9 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 126 194 L 168 194 C 168 213.9 126 213.9 126 194 Z'),
          _Layer('c2', 'E 40 76 7 7', prop: true),
          _Layer('c3', 'M 254.2 60.5 L 273.3 49.5 C 275 48.6 275.5 46.4 274.6 44.8 C 273.6 43.1 271.5 42.5 269.8 43.5 L 250.7 54.5 C 249 55.4 248.5 57.6 249.4 59.2 C 250.4 60.9 252.5 61.5 254.2 60.5 Z', prop: true),
          _Layer('c1', 'M 266.3 122.2 L 277.9 136.3 L 260.2 139.5 Z', prop: true),
          _Layer('c1', 'M 24.9 146.9 L 38.6 158.5 C 40.1 159.7 42.3 159.5 43.6 158 C 44.8 156.6 44.6 154.3 43.1 153.1 L 29.4 141.5 C 27.9 140.3 25.7 140.5 24.4 142 C 23.2 143.4 23.4 145.7 24.9 146.9 Z', prop: true),
          _Layer('c3', 'E 238 18 5 5', prop: true),
        ],
      ),
      Pose.baca: _PoseData(
        eyes: _Eyes('lid', 0.1, 0.995),
        tilt: 0.0,
        layers: [
          _Layer('body', 'E 104 118 52 52 E 196 118 52 52 E 104 208 52 52 E 196 208 52 52 E 150 163 66 60'),
          _Layer('eyes', ''),
          _Layer('paper', 'M 104 196 Q 127 186 150 196 Q 173 186 196 196 L 196 250 Q 173 240 150 250 Q 127 240 104 250 Z'),
          _Layer('paperLine', 'M 114 212 Q 126 208 140 212 M 160 212 Q 174 208 186 212 M 114 224 Q 126 220 140 224 M 160 224 Q 174 220 186 224 M 114 236 Q 126 232 140 236 M 160 236 Q 174 232 186 236 M 150 200 L 150 246', stroke: 4.0),
        ],
      ),
    },
  ),
  Cast.heksa: _CastData(
    name: 'Heksa',
    eyeMode: 'dot',
    eyeSpots: [_EyeSpot(123.0, 146.0, 13.5), _EyeSpot(177.0, 146.0, 13.5)],
    pupilRatio: 0.5,
    lidCut: 0.0,
    arcHalf: 1.3,
    arcLift: 0.55,
    arcStroke: 7.0,
    variants: {
      'terang': {
        'body': 0xFFD2FC59,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFF3760F9,
        'drop': 0xFF3760F9,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFF17161B,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
      'gelap': {
        'body': 0xFFD2FC59,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFFDAD9FB,
        'drop': 0xFF8FA6FF,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFFDAD9FB,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
    },
    poses: {
      Pose.normal: _PoseData(
        eyes: _Eyes('open', 0.857, -0.514),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 145.5 Q 258 168 245 190.5 L 217 239 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239 L 55 190.5 Q 42 168 55 145.5 L 83 97 Q 96 74.5 122 74.5 L 178 74.5 Q 204 74.5 217 97 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 141 180 Q 150 187 159 180', stroke: 6.0),
        ],
      ),
      Pose.halo: _PoseData(
        eyes: _Eyes('open', 0.0, 0.0),
        tilt: 8.0,
        layers: [
          _Layer('body', 'M 245 145.5 Q 258 168 245 190.5 L 217 239 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239 L 55 190.5 Q 42 168 55 145.5 L 83 97 Q 96 74.5 122 74.5 L 178 74.5 Q 204 74.5 217 97 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 137 178 L 163 178 C 163 191.3 137 191.3 137 178 Z'),
          _Layer('mark', 'M 250.1 50.7 C 255.6 52.7 258.8 58.3 257.8 64.1 M 254.2 39.4 C 265.2 43.4 271.7 54.7 269.6 66.2', stroke: 6.0, prop: true),
        ],
      ),
      Pose.senang: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 140.8 Q 258 164.2 245 187.7 L 217 238.1 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 238.1 L 55 187.7 Q 42 164.2 55 140.8 L 83 90.4 Q 96 67 122 67 L 178 67 Q 204 67 217 90.4 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 130 176 L 170 176 C 170 195.9 130 195.9 130 176 Z'),
          _Layer('c2', 'E 38 70 7 7', prop: true),
          _Layer('c3', 'M 246.7 49.5 L 265.8 60.5 C 267.5 61.5 269.6 60.9 270.6 59.2 C 271.5 57.6 271 55.4 269.3 54.5 L 250.2 43.5 C 248.5 42.5 246.4 43.1 245.4 44.8 C 244.5 46.4 245 48.6 246.7 49.5 Z', prop: true),
          _Layer('c2', 'M 274.6 120.3 L 279.1 138.1 L 261.8 133.5 Z', prop: true),
          _Layer('c3', 'M 25.4 158.5 L 39.1 146.9 C 40.6 145.7 40.8 143.4 39.6 142 C 38.3 140.5 36.1 140.3 34.6 141.5 L 20.9 153.1 C 19.4 154.3 19.2 156.6 20.4 158 C 21.7 159.5 23.9 159.7 25.4 158.5 Z', prop: true),
        ],
      ),
      Pose.mikir: _PoseData(
        eyes: _Eyes('open', -0.625, -0.781),
        tilt: -6.0,
        layers: [
          _Layer('body', 'M 245 145.5 Q 258 168 245 190.5 L 217 239 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239 L 55 190.5 Q 42 168 55 145.5 L 83 97 Q 96 74.5 122 74.5 L 178 74.5 Q 204 74.5 217 97 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 152 184 L 168 180', stroke: 6.0),
          _Layer('mark', 'M 241 44 C 241 28 264 26 264 42 C 264 52 252 52 252 63', stroke: 7.0, prop: true),
          _Layer('mark', 'E 252 76 5 5', prop: true),
        ],
      ),
      Pose.panik: _PoseData(
        eyes: _Eyes('wide', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 149 Q 258 170.8 245 192.7 L 217 239.7 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239.7 L 55 192.7 Q 42 170.8 55 149 L 83 101.9 Q 96 80.1 122 80.1 L 178 80.1 Q 204 80.1 217 101.9 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 133 190 Q 135.8 186 138.7 190 Q 141.5 194 144.3 190 Q 147.2 186 150 190 Q 152.8 194 155.7 190 Q 158.5 186 161.3 190 Q 164.2 194 167 190', stroke: 6.0),
          _Layer('drop', 'M 246 56.4 C 250.4 66.3 257 72.9 257 79 C 257 85.5 252.1 89.4 246 89.4 C 239.9 89.4 235 85.5 235 79 C 235 72.9 241.6 66.3 246 56.4 Z', prop: true),
        ],
      ),
      Pose.tidur: _PoseData(
        eyes: _Eyes('closed', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 150.1 Q 258 171.8 245 193.4 L 217 239.9 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239.9 L 55 193.4 Q 42 171.8 55 150.1 L 83 103.6 Q 96 82 122 82 L 178 82 Q 204 82 217 103.6 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'E 150 186 6 7'),
          _Layer('mark', 'M 226 58 L 242 58 L 226 74 L 242 74', stroke: 5.0, prop: true),
          _Layer('mark', 'M 251 21 L 273 21 L 251 43 L 273 43', stroke: 6.0, prop: true),
        ],
      ),
      Pose.juara: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 140.8 Q 258 164.2 245 187.7 L 217 238.1 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 238.1 L 55 187.7 Q 42 164.2 55 140.8 L 83 90.4 Q 96 67 122 67 L 178 67 Q 204 67 217 90.4 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 130 176 L 170 176 C 170 195.9 130 195.9 130 176 Z'),
          _Layer('c3', 'M 115.3 73.1 L 119.7 42.4 L 134.8 60.7 L 157 28.5 L 169.4 65.6 L 189 52.2 L 184.7 82.9 Z'),
          _Layer('c3', 'E 36 76 7 7', prop: true),
          _Layer('c2', 'M 254.2 64.5 L 273.3 53.5 C 275 52.6 275.5 50.4 274.6 48.8 C 273.6 47.1 271.5 46.5 269.8 47.5 L 250.7 58.5 C 249 59.4 248.5 61.6 249.4 63.2 C 250.4 64.9 252.5 65.5 254.2 64.5 Z', prop: true),
          _Layer('c3', 'M 270.3 130.2 L 281.9 144.3 L 264.2 147.5 Z', prop: true),
          _Layer('c2', 'M 20.9 152.9 L 34.6 164.5 C 36.1 165.7 38.3 165.5 39.6 164 C 40.8 162.6 40.6 160.3 39.1 159.1 L 25.4 147.5 C 23.9 146.3 21.7 146.5 20.4 148 C 19.2 149.4 19.4 151.7 20.9 152.9 Z', prop: true),
        ],
      ),
      Pose.baca: _PoseData(
        eyes: _Eyes('lid', 0.0, 1.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 245 145.5 Q 258 168 245 190.5 L 217 239 Q 204 261.5 178 261.5 L 122 261.5 Q 96 261.5 83 239 L 55 190.5 Q 42 168 55 145.5 L 83 97 Q 96 74.5 122 74.5 L 178 74.5 Q 204 74.5 217 97 Z'),
          _Layer('eyes', ''),
          _Layer('paper', 'M 104 190 Q 127 180 150 190 Q 173 180 196 190 L 196 244 Q 173 234 150 244 Q 127 234 104 244 Z'),
          _Layer('paperLine', 'M 114 206 Q 126 202 140 206 M 160 206 Q 174 202 186 206 M 114 218 Q 126 214 140 218 M 160 218 Q 174 214 186 218 M 114 230 Q 126 226 140 230 M 160 230 Q 174 226 186 230 M 150 194 L 150 240', stroke: 4.0),
        ],
      ),
    },
  ),
  Cast.koko: _CastData(
    name: 'Koko',
    eyeMode: 'sclera',
    eyeSpots: [_EyeSpot(129.0, 130.0, 21.0), _EyeSpot(171.0, 130.0, 21.0)],
    pupilRatio: 0.46,
    lidCut: 0.12,
    arcHalf: 0.8,
    arcLift: 0.5,
    arcStroke: 6.5,
    variants: {
      'terang': {
        'body': 0xFFFF7B67,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFF3760F9,
        'drop': 0xFF3760F9,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFF17161B,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
      'gelap': {
        'body': 0xFFFF7B67,
        'c1': 0xFFD2FC59,
        'c2': 0xFFFF7B67,
        'c3': 0xFFDAD9FB,
        'drop': 0xFF8FA6FF,
        'eyeStroke': 0xFF17161B,
        'eyeWhite': 0xFFFFFFFF,
        'mark': 0xFFDAD9FB,
        'mouth': 0xFF17161B,
        'paper': 0xFFFFFFFF,
        'paperLine': 0xFFB9B7F7,
        'pupil': 0xFF17161B,
        'trophy': 0xFFD2FC59,
        'trophyMark': 0xFF17161B,
      },
    },
    poses: {
      Pose.normal: _PoseData(
        eyes: _Eyes('open', 0.848, 0.53),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 66 L 180 66 C 202.1 66 220 83.9 220 106 L 220 222 C 220 244.1 202.1 262 180 262 L 120 262 C 97.9 262 80 244.1 80 222 L 80 106 C 80 83.9 97.9 66 120 66 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 140 174 Q 150 182 160 174', stroke: 6.0),
        ],
      ),
      Pose.halo: _PoseData(
        eyes: _Eyes('open', 0.0, 0.0),
        tilt: -7.0,
        layers: [
          _Layer('body', 'M 120 66 L 180 66 C 202.1 66 220 83.9 220 106 L 220 222 C 220 244.1 202.1 262 180 262 L 120 262 C 97.9 262 80 244.1 80 222 L 80 106 C 80 83.9 97.9 66 120 66 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 137 170 L 163 170 C 163 184.6 137 184.6 137 170 Z'),
          _Layer('mark', 'M 250.1 54.7 C 255.6 56.7 258.8 62.3 257.8 68.1 M 254.2 43.4 C 265.2 47.4 271.7 58.7 269.6 70.2', stroke: 6.0, prop: true),
        ],
      ),
      Pose.senang: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 58.2 L 180 58.2 C 202.1 58.2 220 76.8 220 99.8 L 220 220.4 C 220 243.4 202.1 262 180 262 L 120 262 C 97.9 262 80 243.4 80 220.4 L 80 99.8 C 80 76.8 97.9 58.2 120 58.2 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 131 168 L 169 168 C 169 186.6 131 186.6 131 168 Z'),
          _Layer('c1', 'E 52 54 7 7', prop: true),
          _Layer('c3', 'M 236.7 43.5 L 255.8 54.5 C 257.5 55.5 259.6 54.9 260.6 53.2 C 261.5 51.6 261 49.4 259.3 48.5 L 240.2 37.5 C 238.5 36.5 236.4 37.1 235.4 38.8 C 234.5 40.4 235 42.6 236.7 43.5 Z', prop: true),
          _Layer('c1', 'M 270.6 150.3 L 275.1 168.1 L 257.8 163.5 Z', prop: true),
          _Layer('c3', 'M 25.4 168.5 L 39.1 156.9 C 40.6 155.7 40.8 153.4 39.6 152 C 38.3 150.5 36.1 150.3 34.6 151.5 L 20.9 163.1 C 19.4 164.3 19.2 166.6 20.4 168 C 21.7 169.5 23.9 169.7 25.4 168.5 Z', prop: true),
        ],
      ),
      Pose.mikir: _PoseData(
        eyes: _Eyes('open', -0.573, -0.819),
        tilt: -5.0,
        layers: [
          _Layer('body', 'M 120 66 L 180 66 C 202.1 66 220 83.9 220 106 L 220 222 C 220 244.1 202.1 262 180 262 L 120 262 C 97.9 262 80 244.1 80 222 L 80 106 C 80 83.9 97.9 66 120 66 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 144 180 L 160 176', stroke: 6.0),
          _Layer('mark', 'M 245 48 C 245 32 268 30 268 46 C 268 56 256 56 256 67', stroke: 7.0, prop: true),
          _Layer('mark', 'E 256 80 5 5', prop: true),
        ],
      ),
      Pose.panik: _PoseData(
        eyes: _Eyes('wide', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 69.9 L 180 69.9 C 202.1 69.9 220 87.5 220 109.1 L 220 222.8 C 220 244.5 202.1 262 180 262 L 120 262 C 97.9 262 80 244.5 80 222.8 L 80 109.1 C 80 87.5 97.9 69.9 120 69.9 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'E 150 182 9 11'),
          _Layer('drop', 'M 248 40.4 C 252.4 50.3 259 56.9 259 63 C 259 69.5 254.1 73.4 248 73.4 C 241.9 73.4 237 69.5 237 63 C 237 56.9 243.6 50.3 248 40.4 Z', prop: true),
        ],
      ),
      Pose.tidur: _PoseData(
        eyes: _Eyes('closed', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 71.9 L 180 71.9 C 202.1 71.9 220 89.3 220 110.7 L 220 223.2 C 220 244.6 202.1 262 180 262 L 120 262 C 97.9 262 80 244.6 80 223.2 L 80 110.7 C 80 89.3 97.9 71.9 120 71.9 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'E 150 178 5 6'),
          _Layer('mark', 'M 232 52 L 248 52 L 232 68 L 248 68', stroke: 5.0, prop: true),
          _Layer('mark', 'M 256 20 L 276 20 L 256 40 L 276 40', stroke: 6.0, prop: true),
        ],
      ),
      Pose.juara: _PoseData(
        eyes: _Eyes('happy', 0.0, 0.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 58.2 L 180 58.2 C 202.1 58.2 220 76.8 220 99.8 L 220 220.4 C 220 243.4 202.1 262 180 262 L 120 262 C 97.9 262 80 243.4 80 220.4 L 80 99.8 C 80 76.8 97.9 58.2 120 58.2 Z'),
          _Layer('trophy', 'M 114.4 71 L 109.9 39.1 L 130 53.1 L 142.8 14.5 L 165.7 48 L 181.2 29.1 L 185.6 61 Z'),
          _Layer('eyes', ''),
          _Layer('mouth', 'M 131 168 L 169 168 C 169 186.6 131 186.6 131 168 Z'),
          _Layer('c3', 'E 46 56 7 7', prop: true),
          _Layer('c2', 'M 248.2 58.5 L 267.3 47.5 C 269 46.6 269.5 44.4 268.6 42.8 C 267.6 41.1 265.5 40.5 263.8 41.5 L 244.7 52.5 C 243 53.4 242.5 55.6 243.4 57.2 C 244.4 58.9 246.5 59.5 248.2 58.5 Z', prop: true),
          _Layer('c1', 'M 20.9 156.9 L 34.6 168.5 C 36.1 169.7 38.3 169.5 39.6 168 C 40.8 166.6 40.6 164.3 39.1 163.1 L 25.4 151.5 C 23.9 150.3 21.7 150.5 20.4 152 C 19.2 153.4 19.4 155.7 20.9 156.9 Z', prop: true),
          _Layer('c3', 'M 268.3 150.2 L 279.9 164.3 L 262.2 167.5 Z', prop: true),
        ],
      ),
      Pose.baca: _PoseData(
        eyes: _Eyes('lid', 0.0, 1.0),
        tilt: 0.0,
        layers: [
          _Layer('body', 'M 120 66 L 180 66 C 202.1 66 220 83.9 220 106 L 220 222 C 220 244.1 202.1 262 180 262 L 120 262 C 97.9 262 80 244.1 80 222 L 80 106 C 80 83.9 97.9 66 120 66 Z'),
          _Layer('eyes', ''),
          _Layer('paper', 'M 104 184 Q 127 174 150 184 Q 173 174 196 184 L 196 238 Q 173 228 150 238 Q 127 228 104 238 Z'),
          _Layer('paperLine', 'M 114 200 Q 126 196 140 200 M 160 200 Q 174 196 186 200 M 114 212 Q 126 208 140 212 M 160 212 Q 174 208 186 212 M 114 224 Q 126 220 140 224 M 160 224 Q 174 220 186 224 M 150 188 L 150 234', stroke: 4.0),
        ],
      ),
    },
  ),
};

/// Ukuran anggota samping dan tumpukan kotak dalam MascotGroup (sama dengan pratinjau).
const _groupSide = 0.8;
const _groupOverlap = 0.42;
```

### `lib/ui/parts.dart`
```dart
import 'package:flutter/material.dart';
import 'package:powersync/powersync.dart' hide Column;

import '../data/backend.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'theme.dart';
import 'visuals.dart';

/// Bagian layar yang dipakai di beberapa tempat.

int asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

// ---------------------------------------------------------------------------
// Status sinkron
// ---------------------------------------------------------------------------

/// Pil kecil: tersinkron / menyinkron / offline. Data selalu tersimpan di HP dulu,
/// jadi pengguna tidak pernah menunggu server (Doherty Threshold).
class SyncChip extends StatelessWidget {
  const SyncChip({super.key});

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return StreamBuilder<SyncStatus>(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data;
        final Color dot;
        final String label;
        final String tip;
        if (status == null || !status.connected) {
          dot = hc.ink3;
          label = 'Offline';
          tip = 'Offline: perubahan disimpan di HP dan dikirim otomatis saat online.';
        } else if (status.uploading || status.downloading) {
          dot = Brand.blue;
          label = 'Menyinkron';
          tip = 'Sedang bertukar data dengan tim.';
        } else {
          dot = hc.dark ? Brand.lime : const Color(0xFF7DB500);
          label = 'Tersinkron';
          tip = 'Semua perubahan sudah sampai ke tim.';
        }
        return Pressable(
          onTap: () => showMessage(context, tip),
          semanticLabel: tip,
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Dot(dot),
              const SizedBox(width: 6),
              Text(label, style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
            ]),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Card lomba di daftar
// ---------------------------------------------------------------------------

/// Satu card lomba di daftar: jenis, tim, tahap berikutnya, progres.
/// Semua informasi dalam satu wilayah kartu (Law of Common Region).
class CompetitionCard extends StatelessWidget {
  const CompetitionCard({super.key, required this.card, required this.onTap, this.showTeam = true});

  final Map<String, dynamic> card;
  final VoidCallback onTap;
  final bool showTeam;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = kindVisual(card['kind'] as String?);
    final status = card['status'] as String?;
    final done = asInt(card['task_done']);
    final total = asInt(card['task_total']);
    final nextStage = card['next_stage'] as String?;
    final nextDue = parseTime(card['next_due']);
    final archived = card['archived_at'] != null;
    final role = card['my_role'] as String?;
    final finished = status == 'selesai';
    final meta = [
      if (showTeam) card['team_name'] as String? ?? '',
      cardKindLabels[card['kind']] ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');

    return Opacity(
      opacity: archived ? 0.6 : 1,
      child: FlatCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        semanticLabel: 'Buka ${card['title']}',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(kind.icon, tone: kind.tone, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(card['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium),
                const SizedBox(height: 2),
                Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
            ),
            const SizedBox(width: 8),
            if (role == 'pembimbing')
              const Tag('Pembimbing', tone: Tone.lavender, icon: Icons.school_rounded)
            else if (role == 'tamu')
              const Tag('Tamu', tone: Tone.lavender)
            else if (archived)
              const Tag('Arsip', icon: Icons.inventory_2_rounded)
            else
              Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone),
          ]),
          if (finished && card['result'] != null) ...[
            const SizedBox(height: 14),
            Tag(
              resultText(card['result'] as String?, card['result_rank']),
              tone: resultVisual(card['result'] as String?).tone,
              icon: resultVisual(card['result'] as String?).icon,
              strong: true,
            ),
          ] else ...[
            if (nextStage != null) ...[
              const SizedBox(height: 14),
              Row(children: [
                Icon(Icons.flag_rounded, size: 16, color: hc.ink3),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(nextStage, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium?.copyWith(color: hc.ink2)),
                ),
                const SizedBox(width: 8),
                if (nextDue != null)
                  Tag(relativeDays(nextDue), tone: dueTone(nextDue))
                else
                  const Tag('Belum bertanggal', icon: Icons.event_rounded),
              ]),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: ProgressSegments(done: done, total: total, height: 6)),
              const SizedBox(width: 10),
              Text('$done/$total', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            ]),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Folder berwarna (card di-pin, tim)
// ---------------------------------------------------------------------------

class FolderClipper extends CustomClipper<Path> {
  const FolderClipper();

  @override
  Path getClip(Size s) {
    const r = 22.0;
    const tab = 14.0;
    final tabW = s.width * 0.46;
    return Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(tabW - 14, 0)
      ..quadraticBezierTo(tabW - 2, 0, tabW + 6, tab * 0.6)
      ..quadraticBezierTo(tabW + 12, tab, tabW + 26, tab)
      ..lineTo(s.width - r, tab)
      ..quadraticBezierTo(s.width, tab, s.width, tab + r)
      ..lineTo(s.width, s.height - r)
      ..quadraticBezierTo(s.width, s.height, s.width - r, s.height)
      ..lineTo(r, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - r)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Kartu berbentuk map (folder), warnanya dari [color].
class FolderCard extends StatelessWidget {
  const FolderCard({super.key, required this.color, required this.child, this.onTap, this.semanticLabel});

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fg = onColor(color);
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: ClipPath(
        clipper: const FolderClipper(),
        child: Container(
          color: color,
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: fg),
            child: IconTheme.merge(data: IconThemeData(color: fg), child: child),
          ),
        ),
      ),
    );
  }
}

/// Menyusun anak dalam dua kolom dengan tinggi baris yang sama.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children, this.gap = hGap});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: children[i]),
          SizedBox(width: gap),
          Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
        ]),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

// ---------------------------------------------------------------------------
// Baris tugas
// ---------------------------------------------------------------------------

/// Baris tugas: lingkaran centang besar di kiri (Fitts), judul, lalu keterangan.
/// Persyaratan berlampiran memakai tombol klip, bukan centang.
class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.title,
    required this.done,
    this.onToggle,
    this.needsAttachment = false,
    this.onAttach,
    this.onTap,
    this.meta = const [],
  });

  final String title;
  final bool done;
  final ValueChanged<bool>? onToggle;
  final bool needsAttachment;
  final VoidCallback? onAttach;
  final VoidCallback? onTap;
  final List<Widget> meta;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final leading = needsAttachment && !done
        ? Tooltip(
            message: 'Lampirkan link',
            child: Pressable(
              onTap: onAttach,
              semanticLabel: 'Lampirkan link untuk $title',
              scale: 0.88,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Center(child: IconTile(Icons.attach_file_rounded, tone: Tone.lavender, size: 30)),
              ),
            ),
          )
        : CheckCircle(checked: done, onChanged: onToggle, semanticLabel: title);
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          leading,
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: done ? hc.ink3 : hc.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: hc.ink3,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: meta),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Tag tenggat dengan nada sesuai kedekatan waktu.
Widget dueTag(DateTime? due, {bool done = false}) {
  if (due == null) return const SizedBox.shrink();
  return Tag(relativeDays(due), tone: dueTone(due, done: done), icon: Icons.schedule_rounded);
}
```

### `lib/ui/share_intake.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Menangkap teks yang dibagikan dari aplikasi lain (mis. WhatsApp:
/// tahan pesan > Bagikan > Hihu Lomba) lalu membuka layar "Simpan ke card".
///
/// Bekerja baik saat app sedang terbuka (stream) maupun saat app dibuka
/// karena dibagikan (initial media).
class ShareIntake extends StatefulWidget {
  const ShareIntake({super.key, required this.child});

  final Widget child;

  @override
  State<ShareIntake> createState() => _ShareIntakeState();
}

class _ShareIntakeState extends State<ShareIntake> {
  StreamSubscription<List<SharedMediaFile>>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = ReceiveSharingIntent.instance.getMediaStream().listen(_handle);
    ReceiveSharingIntent.instance.getInitialMedia().then(_handle);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  void _handle(List<SharedMediaFile> items) {
    // Untuk teks dan link, isi dibawa di field `path`.
    final texts = items
        .where((f) => f.type.name == 'text' || f.type.name == 'url')
        .map((f) => f.path.trim())
        .where((t) => t.isNotEmpty)
        .toList();
    ReceiveSharingIntent.instance.reset();
    if (texts.isEmpty || !mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ShareToCardScreen(text: texts.join('\n\n'))),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// "Simpan dari WA": rapikan teks, pilih jenis, pilih card. Card yang di-pin
/// ada di atas, jadi pilihan paling mungkin paling dekat (Hick's Law).
class ShareToCardScreen extends StatefulWidget {
  const ShareToCardScreen({super.key, required this.text});

  final String text;

  @override
  State<ShareToCardScreen> createState() => _ShareToCardScreenState();
}

class _ShareToCardScreenState extends State<ShareToCardScreen> {
  late final bool _hasStamps = hasWhatsAppStamps(widget.text);
  late bool _clean = _hasStamps;
  late final _body = TextEditingController(text: _hasStamps ? cleanWhatsApp(widget.text) : widget.text);
  String _kind = 'catatan';
  String? _cardId;
  String? _teamId;
  String? _cardTitle;
  bool _busy = false;

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  void _toggleClean() {
    setState(() {
      _clean = !_clean;
      _body.text = _clean ? cleanWhatsApp(widget.text) : widget.text;
    });
  }

  Future<void> _save() async {
    final cardId = _cardId;
    final teamId = _teamId;
    if (cardId == null || teamId == null || _body.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: cardId, teamId: teamId, kind: _kind, body: _body.text),
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) {
      // Navigator & messenger diambil sebelum layar ini ditutup, supaya tombol
      // "Buka" tetap bekerja setelah context layar ini tidak aktif.
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text('Tersimpan di ${_cardTitle ?? 'card'}'),
          action: SnackBarAction(
            label: 'Buka',
            onPressed: () => navigator.push(MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId))),
          ),
        ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 20),
              children: [
                Row(children: [
                  CircleIconButton(
                    icon: Icons.close_rounded,
                    tooltip: 'Batal',
                    onPressed: () => Navigator.maybePop(context),
                  ),
                ]),
                const SizedBox(height: 14),
                Text('Simpan dari WA', style: context.tt.displaySmall),
                const SizedBox(height: 4),
                Text('Supaya hasil diskusi tidak tenggelam di grup.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
                const SizedBox(height: 16),
                TextField(
                  controller: _body,
                  minLines: 3,
                  maxLines: 8,
                  textCapitalization: TextCapitalization.sentences,
                  style: context.tt.bodyLarge,
                  decoration: fieldDecoration(context, hint: 'Isi catatan'),
                ),
                if (_hasStamps) ...[
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: ChoicePill(
                      label: 'Hapus jam & tanggal WA',
                      icon: Icons.auto_awesome_rounded,
                      selected: _clean,
                      onTap: _toggleClean,
                    ),
                  ),
                ],
                const SizedBox(height: 18),
                Row(children: [
                  for (final kind in const ['catatan', 'keputusan']) ...[
                    if (kind == 'keputusan') const SizedBox(width: 10),
                    Expanded(
                      child: _KindTile(
                        kind: kind,
                        selected: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                    ),
                  ],
                ]),
                const SectionTitle('Simpan ke lomba'),
                Live<Rows>(
                  stream: shareTargetRepo.watchWritableCards,
                  builder: (context, cards) {
                    if (cards.isEmpty) {
                      return const EmptyState(
                        compact: true,
                        pose: Pose.mikir,
                        who: Cast.heksa,
                        title: 'Belum ada card aktif',
                        message: 'Buat card lomba dulu dari tombol + di beranda.',
                      );
                    }
                    return Column(children: [
                      for (final c in cards)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _TargetTile(
                            card: c,
                            selected: _cardId == c['id'],
                            onTap: () => setState(() {
                              _cardId = c['id'] as String;
                              _teamId = c['team_id'] as String;
                              _cardTitle = c['title'] as String?;
                            }),
                          ),
                        ),
                    ]);
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, 12),
            child: PillButton(
              label: _cardTitle == null ? 'Pilih lomba dulu' : 'Simpan ke ${_cardTitle!}',
              icon: Icons.check_rounded,
              kind: PillKind.accent,
              large: true,
              expand: true,
              busy: _busy,
              onPressed: _cardId == null ? null : _save,
            ),
          ),
        ]),
      ),
    );
  }
}

class _KindTile extends StatelessWidget {
  const _KindTile({required this.kind, required this.selected, required this.onTap});

  final String kind;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final v = noteVisual(kind);
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: noteKindLabels[kind],
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(v.icon, tone: v.tone, size: 38, strong: selected),
          const SizedBox(height: 10),
          Text(noteKindLabels[kind] ?? kind, style: context.tt.titleSmall),
          Text(
            kind == 'keputusan' ? 'Yang sudah disepakati' : 'Info, hasil rapat',
            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
          ),
        ]),
      ),
    );
  }
}

class _TargetTile extends StatelessWidget {
  const _TargetTile({required this.card, required this.selected, required this.onTap});

  final Map<String, dynamic> card;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final v = kindVisual(card['kind'] as String?);
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: card['title'] as String?,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? hc.ink : Colors.transparent, width: 2),
        ),
        child: Row(children: [
          IconTile(v.icon, tone: v.tone, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(card['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              Text(card['team_name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          if (asInt(card['pinned']) == 1) ...[
            Icon(Icons.push_pin_rounded, size: 16, color: hc.ink3),
            const SizedBox(width: 8),
          ],
          AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: selected ? Brand.lime : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? Brand.lime : hc.ink3, width: 2),
            ),
            child: selected ? const Icon(Icons.check_rounded, size: 16, color: Brand.ink) : null,
          ),
        ]),
      ),
    );
  }
}
```

### `lib/ui/teams_screen.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Tab "Tim": tim milikku sebagai map berwarna (model mental: tim = map berisi
/// lomba), plus lomba dari tim lain tempat aku tamu atau pembimbing.
class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: teamRepo.watchMyTeamsSummary,
          builder: (context, teams) => ListView(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
            children: [
              Appear(
                index: 0,
                child: ScreenTitle('Tim', subtitle: teams.isEmpty ? null : '${teams.length} tim'),
              ),
              const SizedBox(height: 14),
              // Aksi langsung terlihat, bukan tersembunyi di menu.
              Appear(
                index: 1,
                child: Row(children: [
                  Expanded(
                    child: PillButton(
                      label: 'Buat tim',
                      icon: Icons.group_add_rounded,
                      expand: true,
                      onPressed: () => createTeamFlow(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PillButton(
                      label: 'Gabung',
                      icon: Icons.key_rounded,
                      kind: PillKind.soft,
                      expand: true,
                      onPressed: () => joinFlow(context),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              if (teams.isEmpty)
                const EmptyState(
                  pose: Pose.halo,
                  group: [(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)],
                  title: 'Mulai dari tim',
                  message: 'Buat tim lalu bagikan kodenya ke anggota, atau minta kode tim ke ketuamu.',
                )
              else
                Appear(
                  index: 2,
                  child: TwoColumnGrid(children: [
                    for (final t in teams) _TeamFolder(team: t),
                  ]),
                ),
              const _SharedCards(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TeamFolder extends StatelessWidget {
  const _TeamFolder({required this.team});

  final Map<String, dynamic> team;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final name = team['name'] as String? ?? 'Tim';
    final bg = hc.tone(toneFor(name)).strong;
    final fg = onColor(bg);
    final members = (team['member_names'] as String? ?? '').split('|').where((s) => s.isNotEmpty).toList();
    final active = asInt(team['active_cards']);
    final wins = asInt(team['achievements']);
    return FolderCard(
      color: bg,
      onTap: () => openTeam(context, team['id'] as String),
      semanticLabel: 'Buka tim $name',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleLarge?.copyWith(color: fg)),
        const SizedBox(height: 4),
        Text(
          [
            '$active lomba aktif',
            if (wins > 0) '$wins prestasi',
          ].join(' · '),
          style: context.tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.75)),
        ),
        const Spacer(),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Align(alignment: Alignment.centerLeft, child: AvatarStack(members, size: 28, ring: bg))),
          if (team['role'] == 'ketua') Icon(Icons.star_rounded, size: 18, color: fg),
        ]),
      ]),
    );
  }
}

class _SharedCards extends StatelessWidget {
  const _SharedCards();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: cardRepo.watchAllCards,
      builder: (context, cards) {
        final shared = cards.where((c) => c['my_role'] == 'tamu' || c['my_role'] == 'pembimbing').toList();
        if (shared.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Lomba dari tim lain', count: shared.length),
          for (final c in shared)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String)),
            ),
        ]);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Satu tim
// ---------------------------------------------------------------------------

enum _TeamFilter { aktif, selesai, arsip }

/// Satu tim: prestasi (cap), daftar card, dan tombol card baru di bawah.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key, required this.teamId});

  final String teamId;

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  _TeamFilter _filter = _TeamFilter.aktif;

  bool _matches(Map<String, dynamic> c) {
    final archived = c['archived_at'] != null;
    final done = c['status'] == 'selesai';
    return switch (_filter) {
      _TeamFilter.aktif => !archived && !done,
      _TeamFilter.selesai => !archived && done,
      _TeamFilter.arsip => archived,
    };
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: AppearScope(
          child: Live<Rows>(
            stream: () => teamRepo.watchTeam(widget.teamId),
            builder: (context, rows) {
              final team = rows.isEmpty ? null : rows.first;
              return Live<Rows>(
                stream: () => cardRepo.watchTeamCards(widget.teamId),
                builder: (context, cards) {
                  final list = cards.where(_matches).toList();
                  final wins = cards.where((c) => c['result'] == 'juara' || c['result'] == 'finalis').toList();
                  return Stack(children: [
                    ListView(
                      padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 110),
                      children: [
                        Row(children: [
                          CircleIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Kembali',
                            onPressed: () => Navigator.maybePop(context),
                          ),
                          const Spacer(),
                          CircleIconButton(
                            icon: Icons.group_rounded,
                            tooltip: 'Anggota dan kode tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => MembersScreen(teamId: widget.teamId)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        Appear(
                          index: 0,
                          child: Text(team?['name'] as String? ?? 'Tim', style: context.tt.displayLarge, maxLines: 3),
                        ),
                        if (team != null) ...[
                          const SizedBox(height: 8),
                          Appear(index: 1, child: _JoinCodeChip(code: team['join_code'] as String? ?? '')),
                        ],
                        if (wins.isNotEmpty) ...[
                          SectionTitle('Prestasi', count: wins.length),
                          SizedBox(
                            height: 168,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              clipBehavior: Clip.none,
                              itemCount: wins.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final c = wins[i];
                                final v = resultVisual(c['result'] as String?);
                                return Pressable(
                                  onTap: () => openCard(context, c['id'] as String),
                                  child: Stamp(
                                    label: resultText(c['result'] as String?, c['result_rank']),
                                    caption: c['title'] as String? ?? '',
                                    icon: v.icon,
                                    tone: v.tone,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        PillRow(padding: EdgeInsets.zero, children: [
                          for (final f in _TeamFilter.values)
                            ChoicePill(
                              label: switch (f) {
                                _TeamFilter.aktif => 'Aktif',
                                _TeamFilter.selesai => 'Selesai',
                                _TeamFilter.arsip => 'Arsip',
                              },
                              count: cards.where((c) {
                                final archived = c['archived_at'] != null;
                                final done = c['status'] == 'selesai';
                                return switch (f) {
                                  _TeamFilter.aktif => !archived && !done,
                                  _TeamFilter.selesai => !archived && done,
                                  _TeamFilter.arsip => archived,
                                };
                              }).length,
                              selected: _filter == f,
                              onTap: () => setState(() => _filter = f),
                            ),
                        ]),
                        const SizedBox(height: 14),
                        if (cards.isEmpty)
                          const EmptyState(
                            pose: Pose.mikir,
                            who: Cast.semi,
                            title: 'Belum ada card lomba',
                            message: 'Tambahkan lomba yang sedang diincar tim ini lewat tombol di bawah.',
                          )
                        else if (list.isEmpty)
                          EmptyState(
                            compact: true,
                            pose: Pose.tidur,
                            who: Cast.semi,
                            title: 'Kosong',
                            message: _filter == _TeamFilter.arsip ? 'Belum ada card yang diarsipkan.' : 'Belum ada card di sini.',
                          )
                        else
                          for (var i = 0; i < list.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Appear(
                                index: i + 2,
                                child: CompetitionCard(
                                  card: list[i],
                                  showTeam: false,
                                  onTap: () => openCard(context, list[i]['id'] as String),
                                ),
                              ),
                            ),
                      ],
                    ),
                    // Aksi utama di zona jempol, satu-satunya elemen lime (Von Restorff).
                    Positioned(
                      left: hPage,
                      right: hPage,
                      bottom: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: hc.paper, width: 4),
                        ),
                        child: PillButton(
                          label: 'Card lomba baru',
                          icon: Icons.add_rounded,
                          kind: PillKind.accent,
                          large: true,
                          expand: true,
                          onPressed: () => startNewCard(context, teamId: widget.teamId),
                        ),
                      ),
                    ),
                  ]);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Kode tim yang bisa diketuk untuk disalin. Ditulis berkelompok "K7P Q2M"
/// supaya mudah dibacakan (Chunking).
class _JoinCodeChip extends StatelessWidget {
  const _JoinCodeChip({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pretty = code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
    return Align(
      alignment: Alignment.centerLeft,
      child: Pressable(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: code));
          if (context.mounted) showMessage(context, 'Kode tim disalin. Kirim ke anggota baru lewat WA.');
        },
        semanticLabel: 'Salin kode tim $code',
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Kode tim  ', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            Text(pretty, style: context.tt.labelLarge?.copyWith(letterSpacing: 1.5)),
            const SizedBox(width: 8),
            Icon(Icons.content_copy_rounded, size: 16, color: hc.ink3),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Anggota
// ---------------------------------------------------------------------------

/// Anggota tim, kode tim, dan keluar dari tim.
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.teamId});

  final String teamId;

  Future<void> _memberActions(BuildContext context, Map<String, dynamic> m) async {
    final userId = m['user_id'] as String;
    final name = m['display_name'] as String? ?? 'anggota';
    final isLeader = m['role'] == 'ketua';
    final action = await showOptionsSheet<String>(
      context,
      title: name,
      options: [
        SheetOption('role', isLeader ? 'Jadikan anggota biasa' : 'Jadikan ketua', Icons.star_rounded, tone: Tone.lime),
        const SheetOption('remove', 'Keluarkan dari tim', Icons.person_remove_rounded, danger: true),
      ],
    );
    if (!context.mounted || action == null) return;
    if (action == 'role') {
      await runAction(context, () => teamRepo.setMemberRole(teamId, userId, isLeader ? 'anggota' : 'ketua'));
    } else if (action == 'remove') {
      final ok = await confirmDialog(
        context,
        title: 'Keluarkan $name?',
        message: 'Tugasnya yang belum selesai menjadi belum ditugaskan. Catatannya tetap tersimpan.',
        confirm: 'Keluarkan',
      );
      if (ok && context.mounted) await runAction(context, () => teamRepo.removeMember(teamId, userId));
    }
  }

  Future<void> _leave(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari tim?',
      message: 'Kamu tidak bisa melihat card tim ini lagi sampai bergabung kembali.',
      confirm: 'Keluar dari tim',
      pose: Pose.panik,
      who: Cast.semi,
    );
    if (!ok || !context.mounted) return;
    final done = await runAction(context, () => teamRepo.leaveTeam(teamId));
    if (done && context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<String?>(
          stream: () => teamRepo.watchMyRole(teamId),
          builder: (context, myRole) => ListView(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
              const SizedBox(height: 14),
              Text('Anggota', style: context.tt.displayLarge),
              const SizedBox(height: 16),
              Live<Rows>(
                stream: () => teamRepo.watchTeam(teamId),
                builder: (context, rows) {
                  if (rows.isEmpty) return const SizedBox.shrink();
                  final code = rows.first['join_code'] as String? ?? '';
                  final pretty = code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
                  return FlatCard(
                    color: hc.anchor,
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Kode tim', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
                      const SizedBox(height: 4),
                      Text(pretty, style: context.tt.displayMedium?.copyWith(color: Brand.lime, letterSpacing: 4)),
                      const SizedBox(height: 4),
                      Text(
                        'Anggota baru membuka Tim > Gabung, lalu mengetik kode ini.',
                        style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
                      ),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        PillButton(
                          label: 'Salin kode',
                          icon: Icons.content_copy_rounded,
                          kind: PillKind.accent,
                          onPressed: () async {
                            await Clipboard.setData(ClipboardData(text: code));
                            if (context.mounted) showMessage(context, 'Kode tim disalin');
                          },
                        ),
                        if (myRole == 'ketua')
                          PillButton(
                            label: 'Ganti kode',
                            icon: Icons.refresh_rounded,
                            kind: PillKind.onAnchor,
                            onPressed: () async {
                              final ok = await confirmDialog(
                                context,
                                title: 'Ganti kode tim?',
                                message: 'Kode lama langsung tidak berlaku. Anggota yang sudah bergabung tidak terpengaruh.',
                                confirm: 'Ganti kode',
                                danger: false,
                              );
                              if (ok && context.mounted) {
                                await runAction(context, () => teamRepo.regenerateJoinCode(teamId), success: 'Kode baru dibuat');
                              }
                            },
                          ),
                      ]),
                    ]),
                  );
                },
              ),
              const SizedBox(height: 8),
              Live<Rows>(
                stream: () => teamRepo.watchMembers(teamId),
                builder: (context, members) {
                  final activeMembers = members.where((m) => m['status'] == 'aktif').toList();
                  final former = members.where((m) => m['status'] != 'aktif').toList();
                  Widget row(Map<String, dynamic> m) {
                    final me = m['user_id'] == currentUserId;
                    final canManage = myRole == 'ketua' && m['status'] == 'aktif' && !me;
                    return Pressable(
                      onTap: canManage ? () => _memberActions(context, m) : null,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          Avatar(m['display_name'] as String?, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              m['display_name'] as String? ?? 'Pengguna',
                              style: context.tt.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (me) ...[const Tag('Kamu', tone: Tone.blue), const SizedBox(width: 6)],
                          if (m['role'] == 'ketua') const Tag('Ketua', tone: Tone.lime, icon: Icons.star_rounded, strong: true),
                          if (canManage) Icon(Icons.more_horiz_rounded, color: hc.ink3),
                        ]),
                      ),
                    );
                  }

                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionTitle('Aktif', count: activeMembers.length),
                    FlatCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(children: [for (final m in activeMembers) row(m)]),
                    ),
                    if (former.isNotEmpty) ...[
                      SectionTitle('Sudah keluar', count: former.length),
                      Opacity(
                        opacity: 0.6,
                        child: FlatCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Column(children: [for (final m in former) row(m)]),
                        ),
                      ),
                    ],
                  ]);
                },
              ),
              const SizedBox(height: 28),
              PillButton(
                label: 'Keluar dari tim',
                icon: Icons.logout_rounded,
                kind: PillKind.danger,
                expand: true,
                onPressed: () => _leave(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### `lib/ui/theme.dart`
```dart
import 'package:flutter/material.dart';

/// Warna brand Hihu Lomba (palet referensi): biru, tinta, lime, lavender.
abstract final class Brand {
  static const blue = Color(0xFF3760F9);
  static const ink = Color(0xFF17161B);
  static const lime = Color(0xFFD2FC59);
  static const lavender = Color(0xFFDAD9FB);
  static const white = Color(0xFFFFFFFF);
}

/// Nada warna dengan arti yang sama di seluruh app (Law of Similarity):
///  * lime     = selesai, berhasil, aksi utama
///  * blue     = sedang berjalan, aktif
///  * lavender = info, pembimbing, sekunder
///  * coral    = mendesak, lewat tenggat, bahaya
///  * neutral  = biasa
enum Tone { lime, blue, lavender, coral, neutral }

@immutable
class ToneColors {
  const ToneColors({required this.strong, required this.soft, required this.ink, required this.onStrong});

  /// Blok berwarna penuh.
  final Color strong;

  /// Latar lembut (tile ikon, tag).
  final Color soft;

  /// Teks/ikon di atas [soft].
  final Color ink;

  /// Teks/ikon di atas [strong].
  final Color onStrong;
}

/// Token warna app. Dibaca lewat `context.hc`.
/// Desain datar: tanpa bayangan, permukaan dibedakan lewat warna.
@immutable
class Hc extends ThemeExtension<Hc> {
  const Hc({
    required this.dark,
    required this.paper,
    required this.card,
    required this.muted,
    required this.line,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.anchor,
    required this.onAnchor,
    required this.onAnchorMuted,
    required this.tones,
  });

  final bool dark;

  /// Latar halaman.
  final Color paper;

  /// Kartu standar.
  final Color card;

  /// Chip, kolom isian, track progres.
  final Color muted;
  final Color line;
  final Color ink;
  final Color ink2;
  final Color ink3;

  /// Kartu "jangkar" gelap: ringkasan utama, nav, kode tim.
  final Color anchor;
  final Color onAnchor;
  final Color onAnchorMuted;
  final Map<Tone, ToneColors> tones;

  ToneColors tone(Tone t) => tones[t]!;

  static const light = Hc(
    dark: false,
    paper: Color(0xFFF3F3F7),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFFE8E8EF),
    line: Color(0xFFDEDEE7),
    ink: Brand.ink,
    ink2: Color(0xFF4A4954),
    ink3: Color(0xFF6E6D78),
    anchor: Brand.ink,
    onAnchor: Color(0xFFFFFFFF),
    onAnchorMuted: Color(0xFFA09FAA),
    tones: {
      Tone.lime: ToneColors(strong: Brand.lime, soft: Color(0xFFEFFBC9), ink: Color(0xFF4A5E00), onStrong: Brand.ink),
      Tone.blue: ToneColors(strong: Brand.blue, soft: Color(0xFFE3E9FF), ink: Color(0xFF2342C9), onStrong: Brand.white),
      Tone.lavender: ToneColors(strong: Brand.lavender, soft: Color(0xFFEDECFD), ink: Color(0xFF4D49AE), onStrong: Brand.ink),
      Tone.coral: ToneColors(strong: Color(0xFFFF7B67), soft: Color(0xFFFFE6E1), ink: Color(0xFFB3321F), onStrong: Brand.ink),
      Tone.neutral: ToneColors(strong: Color(0xFFDCDCE5), soft: Color(0xFFE8E8EF), ink: Color(0xFF4A4954), onStrong: Brand.ink),
    },
  );

  static const darkTheme = Hc(
    dark: true,
    paper: Color(0xFF0F0F12),
    card: Color(0xFF1B1A20),
    muted: Color(0xFF26252C),
    line: Color(0xFF2E2D35),
    ink: Color(0xFFF4F3F8),
    ink2: Color(0xFFC6C5CF),
    ink3: Color(0xFF8E8D98),
    anchor: Color(0xFF2A2932),
    onAnchor: Color(0xFFF4F3F8),
    onAnchorMuted: Color(0xFFA09FAA),
    tones: {
      Tone.lime: ToneColors(strong: Brand.lime, soft: Color(0xFF262E10), ink: Brand.lime, onStrong: Brand.ink),
      Tone.blue: ToneColors(strong: Brand.blue, soft: Color(0xFF1D2547), ink: Color(0xFFA9BAFF), onStrong: Brand.white),
      Tone.lavender: ToneColors(strong: Color(0xFFB9B7F7), soft: Color(0xFF25243F), ink: Color(0xFFCFCDFC), onStrong: Brand.ink),
      Tone.coral: ToneColors(strong: Color(0xFFFF8A78), soft: Color(0xFF3A1E1A), ink: Color(0xFFFFB2A6), onStrong: Brand.ink),
      Tone.neutral: ToneColors(strong: Color(0xFF3A3942), soft: Color(0xFF26252C), ink: Color(0xFFC6C5CF), onStrong: Color(0xFFF4F3F8)),
    },
  );

  @override
  Hc copyWith() => this;

  @override
  Hc lerp(ThemeExtension<Hc>? other, double t) => (other is Hc && t >= 0.5) ? other : this;
}

extension HcContext on BuildContext {
  Hc get hc => Theme.of(this).extension<Hc>() ?? Hc.light;
  TextTheme get tt => Theme.of(this).textTheme;
}

/// Teks yang terbaca di atas warna [bg] (gelap -> terang, terang -> tinta).
Color onColor(Color bg) => bg.computeLuminance() < 0.4 ? const Color(0xFFF7F7FA) : Brand.ink;

const _font = 'PlusJakartaSans';

TextStyle _style(double size, double height, FontWeight weight, [double track = 0]) => TextStyle(
      fontFamily: _font,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: track,
    );

/// Skala huruf: judul besar rapat (ala referensi), isi lega.
TextTheme _textTheme(Hc c) => TextTheme(
      displayLarge: _style(40, 44, FontWeight.w800, -1.4),
      displayMedium: _style(32, 36, FontWeight.w800, -1.0),
      displaySmall: _style(26, 30, FontWeight.w800, -0.6),
      headlineSmall: _style(22, 30, FontWeight.w700, -0.3),
      titleLarge: _style(20, 26, FontWeight.w800, -0.4),
      titleMedium: _style(16, 22, FontWeight.w700, -0.1),
      titleSmall: _style(14, 20, FontWeight.w700),
      bodyLarge: _style(16, 24, FontWeight.w400),
      bodyMedium: _style(14, 20, FontWeight.w400),
      bodySmall: _style(12, 16, FontWeight.w500),
      labelLarge: _style(14, 18, FontWeight.w700),
      labelMedium: _style(12, 16, FontWeight.w600),
      labelSmall: _style(11, 14, FontWeight.w600, 0.2),
    ).apply(bodyColor: c.ink, displayColor: c.ink);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? Hc.darkTheme : Hc.light;
  final scheme = ColorScheme.fromSeed(seedColor: Brand.blue, brightness: brightness).copyWith(
    primary: c.ink,
    onPrimary: c.paper,
    secondary: Brand.blue,
    onSecondary: Brand.white,
    tertiary: Brand.lime,
    onTertiary: Brand.ink,
    error: c.tone(Tone.coral).ink,
    surface: c.paper,
    onSurface: c.ink,
    onSurfaceVariant: c.ink2,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.muted,
    outline: c.line,
    outlineVariant: c.line,
    surfaceTint: Colors.transparent,
  );
  final text = _textTheme(c);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    canvasColor: c.paper,
    fontFamily: _font,
    textTheme: text,
    extensions: [c],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.dark ? c.muted : Brand.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Brand.white),
      actionTextColor: Brand.lime,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.paper,
      modalBackgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.line,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Brand.blue,
      selectionColor: Brand.blue.withValues(alpha: 0.25),
      selectionHandleColor: Brand.blue,
    ),
  );
}
```

### `lib/ui/today_screen.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../update/update_check.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Beranda "Hari ini": satu kalimat ringkasan dulu (yang paling penting di
/// posisi pertama, Serial Position Effect), lalu tugasku, deadline, dan card
/// yang di-pin. Setiap bagian dibatasi supaya mudah dipindai (Miller's Law).
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.update,
    required this.onUpdate,
    required this.onDismissUpdate,
    required this.onProfile,
  });

  final AvailableUpdate? update;
  final ValueChanged<AvailableUpdate> onUpdate;
  final VoidCallback onDismissUpdate;
  final VoidCallback onProfile;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  static const _taskLimit = 5;
  bool _allTasks = false;

  Future<void> _toggle(Map<String, dynamic> task, bool done, int openCount) async {
    final id = task['id'] as String;
    final ok = await runAction(context, () => taskRepo.setDone(id, done));
    if (!ok || !mounted || !done) return;
    if (openCount == 1) {
      // Tugas terakhir beres: momen puncak dirayakan (Peak-End Rule).
      await showCelebration(context,
          title: 'Semua beres!', message: 'Tidak ada tugas terbuka lagi untukmu. Mantap.', who: Cast.heksa);
    } else {
      showMessage(context, 'Tugas selesai', actionLabel: 'Batal', onAction: () => taskRepo.setDone(id, false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;
    return SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<String?>(
          stream: todayRepo.watchMyName,
          builder: (context, name) => Live<Rows>(
            stream: todayRepo.watchMyOpenTasks,
            builder: (context, tasks) => Live<Rows>(
              stream: todayRepo.watchUpcomingStages,
              builder: (context, stages) {
                final shown = _allTasks ? tasks : tasks.take(_taskLimit).toList();
                return ListView(
                  padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
                  children: [
                    Appear(index: 0, child: _Header(name: name, onProfile: widget.onProfile)),
                    if (update != null) ...[
                      const SizedBox(height: 16),
                      _UpdateCard(
                        update: update,
                        onUpdate: () => widget.onUpdate(update),
                        onDismiss: widget.onDismissUpdate,
                      ),
                    ],
                    const _RejectedCard(),
                    const SizedBox(height: 16),
                    Appear(index: 1, child: _Hero(name: name, tasks: tasks, stages: stages)),
                    Appear(
                      index: 2,
                      child: SectionTitle(
                        'Tugasku',
                        count: tasks.isEmpty ? null : tasks.length,
                        action: tasks.length > _taskLimit ? (_allTasks ? 'Ringkas' : 'Semua') : null,
                        onAction: () => setState(() => _allTasks = !_allTasks),
                      ),
                    ),
                    if (tasks.isEmpty)
                      const Appear(
                        index: 3,
                        child: EmptyState(
                          compact: true,
                          pose: Pose.senang,
                          who: Cast.heksa,
                          title: 'Tidak ada tugas terbuka',
                          message: 'Tugas yang ditugaskan ke kamu muncul di sini, dari semua tim.',
                        ),
                      )
                    else
                      Appear(
                        index: 3,
                        child: FlatCard(
                          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                          child: Column(children: [
                            for (var i = 0; i < shown.length; i++) ...[
                              if (i > 0) Divider(height: 1, indent: 52, color: context.hc.line),
                              _myTaskRow(shown[i], tasks.length),
                            ],
                          ]),
                        ),
                      ),
                    if (!_allTasks && tasks.length > _taskLimit)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          '+${tasks.length - _taskLimit} tugas lain',
                          textAlign: TextAlign.center,
                          style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
                        ),
                      ),
                    Appear(index: 4, child: const SectionTitle('Deadline terdekat')),
                    Appear(index: 5, child: _Deadlines(stages: stages)),
                    Appear(index: 6, child: const SectionTitle('Di-pin')),
                    const Appear(index: 7, child: _Pinned()),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _myTaskRow(Map<String, dynamic> t, int openCount) {
    final needs = asInt(t['requires_attachment']) == 1;
    return TaskRow(
      title: t['title'] as String? ?? '',
      done: false,
      needsAttachment: needs,
      onToggle: (v) => _toggle(t, v, openCount),
      onAttach: () => attachLinkFlow(
        context,
        cardId: t['card_id'] as String,
        teamId: t['team_id'] as String,
        taskId: t['id'] as String,
        title: t['title'] as String? ?? '',
      ),
      onTap: () => openCard(context, t['card_id'] as String),
      meta: [
        Text(
          t['card_title'] as String? ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
        ),
        if (parseTime(t['due_at']) != null) dueTag(parseTime(t['due_at'])),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.name, required this.onProfile});

  final String? name;
  final VoidCallback onProfile;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final now = DateTime.now();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('Hari ini', style: context.tt.displayLarge)),
        Tooltip(
          message: 'Akun',
          child: Pressable(
            onTap: onProfile,
            semanticLabel: 'Akun dan keluar',
            child: Avatar(name, size: 48),
          ),
        ),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Dot(hc.tone(Tone.coral).strong),
        const SizedBox(width: 8),
        Expanded(child: Text(longDate(now), style: context.tt.titleSmall?.copyWith(color: hc.ink2))),
        const SyncChip(),
      ]),
    ]);
  }
}

/// Kartu jangkar gelap: satu kalimat yang merangkum hari ini (Chunking +
/// Selective Attention). Bagian penting ditulis terang, sisanya redup.
class _Hero extends StatelessWidget {
  const _Hero({required this.name, required this.tasks, required this.stages});

  final String? name;
  final Rows tasks;
  final Rows stages;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final first = (name ?? '').trim().split(' ').first;
    final now = DateTime.now();
    final open = tasks.length;
    final overdue = tasks.where((t) {
      final due = parseTime(t['due_at']);
      return due != null && due.isBefore(now);
    }).length;
    final next = stages.isEmpty ? null : stages.first;
    final nextDue = next == null ? null : parseTime(next['due_at']);

    final coral = hc.tone(Tone.coral).strong;
    TextSpan plain(String s) => TextSpan(text: s);
    TextSpan hi(String s, [Color? color]) =>
        TextSpan(text: s, style: TextStyle(color: color ?? hc.onAnchor, fontWeight: FontWeight.w800));

    final spans = <InlineSpan>[hi(first.isEmpty ? 'Hai! ' : 'Hai, $first! ')];
    if (open == 0 && next == null) {
      spans.addAll([plain('Hari ini '), hi('tidak ada tugas', Brand.lime), plain(' untukmu. Cari lomba baru, atau istirahat dulu.')]);
    } else {
      if (open > 0) {
        spans.addAll([plain('Kamu punya '), hi('$open tugas', Brand.lime)]);
        if (overdue > 0) spans.addAll([plain(', '), hi('$overdue lewat tenggat', coral)]);
      } else {
        spans.add(plain('Tugasmu sudah beres'));
      }
      if (next != null && nextDue != null) {
        spans.addAll([
          plain(open > 0 ? ', lalu ' : '. Berikutnya '),
          hi(next['title'] as String? ?? 'tahap berikutnya'),
          plain(' untuk '),
          hi(next['card_title'] as String? ?? 'lomba'),
          plain(' '),
          hi(relativeDays(nextDue), nextDue.isBefore(now) ? coral : null),
        ]);
      }
      spans.add(plain('.'));
    }

    final Pose pose;
    if (open == 0 && next == null) {
      pose = Pose.tidur;
    } else {
      pose = poseFor(overdue: overdue, due: nextDue, done: 0, total: open == 0 ? 0 : open);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(hRadius),
      child: Container(
        color: hc.anchor,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
            child: Padding(
              padding: const EdgeInsets.only(right: 84),
              child: Text.rich(
                TextSpan(children: spans),
                style: context.tt.headlineSmall?.copyWith(color: hc.onAnchorMuted, height: 1.35),
              ),
            ),
          ),
          Positioned(
            right: -14,
            bottom: -22,
            child: Mascot(pose == Pose.normal ? Pose.halo : pose, who: Cast.heksa, size: 112, onDark: true),
          ),
        ]),
      ),
    );
  }
}

class _Deadlines extends StatelessWidget {
  const _Deadlines({required this.stages});

  final Rows stages;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    if (stages.isEmpty) {
      return FlatCard(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          const IconTile(Icons.event_rounded, tone: Tone.blue, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Belum ada tahap bertanggal. Atur tanggalnya di timeline card supaya hitung mundurnya muncul di sini.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
            ),
          ),
        ]),
      );
    }
    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.6).toDouble();
    final items = stages.take(8).toList();
    return SizedBox(
      height: 168 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = items[i];
          final due = parseTime(s['due_at'])!;
          final tone = dueTone(due);
          final bg = tone == Tone.neutral ? hc.card : hc.tone(tone).strong;
          final (big, small) = countdownParts(due);
          return SizedBox(
            width: 176,
            child: FlatCard(
              color: bg,
              padding: const EdgeInsets.all(16),
              onTap: () => openCard(context, s['card_id'] as String),
              semanticLabel: '${s['title']}, ${relativeDays(due)}',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(big, style: context.tt.displayMedium?.copyWith(color: onColor(bg), height: 1)),
                if (small.isNotEmpty) Text(small, style: context.tt.labelMedium?.copyWith(color: onColor(bg).withValues(alpha: 0.7))),
                const Spacer(),
                Text(s['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall?.copyWith(color: onColor(bg))),
                Text(
                  s['card_title'] as String? ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: onColor(bg).withValues(alpha: 0.7)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

class _Pinned extends StatelessWidget {
  const _Pinned();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: todayRepo.watchPinnedCards,
      builder: (context, cards) {
        if (cards.isEmpty) {
          return FlatCard(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              const IconTile(Icons.push_pin_rounded, tone: Tone.lavender, size: 40),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Pin card yang sedang jalan (ikon pin di halaman card) supaya selalu ada di sini.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
                ),
              ),
            ]),
          );
        }
        return TwoColumnGrid(children: [
          for (final c in cards) _PinnedFolder(card: c),
        ]);
      },
    );
  }
}

class _PinnedFolder extends StatelessWidget {
  const _PinnedFolder({required this.card});

  final Map<String, dynamic> card;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = kindVisual(card['kind'] as String?);
    final bg = hc.tone(kind.tone).strong;
    final fg = onColor(bg);
    final done = asInt(card['task_done']);
    final total = asInt(card['task_total']);
    final nextDue = parseTime(card['next_due']);
    return FolderCard(
      color: bg,
      onTap: () => openCard(context, card['id'] as String),
      semanticLabel: 'Buka ${card['title']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: fg.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
          child: Icon(kind.icon, size: 20, color: fg),
        ),
        const SizedBox(height: 12),
        Text(card['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(color: fg)),
        const SizedBox(height: 2),
        Text(
          card['next_stage'] == null
              ? (cardStatusLabels[card['status']] ?? '')
              : '${card['next_stage']}${nextDue == null ? '' : ' · ${relativeDays(nextDue)}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.75)),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ProgressSegments(done: done, total: total, fill: fg, track: fg.withValues(alpha: 0.18), height: 6),
      ]),
    );
  }
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.update, required this.onUpdate, required this.onDismiss});

  final AvailableUpdate update;
  final VoidCallback onUpdate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      color: Brand.blue,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconTile(Icons.system_update_rounded, tone: Tone.lime, size: 40, strong: true),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Versi baru siap dipasang (${update.tag})', style: context.tt.titleSmall?.copyWith(color: Brand.white)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          PillButton(label: 'Unduh', icon: Icons.download_rounded, kind: PillKind.accent, onPressed: onUpdate),
          const SizedBox(width: 8),
          PillButton(label: 'Nanti', kind: PillKind.onAnchor, onPressed: onDismiss),
        ]),
      ]),
    );
  }
}

/// Perubahan yang ditolak server (mis. dikeluarkan dari tim saat offline).
class _RejectedCard extends StatelessWidget {
  const _RejectedCard();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: rejectedRepo.watch,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: FlatCard(
            color: hc.tone(Tone.coral).soft,
            padding: const EdgeInsets.fromLTRB(10, 12, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Mascot(Pose.panik, who: Cast.koko, size: 60),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${rows.length} perubahan ditolak server dan tidak tersimpan.',
                    style: context.tt.titleSmall?.copyWith(color: hc.tone(Tone.coral).ink),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                PillButton(label: 'Lihat', kind: PillKind.soft, onPressed: () => _showDetails(context, rows)),
                const SizedBox(width: 8),
                PillButton(label: 'Mengerti', onPressed: rejectedRepo.clear),
              ]),
            ]),
          ),
        );
      },
    );
  }

  void _showDetails(BuildContext context, Rows rows) {
    showHihuSheet<void>(
      context,
      builder: (sheetContext) => SheetBody(
        title: 'Perubahan yang ditolak',
        message: 'Biasanya karena aksesmu berubah saat HP offline, atau card sudah diarsipkan orang lain.',
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FlatCard(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${r['message'] ?? 'Ditolak'}', style: sheetContext.tt.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${r['table_name']} · ${r['operation']}',
                    style: sheetContext.tt.bodySmall?.copyWith(color: sheetContext.hc.ink3),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}
```

### `lib/ui/visuals.dart`
```dart
import 'package:flutter/material.dart';

import '../domain/labels.dart';
import 'mascot.dart';
import 'theme.dart';

/// Pemetaan data -> ikon & nada warna. Satu tempat supaya arti warna konsisten
/// di semua layar (Law of Similarity) dan mudah diubah.

class Visual {
  const Visual(this.icon, this.tone);

  final IconData icon;
  final Tone tone;
}

Visual kindVisual(String? kind) => switch (kind) {
      'karya_tulis' => const Visual(Icons.history_edu_rounded, Tone.lavender),
      'hackathon' => const Visual(Icons.terminal_rounded, Tone.blue),
      'bisnis' => const Visual(Icons.rocket_launch_rounded, Tone.lime),
      _ => const Visual(Icons.emoji_events_rounded, Tone.coral),
    };

Visual statusVisual(String? status) => switch (status) {
      'persiapan' => const Visual(Icons.edit_calendar_rounded, Tone.lavender),
      'berjalan' => const Visual(Icons.bolt_rounded, Tone.blue),
      'selesai' => const Visual(Icons.done_all_rounded, Tone.lime),
      _ => const Visual(Icons.bookmark_rounded, Tone.neutral),
    };

Visual resultVisual(String? result) => switch (result) {
      'juara' => const Visual(Icons.emoji_events_rounded, Tone.lime),
      'finalis' => const Visual(Icons.workspace_premium_rounded, Tone.blue),
      'tidak_lolos' => const Visual(Icons.school_rounded, Tone.lavender),
      _ => const Visual(Icons.do_not_disturb_on_rounded, Tone.neutral),
    };

String resultText(String? result, Object? rank) {
  final label = cardResultLabels[result] ?? 'Selesai';
  if (result == 'juara' && rank != null) return 'Juara $rank';
  return label;
}

const _categoryTones = [Tone.lavender, Tone.blue, Tone.lime, Tone.coral];

/// Ikon kategori to-do dari namanya (template memakai nama yang tetap).
Visual categoryVisual(String name, int index) {
  final n = name.toLowerCase();
  final tone = _categoryTones[index % _categoryTones.length];
  final IconData icon;
  if (n.contains('administrasi')) {
    icon = Icons.badge_rounded;
  } else if (n.contains('riset')) {
    icon = Icons.query_stats_rounded;
  } else if (n.contains('penulisan')) {
    icon = Icons.edit_note_rounded;
  } else if (n.contains('presentasi')) {
    icon = Icons.slideshow_rounded;
  } else if (n.contains('produk') || n.contains('dev')) {
    icon = Icons.code_rounded;
  } else if (n.contains('desain')) {
    icon = Icons.palette_rounded;
  } else if (n.contains('pitch')) {
    icon = Icons.campaign_rounded;
  } else if (n.contains('model')) {
    icon = Icons.account_tree_rounded;
  } else if (n.contains('persiapan')) {
    icon = Icons.checklist_rounded;
  } else if (n.contains('pelaksanaan')) {
    icon = Icons.flag_rounded;
  } else {
    icon = Icons.category_rounded;
  }
  return Visual(icon, tone);
}

Visual noteVisual(String? kind) => switch (kind) {
      'keputusan' => const Visual(Icons.gavel_rounded, Tone.lime),
      'masukan' => const Visual(Icons.school_rounded, Tone.lavender),
      'komentar' => const Visual(Icons.chat_bubble_rounded, Tone.blue),
      _ => const Visual(Icons.sticky_note_2_rounded, Tone.neutral),
    };

/// Nada tenggat: lewat/hari ini = coral, 3 hari = biru, selebihnya netral.
Tone dueTone(DateTime? due, {bool done = false}) {
  if (due == null || done) return Tone.neutral;
  final today = DateUtils.dateOnly(DateTime.now());
  final days = DateUtils.dateOnly(due).difference(today).inDays;
  if (days <= 0) return Tone.coral;
  if (days <= 3) return Tone.blue;
  return Tone.neutral;
}

/// Pose maskot untuk keadaan sebuah card/tahap.
Pose poseFor({required int overdue, required DateTime? due, required int done, required int total, bool hasStage = true}) {
  if (overdue > 0) return Pose.panik;
  if (due != null) {
    final days = DateUtils.dateOnly(due).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    if (days <= 2) return Pose.panik;
  }
  if (total > 0 && done == total) return Pose.senang;
  if (!hasStage) return Pose.mikir;
  return Pose.normal;
}

const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _monthsLong = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// "Jumat, 11 Desember".
String longDate(DateTime t) => '${_days[t.weekday - 1]}, ${t.day} ${_monthsLong[t.month - 1]}';
```

### `lib/ui/widgets.dart`
```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Membangun tampilan dari stream data lokal. Stream dibuat sekali saja
/// (bukan di setiap build) supaya tidak berlangganan ulang terus-menerus.
class Live<T> extends StatefulWidget {
  const Live({super.key, required this.stream, required this.builder});

  final Stream<T> Function() stream;
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<Live<T>> createState() => _LiveState<T>();
}

class _LiveState<T> extends State<Live<T>> {
  late final Stream<T> _stream = widget.stream();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: EmptyState(
              compact: true,
              pose: Pose.panik,
              who: Cast.koko,
              title: 'Gagal memuat data',
              message: '${snapshot.error}',
            ),
          );
        }
        // Tunggu hasil pertama. Setelah itu nilai null pun diteruskan ke builder
        // (mis. card yang belum tersinkron atau sudah dihapus).
        if (snapshot.connectionState == ConnectionState.waiting) return const DelayedSpinner();
        return widget.builder(context, snapshot.data as T);
      },
    );
  }
}

/// Pesan error yang bisa dibaca manusia (pesan RPC Supabase sudah berbahasa Indonesia).
String errorMessage(Object error) {
  if (error is PostgrestException) return error.message;
  if (error is AuthException) return error.message;
  final text = error.toString();
  if (text.contains('SocketException') || text.contains('ClientException')) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  return text.replaceFirst('Exception: ', '').replaceFirst('Bad state: ', '');
}

/// Menjalankan aksi dan menampilkan error-nya sebagai snackbar.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  try {
    await action();
    if (success != null && context.mounted) showMessage(context, success);
    return true;
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return false;
  }
}

/// Minta satu isian teks lewat sheet bawah. Mengembalikan null jika batal/kosong.
Future<String?> askText(
  BuildContext context, {
  required String title,
  String? message,
  String? hint,
  String? initial,
  String confirm = 'Simpan',
  int maxLines = 1,
  TextCapitalization capitalization = TextCapitalization.sentences,
  TextInputType? keyboardType,
}) async {
  final value = await showHihuSheet<String>(
    context,
    builder: (_) => _TextSheet(
      title: title,
      message: message,
      hint: hint,
      initial: initial,
      confirm: confirm,
      maxLines: maxLines,
      capitalization: capitalization,
      keyboardType: keyboardType,
    ),
  );
  final trimmed = value?.trim();
  return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
}

/// Isi sheet [askText]. Controller dimiliki widget ini supaya baru dibuang
/// setelah sheet benar-benar hilang (keyboard yang menutup memicu build ulang).
class _TextSheet extends StatefulWidget {
  const _TextSheet({
    required this.title,
    required this.message,
    required this.hint,
    required this.initial,
    required this.confirm,
    required this.maxLines,
    required this.capitalization,
    required this.keyboardType,
  });

  final String title;
  final String? message;
  final String? hint;
  final String? initial;
  final String confirm;
  final int maxLines;
  final TextCapitalization capitalization;
  final TextInputType? keyboardType;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final TextEditingController _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final single = widget.maxLines == 1;
    return SheetBody(
      title: widget.title,
      message: widget.message,
      children: [
        TextField(
          controller: _controller,
          autofocus: true,
          minLines: 1,
          maxLines: widget.maxLines,
          keyboardType: widget.keyboardType ?? (single ? TextInputType.text : TextInputType.multiline),
          textCapitalization: widget.capitalization,
          textInputAction: single ? TextInputAction.done : TextInputAction.newline,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: widget.hint),
          onSubmitted: single ? (v) => Navigator.pop(context, v) : null,
        ),
      ],
      actions: [
        PillButton(
          label: widget.confirm,
          large: true,
          expand: true,
          onPressed: () => Navigator.pop(context, _controller.text),
        ),
      ],
    );
  }
}

/// Konfirmasi lewat sheet. Aksi berbahaya memakai tombol coral, dan konsekuensinya
/// ditulis jelas di [message].
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirm = 'Ya',
  bool danger = true,
  Pose? pose,
  Cast who = Cast.semi,
}) async {
  final result = await showHihuSheet<bool>(
    context,
    builder: (sheetContext) => SheetBody(
      leading: pose == null ? null : Mascot(pose, who: who, size: 96),
      title: title,
      message: message,
      actions: [
        PillButton(
          label: confirm,
          large: true,
          expand: true,
          kind: danger ? PillKind.danger : PillKind.primary,
          onPressed: () => Navigator.pop(sheetContext, true),
        ),
        PillButton(
          label: 'Batal',
          large: true,
          expand: true,
          kind: PillKind.soft,
          onPressed: () => Navigator.pop(sheetContext, false),
        ),
      ],
    ),
  );
  return result ?? false;
}
```

### `lib/update/update_check.dart`
```dart
import 'dart:convert';
import 'dart:io';

/// Nomor build dan repo diisi oleh GitHub Actions saat build:
///   --dart-define=APP_BUILD=`<nomor run>`  --dart-define=GITHUB_REPO=`<pemilik/repo>`
/// Build lokal tidak mengisinya, jadi pengecekan update dilewati.
const appBuild = int.fromEnvironment('APP_BUILD');
const githubRepo = String.fromEnvironment('GITHUB_REPO');

class AvailableUpdate {
  const AvailableUpdate({required this.tag, required this.build, required this.url});

  final String tag;
  final int build;

  /// Link unduhan APK (atau halaman rilis jika APK tidak ditemukan).
  final String url;
}

/// Mengecek rilis terbaru di GitHub Releases. Rilis dibuat oleh workflow
/// dengan tag `v<versi>-b<nomor build>`. Hanya bekerja untuk repo publik;
/// repo privat menjawab 404 dan pengecekan diam-diam dilewati.
Future<AvailableUpdate?> checkForUpdate() async {
  if (githubRepo.isEmpty || appBuild == 0) return null;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(Uri.parse('https://api.github.com/repos/$githubRepo/releases/latest'));
    request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    request.headers.set(HttpHeaders.userAgentHeader, 'hihu-lomba-app');
    final response = await request.close();
    if (response.statusCode != 200) return null;
    final body = jsonDecode(await response.transform(utf8.decoder).join()) as Map<String, dynamic>;

    final tag = body['tag_name'] as String? ?? '';
    final match = RegExp(r'-b(\d+)$').firstMatch(tag);
    if (match == null) return null;
    final build = int.parse(match.group(1)!);
    if (build <= appBuild) return null;

    String? apkUrl;
    for (final asset in (body['assets'] as List<dynamic>? ?? const [])) {
      final map = asset as Map<String, dynamic>;
      if ((map['name'] as String? ?? '').endsWith('.apk')) {
        apkUrl = map['browser_download_url'] as String?;
        break;
      }
    }
    return AvailableUpdate(tag: tag, build: build, url: apkUrl ?? body['html_url'] as String);
  } catch (_) {
    // Offline atau GitHub tidak bisa dihubungi: coba lagi saat app dibuka berikutnya.
    return null;
  } finally {
    client.close();
  }
}
```

### `pubspec.yaml`
```yaml
name: hihu_lomba
description: Aplikasi manajemen tim lomba (Android dulu, web menyusul).
publish_to: 'none'
version: 0.1.0+1

environment:
  sdk: '>=3.5.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  # Database lokal + sinkron offline dengan Supabase.
  powersync: ^2.6.4
  # Login, RPC, dan unggah file. Versi 3 sudah rilis dengan perubahan besar;
  # proyek ini sengaja tetap di 2.x sampai migrasinya diputuskan.
  supabase_flutter: ^2.17.1
  google_sign_in: ^7.2.0
  path_provider: ^2.1.5
  path: ^1.9.0
  # Menerima teks yang dibagikan dari WhatsApp (dan app lain) menjadi catatan.
  receive_sharing_intent: ^1.9.0
  # Membuka link unduhan versi baru dari GitHub Releases.
  url_launcher: ^6.3.2

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
  # Plus Jakarta Sans (SIL OFL 1.1, lihat assets/fonts/OFL.txt), dibundel supaya
  # tampil sama saat offline. Subset Latin dari Fontsource.
  fonts:
    - family: PlusJakartaSans
      fonts:
        - asset: assets/fonts/PlusJakartaSans-Regular.ttf
          weight: 400
        - asset: assets/fonts/PlusJakartaSans-Medium.ttf
          weight: 500
        - asset: assets/fonts/PlusJakartaSans-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/PlusJakartaSans-Bold.ttf
          weight: 700
        - asset: assets/fonts/PlusJakartaSans-ExtraBold.ttf
          weight: 800
```

### `test/design_test.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/ui/kit.dart';
import 'package:hihu_lomba/ui/mascot.dart';
import 'package:hihu_lomba/ui/parts.dart';
import 'package:hihu_lomba/ui/theme.dart';

/// Memastikan semua komponen design system bisa dirender di tema terang dan
/// gelap tanpa error layout (dijalankan oleh workflow Build Android).
Widget _app(Widget child, Brightness brightness) => MaterialApp(
      theme: buildTheme(brightness),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

final _card = <String, dynamic>{
  'id': 'c1',
  'team_id': 't1',
  'title': 'LKTI OLIVIA 2027 dengan judul yang cukup panjang untuk dua baris',
  'kind': 'karya_tulis',
  'status': 'berjalan',
  'team_name': 'Tim Riset',
  'my_role': 'anggota',
  'task_done': 3,
  'task_total': 8,
  'next_stage': 'Pengumpulan full paper',
  'next_due': DateTime.now().add(const Duration(days: 2)).toUtc().toIso8601String(),
  'archived_at': null,
};

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('komponen dasar tampil tanpa error ($brightness)', (tester) async {
      await tester.pumpWidget(_app(
        Column(children: [
          for (final who in Cast.values)
            for (final pose in Pose.values) Mascot(pose, who: who, size: 80, animate: false),
          const MascotGroup([(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)],
              size: 120, animate: false),
          const MascotGroup([(Cast.semi, Pose.senang), (Cast.koko, Pose.senang)], size: 120, animate: false),
          const PillButton(label: 'Simpan', onPressed: null),
          PillButton(label: 'Buat card', onPressed: () {}, kind: PillKind.accent, expand: true, icon: Icons.add_rounded),
          Row(children: [PillButton(label: 'Dalam baris', onPressed: () {}, kind: PillKind.soft)]),
          const Tag('Lewat tenggat', tone: Tone.coral, icon: Icons.warning_rounded),
          ChoicePill(label: 'Aktif', selected: true, count: 3, onTap: () {}),
          PillRow(children: [for (var i = 0; i < 6; i++) ChoicePill(label: 'Filter $i', selected: i == 0, onTap: () {})]),
          const ProgressSegments(done: 3, total: 8),
          const ProgressSegments(done: 3, total: 20),
          const Avatar('Raka Pratama'),
          const AvatarStack(['Raka', 'Sinta', 'Dewi', 'Bima', 'Ayu']),
          const Stamp(label: 'Juara 1', caption: 'OLIVIA 2027', icon: Icons.emoji_events_rounded),
          CheckCircle(checked: true, onChanged: (_) {}),
          TaskRow(title: 'Abstrak', done: false, onToggle: (_) {}, meta: const [Tag('besok')]),
          TaskRow(title: 'Surat orisinalitas', done: false, needsAttachment: true, onAttach: () {}),
          const EmptyState(pose: Pose.mikir, title: 'Kosong', message: 'Belum ada', animateMascot: false),
          const EmptyState(compact: true, pose: Pose.tidur, title: 'Kosong', message: 'Belum ada', animateMascot: false),
          TwoColumnGrid(children: [
            FolderCard(color: Brand.lime, child: const Text('Map satu')),
            FolderCard(color: Brand.blue, child: const Text('Map dua\ndengan dua baris')),
            FolderCard(color: Brand.lavender, child: const Text('Map tiga')),
          ]),
          CompetitionCard(card: _card, onTap: () {}),
          CompetitionCard(card: {..._card, 'status': 'selesai', 'result': 'juara', 'result_rank': 1}, onTap: () {}),
        ]),
        brightness,
      ));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });
  }

  test('pembulatan teks progres', () {
    expect(progressLine(0, 0), 'Belum ada tugas');
    expect(progressLine(6, 8), 'Tinggal 2 lagi dari 8');
    expect(progressLine(8, 8), 'Semua 8 tugas beres');
  });

  test('inisial nama', () {
    expect(initials('raka pratama'), 'RP');
    expect(initials(null), '?');
  });
}
```

### `test/text_clean_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/text_clean.dart';

void main() {
  group('cleanWhatsApp', () {
    test('membuang jam dan tanggal, nama pengirim tetap', () {
      const raw = '[11/12/26 19.02] Raka: Abstrak dikumpul Jumat ya\n'
          '[11/12/26 19.03] Sinta: Oke, aku cek format';
      expect(hasWhatsAppStamps(raw), isTrue);
      expect(cleanWhatsApp(raw), 'Raka: Abstrak dikumpul Jumat ya\nSinta: Oke, aku cek format');
    });

    test('format ekspor dan AM/PM', () {
      expect(cleanWhatsApp('11/12/26 19.02 - Raka: siap'), 'Raka: siap');
      expect(cleanWhatsApp('[11/12/2026, 7:02 PM] Raka: siap'), 'Raka: siap');
    });

    test('teks biasa tidak diubah', () {
      const raw = 'Deadline full paper 20 Des, jam 23.59';
      expect(hasWhatsAppStamps(raw), isFalse);
      expect(cleanWhatsApp(raw), raw);
    });
  });

  group('normalisasi isian', () {
    test('kode tim menerima huruf kecil, spasi, dan tanda hubung', () {
      expect(normalizeJoinCode(' k7p-q2m '), 'K7PQ2M');
      expect(normalizeJoinCode('K7P Q2M'), 'K7PQ2M');
    });

    test('link tanpa https ditambahkan', () {
      expect(normalizeUrl('drive.google.com/x'), 'https://drive.google.com/x');
      expect(normalizeUrl('http://a.b'), 'http://a.b');
      expect(normalizeUrl('  '), '');
    });

    test('token undangan bebas spasi dan baris baru', () {
      expect(normalizeToken(' ab12\ncd34 '), 'ab12cd34');
    });
  });
}
```

### `tool/apply_update.py`
````python
#!/usr/bin/env python3
"""Menerapkan update.md ke repo, lalu menghapus update.md.

Dijalankan otomatis oleh workflow "Terapkan update.md" setiap kali update.md
di-upload ke akar repo. Bisa juga dijalankan manual:  python3 tool/apply_update.py update.md

Format update.md: setiap file adalah judul berisi path di dalam backtick,
diikuti satu blok kode berisi ISI LENGKAP file itu.

    ### `lib/ui/kit.dart`
    ```dart
    ...isi lengkap...
    ```

Jenis blok khusus (kata setelah backtick pembuka):
    base64  isi file biner (font, gambar) dalam base64
    hapus   file itu dihapus dari repo (isi blok diabaikan)

Blok boleh memakai pagar lebih panjang (````) supaya isi file yang sendirinya
berisi ``` (mis. README) tetap utuh. Judul H1 pertama dipakai sebagai pesan commit.

Demi keamanan, file berikut tidak pernah diubah lewat update.md: .github/
(workflow harus diubah manual), .git/, config.json, keystore, dan path di luar repo.
"""
from __future__ import annotations

import base64
import binascii
import os
import re
import sys
from pathlib import Path

HEADING = re.compile(r"^#{2,4}[ \t]+`([^`\n]+)`[^\n]*$")
FENCE = re.compile(r"^(`{3,}|~{3,})[ \t]*([^\n`]*?)[ \t]*$")
TITLE = re.compile(r"^#[ \t]+(.+?)[ \t]*$", re.M)


def blocked(path: str) -> str | None:
    p = Path(path)
    name = p.name.lower()
    if p.is_absolute() or ".." in p.parts or path.startswith(("/", "\\")):
        return "di luar repo"
    if path.startswith(".github/"):
        return "workflow diubah manual"
    if path.startswith(".git/") or path == ".git":
        return "folder git"
    if name == "config.json" or name.endswith((".jks", ".keystore", ".base64.txt")):
        return "berisi rahasia"
    if path in ("update.md",):
        return "file update itu sendiri"
    return None


def parse(md: str):
    """Mengembalikan daftar (path, jenis, isi). jenis: 'teks', 'base64', 'hapus'."""
    lines = md.split("\n")
    out = []
    i = 0
    while i < len(lines):
        h = HEADING.match(lines[i])
        if not h:
            i += 1
            continue
        path = h.group(1).strip().replace("\\", "/")
        while path.startswith("./"):
            path = path[2:]
        j = i + 1
        while j < len(lines) and not lines[j].strip():
            j += 1
        f = FENCE.match(lines[j]) if j < len(lines) else None
        if not f:
            i += 1
            continue
        fence, info = f.group(1), f.group(2).strip().lower()
        body = []
        k = j + 1
        closed = False
        while k < len(lines):
            line = lines[k]
            stripped = line.strip()
            if stripped and set(stripped) == {fence[0]} and len(stripped) >= len(fence) and line.startswith(fence[0]):
                closed = True
                break
            body.append(line)
            k += 1
        if not closed:
            sys.exit(f"Blok untuk {path} tidak ditutup. Pastikan update.md tersalin utuh.")
        kind = "base64" if info == "base64" else "hapus" if info in ("hapus", "delete") else "teks"
        out.append((path, kind, "\n".join(body)))
        i = k + 1
    return out


def main() -> int:
    src = Path(sys.argv[1] if len(sys.argv) > 1 else "update.md")
    if not src.exists():
        print(f"{src} tidak ada; tidak ada yang diterapkan.")
        return 0
    md = src.read_text(encoding="utf-8").replace("\r\n", "\n")
    entries = parse(md)
    if not entries:
        sys.exit("Tidak ada file di update.md. Format: judul ### `path` lalu blok kode berisi isi file.")

    written, deleted, skipped = [], [], []
    for path, kind, body in entries:
        reason = blocked(path)
        if reason:
            skipped.append(f"{path} ({reason})")
            continue
        p = Path(path)
        if kind == "hapus":
            if p.exists():
                p.unlink()
                deleted.append(path)
            continue
        p.parent.mkdir(parents=True, exist_ok=True)
        if kind == "base64":
            try:
                data = base64.b64decode("".join(body.split()), validate=True)
            except (binascii.Error, ValueError):
                sys.exit(f"Isi base64 untuk {path} rusak. Pastikan update.md tersalin utuh.")
            p.write_bytes(data)
        else:
            p.write_text(body.rstrip("\n") + "\n", encoding="utf-8")
        written.append(path)

    if not written and not deleted:
        sys.exit("Semua file di update.md dilewati; tidak ada yang berubah.")

    src.unlink()
    title = TITLE.search(md)
    judul = title.group(1) if title else "Terapkan update.md"

    lines = [f"### {judul}", "", f"{len(written)} file ditulis, {len(deleted)} dihapus, {len(skipped)} dilewati.", ""]
    lines += [f"- ditulis: `{w}`" for w in written]
    lines += [f"- dihapus: `{d}`" for d in deleted]
    lines += [f"- dilewati: `{s}`" for s in skipped]
    report = "\n".join(lines)
    print(report)
    if os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(os.environ["GITHUB_STEP_SUMMARY"], "a", encoding="utf-8") as fh:
            fh.write(report + "\n")
    if os.environ.get("GITHUB_OUTPUT"):
        with open(os.environ["GITHUB_OUTPUT"], "a", encoding="utf-8") as fh:
            fh.write(f"judul={judul.replace(chr(10), ' ')}\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
````

### `tool/make_update.py`
```python
#!/usr/bin/env python3
"""Membuat update.md dari perubahan git sejak commit tertentu.

    python3 tool/make_update.py <commit-dasar> [--judul "Judul update"] [--keluar update.md]

Isi file teks ditulis lengkap; file biner ditulis sebagai base64; file yang
dihapus ditandai "hapus". File di .github/ tidak ikut (workflow diubah manual),
dan gambar yang dibuat ulang oleh tool/mascot.py juga tidak ikut, karena
workflow "Terapkan update.md" menggambarnya ulang.
"""
from __future__ import annotations

import argparse
import base64
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LANG = {".dart": "dart", ".py": "python", ".sql": "sql", ".yaml": "yaml", ".yml": "yaml", ".md": "markdown",
        ".sh": "bash", ".json": "json", ".xml": "xml", ".toml": "toml", ".txt": "text"}
REGENERATED = ("assets/launcher/", "docs/gambar/")


def git(*args: str) -> str:
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout


def skip(path: str) -> bool:
    return path.startswith(".github/") or (path.startswith(REGENERATED) and not path.endswith(".xml"))


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("base")
    ap.add_argument("--judul", default="Update Hihu Lomba")
    ap.add_argument("--keluar", default="update.md")
    ap.add_argument("--hapus", action="append", default=[],
                    help="file yang juga dihapus walau tidak ada di git (mis. gambar lama buatan script)")
    a = ap.parse_args()

    changes = []
    for line in git("diff", "--name-status", "--no-renames", f"{a.base}..HEAD").splitlines():
        status, path = line.split("\t", 1)
        if not skip(path) or (status[0] == "D" and not path.startswith(".github/")):
            changes.append((status[0], path))
    changes += [("D", path) for path in a.hapus if ("D", path) not in changes]
    if not changes:
        sys.exit("Tidak ada perubahan.")

    head = git("rev-parse", "--short", "HEAD").strip()
    out = [
        f"# {a.judul}",
        "",
        f"Dibuat dari commit {a.base} sampai {head}. Upload file ini ke akar repo; workflow",
        '"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.',
        "",
    ]
    for status, path in changes:
        if status == "D":
            out += [f"### `{path}`", "```hapus", "```", ""]
            continue
        data = (ROOT / path).read_bytes()
        try:
            text = data.decode("utf-8")
            binary = "\x00" in text
        except UnicodeDecodeError:
            binary = True
        if binary:
            b64 = base64.b64encode(data).decode()
            body = "\n".join(b64[i:i + 100] for i in range(0, len(b64), 100))
            out += [f"### `{path}`", "```base64", body, "```", ""]
            continue
        longest = max([len(m.group(1)) for m in re.finditer(r"^[ \t]*(`{3,})", text, re.M)] + [2])
        fence = "`" * max(3, longest + 1)
        lang = LANG.get(Path(path).suffix, "")
        out += [f"### `{path}`", f"{fence}{lang}", text.rstrip("\n"), fence, ""]

    Path(a.keluar).write_text("\n".join(out), encoding="utf-8")
    size = Path(a.keluar).stat().st_size
    print(f"{a.keluar}: {len(changes)} file, {size / 1024:.0f} KB")
    return 0


if __name__ == "__main__":
    sys.exit(main())
```

### `tool/mascot.py`
```python
#!/usr/bin/env python3
"""Sumber tunggal trio maskot dan ikon app Hihu Lomba.

Trio: Semi (semanggi biru, wajah tim), Heksa (segi enam lime, si kalem pencatat),
dan Koko (kartu lomba coral, si heboh). Ketiganya dipakai di app; siapa tampil di
mana diatur di kode UI (lihat docs/desain.md). IKON_APP memilih ikon launcher:
"semi", "heksa", "koko", atau "trio". Commit perubahan script ini; workflow
"Terapkan update.md" menjalankannya dan membuat build baru.

Satu spesifikasi bentuk dipakai untuk semua keluaran, jadi gambar di app,
pratinjau, dan ikon selalu sama:
  * lib/ui/mascot_data.dart      (dibaca _MascotPainter di Flutter, ketiga maskot)
  * assets/launcher/res/...      (ikon launcher Android, disalin patch_android.py)
  * docs/gambar/maskot.png       (semua pose ketiga maskot)
  * docs/gambar/trio.png         (contoh tampil bersama)
  * docs/gambar/ikon.png, opsi-ikon.png

Jalankan:  python3 tool/mascot.py   (butuh: pip install cairocffi)

Gaya: bentuk dasar datar tanpa garis tepi, bayangan, pipi merah, atau kilau.
Karakter datang dari bentuk badan dan mata (putih besar, pupil menempel di tepi
sesuai arah pandang, ukuran mata boleh beda).

Kanvas 300 x 300, lantai di y = 262. Path hanya memakai perintah absolut
M, L, C, Q, Z, ditambah E (elips: cx cy rx ry) supaya parser di Dart kecil.
"""
from __future__ import annotations

import math
import pathlib
import sys

IKON_APP = "semi"

ROOT = pathlib.Path(__file__).resolve().parent.parent

INK = "#17161B"
LIME = "#D2FC59"
BLUE = "#3760F9"
LAVENDER = "#DAD9FB"
LAVENDER_DEEP = "#B9B7F7"
CORAL = "#FF7B67"
WHITE = "#FFFFFF"
PAPER = "#F3F3F7"

POSES = ["normal", "halo", "senang", "mikir", "panik", "tidur", "juara", "baca"]
POSE_LABELS = {
    "normal": "Normal", "halo": "Halo", "senang": "Senang", "mikir": "Mikir",
    "panik": "Panik", "tidur": "Tidur", "juara": "Juara", "baca": "Baca",
}

# Warna bersama. Badan dan bagian khusus diatur per maskot.
_ACC_LIGHT = {"eyeWhite": WHITE, "pupil": INK, "eyeStroke": INK, "mouth": INK, "mark": INK, "drop": BLUE,
              "c1": LIME, "c2": CORAL, "c3": BLUE, "trophy": LIME, "trophyMark": INK,
              "paper": WHITE, "paperLine": LAVENDER_DEEP}
_ACC_DARK = {"eyeWhite": WHITE, "pupil": INK, "eyeStroke": INK, "mouth": INK, "mark": LAVENDER, "drop": "#8FA6FF",
             "c1": LIME, "c2": CORAL, "c3": LAVENDER, "trophy": LIME, "trophyMark": INK,
             "paper": WHITE, "paperLine": LAVENDER_DEEP}


# ---------------------------------------------------------------------------
# Pembangun path. Transformasi langsung diterapkan ke koordinat, jadi Dart
# hanya menggambar titik jadi.
# ---------------------------------------------------------------------------

class P:
    def __init__(self, ox=0.0, oy=0.0, rot=0.0, sx=1.0, sy=1.0, pivot=(0.0, 0.0)):
        self.cmds: list[tuple] = []
        self.ox, self.oy, self.rot, self.sx, self.sy, self.pivot = ox, oy, rot, sx, sy, pivot

    def _t(self, x, y):
        px, py = self.pivot
        x, y = (x - px) * self.sx, (y - py) * self.sy
        a = math.radians(self.rot)
        x, y = x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a)
        return x + px + self.ox, y + py + self.oy

    def M(self, x, y):
        self.cmds.append(("M", *self._t(x, y)))
        return self

    def L(self, x, y):
        self.cmds.append(("L", *self._t(x, y)))
        return self

    def C(self, x1, y1, x2, y2, x, y):
        self.cmds.append(("C", *self._t(x1, y1), *self._t(x2, y2), *self._t(x, y)))
        return self

    def Q(self, x1, y1, x, y):
        self.cmds.append(("Q", *self._t(x1, y1), *self._t(x, y)))
        return self

    def Z(self):
        self.cmds.append(("Z",))
        return self

    def E(self, cx, cy, rx, ry):
        x, y = self._t(cx, cy)
        self.cmds.append(("E", x, y, rx * abs(self.sx), ry * abs(self.sy)))
        return self

    def poly(self, pts, close=True):
        self.M(*pts[0])
        for p in pts[1:]:
            self.L(*p)
        return self.Z() if close else self

    def d(self) -> str:
        out = []
        for c in self.cmds:
            out.append(c[0])
            out.extend(f"{v:.1f}".rstrip("0").rstrip(".") for v in c[1:])
        return " ".join(out)


class Layer:
    """prop=True menandai hiasan (konfeti, tanda tanya, zz, tetes keringat). Saat tampil
    bersama (duo/trio), hiasan hanya digambar pada maskot paling depan supaya tidak ramai."""

    def __init__(self, role: str, path: P | None = None, stroke: float = 0.0, alpha: float = 1.0, prop=False):
        self.role, self.path, self.stroke, self.alpha, self.prop = role, path or P(), stroke, alpha, prop


def deco(role: str, path: P, stroke: float = 0.0) -> Layer:
    return Layer(role, path, stroke=stroke, prop=True)


EYES = Layer("eyes")  # penanda: mata digambar di posisi ini


def look(dx, dy):
    """Arah pandang sebagai vektor satuan (0, 0 = lurus ke depan)."""
    n = math.hypot(dx, dy)
    return (0.0, 0.0) if n == 0 else (round(dx / n, 3), round(dy / n, 3))


class Pose:
    """eyes = (gaya, arah x, arah y). Gaya: open, lid, wide, happy, closed, none."""

    def __init__(self, name, layers, eyes=("open", 0.0, 0.0), tilt=0.0):
        style, dx, dy = eyes
        self.name, self.layers, self.tilt = name, layers, tilt
        self.eyes = (style, *look(dx, dy))
        self.label = POSE_LABELS.get(name, name)


# ---------------------------------------------------------------------------
# Bentuk bersama
# ---------------------------------------------------------------------------

def capsule(x1, y1, x2, y2, w, **tf) -> P:
    """Batang berujung bulat dari (x1, y1) ke (x2, y2)."""
    r = w / 2
    dx, dy = x2 - x1, y2 - y1
    length = math.hypot(dx, dy) or 1
    ux, uy = dx / length, dy / length
    nx, ny = -uy, ux
    k = 0.5523 * r
    a = (x1 + nx * r, y1 + ny * r)
    b = (x2 + nx * r, y2 + ny * r)
    c = (x2 - nx * r, y2 - ny * r)
    d = (x1 - nx * r, y1 - ny * r)
    t2 = (x2 + ux * r, y2 + uy * r)
    t1 = (x1 - ux * r, y1 - uy * r)
    p = P(**tf).M(*a).L(*b)
    p.C(b[0] + ux * k, b[1] + uy * k, t2[0] + nx * k, t2[1] + ny * k, *t2)
    p.C(t2[0] - nx * k, t2[1] - ny * k, c[0] + ux * k, c[1] + uy * k, *c)
    p.L(*d)
    p.C(d[0] - ux * k, d[1] - uy * k, t1[0] - nx * k, t1[1] - ny * k, *t1)
    p.C(t1[0] + nx * k, t1[1] + ny * k, a[0] - ux * k, a[1] - uy * k, *a)
    return p.Z()


def rrect(x0, y0, x1, y1, r, p: P | None = None, top=True, bottom=True) -> P:
    p = p or P()
    k = 0.5523
    rt = r if top else 0.0
    rb = r if bottom else 0.0
    p.M(x0 + rt, y0).L(x1 - rt, y0)
    if rt:
        p.C(x1 - rt + rt * k, y0, x1, y0 + rt - rt * k, x1, y0 + rt)
    p.L(x1, y1 - rb)
    if rb:
        p.C(x1, y1 - rb + rb * k, x1 - rb + rb * k, y1, x1 - rb, y1)
    p.L(x0 + rb, y1)
    if rb:
        p.C(x0 + rb - rb * k, y1, x0, y1 - rb + rb * k, x0, y1 - rb)
    p.L(x0, y0 + rt)
    if rt:
        p.C(x0, y0 + rt - rt * k, x0 + rt - rt * k, y0, x0 + rt, y0)
    return p.Z()


def arc(cx, cy, r, a0, a1, p: P | None = None) -> P:
    """Busur lingkaran (derajat, searah jarum jam di layar) sebagai kurva kubik."""
    p = p or P()
    steps = max(1, math.ceil(abs(a1 - a0) / 90))
    da = (a1 - a0) / steps
    a = math.radians(a0)
    p.M(cx + r * math.cos(a), cy + r * math.sin(a))
    for i in range(steps):
        s, e = math.radians(a0 + da * i), math.radians(a0 + da * (i + 1))
        k = 4 / 3 * math.tan((e - s) / 4) * r
        p.C(cx + r * math.cos(s) - k * math.sin(s), cy + r * math.sin(s) + k * math.cos(s),
            cx + r * math.cos(e) + k * math.sin(e), cy + r * math.sin(e) - k * math.cos(e),
            cx + r * math.cos(e), cy + r * math.sin(e))
    return p


def smile(cx, cy, w, depth) -> P:
    return P().M(cx - w, cy).Q(cx, cy + depth, cx + w, cy)


def open_mouth(cx, cy, w, h) -> P:
    """Mulut terbuka berbentuk D (atas datar)."""
    return P().M(cx - w, cy).L(cx + w, cy).C(cx + w, cy + h * 1.33, cx - w, cy + h * 1.33, cx - w, cy).Z()


def wobble(cx, cy, w, amp=4.0, waves=3) -> P:
    p = P().M(cx - w, cy)
    seg = 2 * w / (waves * 2)
    x = cx - w
    for i in range(waves * 2):
        p.Q(x + seg / 2, cy + (amp if i % 2 else -amp), x + seg, cy)
        x += seg
    return p


def qmark(x, y, s=1.0) -> tuple[P, P]:
    hook = (P().M(x - 11 * s, y - 6 * s).C(x - 11 * s, y - 22 * s, x + 12 * s, y - 24 * s, x + 12 * s, y - 8 * s)
            .C(x + 12 * s, y + 2 * s, x, y + 2 * s, x, y + 13 * s))
    return hook, P().E(x, y + 26 * s, 5 * s, 5 * s)


def zz(cx, cy, s) -> P:
    return P().M(cx - s, cy - s).L(cx + s, cy - s).L(cx - s, cy + s).L(cx + s, cy + s)


def drop(cx, cy, s) -> P:
    return (P().M(cx, cy - s * 1.6).C(cx + s * 0.4, cy - s * 0.7, cx + s, cy - s * 0.1, cx + s, cy + s * 0.45)
            .C(cx + s, cy + s * 1.05, cx + s * 0.55, cy + s * 1.4, cx, cy + s * 1.4)
            .C(cx - s * 0.55, cy + s * 1.4, cx - s, cy + s * 1.05, cx - s, cy + s * 0.45)
            .C(cx - s, cy - s * 0.1, cx - s * 0.4, cy - s * 0.7, cx, cy - s * 1.6).Z())


def spiral(cx, cy, r, turns=2.25) -> P:
    p = P()
    n = int(turns * 24)
    for i in range(n + 1):
        t = i / n
        a = t * turns * 2 * math.pi - math.pi / 2
        rr = 2 + (r - 2) * t
        x, y = cx + rr * math.cos(a), cy + rr * math.sin(a)
        p.M(x, y) if i == 0 else p.L(x, y)
    return p


def waves(x, y) -> P:
    """Dua busur kecil: tanda gerak melambai."""
    p = arc(x, y, 12, -70, 10)
    return arc(x, y, 24, -70, 10, p)


def crown(cx, base, w, h, rot=0.0) -> P:
    return P(rot=rot, pivot=(cx, base)).poly([(cx - w / 2, base), (cx - w / 2, base - h * 0.62), (cx - w / 4, base - h * 0.3), (cx, base - h),
                     (cx + w / 4, base - h * 0.3), (cx + w / 2, base - h * 0.62), (cx + w / 2, base)])


def confetti(spots) -> list[Layer]:
    """spots: (jenis, peran warna, x, y, ukuran, sudut). jenis: dot, dash, tri."""
    out = []
    for kind, role, x, y, s, ang in spots:
        if kind == "dot":
            out.append(deco(role, P().E(x, y, s, s)))
        elif kind == "dash":
            a = math.radians(ang)
            dx, dy = math.cos(a) * s, math.sin(a) * s
            out.append(deco(role, capsule(x - dx, y - dy, x + dx, y + dy, 7)))
        else:
            out.append(deco(role, P(rot=ang, pivot=(x, y)).poly([(x, y - s), (x + s * 0.9, y + s * 0.6),
                                                                  (x - s * 0.9, y + s * 0.6)])))
    return out


def trophy(cx, top, s=1.0) -> list[Layer]:
    """Piala lime dengan bintang tinta; lebar sekitar 92 x s."""
    def t(x, y):
        return cx + (x - 150) * s, top + (y - 176) * s
    cup = P()
    cup.M(*t(116, 176)).L(*t(184, 176)).C(*t(184, 214), *t(170, 228), *t(150, 228)) \
        .C(*t(130, 228), *t(116, 214), *t(116, 176)).Z()
    cup.M(*t(143, 226)).L(*t(157, 226)).L(*t(160, 242)).L(*t(140, 242)).Z()
    cup.M(*t(126, 242)).L(*t(174, 242)).L(*t(174, 254)).L(*t(126, 254)).Z()
    handles = P().M(*t(118, 184)).C(*t(98, 182), *t(96, 206), *t(122, 208)) \
        .M(*t(182, 184)).C(*t(202, 182), *t(204, 206), *t(178, 208))
    star = P()
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = 11 if i % 2 == 0 else 5
        pts.append(t(150 + rr * math.cos(a), 199 + rr * math.sin(a)))
    star.poly(pts)
    return [Layer("trophy", handles, stroke=8 * s), Layer("trophy", cup), Layer("trophyMark", star)]


def book(cx, top) -> list[Layer]:
    ox, oy = cx - 150, top - 184
    b = P(ox=ox, oy=oy).M(104, 184).Q(127, 174, 150, 184).Q(173, 174, 196, 184).L(196, 238) \
        .Q(173, 228, 150, 238).Q(127, 228, 104, 238).Z()
    lines = P(ox=ox, oy=oy)
    for y in (200, 212, 224):
        lines.M(114, y).Q(126, y - 4, 140, y)
        lines.M(160, y).Q(174, y - 4, 186, y)
    lines.M(150, 188).L(150, 234)
    return [Layer("paper", b), Layer("paperLine", lines, stroke=4)]


# ---------------------------------------------------------------------------
# Maskot
# ---------------------------------------------------------------------------

class Species:
    key = ""
    name = ""
    concept = ""
    eye_mode = "sclera"       # "sclera" (mata putih + pupil) atau "dot" (mata titik tinta)
    eye_spots = ((127.0, 146.0, 22.0), (173.0, 146.0, 22.0))  # x, y, jari-jari
    pupil_ratio = 0.5         # jari-jari pupil terhadap mata
    lid_cut = 0.12            # gaya "lid": bagian atas mata terpotong datar di y - r x lid_cut
    arc = (0.78, 0.5, 7.0)    # mata senang/tidur: lebar setengah dan tinggi (x jari-jari), tebal garis
    icon_bg = LIME
    icon_tf = (-40.0, 70.0, 1.25)
    icon_look = (0.7, -0.7)
    light: dict = {}
    dark: dict = {}

    def colors(self, variant):
        base = dict(_ACC_LIGHT if variant == "terang" else _ACC_DARK)
        base.update(self.light if variant == "terang" else self.dark)
        return base

    def pose(self, name) -> Pose:
        raise NotImplementedError

    def icon_layers(self) -> list:
        raise NotImplementedError


class Semi(Species):
    """Semanggi: empat lingkaran yang menyatu. Tanpa tangan dan kaki."""
    key = "semi"
    name = "Semi"
    concept = "Semanggi biru, wajah tim: empat lingkaran menyatu. Ramah, mata beda ukuran, suka melirik"
    eye_spots = ((121.0, 152.0, 25.0), (172.0, 146.0, 30.0))
    pupil_ratio = 0.48
    arc = (0.72, 0.5, 8.0)
    icon_bg = LIME
    icon_tf = (-44.0, -40.0, 1.42)
    light = {"body": BLUE}
    dark = {"body": "#4A6DFF"}
    LOBES = ((104.0, 118.0), (196.0, 118.0), (104.0, 208.0), (196.0, 208.0))
    R = 52.0

    def body(self, squash=1.0) -> list[Layer]:
        p = P(sy=squash, pivot=(150, 262))
        for x, y in self.LOBES:
            p.E(x, y, self.R, self.R)
        return [Layer("body", p.E(150, 163, 66, 60))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES], ("open", 1, -1))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(148, 192, 13, 10)),
                                   deco("mark", waves(246, 58), stroke=6)], ("open", 0.25, 0.35), tilt=-8)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(147, 194, 21, 15))] + confetti([
                ("dot", "c1", 40, 70, 7, 0), ("dash", "c2", 258, 46, 11, 30), ("tri", "c1", 270, 120, 10, 15),
                ("dash", "c3", 30, 140, 9, -40), ("dot", "c2", 64, 30, 5, 0)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(250, 52)
            return Pose(name, b + [EYES, Layer("mouth", P().M(152, 200).L(168, 196), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.8, -1), tilt=-6)
        if name == "panik":
            (lx, ly, lr), (rx, ry, rr) = self.eye_spots
            return Pose(name, b + [Layer("eyeWhite", P().E(lx, ly, lr + 2, lr + 2).E(rx, ry, rr + 2, rr + 2)),
                                   Layer("pupil", P().E(lx + 3, ly - 2, 6.5, 6.5)),
                                   Layer("pupil", spiral(rx, ry, rr - 6), stroke=4.5),
                                   Layer("mouth", wobble(148, 200, 17), stroke=6),
                                   deco("drop", drop(246, 72, 11))], ("none", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.96) + [EYES, Layer("mouth", P().E(150, 198, 6, 7)),
                                                 deco("mark", zz(232, 70, 8), stroke=5),
                                                 deco("mark", zz(260, 36, 11), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [Layer("trophy", crown(112, 74, 66, 48, rot=-16)), EYES,
                                                Layer("mouth", open_mouth(147, 194, 21, 15))] + confetti([
                ("dot", "c2", 40, 76, 7, 0), ("dash", "c3", 262, 52, 11, -30), ("tri", "c1", 268, 132, 10, -10),
                ("dash", "c1", 34, 150, 9, 40), ("dot", "c3", 238, 18, 5, 0)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 196), ("lid", 0.1, 1))
        raise KeyError(name)


class Heksa(Species):
    """Segi enam lime bersudut bulat. Mata titik, tanpa tangan dan kaki."""
    key = "heksa"
    name = "Heksa"
    concept = "Segi enam lime, si kalem: rapi mencatat dan mengurus tugas harian. Mata titik"
    eye_mode = "dot"
    eye_spots = ((123.0, 146.0, 13.5), (177.0, 146.0, 13.5))
    lid_cut = 0.0
    arc = (1.3, 0.55, 7.0)
    icon_bg = INK
    icon_tf = (-40.0, -26.0, 1.38)
    icon_look = (0.8, -0.6)
    light = {"body": LIME}
    dark = {"body": LIME}

    @staticmethod
    def hexagon(squash=1.0, cx=150.0, cy=168.0, size=108.0, rad=26.0) -> P:
        pts = [(cx + size * math.cos(math.radians(a)), cy + size * math.sin(math.radians(a)))
               for a in (0, 60, 120, 180, 240, 300)]
        p = P(sy=squash, pivot=(150, 262))
        n = len(pts)
        for i in range(n):
            prev, cur, nxt = pts[i - 1], pts[i], pts[(i + 1) % n]
            def toward(a, b, d):
                length = math.hypot(b[0] - a[0], b[1] - a[1])
                return a[0] + (b[0] - a[0]) * d / length, a[1] + (b[1] - a[1]) * d / length
            a = toward(cur, prev, rad)
            b = toward(cur, nxt, rad)
            if i == 0:
                p.M(*a)
            else:
                p.L(*a)
            p.Q(cur[0], cur[1], *b)
        return p.Z()

    def body(self, squash=1.0) -> list[Layer]:
        return [Layer("body", self.hexagon(squash))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES, Layer("mouth", smile(150, 180, 9, 7), stroke=6)], ("open", 0.5, -0.3))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(150, 178, 13, 10)),
                                   deco("mark", waves(246, 62), stroke=6)], ("open", 0, 0), tilt=8)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 176, 20, 15))] + confetti([
                ("dot", "c2", 38, 70, 7, 0), ("dash", "c3", 258, 52, 11, 30), ("tri", "c2", 272, 130, 10, 15),
                ("dash", "c3", 30, 150, 9, -40)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(252, 50)
            return Pose(name, b + [EYES, Layer("mouth", P().M(152, 184).L(168, 180), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.8, -1), tilt=-6)
        if name == "panik":
            return Pose(name, self.body(0.97) + [EYES, Layer("mouth", wobble(150, 190, 17), stroke=6),
                                                 deco("drop", drop(246, 74, 11))], ("wide", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.96) + [EYES, Layer("mouth", P().E(150, 186, 6, 7)),
                                                 deco("mark", zz(234, 66, 8), stroke=5),
                                                 deco("mark", zz(262, 32, 11), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 176, 20, 15)),
                                                 Layer("c3", crown(150, 78, 70, 50, rot=8))] + confetti([
                ("dot", "c3", 36, 76, 7, 0), ("dash", "c2", 262, 56, 11, -30), ("tri", "c3", 272, 140, 10, -10),
                ("dash", "c2", 30, 156, 9, 40)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 190), ("lid", 0, 1))
        raise KeyError(name)


class Koko(Species):
    """Kartu lomba yang hidup: kotak membulat tegak, tanpa tangan dan kaki. Kedua mata menempel."""
    key = "koko"
    name = "Koko"
    concept = "Kartu lomba coral, si heboh: gampang panik, paling semangat merayakan. Matanya menempel"
    eye_spots = ((129.0, 130.0, 21.0), (171.0, 130.0, 21.0))  # jarak pusat = 2 x jari-jari: menempel
    pupil_ratio = 0.46
    arc = (0.8, 0.5, 6.5)
    icon_bg = BLUE
    icon_tf = (-36.0, 2.0, 1.3)
    light = {"body": CORAL}
    dark = {"body": CORAL}

    @staticmethod
    def card(squash=1.0) -> P:
        return rrect(80, 66, 220, 262, 40, P(sy=squash, pivot=(150, 262)))

    def body(self, squash=1.0) -> list[Layer]:
        return [Layer("body", self.card(squash))]

    def icon_layers(self):
        return self.body() + [EYES]

    def pose(self, name) -> Pose:
        b = self.body()
        if name == "normal":
            return Pose(name, b + [EYES, Layer("mouth", smile(150, 174, 10, 8), stroke=6)], ("open", 0.4, 0.25))
        if name == "halo":
            return Pose(name, b + [EYES, Layer("mouth", open_mouth(150, 170, 13, 11)),
                                   deco("mark", waves(246, 66), stroke=6)], ("open", 0, 0), tilt=-7)
        if name == "senang":
            return Pose(name, self.body(1.04) + [EYES, Layer("mouth", open_mouth(150, 168, 19, 14))] +
                        confetti([("dot", "c1", 52, 54, 7, 0), ("dash", "c3", 248, 46, 11, 30),
                                  ("tri", "c1", 268, 160, 10, 15), ("dash", "c3", 30, 160, 9, -40)]), ("happy", 0, 0))
        if name == "mikir":
            hook, dot = qmark(256, 54)
            return Pose(name, b + [EYES, Layer("mouth", P().M(144, 180).L(160, 176), stroke=6),
                                   deco("mark", hook, stroke=7), deco("mark", dot)], ("open", -0.7, -1), tilt=-5)
        if name == "panik":
            return Pose(name, self.body(0.98) + [EYES, Layer("mouth", P().E(150, 182, 9, 11)),
                                                 deco("drop", drop(248, 58, 11))], ("wide", 0, 0))
        if name == "tidur":
            return Pose(name, self.body(0.97) + [EYES, Layer("mouth", P().E(150, 178, 5, 6)),
                                                 deco("mark", zz(240, 60, 8), stroke=5),
                                                 deco("mark", zz(266, 30, 10), stroke=6)], ("closed", 0, 0))
        if name == "juara":
            return Pose(name, self.body(1.04) + [Layer("trophy", crown(150, 66, 72, 52, rot=-8)), EYES,
                                                 Layer("mouth", open_mouth(150, 168, 19, 14))] +
                        confetti([("dot", "c3", 46, 56, 7, 0), ("dash", "c2", 256, 50, 11, -30),
                                  ("dash", "c1", 30, 160, 9, 40), ("tri", "c3", 270, 160, 10, -10)]), ("happy", 0, 0))
        if name == "baca":
            return Pose(name, b + [EYES] + book(150, 184), ("lid", 0, 1))
        raise KeyError(name)


SPECIES = {s.key: s for s in (Semi(), Heksa(), Koko())}


# ---------------------------------------------------------------------------
# Render cairo (pratinjau dan ikon). Harus sama dengan _MascotPainter di Dart.
# ---------------------------------------------------------------------------

def hex_rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


def trace(ctx, path: P):
    for c in path.cmds:
        k = c[0]
        if k == "M":
            ctx.move_to(c[1], c[2])
        elif k == "L":
            ctx.line_to(c[1], c[2])
        elif k == "C":
            ctx.curve_to(*c[1:])
        elif k == "Q":
            x0, y0 = ctx.get_current_point()
            x1, y1, x, y = c[1:]
            ctx.curve_to(x0 + 2 / 3 * (x1 - x0), y0 + 2 / 3 * (y1 - y0),
                         x + 2 / 3 * (x1 - x), y + 2 / 3 * (y1 - y), x, y)
        elif k == "Z":
            ctx.close_path()
        elif k == "E":
            cx, cy, rx, ry = c[1:]
            ctx.new_sub_path()
            ctx.save()
            ctx.translate(cx, cy)
            ctx.scale(rx, ry)
            ctx.arc(0, 0, 1, 0, 2 * math.pi)
            ctx.restore()
            ctx.close_path()


def draw_layer(ctx, layer: Layer, colors):
    ctx.new_path()
    trace(ctx, layer.path)
    r, g, b = hex_rgb(colors.get(layer.role, "#FF00FF"))
    ctx.set_source_rgba(r, g, b, layer.alpha)
    if layer.stroke > 0:
        ctx.set_line_width(layer.stroke)
        ctx.set_line_cap(1)
        ctx.set_line_join(1)
        ctx.stroke()
    else:
        ctx.fill()


def _fill(ctx, colors, role, mono, punch=False):
    if mono:
        ctx.save()
        if punch:
            ctx.set_operator(0)  # CLEAR: lubang di siluet
        else:
            ctx.set_source_rgb(0, 0, 0)
        ctx.fill()
        ctx.restore()
    else:
        ctx.set_source_rgb(*hex_rgb(colors[role]))
        ctx.fill()


def draw_eyes(ctx, sp: Species, eyes, colors, mono=False):
    style, dx, dy = eyes
    if style == "none":
        return
    half_k, lift_k, width = sp.arc
    for (ex, ey, r) in sp.eye_spots:
        ctx.new_path()
        if style in ("happy", "closed"):
            half = r * half_k
            lift = half * lift_k * 2
            if style == "happy":
                ctx.move_to(ex - half, ey + lift / 2)
                ctx.curve_to(ex - half * 0.6, ey - lift, ex + half * 0.6, ey - lift, ex + half, ey + lift / 2)
            else:
                ctx.move_to(ex - half, ey)
                ctx.curve_to(ex - half * 0.6, ey + lift, ex + half * 0.6, ey + lift, ex + half, ey)
            ctx.set_line_width(width)
            ctx.set_line_cap(1)
            if mono:
                ctx.save()
                ctx.set_operator(0)
                ctx.stroke()
                ctx.restore()
            else:
                ctx.set_source_rgb(*hex_rgb(colors["eyeStroke"]))
                ctx.stroke()
            continue
        ctx.save()
        if style == "lid":
            ctx.rectangle(ex - r * 2, ey - r * sp.lid_cut, r * 4, r * 3)
            ctx.clip()
        if style == "wide":
            rw = r * (1.12 if sp.eye_mode == "sclera" else 1.75)
            ctx.arc(ex, ey, rw, 0, 2 * math.pi)
            _fill(ctx, colors, "eyeWhite", mono, punch=True)
            ctx.arc(ex, ey, rw * 0.28, 0, 2 * math.pi)
            _fill(ctx, colors, "pupil", mono)
        elif sp.eye_mode == "sclera":
            ctx.arc(ex, ey, r, 0, 2 * math.pi)
            _fill(ctx, colors, "eyeWhite", mono, punch=True)
            pr = r * sp.pupil_ratio
            ctx.arc(ex + dx * (r - pr), ey + dy * (r - pr), pr, 0, 2 * math.pi)
            _fill(ctx, colors, "pupil", mono)
        else:
            ctx.save()
            ctx.translate(ex + dx * r * 0.35, ey + dy * r * 0.35)
            ctx.scale(1, 1.15)
            ctx.arc(0, 0, r, 0, 2 * math.pi)
            ctx.restore()
            _fill(ctx, colors, "pupil", mono, punch=True)
        ctx.restore()


def draw_pose(ctx, sp: Species, pose: Pose, variant="terang", props=True, look_at=None):
    colors = sp.colors(variant)
    eyes = pose.eyes
    if look_at is not None and eyes[0] in ("open", "lid"):
        eyes = (eyes[0], *look(*look_at))
    if pose.tilt:
        ctx.translate(150, 262)
        ctx.rotate(math.radians(pose.tilt))
        ctx.translate(-150, -262)
    for layer in pose.layers:
        if layer.role == "eyes":
            draw_eyes(ctx, sp, eyes, colors)
        elif props or not layer.prop:
            draw_layer(ctx, layer, colors)


def group_layout(n, size):
    """Sama dengan MascotGroup di Dart: (kiri, ukuran) tiap anggota, dan urutan gambar."""
    front = n // 2 if n % 2 else n - 1
    sizes = [size if (i == front or n < 3) else size * GROUP_SIDE for i in range(n)]
    lefts, x = [], 0.0
    for sz in sizes:
        lefts.append(x)
        x += sz * (1 - GROUP_OVERLAP)
    width = lefts[-1] + sizes[-1]
    order = [i for i in range(n) if i != front] + [front]
    return lefts, sizes, width, order, front


GROUP_SIDE = 0.8      # anggota samping lebih kecil (trio)
GROUP_OVERLAP = 0.42  # kotak tiap maskot saling tumpuk 42% (badan saling menempel)


def draw_group(ctx, members, x, y, size, variant="terang"):
    """members: daftar (kunci maskot, pose). Hiasan hanya untuk anggota depan;
    anggota lain melirik ke arah anggota depan."""
    lefts, sizes, width, order, front = group_layout(len(members), size)
    for i in order:
        key, pose_name = members[i]
        sp = SPECIES[key]
        sz = sizes[i]
        look_at = None if i == front else ((0.85, -0.35) if i < front else (-0.85, -0.35))
        ctx.save()
        ctx.translate(x + lefts[i], y + size - sz)
        ctx.scale(sz / 300, sz / 300)
        draw_pose(ctx, sp, sp.pose(pose_name), variant, props=(i == front), look_at=look_at)
        ctx.restore()
    return width


def squircle(ctx, x, y, s, n=5.0):
    pts = []
    for i in range(361):
        t = math.radians(i)
        c, si = math.cos(t), math.sin(t)
        px = abs(c) ** (2 / n) * (1 if c >= 0 else -1)
        py = abs(si) ** (2 / n) * (1 if si >= 0 else -1)
        pts.append((x + s / 2 + px * s / 2, y + s / 2 + py * s / 2))
    ctx.move_to(*pts[0])
    for p in pts[1:]:
        ctx.line_to(*p)
    ctx.close_path()


def icon_foreground(ctx, key: str, size, mono=False):
    """Ikon: satu maskot mengintip dari kiri bawah, atau trio mengintip dari bawah."""
    if key == "trio":
        _trio_foreground(ctx, size, mono)
        return
    sp = SPECIES[key]
    variant = "gelap" if sp.icon_bg == INK else "terang"
    colors = sp.colors(variant)
    tx, ty, sc = sp.icon_tf
    ctx.save()
    ctx.scale(size / 300, size / 300)
    ctx.translate(tx, ty)
    ctx.scale(sc, sc)
    _icon_body(ctx, sp, colors, sp.icon_look, mono)
    ctx.restore()


def _icon_body(ctx, sp, colors, gaze, mono):
    for layer in sp.icon_layers():
        if layer.role == "eyes":
            draw_eyes(ctx, sp, ("open", *look(*gaze)), colors, mono=mono)
        elif mono:
            ctx.new_path()
            trace(ctx, layer.path)
            ctx.set_source_rgb(0, 0, 0)
            ctx.fill()
        else:
            draw_layer(ctx, layer, colors)


# Trio di ikon: (kunci, geser x, geser y, skala, arah pandang). Semi di depan.
TRIO_ICON = (("heksa", -66.0, 104.0, 0.8, (0.9, -0.45)),
             ("koko", 112.0, 95.0, 0.9, (-0.9, -0.45)),
             ("semi", 22.0, 86.0, 0.86, (0.2, -1.0)))
TRIO_ICON_BG = INK


def _trio_foreground(ctx, size, mono):
    ctx.save()
    ctx.scale(size / 300, size / 300)
    for key, tx, ty, sc, gaze in TRIO_ICON:
        sp = SPECIES[key]
        ctx.save()
        ctx.translate(tx, ty)
        ctx.scale(sc, sc)
        if mono:
            # Monokrom: siluet anggota depan dilubangi tipis supaya tetap terbaca terpisah.
            ctx.save()
            for layer in sp.icon_layers():
                if layer.role != "eyes":
                    ctx.new_path()
                    trace(ctx, layer.path)
                    ctx.set_line_width(14)
                    ctx.set_operator(0)
                    ctx.stroke()
            ctx.restore()
        _icon_body(ctx, sp, sp.colors("gelap"), gaze, mono)
        ctx.restore()
    ctx.restore()


def icon_bg(key):
    return TRIO_ICON_BG if key == "trio" else SPECIES[key].icon_bg


def icon_png(key: str, n: int):
    import cairocffi as cairo
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, n, n)
    ctx = cairo.Context(surf)
    squircle(ctx, n * 0.04, n * 0.04, n * 0.92)
    ctx.set_source_rgb(*hex_rgb(icon_bg(key)))
    ctx.fill_preserve()
    ctx.clip()
    ctx.translate(n * 0.04, n * 0.04)
    icon_foreground(ctx, key, n * 0.92)
    return surf


# ---------------------------------------------------------------------------
# Keluaran
# ---------------------------------------------------------------------------

def _dart_pose(pose: Pose, indent: str) -> list[str]:
    style, gx, gy = pose.eyes
    out = [f"{indent}Pose.{pose.name}: _PoseData(",
           f"{indent}  eyes: _Eyes('{style}', {float(gx)}, {float(gy)}),",
           f"{indent}  tilt: {float(pose.tilt)},",
           f"{indent}  layers: ["]
    for layer in pose.layers:
        extra = ""
        if layer.stroke:
            extra += f", stroke: {float(layer.stroke)}"
        if layer.alpha != 1.0:
            extra += f", alpha: {layer.alpha}"
        if layer.prop:
            extra += ", prop: true"
        out.append(f"{indent}    _Layer('{layer.role}', '{layer.path.d()}'{extra}),")
    out += [f"{indent}  ],", f"{indent}),"]
    return out


def write_dart():
    lines = [
        "// DIBUAT OTOMATIS oleh tool/mascot.py. Jangan diedit manual:",
        "// ubah bentuknya di tool/mascot.py lalu jalankan ulang.",
        "",
        "part of 'mascot.dart';",
        "",
        "/// Trio maskot Hihu Lomba.",
        "enum Cast {",
    ]
    for sp in SPECIES.values():
        lines.append(f"  /// {sp.concept}.")
        lines.append(f"  {sp.key},")
    lines += ["}", "", "const _cast = <Cast, _CastData>{"]
    for sp in SPECIES.values():
        half_k, lift_k, width = sp.arc
        spots = ", ".join(f"_EyeSpot({float(x)}, {float(y)}, {float(r)})" for x, y, r in sp.eye_spots)
        lines += [
            f"  Cast.{sp.key}: _CastData(",
            f"    name: '{sp.name}',",
            f"    eyeMode: '{sp.eye_mode}',",
            f"    eyeSpots: [{spots}],",
            f"    pupilRatio: {float(sp.pupil_ratio)},",
            f"    lidCut: {float(sp.lid_cut)},",
            f"    arcHalf: {float(half_k)},",
            f"    arcLift: {float(lift_k)},",
            f"    arcStroke: {float(width)},",
            "    variants: {",
        ]
        for variant in ("terang", "gelap"):
            lines.append(f"      '{variant}': {{")
            for role, hexv in sorted(sp.colors(variant).items()):
                lines.append(f"        '{role}': 0xFF{hexv.lstrip('#').upper()},")
            lines.append("      },")
        lines += ["    },", "    poses: {"]
        for name in POSES:
            lines += _dart_pose(sp.pose(name), "      ")
        lines += ["    },", "  ),"]
    lines += ["};", "",
              "/// Ukuran anggota samping dan tumpukan kotak dalam MascotGroup (sama dengan pratinjau).",
              f"const _groupSide = {GROUP_SIDE};",
              f"const _groupOverlap = {GROUP_OVERLAP};"]
    out = ROOT / "lib/ui/mascot_data.dart"
    out.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("tulis", out.relative_to(ROOT), f"({', '.join(sp.name for sp in SPECIES.values())})")


def _text(ctx, x, y, s, size, bold=False, color=INK):
    ctx.select_font_face("Plus Jakarta Sans", 0, 1 if bold else 0)
    ctx.set_font_size(size)
    ctx.set_source_rgb(*hex_rgb(color))
    ctx.move_to(x, y)
    ctx.show_text(s)


def _cell(ctx, sp, pose_name, x, y, w, variant, bg):
    ctx.save()
    ctx.rectangle(x, y, w, w)
    ctx.set_source_rgb(*hex_rgb(bg))
    ctx.fill()
    ctx.translate(x + 6, y + 6)
    ctx.scale((w - 12) / 300, (w - 12) / 300)
    draw_pose(ctx, sp, sp.pose(pose_name), variant)
    ctx.restore()


# Contoh tampil bersama di app (sama dengan pemakaian di lib/ui).
TRIO_SCENES = (
    ("Layar masuk, belum punya tim", (("heksa", "normal"), ("semi", "halo"), ("koko", "normal")), "terang"),
    ("Card juara", (("heksa", "senang"), ("koko", "juara"), ("semi", "senang")), "gelap"),
    ("Card finalis", (("semi", "senang"), ("koko", "senang")), "gelap"),
)

ROLES = {
    "semi": "Tab Tim: tim, anggota, undangan",
    "heksa": "Tab Hari ini dan catatan: tugasmu, catatan, simpan dari WA",
    "koko": "Tab Lomba dan isi card: tahap, deadline, hasil. Juga saat ada error",
}


def render_previews():
    import cairocffi as cairo
    docs = ROOT / "docs/gambar"
    docs.mkdir(parents=True, exist_ok=True)

    # 1. Semua pose ketiga maskot + mode gelap.
    cw, left = 150, 24
    rh = cw + 92
    width = left * 2 + (cw + 8) * (len(POSES) + 1)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, width, 90 + rh * len(SPECIES))
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, left, 46, "Trio maskot Hihu Lomba", 28, bold=True)
    _text(ctx, left, 72, "Semua pose, latar terang dan gelap", 15, color="#4A4954")
    for r, sp in enumerate(SPECIES.values()):
        y0 = 94 + r * rh
        _text(ctx, left, y0 + 22, sp.name, 21, bold=True)
        _text(ctx, left, y0 + 44, f"{sp.concept}. {ROLES[sp.key]}.", 14, color="#4A4954")
        y = y0 + 60
        for i, name in enumerate(POSES):
            x = left + (cw + 8) * i
            _cell(ctx, sp, name, x, y, cw, "terang", WHITE)
            _text(ctx, x + 8, y + cw - 10, POSE_LABELS[name], 12, color="#8E8D98")
        x = left + (cw + 8) * len(POSES)
        _cell(ctx, sp, "halo", x, y, cw, "gelap", INK)
        _text(ctx, x + 8, y + cw - 10, "Mode gelap", 12, color="#8E8D98")
    surf.write_to_png(str(docs / "maskot.png"))

    # 2. Tampil bersama.
    gs = 210
    total = 24 + sum(group_layout(len(m), gs)[2] + 64 for _, m, _ in TRIO_SCENES)
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, int(total), 140 + gs + 70)
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, 24, 46, "Tampil bersama, tidak selalu bertiga", 28, bold=True)
    _text(ctx, 24, 72, "Hiasan hanya untuk yang di depan; yang lain melirik ke arahnya.", 15, color="#4A4954")
    x = 24
    for title, members, variant in TRIO_SCENES:
        lefts, sizes, w, order, front = group_layout(len(members), gs)
        box = w + 40
        ctx.rectangle(x, 100, box, gs + 40)
        ctx.set_source_rgb(*hex_rgb(WHITE if variant == "terang" else INK))
        ctx.fill()
        draw_group(ctx, members, x + 20, 116, gs, variant)
        _text(ctx, x, 100 + gs + 66, title, 15, bold=True)
        x += box + 24
    surf.write_to_png(str(docs / "trio.png"))

    # 3. Ikon app terpilih dan semua pilihan ikon.
    icon_png(IKON_APP, 512).write_to_png(str(docs / "ikon.png"))
    keys = ["trio"] + list(SPECIES)
    cell = 200
    surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, 24 * 2 + (cell + 20) * len(keys), cell + 130)
    ctx = cairo.Context(surf)
    ctx.set_source_rgb(*hex_rgb(PAPER))
    ctx.paint()
    _text(ctx, 24, 46, "Pilihan ikon app", 28, bold=True)
    _text(ctx, 24, 72, f"Ganti di tool/mascot.py: IKON_APP = \"...\"   (sekarang: {IKON_APP})", 15, color="#4A4954")
    for i, key in enumerate(keys):
        x = 24 + i * (cell + 20)
        ctx.set_source_surface(icon_png(key, cell), x, 90)
        ctx.paint()
        _text(ctx, x + 12, 90 + cell + 26, f"\"{key}\"" + ("  (dipakai)" if key == IKON_APP else ""), 15, bold=True)
    surf.write_to_png(str(docs / "opsi-ikon.png"))
    print("tulis docs/gambar/maskot.png, trio.png, ikon.png, opsi-ikon.png")


def render_launcher(key: str):
    import cairocffi as cairo
    res = ROOT / "assets/launcher/res"
    for name, f in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
        d = res / f"mipmap-{name}"
        d.mkdir(parents=True, exist_ok=True)
        icon_png(key, int(48 * f)).write_to_png(str(d / "ic_launcher.png"))
        n = int(108 * f)
        for fname, mono in (("ic_launcher_foreground.png", False), ("ic_launcher_monochrome.png", True)):
            surf = cairo.ImageSurface(cairo.FORMAT_ARGB32, n, n)
            ctx = cairo.Context(surf)
            ctx.rectangle(0, 0, n, n)
            ctx.clip()
            ctx.translate(n * 0.12, n * 0.12)
            icon_foreground(ctx, key, n * 0.76, mono=mono)
            surf.write_to_png(str(d / fname))
    anydpi = res / "mipmap-anydpi-v26"
    anydpi.mkdir(parents=True, exist_ok=True)
    (anydpi / "ic_launcher.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n'
        '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
        '    <background android:drawable="@color/ic_launcher_background" />\n'
        '    <foreground android:drawable="@mipmap/ic_launcher_foreground" />\n'
        '    <monochrome android:drawable="@mipmap/ic_launcher_monochrome" />\n'
        '</adaptive-icon>\n', encoding="utf-8")
    values = res / "values"
    values.mkdir(parents=True, exist_ok=True)
    (values / "hihu_colors.xml").write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{icon_bg(key)}</color>\n'
        '    <color name="hihu_paper">#F3F3F7</color>\n'
        '</resources>\n', encoding="utf-8")
    print("tulis assets/launcher/res/*", f"(ikon: {key})")


if __name__ == "__main__":
    if IKON_APP not in ("trio", *SPECIES):
        sys.exit(f"IKON_APP harus salah satu dari: trio, {', '.join(SPECIES)}")
    write_dart()
    try:
        render_previews()
        render_launcher(IKON_APP)
    except (ImportError, OSError) as e:
        print(f"Gambar dan ikon dilewati ({e}). Pasang: pip install cairocffi", file=sys.stderr)
        sys.exit(1 if "--wajib-gambar" in sys.argv else 0)
```

### `tool/patch_android.py`
```python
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
```

### `docs/gambar/opsi-maskot.png`
```hapus
```

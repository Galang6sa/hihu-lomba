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

Ikon bawaan diatur di `tool/mascot.py`: `IKON_APP = "semi"`, `"heksa"`, `"koko"`, atau `"trio"`, lalu commit.
Pengguna juga bisa memilih sendiri di Akun > Ikon app (keempat ikon dipasang sebagai `<activity-alias>`).
Di update pertama yang memakai alias ini, ikon di layar utama mungkin hilang sekali; pasang lagi dari laci app.
Workflow **Terapkan update.md** menggambar ulang ikon dan pratinjaunya, lalu menjalankan build.

## Isi repo

| Folder / file | Isi |
| --- | --- |
| `.github/workflows/` | `android.yml` (build + rilis APK), `update.yml` (terapkan update.md), `database.yml` (tes DB), `deploy-supabase.yml` (deploy manual), `jaga-backend.yml` (pembersih berkas + penjaga backend) |
| `tool/android/` | Kode Kotlin (MainActivity, widget "Tugasku", pemilih foto) dan resource widget, dipasang oleh `patch_android.py` |
| `tool/patch_android.py` | Menyesuaikan `android/` hasil `flutter create` (izin, terima share dari WA, link undangan, pengingat, nama app, minSdk) |
| `docs/gabung/` | Halaman link undangan (GitHub Pages) yang membuka app |
| `docs/privasi/` | Halaman kebijakan privasi (GitHub Pages), ditautkan dari login dan Profil |
| `supabase/functions/` | Edge Function: `kirim-notifikasi` (push), `hapus-akun`, `bersihkan-berkas` |
| `tool/buat_keystore.sh` | Membuat keystore rilis sekali saja + menampilkan SHA-1 untuk Google Sign-In |
| `tool/mascot.py` | Sumber trio maskot dan ikon app: menulis `lib/ui/mascot_data.dart`, `assets/launcher/`, `assets/ikon/`, dan `docs/gambar/` |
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
| `lib/services/` | Pengingat lokal, push, link undangan, kalender dan alarm |
| `lib/update/` | Cek versi baru di GitHub Releases |
| `test/` | Tes logika (progres, template) |

Folder `android/` tidak disimpan di repo; dibuat ulang oleh workflow setiap build. Kalau suatu saat kamu
commit folder `android/` sendiri, workflow tetap memakainya dan hanya menjalankan `patch_android.py`.

## Yang sudah jalan di versi ini

- Tampilan baru: trio maskot, ikon app, mode gelap otomatis, tiga tab (Hari ini, Lomba, Tim) dengan tombol + yang memekar
  jadi panel aksi, tombol profil di tiap tab (lihat [docs/desain.md](docs/desain.md))

- Login Google (Gmail pribadi), sesi tetap tersimpan dan tahan offline
- Buat tim, gabung dengan kode 6 karakter, keluar tim, ganti peran, keluarkan anggota
- **Tamu card**: orang luar tim yang ikut satu lomba saja. Bisa mengisi to-do, catatan, dan tahapan di card itu, bisa ditugaskan, tidak bisa melihat card lain atau mengundang orang
- **Pembimbing per card**: melihat card + memberi komentar/masukan
- Undangan tamu/pembimbing dari menu card: token sekali pakai, berlaku 7 hari, akses bisa dicabut
- Card dari template jenis lomba (karya tulis, hackathon, business plan, lainnya): kategori, tahapan, persyaratan administrasi, dan berkas wajib dibuat otomatis
- Status card dengan hasil wajib saat selesai, objektif, timeline tahapan (lolos/gugur)
- To-do per kategori: penugasan, tenggat, centang, hapus; persyaratan selesai saat file atau link dilampirkan
- Catatan dan keputusan (tidak bisa diedit, bisa disematkan)
- **Simpan dari WhatsApp**: tahan pesan > Bagikan > Hihu Lomba > pilih card > simpan sebagai catatan/keputusan
- Beranda "Hari ini": tugasku, deadline terdekat, card yang di-pin; bagian "Lomba dari tim lain" di tab Tim
- Offline: semua di atas bisa dibaca dan ditulis tanpa sinyal (kecuali keanggotaan dan undangan); perubahan yang ditolak server dilaporkan ke pengguna
- Banner versi baru dari GitHub Releases
- Status sinkron di beranda: Tersinkron, Menyinkron, Offline, atau **Gagal sinkron**. Ketuk untuk melihat alasannya,
  menyambung ulang, dan menyalin info diagnosa. Bagian layar yang gagal tampil menunjukkan pesan error yang bisa disalin

- **Kelola isi lomba**: ganti nama lomba, tugas, dan tahap; urutkan dan hapus tahap; atur kategori tugas
  (tambah, ganti nama, urutkan, hapus); pindahkan tugas antar kategori
- **Tempat sampah**: ketua menghapus lomba ke tempat sampah (ikon di halaman tim), bisa dipulihkan,
  terhapus permanen otomatis setelah 30 hari (pg_cron di Supabase)
- **Berkas**: unggah file (maks. 20 MB) atau tempel link per kategori; persyaratan bisa dilampiri file;
  unggahan bisa **disimpan offline** dan dibersihkan otomatis saat lomba diarsipkan atau dihapus
- **Pengingat deadline** di HP (tanpa server): H-1/2/3/7 dan hari-H untuk tugasku dan tahap lomba, jam bisa diatur;
  izin notifikasi diminta saat pertama kali memasang deadline
- **Tambah ke kalender** dan **Pasang alarm** (lewat app kalender dan jam bawaan HP) dari tugas, tahap, dan ajakan ketemu
- **Ajakan ketemu**: 2–4 pilihan waktu, anggota menandai yang bisa, satu waktu ditetapkan, lalu tambah ke kalender
- **Minta review pembimbing**: anggota meminta review satu tugas; pembimbing melihat antreannya di Hari ini dan
  menjawab dengan masukan yang tampil di Ringkasan lomba
- **Link undangan**: kode tim dan token tamu/pembimbing dikirim lewat WA sebagai link yang langsung membuka app
  (butuh GitHub Pages, lihat setup)
- **Notifikasi push** (opsional, butuh Firebase): saat ditugaskan, diminta review, atau mendapat masukan
- **Profil & pengaturan**: ganti nama, daftar tim, prestasi, portofolio PDF, tema terang/gelap, pengingat dan ringkasan pagi,
  status sinkron, ukuran berkas offline, cek pembaruan, laporkan masalah, tips gestur, kebijakan privasi, keluar

- **Stepper** untuk membuat tim (nama, logo, undang) dan lomba baru (jenis, detail, tahapan bertanggal, bagi tugas per kategori)
- **Bedah guidebook dengan AI**: salin prompt ke ChatGPT/Gemini/Claude, tempel jawabannya, app mengisi tahapan, tanggal,
  persyaratan, kriteria, dan hadiah (pratinjau dulu). Tanpa API key di app
- **Objektif dalam tabel**: kriteria penilaian (bobot %, total) dan hadiah per peringkat
- **Folder berkas bertingkat** seperti Drive (pindah, ganti nama, hapus tanpa kehilangan isi), **galeri foto** per lomba dan per tim,
  foto dikecilkan otomatis sebelum diunggah, peringatan jika berkas offline lewat 500 MB
- **Jadwal**: Gantt (batang per hari, akhir pekan diarsir, garis hari ini) dan kalender bulan dengan batang lintas tanggal,
  per lomba dan gabungan. Tahap bisa punya periode (mis. pendaftaran 7–14 Sep) atau satu tanggal (berlian)
- **Tahan lama untuk memilih** lomba, tim, anggota, tugas, atau berkas, lalu jalankan satu aksi untuk semuanya
  (arsipkan, sematkan, ubah status, tugaskan, atur tenggat, pindah folder, hapus, keluar, **bubarkan tim**)
- **Foto profil** dari galeri atau karakter trio (bawaan: foto akun Google) dan **ikon app** pilihan (Semi, Heksa, Koko, Trio)
- **Geser tugas**: kanan = selesai (atau lampirkan), kiri = tunda ke besok
- **Cek kesiapan H-3**: persyaratan tanpa berkas diingatkan ke PJ (yang belum ada PJ ke ketua) + kartu di lomba dan pesan WA
- **Pengingat awal periode** ("Mulai hari ini: Pendaftaran")
- **Beban kerja** per anggota di halaman tim dan saat memilih PJ
- **Template tim**: simpan struktur lomba, pakai lagi saat membuat lomba baru
- **Ekspor PDF**: laporan LPJ/SKPI dan proposal permohonan bantuan dana, tiga layout (formal kampus, modern, ringkas),
  logo institusi di sampul, kop surat, kolom tanda tangan yang bisa diatur (susunan kampus/sekolah, bawaan tim). **Portofolio prestasi** dari Profil
- **Dana/RAB** per lomba (tersimpan langsung, dipakai proposal)
- **Tambah ke kalender HP**: pilih tahap/tugas atau semuanya sekaligus (izin kalender diminta saat dipakai)
- **Recap**: per lomba dan per tahun, slide penuh layar seperti story dengan gaya polos (angka besar, satu kalimat dari data,
  foto dokumentasi); poster dibagikan sebagai story 9:16 atau kotak 1:1
- Beranda selalu terisi: lomba berjalan, tugas tanpa PJ, aktivitas terbaru; **pencarian** offline; **daftar keputusan** per lomba dan per tim
- **@mention** di catatan (notifikasi ke yang disebut), notifikasi keputusan baru; **kartu profil anggota**; **logo tim dan lomba**
- **Bagikan ringkasan lomba ke WA**, **duplikat lomba** lama, **perkenalan trio** saat pertama dibuka
- **Widget layar utama** "Tugasku" (2x2: tahap terdekat, tugas lewat tenggat, tugas terdekat sebanyak yang muat; ketuk untuk membuka lombanya),
  **panduan penghemat baterai**, **hapus akun** dari dalam app
- **Aktivitas**: lonceng di Hari ini (ditugaskan, disebut, review, catatan, tugas selesai, berkas), jalan offline
- **Cek notifikasi** di Profil: izin, penghemat baterai, status push, kirim notifikasi tes dan push tes ke HP sendiri
- **Unggah foto** dari Galeri (Photo Picker Android) atau Google Photos / app lain
- Pembersih berkas Storage dan penjaga backend tetap aktif (workflow **Jaga backend**, lihat setup)

- **Tahap aktif otomatis** dari tanggal hari ini (bisa dipilih manual), tujuan + kriteria + berkas wajib per tahap,
  tab Tugas terfilter ke tahap aktif; AI guidebook mengisi kriteria dan berkas per tahap
- **To-do AI**: prompt menyusun to-do per tahap, tempel hasilnya, tugas dibuat dengan tahap, kategori, dan PJ
- **Jalan pintas di layar lomba**: Berkas, To-do AI, Jadwal, Dana, Ekspor PDF, Undang, Kalender HP, Bagikan
- **Berkas seperti Drive**: daftar/kotak, thumbnail, pratinjau gambar dan PDF di app, kamera, antrean unggah yang lanjut otomatis
- **Notifikasi bawaan HP** per jenis (tugas, review, sebutan, deadline, kesiapan, ringkasan), dikelompokkan per lomba,
  tombol Selesai/Tunda; **ringkasan pagi** (bisa diatur atau dimatikan)
- **Kalender dua lapisan** (Timeline lomba dan Timeline tim; yang tidak dicentang samar), **bagikan jadwal sebagai gambar**
- Pesan error yang manusiawi, **laporkan masalah lewat WA/email**, **kebijakan privasi**, tips gestur, lebar tablet

Belum ada: Google Drive Picker, web pembimbing, tata letak dua panel untuk tablet.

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
   Jika memakai tombol integrasi Supabase di dashboard PowerSync, PowerSync membuat role sendiri (`powersync_<id>`);
   migration `20261212000005` memberi semua role berawalan `powersync` izin baca untuk tabel baru.
3. Di **Client Auth**: centang **Use Supabase Auth**, isi **JWKS URI**
   `https://<project-ref>.supabase.co/auth/v1/.well-known/jwks.json`, dan tambahkan `authenticated` di **JWT Audience**,
   lalu **Save and Deploy**. Tanpa audience ini sinkron ditolak dengan `PSYNC_S2105 Unexpected "aud"` (deteksi otomatis
   Supabase tidak jalan jika koneksi database lewat alamat pooler).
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
| Variable | `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID` | Opsional, untuk push (langkah 7) |
| Secret | `ANDROID_KEYSTORE_BASE64` | Isi file `.base64.txt` dari langkah 4 |
| Secret | `ANDROID_KEYSTORE_PASSWORD` | Password keystore |
| Secret | `ANDROID_KEY_ALIAS` | `hihu` |
| Secret | `ANDROID_KEY_PASSWORD` | Password keystore (sama) |
| Secret | `SUPABASE_ACCESS_TOKEN` | Access token Supabase |
| Secret | `SUPABASE_DB_PASSWORD` | Password database Supabase |
| Secret | `RELEASE_TOKEN` | Hanya untuk opsi repo privat |
| Secret | `CRON_SECRET` | Teks acak untuk workflow Jaga backend (langkah 7) |

Lalu: Actions > **Deploy Supabase** > Run workflow (menerapkan migration), deploy sync config PowerSync,
dan Actions > **Build Android** > Run workflow.

### 7. Fitur opsional: link undangan dan notifikasi push

**Link undangan (gratis, 1 menit).** Settings > Pages > Source: **Deploy from a branch**, branch `main`, folder `/docs`.
Halaman `docs/gabung/` lalu tersedia di `https://<pemilik>.github.io/<repo>/gabung/` dan membuka app lewat
`hihulomba://gabung`. Tanpa ini, link tetap terkirim tetapi tidak terbuka; kode di pesannya masih bisa diketik.

**Notifikasi push (gratis, ±10 menit).** Pengingat deadline jalan tanpa ini; push hanya untuk kabar dari orang lain.

1. Buat project di console.firebase.google.com (tanpa Google Analytics juga boleh).
2. Tambah app **Android** dengan package `com.hihu.hihu_lomba`. File `google-services.json` tidak perlu diunggah ke repo.
3. Project settings > General > app Android: salin **API key**, **App ID**, **Project number** (sender ID), dan **Project ID**
   ke Variables GitHub `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID`, `FIREBASE_PROJECT_ID`.
4. Project settings > Service accounts > **Generate new private key**. Isi file JSON-nya disimpan sebagai secret Supabase
   (Edge Functions > Secrets) bernama `FCM_SERVICE_ACCOUNT`. Jangan commit file ini.
5. Jalankan **Deploy Supabase** (men-deploy semua Edge Function) lalu **Build Android**.

**Pembersih berkas dan penjaga backend (gratis, 2 menit).** Buat satu teks acak (mis. 32 huruf/angka), lalu simpan sebagai
Secret GitHub `CRON_SECRET` dan sebagai secret Supabase (Edge Functions > Secrets) dengan nama yang sama. Workflow
**Jaga backend** tiga hari sekali menghapus berkas Storage milik berkas/lomba yang sudah dihapus, sekaligus menjaga
project Supabase gratis tidak tidur. Coba sekali lewat Actions > Jaga backend > Run workflow.

### 8. Bagikan APK ke tim (tanpa Play Store)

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

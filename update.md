# Revisi 2 Update 1: bug Prestasi, notifikasi, tombol +, Aktivitas, widget, foto, recap polos

Dibuat dari commit 98c3ffa sampai 78bd000. Upload file ini ke akar repo; workflow
"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.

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
````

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
| Push FCM untuk 3 kejadian: ditugaskan, masukan pada tugas, minta review (deadline lewat pengingat lokal) | MVP akhir |
| Ajakan ketemu (polling waktu) | MVP akhir |
| "Minta review" ke pembimbing pada to-do atau file | MVP akhir |
| Panduan penghemat baterai untuk HP Xiaomi, Oppo, Vivo, Realme (dibuat 12 Des) | MVP akhir |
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

## Keputusan implementasi MVP akhir (11 Des 2026)

Semua fitur MVP akhir sudah dibangun kecuali panduan penghemat baterai. Pilihan yang diambil:

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Pengingat deadline | Dijadwalkan di HP (tanpa server, tanpa izin alarm tepat waktu): H-n dan hari-H untuk tugasku dan tahap lomba, jam dan H-n bisa diatur di Akun. Izin notifikasi diminta saat pertama memasang deadline | Jalan tanpa sinyal dan tanpa biaya; izin diminta saat jelas gunanya |
| Push | Hanya kabar dari orang lain (ditugaskan, minta review, masukan). App mengirim kejadian ke Edge Function `kirim-notifikasi` setelah perubahan sampai di server; function memeriksa pengirim lewat RLS. Opsional: tanpa Firebase, app tetap jalan | Deadline sudah ditangani pengingat lokal, jadi push tidak perlu jadwal di server |
| Link undangan | Halaman statis di GitHub Pages (`docs/gabung/`) membuka app lewat skema `hihulomba://`; kode tetap tertulis di pesan untuk diketik manual | Gratis, tanpa domain dan tanpa verifikasi App Links; konfirmasi sebelum bergabung mencegah salah gabung |
| Hapus lomba | Ketua memindahkan ke tempat sampah; pulihkan atau hapus permanen; pg_cron menghapus otomatis setelah 30 hari | Salah hapus bisa diperbaiki; anggota biasa cukup mengarsipkan |
| Minta review | Per tugas. "Sudah direview" = ada masukan pembimbing setelah permintaan, jadi pembimbing tidak perlu hak menulis tugas | RLS pembimbing tetap sempit (hanya menambah komentar/masukan) |
| Berkas offline | Simpan per berkas atas pilihan pengguna, dibersihkan saat lomba diarsipkan, dihapus, atau berkasnya dihapus; total ukurannya tampil di Akun | Batas angka ditentukan setelah melihat pemakaian |
| Kalender dan alarm | Diserahkan ke app bawaan lewat intent; alarm hanya untuk deadline dalam 24 jam (12 Des: tambah banyak sekaligus memakai izin kalender) | Tanpa izin alarm tepat waktu |
| Sinkron PowerSync | Client Auth wajib menerima audience `authenticated` | Tanpa itu sinkron ditolak (`PSYNC_S2105`) jika koneksi database lewat pooler |

## Keputusan gelombang 12 Des 2026

Semua saran yang disetujui dikerjakan dalam satu gelombang, termasuk perkenalan trio, hapus akun, dan widget.
Rekomendasi lomba lintas tim tidak ikut, karena bertentangan dengan posisi "alat eksekusi lomba" dan butuh moderasi.

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Folder berkas | Bertingkat seperti Drive, menggantikan kategori tetap. Lomba baru punya folder awal (Administrasi, Referensi, Data primer, Data sekunder, Deliverable, Dokumentasi). Menghapus folder memindahkan isinya ke folder di atasnya | Pilihan pengguna; isi tidak pernah hilang karena salah hapus folder |
| Timeline | Gantt dan kalender bulan, dibuat otomatis dari data yang ada. Tanggal mulai tugas opsional (kosong = tanggal tugas dibuat) | Pengguna meminta tampilan Gantt; tidak menambah isian wajib, jadi alasan lama menolak Gantt tetap terjaga |
| Notifikasi catatan | Hanya @mention dan keputusan baru (plus masukan pembimbing) | Tidak menjadi grup chat kedua |
| AI | Prompt yang disalin ke AI pilihan pengguna + tempel hasil JSON dengan pratinjau | Fitur AI pertama tanpa biaya API dan tanpa kunci di app |
| Tabel objektif | Kriteria (bobot %) dan hadiah disimpan sebagai JSON di baris lomba | Jarang diubah bersamaan, ikut offline tanpa tabel baru |
| Logo | Gambar kecil (maks. 192 px) disimpan base64 di baris tim/lomba | Tampil offline, tanpa aturan Storage baru |
| Foto | Dikecilkan ke 1600 px JPEG sebelum diunggah | Kuota Storage gratis 1 GB |
| Recap | Animasi per lomba dan per tahun di dalam app; dibagikan sebagai gambar poster | Ekspor video terlalu berat untuk HP dan CI |
| Hapus akun | Keluar dari semua tim, nama jadi "Pengguna terhapus", akun login dihapus lunak; ketua terakhir harus menunjuk ketua lain dulu | Data tim tetap utuh |
| Widget | Kode Android native sendiri (tanpa plugin), membaca berkas JSON yang ditulis app | Lebih sedikit dependensi; diperbarui saat app dibuka atau tersinkron |
| Pembersih Storage | Trigger mencatat berkas terhapus; Edge Function dipanggil workflow GitHub tiap 3 hari | Sekaligus menjaga Supabase gratis tetap aktif |

## Revisi 12 Des 2026 (malam)

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Periode tahap | Tahap boleh punya tanggal mulai (mis. pendaftaran 7–14 Sep). Di Gantt dan kalender tampil sebagai satu batang panjang; tanpa tanggal mulai tetap satu titik. AI guidebook ikut mengisi tanggal mulai | Pengguna sulit membaca rentang dari titik deadline saja |
| Kalender bulan | Batang membentang lintas hari seperti kalender Google, maksimal tiga lajur per minggu, sisanya "+n" | Rentang 7–14 Sep langsung terbaca tanpa membuka tiap tanggal |
| Tahan lama | Mode pilih bersama untuk lomba, tim, anggota, tugas, dan berkas dalam folder. Aksi muncul di bar atas; yang berlaku untuk satu item saja (ganti nama, buka) hanya tampil jika satu yang dipilih | Satu pola untuk semua daftar, lebih cepat untuk aksi massal |
| Bubarkan tim | Hanya ketua, lewat RPC di server, wajib mengetik nama tim. Menghapus permanen seluruh isi tim untuk semua anggota; berkas Storage masuk antrean pembersihan | Aksi paling merusak di app; dua lapis konfirmasi dan dicek ulang di server |
| Foto profil | Foto galeri dipotong persegi 256 px JPEG, disimpan base64 di profil (maks. 90 KB); atau karakter trio dengan warna latar; bawaan = foto akun Google, cadangan inisial | Tampil offline untuk rekan setim tanpa aturan Storage baru |
| Ikon app | Empat pilihan (Semi, Heksa, Koko, Trio) lewat activity-alias Android. Setelah update ini, ikon di layar utama mungkin perlu dipasang ulang sekali dari laci app | Tanpa plugin tambahan; risiko sekali di update pertama |
| Tombol + | Tiga ubin besar (lomba baru paling menonjol) + jalan pintas "Lomba dari guidebook (AI)" dan "Jadwal" | Pilihan utama tetap tiga (Hick's Law), jalan pintas untuk alur yang sering dipakai |
| Login | Latar kotak-kotak dihapus | Permintaan pengguna; layar lebih bersih |

## Gelombang 12 Des 2026 (pagi)

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Geser tugas | Kanan = selesai (persyaratan: lampirkan), kiri = tunda: tenggat lewat/hari ini/kosong pindah ke besok, tenggat masa depan mundur 1 hari. Selalu bisa dibatalkan | Aksi harian paling sering, satu gerakan |
| Cek kesiapan H-3 | Persyaratan tanpa berkas: pengingat lokal 3 hari sebelum deadline efektif (tenggat tugas, deadline tahapnya, atau tahap terdekat) di HP PJ; yang belum ada PJ ke ketua. Kartu "Cek kesiapan" di lomba + tombol ingatkan lewat WA | Tanpa server dan biaya, sejalan dengan pengingat deadline; WA untuk mendorong orang lain |
| Awal periode | Pengingat "Mulai hari ini" pada hari mulai tahap berperiode | Memanfaatkan tanggal mulai tahap |
| Beban kerja | Tugas aktif, lewat tenggat, dan tenggat minggu ini per anggota di halaman tim; jumlah tugas aktif tampil saat memilih PJ | Pembagian tugas lebih adil tanpa layar baru |
| Template tim | Tabel `team_templates` (tersinkron), isinya struktur lomba tanpa tanggal, orang, catatan, dan berkas. Semua anggota bisa membuat; hapus oleh pembuat atau ketua. Dipakai di langkah pertama lomba baru | Lomba tahunan tidak perlu disusun ulang |
| Ekspor PDF | Dibuat di HP dengan paket `pdf` (Dart murni, jalan offline): laporan LPJ/SKPI dan proposal bantuan dana. RAB dan isian (tingkat, kampus, kota, tujuan, NIM) disimpan di lomba | Tanpa server; isian tidak diketik ulang |
| Kalender HP | Menulis langsung lewat CalendarContract (kode Kotlin sendiri); izin kalender diminta saat tombol ditekan. Acara yang sama diperbarui, tidak dobel | Mengubah keputusan lama "tanpa izin kalender", karena menambah banyak jadwal sekaligus tidak bisa lewat intent satu per satu |

## Gelombang audit UX 12 Des 2026 (satu update)

Hasil audit UX dan revisi pengguna dikerjakan dalam satu `update.md`.

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Navigasi | Tiga tab (Hari ini, Lomba, Tim) + tombol + yang memekar menjadi panel 4 kolom: Tugas, Unggah, Catatan, To-do AI, Lomba, Guidebook AI, Tim, Gabung. Tombol + berubah jadi ×; tombol kembali menutup panel | Referensi pengguna (Opsi A); aksi yang sering dipakai satu ketukan dari mana saja |
| Notifikasi | Notifikasi bawaan HP, tanpa tab notifikasi di app. Kanal terpisah (tugas, review, sebutan, deadline, kesiapan, ringkasan), dikelompokkan per lomba, tombol Selesai dan Tunda di notifikasi tugas, ketukan membuka tugas atau catatannya | Pilihan pengguna; tidak menambah layar, pengguna mengatur suara per jenis di pengaturan HP |
| Ringkasan pagi | Satu notifikasi tenang per hari (bawaan jam 6, bisa diubah atau dimatikan), hanya di hari yang ada tenggat, tugas lewat, atau tahap dekat | Pengganti tab notifikasi tanpa spam |
| Profil | Avatar 56 dp dengan lencana gigi di kanan atas tiap tab, membuka "Profil & pengaturan" | Dulu susah dipencet dan pengaturan susah dicari |
| Tahap aktif | Otomatis dari tanggal hari ini (periode yang mencakup hari ini, lalu deadline terdekat, lalu tahap tanpa tanggal, lalu "Menunggu hasil"); ketua bisa memilih manual (`cards.current_stage_id`) | Lomba bertahap; default benar tanpa diisi |
| Per tahap | Tujuan tahap, kriteria penilaian, dan berkas wajib per tahap (tidak dicampur dengan kriteria umum). AI guidebook mengisinya per tahap. Tab Tugas memfilter tahap aktif secara bawaan | Penilaian tiap tahap berbeda; to-do fokus ke tahap berjalan |
| Kalender | Satu kalender dengan dua lapisan yang bisa dicentang: Timeline lomba (tahap) dan Timeline tim (tugas). Lapisan yang tidak dicentang tampil samar, bukan hilang. Bisa dibagikan sebagai gambar | Jawaban pengguna; rencana tim tetap terlihat terhadap deadline resmi |
| Berkas | Tampilan daftar atau kotak seperti Drive, thumbnail gambar, pratinjau gambar dan PDF di dalam app (PdfRenderer bawaan Android), kamera langsung, antrean unggah yang lanjut sendiri saat sinyal kembali | Tidak perlu pindah ke browser untuk mengecek isi |
| Pilih banyak | Tahan lama di semua daftar + tombol "Pilih" yang terlihat; menu satu item lewat tombol ⋯ | Tahan lama dulu kadang hanya membuka menu |
| To-do AI | Prompt menyusun to-do per tahap/fokus, ditempel balik dengan pratinjau; tahap, kategori, dan PJ dicocokkan dengan nama | Mengikuti pola AI guidebook tanpa API key |
| Dana/RAB | Layar Dana sendiri yang menyimpan langsung, dipakai proposal | RAB dulu hanya tersimpan saat membuat PDF |
| PDF | Tiga layout (Formal kampus: Times 12, margin 4-4-3-3; Modern; Ringkas tanpa sampul). Sampul berlogo institusi + lomba/tim, kop surat, kolom tanda tangan yang bisa diatur (pengusul, mengetahui, menyetujui) dengan susunan kampus/sekolah; kop dan penanda tangan bisa jadi bawaan tim (ketua) | Format proposal/LPJ kampus dan sekolah butuh beberapa pihak bertanda tangan dan logo di sampul |
| Portofolio | PDF semua lomba selesai milik pengguna dari Profil | Untuk SKPI, beasiswa, CV |
| Recap | Paspor + scrapbook: sampul, halaman data dengan baris mesin, satu cap bertanggal per tahap (Lolos/Gugur/Diikuti/Menanti), halaman tempel (polaroid dokumentasi, keputusan yang disematkan, hari tersibuk), turus kontribusi, cap hasil. Konfeti dan latar bergerak dihapus; kalimat dari data. Dibagikan 9:16 atau 1:1 | Recap lama terasa generik |
| Pesan error | Bahasa manusia, detail teknis disembunyikan di "Detail untuk admin"; batal login tidak memunculkan error | Pengguna awam tidak perlu membaca kode error |
| Laporan masalah | Lewat menu bagikan HP (WA, email) dengan info diagnosa otomatis | Pengguna tidak punya akun GitHub |
| Privasi | Halaman kebijakan privasi di GitHub Pages (`docs/privasi/`), ditautkan dari login dan Profil | Syarat verifikasi login Google dan kepercayaan pengguna |
| Tablet | Isi dibatasi 720 dp di tengah layar | Versi sederhana; tata letak dua panel nanti |
| Lomba baru | "Buat sekarang, lengkapi nanti" setelah nama | Jalur cepat, tahapan bawaan tanpa tanggal |

## Revisi 2, Update 1 (22 Des 2026)

Perbaikan bug dan revisi tampilan dari pengguna. Penulisan ulang semua teks dan kode penjualan ditunda sampai arah produk (kerja kelompok dan manajemen kelas) diputuskan.

| Hal | Keputusan | Alasan |
| --- | --- | --- |
| Prestasi di Profil | Peringkat juara dibaca sebagai angka (`result_rank` INTEGER) lewat `resultText` | Kartu Prestasi error "int is not a subtype of String?" |
| Error program | Error tipe Dart (TypeError, RangeError, dll.) tidak tampil mentah; diganti pesan umum, detailnya ikut di Laporkan masalah | Pengguna melihat pesan teknis berbahasa Inggris |
| Maskot di dalam tombol | Maskot tanpa animasi atau `interactive: false` tidak menangkap ketukan | Avatar karakter hanya bisa dipencet di tepinya |
| Judul bagian | Tombol aksi ("Semua", "Jadwal") selalu menempel di kanan | Flexible + Spacer membuat tombol jatuh di tengah |
| Avatar tim | Satu komponen `TeamAvatar`: logo, atau inisial berwarna dari nama tim. Dipakai di daftar Tim, Timku di Profil, pemilih tim, dan label tim | Logo tim tidak tampil di beberapa tempat |
| Izin notifikasi | Ditanyakan sekali setelah masuk, dengan penjelasan, sebelum push disambungkan. Push tidak lagi meminta izin sendiri | Dialog sistem muncul tanpa alasan, atau tidak pernah muncul sampai memasang deadline |
| Cek notifikasi | Layar di Profil: izin, pengingat, penghemat baterai, status kabar dari tim, kirim notifikasi tes, dan kirim push tes ke HP sendiri (event `tes` di `kirim-notifikasi`) | Pengguna dengan satu HP bisa memastikan push jalan |
| Tombol + | Wadah tab bar yang sama tumbuh menjadi panel aksi; ubin muncul berurutan, memudar dulu saat ditutup (opsi A) | Dua benda yang bergantian terasa aneh |
| Aktivitas | Lonceng menggantikan ikon jadwal di Hari ini, dengan angka kabar baru. Layar Aktivitas: ditugaskan, disebut, review, catatan, tugas selesai, dan berkas dari orang lain selama 14 hari, dari data tersinkron. Jadwal dibuka dari judul "Tahap sekarang" | Permintaan pengguna; jalan offline tanpa server baru |
| Widget | Ukuran awal 2x2. Tahap terdekat (H-n), jumlah tugas lewat tenggat, lalu tugas terdekat (yang lewat berwarna coral). Jumlah baris tugas mengikuti tinggi widget supaya tidak ada baris terpotong. Ketuk baris membuka lombanya lewat `hihulomba://lomba`. Label hari dihitung widget sendiri | Widget lama kurang informatif |
| Unggah foto | Dua pilihan: Galeri (Photo Picker Android 13+, tanpa izin) dan Google Photos atau app lain (pemilih app). Kode native di `Foto.kt` | Dulu membuka app Files |
| Recap | Gaya sederhana untuk dibagikan: latar warna polos, satu gagasan per slide (angka besar + satu kalimat dari data: hari tersibuk, keputusan beserta penulisnya, tahap tempat berhenti, tahap berikutnya), foto dokumentasi di sampul, slide jejak, dan poster. Gerak hanya memudar sambil naik sedikit dan angka menghitung; tanpa gumpalan latar, huruf jatuh, kartu berputar, efek ketik, atau konfeti. Poster story 9:16 atau kotak 1:1 | Versi paspor dan versi animasi lama sama-sama terasa generik dan ramai |
| Teks Hari ini | Kartu atas tanpa sapaan: jumlah tugas dan yang lewat tenggat dulu, tahap terdekat di baris kedua | Kalimat lama panjang dan terpotong |
| Pemeriksaan | `flutter analyze` dan `flutter test` dijalankan di workspace, dan layar yang berubah dirender sebelum/sesudah untuk ditinjau sebelum update dikirim | CI sempat gagal tiga kali berturut-turut; tampilan perlu dilihat sebelum diterapkan |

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
| Notifikasi telat di HP Xiaomi, Oppo, Vivo, Realme | Pengingat tidak sampai | Panduan mematikan optimasi baterai di Akun; alarm penting diserahkan ke app Jam |
| Paket gratis nonaktif setelah 1 minggu tidak dipakai | Aplikasi tidak bisa sinkron setelah masa sepi | Aktifkan ulang Supabase dan PowerSync dari dashboard |
| Tidak ada backup otomatis | Data hilang permanen jika terjadi kesalahan | Backup manual berkala |
| Kuota file 1 GB | Upload gagal saat file menumpuk | Utamakan link Drive untuk file besar; pantau pemakaian |
| Solo developer + bantuan AI | Error build native dan masalah di HP tertentu sulit dilacak dari jauh | Kerjakan bertahap, CI menangkap error build lebih awal, tes di HP sendiri sesering mungkin |

## Pertanyaan terbuka

- [ ] Repo GitHub publik, atau repo kode privat + repo rilis publik?
- [ ] Angka batas file offline per HP: sementara peringatan di 500 MB; tinjau setelah melihat pemakaian nyata.
- [ ] Siapa yang mendaftarkan test user Google dan mengotorisasi perangkat setiap ada tamu baru?
- [ ] Apakah pembimbing butuh notifikasi email, karena tidak memasang app?
- [x] Berkas unggahan lomba yang terhapus otomatis: dibersihkan workflow Jaga backend (12 Des).
- [ ] Jenis lomba lain yang sering diikuti tim (mis. desain, debat, video) dan perlu template sendiri.
- [ ] Siapa yang membayar saat jadi produk: tim, atau kampus/ormawa untuk rekap prestasi?
```

### `lib/data/errors.dart`
```dart
import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Pesan error yang bisa dibaca manusia. Pesan RPC buatan kita sudah
/// berbahasa Indonesia; pesan bawaan Postgres, Storage, atau jaringan yang
/// berbahasa Inggris dan teknis diterjemahkan ke kalimat biasa.
String friendlyError(Object error) {
  // Kesalahan program (salah tipe, salah indeks, dll.) bukan salah pengguna;
  // pesannya teknis dan berbahasa Inggris, jadi tidak ditampilkan mentah.
  if (isProgramError(error)) return programErrorMessage;
  if (error is PostgrestException) return _postgres(error);
  if (error is AuthException) {
    final m = error.message.toLowerCase();
    if (m.contains('expired') || m.contains('jwt')) return 'Sesi masuk habis. Tutup lalu buka lagi app-nya.';
    return 'Gagal masuk: ${error.message}';
  }
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] != null) return details['error'].toString();
    return 'Server sedang menolak permintaan. Coba lagi beberapa saat lagi.';
  }
  if (error is StorageException) {
    final code = error.statusCode ?? '';
    if (code == '413' || error.message.toLowerCase().contains('size')) return 'Berkas terlalu besar (maksimal 20 MB).';
    if (code == '403' || code == '401') return 'Kamu tidak punya izin mengubah berkas di lomba ini.';
    if (code == '404') return 'Berkas tidak ditemukan di server. Mungkin sudah dihapus.';
    return 'Berkas gagal diproses. Coba lagi saat koneksi stabil.';
  }
  if (error is SocketException || error is TimeoutException || error is HttpException) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  final text = error.toString();
  if (text.contains('SocketException') || text.contains('ClientException') || text.contains('Failed host lookup')) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  final clean = text.replaceFirst('Exception: ', '').replaceFirst('Bad state: ', '').trim();
  // Pesan teknis (nama kelas, kode, jejak) tidak ditampilkan mentah.
  if (RegExp(r'[A-Z][a-zA-Z]+(Exception|Error)\b|\bcode\b|\bnull\b|at line|\{|=>|is not a subtype|type \x27').hasMatch(clean)) {
    return 'Terjadi kesalahan. Coba lagi, dan kalau terus terjadi laporkan lewat Profil & pengaturan.';
  }
  return clean;
}

String _postgres(PostgrestException e) {
  final m = e.message;
  final lower = m.toLowerCase();
  if (e.code == '42501' || lower.contains('row-level security') || lower.contains('permission denied')) {
    return 'Kamu tidak punya izin untuk mengubah data ini.';
  }
  if (lower.contains('violates check constraint')) return 'Isian terlalu panjang atau tidak valid.';
  if (lower.contains('duplicate key')) return 'Data ini sudah ada.';
  if (lower.contains('violates foreign key')) return 'Data yang dirujuk sudah tidak ada. Tarik ke bawah untuk memuat ulang.';
  if (lower.contains('jwt')) return 'Sesi masuk habis. Tutup lalu buka lagi app-nya.';
  // Pesan dari fungsi database kita sudah berbahasa Indonesia.
  return m;
}

/// Pesan untuk kesalahan program. Detail teknisnya ikut di Laporkan masalah.
const programErrorMessage =
    'Ada bagian app yang salah membaca data. Laporkan lewat Profil & pengaturan > Laporkan masalah supaya cepat diperbaiki.';

/// Kesalahan dari kode app sendiri, bukan dari jaringan, server, atau isian
/// pengguna. StateError dan ArgumentError sengaja tidak masuk karena app memakai
/// keduanya untuk pesan berbahasa Indonesia (kecuali RangeError).
bool isProgramError(Object error) =>
    error is TypeError ||
    error is NoSuchMethodError ||
    error is RangeError ||
    error is ConcurrentModificationError ||
    error is UnimplementedError ||
    error is AssertionError;
```

### `lib/data/repo_extra.dart`
```dart
part of 'repositories.dart';

// ---------------------------------------------------------------------------
// Folder berkas bertingkat
// ---------------------------------------------------------------------------

class FolderRepository {
  /// Semua folder satu lomba (untuk pemilih folder dan jalur).
  Stream<Rows> watchAll(String cardId) => _watch(
      'SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ? ORDER BY position, name COLLATE NOCASE',
      [cardId]);

  /// Isi satu folder (null = akar lomba), dengan jumlah isinya.
  Stream<Rows> watchChildren(String cardId, String? parentId) => _watch('''
    SELECT f.id, f.parent_id, f.name, f.position,
           (SELECT COUNT(*) FROM files x WHERE x.folder_id = f.id AND x.deleted_at IS NULL) AS file_count,
           (SELECT COUNT(*) FROM file_folders y WHERE y.parent_id = f.id) AS folder_count
    FROM file_folders f
    WHERE f.card_id = ?1 AND ((?2 IS NULL AND f.parent_id IS NULL) OR f.parent_id = ?2)
    ORDER BY f.position, f.name COLLATE NOCASE
  ''', [cardId, parentId]);

  /// Berkas di satu folder (null = akar; termasuk berkas yang foldernya belum sampai).
  Stream<Rows> watchFiles(String cardId, String? folderId) => _watch('''
    SELECT f.*, o.local_path, p.display_name AS uploader_name
    FROM files f
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.card_id = ?1 AND f.deleted_at IS NULL
      AND ((?2 IS NULL AND (f.folder_id IS NULL OR NOT EXISTS (SELECT 1 FROM file_folders d WHERE d.id = f.folder_id)))
           OR f.folder_id = ?2)
    ORDER BY f.created_at DESC
  ''', [cardId, folderId]);

  Stream<int> watchFileCount(String cardId) =>
      _watch('SELECT COUNT(*) AS n FROM files WHERE card_id = ? AND deleted_at IS NULL', [cardId])
          .map((r) => r.isEmpty ? 0 : (r.first['n'] as num? ?? 0).toInt());

  Future<String> create({required String cardId, required String teamId, String? parentId, required String name}) async {
    final userId = _requireUser();
    final now = nowIso();
    final id = (await db.get('SELECT uuid() AS id'))['id'] as String;
    final next = await db.get(
        'SELECT COALESCE(MAX(position), -1) + 1 AS p FROM file_folders WHERE card_id = ?1 AND ((?2 IS NULL AND parent_id IS NULL) OR parent_id = ?2)',
        [cardId, parentId]);
    await db.execute('''
      INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [id, cardId, teamId, parentId, name.trim(), (next['p'] as num? ?? 0).toInt(), userId, now, now]);
    return id;
  }

  Future<void> rename(String folderId, String name) =>
      db.execute('UPDATE file_folders SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), folderId]);

  /// Menghapus folder tanpa kehilangan isi: subfolder dan berkasnya naik ke induk.
  Future<void> delete(String folderId) => db.writeTransaction((tx) async {
        final row = await tx.getOptional('SELECT parent_id FROM file_folders WHERE id = ?', [folderId]);
        if (row == null) return;
        final parent = row['parent_id'] as String?;
        final now = nowIso();
        await tx.execute('UPDATE file_folders SET parent_id = ?, updated_at = ? WHERE parent_id = ?', [parent, now, folderId]);
        await tx.execute('UPDATE files SET folder_id = ?, updated_at = ? WHERE folder_id = ?', [parent, now, folderId]);
        await tx.execute('DELETE FROM file_folders WHERE id = ?', [folderId]);
      });

  /// Id folder ini beserta semua turunannya (untuk mencegah folder masuk ke dirinya sendiri).
  Future<Set<String>> descendants(String folderId) async {
    final rows = await db.getAll('''
      WITH RECURSIVE sub(id) AS (
        SELECT id FROM file_folders WHERE id = ?
        UNION ALL
        SELECT f.id FROM file_folders f JOIN sub ON f.parent_id = sub.id
      )
      SELECT id FROM sub
    ''', [folderId]);
    return rows.map((r) => r['id'] as String).toSet();
  }

  Future<void> moveFolder(String folderId, String? newParentId) async {
    if (newParentId != null && (await descendants(folderId)).contains(newParentId)) {
      throw StateError('Folder tidak bisa dipindah ke dalam dirinya sendiri.');
    }
    await db.execute('UPDATE file_folders SET parent_id = ?, updated_at = ? WHERE id = ?', [newParentId, nowIso(), folderId]);
  }

  Future<void> moveFile(String fileId, String? folderId) =>
      db.execute('UPDATE files SET folder_id = ?, updated_at = ? WHERE id = ?', [folderId, nowIso(), fileId]);

  /// Jalur dari akar sampai folder ini (untuk breadcrumb).
  Future<Rows> path(String folderId) async {
    final rows = await db.getAll('''
      WITH RECURSIVE up(id, parent_id, name, depth) AS (
        SELECT id, parent_id, name, 0 FROM file_folders WHERE id = ?
        UNION ALL
        SELECT f.id, f.parent_id, f.name, up.depth + 1 FROM file_folders f JOIN up ON f.id = up.parent_id
        WHERE up.depth < 20
      )
      SELECT id, name FROM up ORDER BY depth DESC
    ''', [folderId]);
    return rows.map((r) => Map<String, dynamic>.of(r)).toList();
  }

  /// Folder di akar lomba dengan nama ini (tanpa beda huruf besar), dibuat jika belum ada.
  Future<String> ensureRoot({required String cardId, required String teamId, required String name}) async {
    final row = await db.getOptional(
        'SELECT id FROM file_folders WHERE card_id = ? AND parent_id IS NULL AND lower(name) = lower(?) LIMIT 1',
        [cardId, name]);
    if (row != null) return row['id'] as String;
    return create(cardId: cardId, teamId: teamId, name: name);
  }

  Future<String?> findRoot(String cardId, String name) async => (await db.getOptional(
          'SELECT id FROM file_folders WHERE card_id = ? AND parent_id IS NULL AND lower(name) = lower(?) LIMIT 1',
          [cardId, name]))?['id'] as String?;

  /// Foto unggahan satu lomba, atau semua lomba satu tim.
  Stream<Rows> watchPhotos({String? cardId, String? teamId}) => _watch('''
    SELECT f.id, f.card_id, f.title, f.storage_path, f.size_bytes, f.created_at, f.kind, f.mime_type,
           o.local_path, c.title AS card_title, p.display_name AS uploader_name
    FROM files f
    JOIN cards c ON c.id = f.card_id
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.deleted_at IS NULL AND f.kind = 'upload' AND f.mime_type LIKE 'image/%'
      AND c.deleted_at IS NULL
      AND (?1 IS NULL OR f.card_id = ?1) AND (?2 IS NULL OR f.team_id = ?2)
    ORDER BY f.created_at DESC
  ''', [cardId, teamId]);
}

// ---------------------------------------------------------------------------
// Isi lomba tambahan: tabel objektif, logo, tanggal mulai, duplikat, impor AI
// ---------------------------------------------------------------------------

class LombaExtras {
  Future<void> setCriteria(String cardId, List<CriteriaRow> rows) =>
      cardRepo.updateFields(cardId, {'criteria_table': encodeCriteria(rows)});

  Future<void> setPrizes(String cardId, List<PrizeRow> rows) =>
      cardRepo.updateFields(cardId, {'prizes_table': encodePrizes(rows)});

  Future<void> setCardLogo(String cardId, String? base64) => cardRepo.updateFields(cardId, {'logo_data': base64});

  /// Logo tim (khusus ketua; aturan yang sama ada di server). Tim yang baru
  /// dibuat mungkin belum sampai ke HP, jadi logonya dikirim langsung.
  Future<void> setTeamLogo(String teamId, String? base64) async {
    final local = await db.getOptional('SELECT id FROM teams WHERE id = ?', [teamId]);
    if (local != null) {
      await db.execute('UPDATE teams SET logo_data = ?, updated_at = ? WHERE id = ?', [base64, nowIso(), teamId]);
    } else {
      await supabase.from('teams').update({'logo_data': base64}).eq('id', teamId);
    }
  }

  /// Kode gabung tim baru (langsung dari server; data HP mungkin belum sampai).
  Future<String?> joinCode(String teamId) async {
    final local = await db.getOptional('SELECT join_code FROM teams WHERE id = ?', [teamId]);
    if (local?['join_code'] != null) return local!['join_code'] as String;
    final row = await supabase.from('teams').select('join_code').eq('id', teamId).maybeSingle();
    return row?['join_code'] as String?;
  }

  /// Merapikan lomba baru dari stepper: tahapan + tanggal, detail, hasil bedah
  /// guidebook, dan penanggung jawab per kategori.
  Future<void> setupNewLomba({
    required String cardId,
    required String teamId,
    required List<ImportedStage> stages,
    Map<String, Object?> fields = const {},
    GuidebookImport? imported,
    Map<String, String> assignments = const {},
  }) async {
    final now = nowIso();
    await db.writeTransaction((tx) async {
      await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
      for (var i = 0; i < stages.length; i++) {
        final s = stages[i];
        if (s.title.trim().isEmpty) continue;
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, criteria_table, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, s.title.trim(), s.start?.toUtc().toIso8601String(), s.due?.toUtc().toIso8601String(), i,
          encodeCriteria(s.criteria), now, now,
        ]);
      }
    });
    if (fields.isNotEmpty) await cardRepo.updateFields(cardId, fields);
    if (imported != null) {
      await applyImport(
        cardId: cardId,
        teamId: teamId,
        data: GuidebookImport(
          // Tahap sudah dibuat di atas; dikirim lagi supaya berkas wajib per
          // tahap ikut dibuat dan tertaut ke tahapnya.
          stages: stages.where((s) => s.deliverables.isNotEmpty).toList(),
          organizer: imported.organizer,
          guidebookUrl: imported.guidebookUrl,
          theme: imported.theme,
          requirements: imported.requirements,
          deliverables: imported.deliverables,
          criteria: imported.criteria,
          prizes: imported.prizes,
          notes: imported.notes,
        ),
      );
    }
    for (final e in assignments.entries) {
      final row = await db.getOptional(
          'SELECT id FROM task_categories WHERE card_id = ? AND lower(name) = lower(?) LIMIT 1', [cardId, e.key]);
      if (row != null) await assignCategory(cardId: cardId, categoryId: row['id'] as String, userId: e.value);
    }
  }

  Future<void> setStart(String taskId, DateTime? start) => db.execute(
      'UPDATE tasks SET starts_at = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [start?.toUtc().toIso8601String(), currentUserId, nowIso(), taskId]);

  /// Menyalin lomba (tanpa tanggal, hasil, penugasan, catatan, dan berkas)
  /// ke tim [teamId]. Cocok untuk lomba yang diikuti tiap tahun.
  Future<String> duplicate({required String sourceCardId, required String teamId}) async {
    final userId = _requireUser();
    final now = nowIso();
    return db.writeTransaction((tx) async {
      Future<String> newId() async => (await tx.get('SELECT uuid() AS id'))['id'] as String;
      final src = await tx.get('SELECT * FROM cards WHERE id = ?', [sourceCardId]);
      final cardId = await newId();
      final title = '${src['title'] ?? 'Lomba'} (salinan)';
      await tx.execute('''
        INSERT INTO cards (id, team_id, title, organizer, guidebook_url, kind, status, target, criteria, main_idea,
                           criteria_table, prizes_table, logo_data, created_by, updated_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, 'diincar', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ''', [
        cardId, teamId, title.length > 160 ? title.substring(0, 160) : title, src['organizer'], src['guidebook_url'],
        src['kind'] ?? 'lainnya', src['target'], src['criteria'], src['main_idea'], src['criteria_table'],
        src['prizes_table'], src['logo_data'], userId, userId, now, now,
      ]);

      final categoryMap = <String, String>{};
      for (final c in await tx.getAll('SELECT id, name, position FROM task_categories WHERE card_id = ? ORDER BY position', [sourceCardId])) {
        final id = await newId();
        categoryMap[c['id'] as String] = id;
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, c['name'], c['position'], now, now]);
      }
      final stageMap = <String, String>{};
      for (final s in await tx.getAll('SELECT id, title, position FROM card_stages WHERE card_id = ? ORDER BY position', [sourceCardId])) {
        final id = await newId();
        stageMap[s['id'] as String] = id;
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, s['title'], s['position'], now, now]);
      }
      for (final t in await tx.getAll(
          'SELECT title, description, category_id, stage_id, requires_attachment FROM tasks WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at',
          [sourceCardId])) {
        await tx.execute('''
          INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, description, requires_attachment,
                             created_by, updated_by, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [
          cardId, teamId, categoryMap[t['category_id']], stageMap[t['stage_id']], t['title'], t['description'],
          asIntValue(t['requires_attachment']), userId, userId, now, now,
        ]);
      }
      // Struktur folder (tanpa isinya), induk lebih dulu.
      final folders = await tx.getAll('SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ?', [sourceCardId]);
      final folderMap = <String, String>{};
      var pending = folders.map((f) => Map<String, dynamic>.of(f)).toList();
      for (var guard = 0; pending.isNotEmpty && guard < 20; guard++) {
        final next = <Map<String, dynamic>>[];
        for (final f in pending) {
          final parent = f['parent_id'] as String?;
          if (parent != null && !folderMap.containsKey(parent)) {
            next.add(f);
            continue;
          }
          final id = await newId();
          folderMap[f['id'] as String] = id;
          await tx.execute('''
            INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
          ''', [id, cardId, teamId, parent == null ? null : folderMap[parent], f['name'], f['position'], userId, now, now]);
        }
        pending = next;
      }
      return cardId;
    });
  }

  /// Menerapkan hasil bedah guidebook ke lomba. Tahapan yang namanya sudah ada
  /// hanya diberi tanggal; yang belum ada ditambahkan. Persyaratan dan berkas
  /// wajib menjadi to-do yang selesai saat dilampiri.
  Future<void> applyImport({
    required String cardId,
    required String teamId,
    required GuidebookImport data,
    bool replaceStages = false,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.writeTransaction((tx) async {
      final card = await tx.get('SELECT * FROM cards WHERE id = ?', [cardId]);
      String? keep(Object? current, String? incoming) {
        final c = current as String?;
        if (c != null && c.trim().isNotEmpty) return c;
        return incoming;
      }

      await tx.execute('''
        UPDATE cards SET organizer = ?, guidebook_url = ?, main_idea = ?, criteria_table = ?, prizes_table = ?,
                         updated_by = ?, updated_at = ?
        WHERE id = ?
      ''', [
        keep(card['organizer'], data.organizer),
        keep(card['guidebook_url'], data.guidebookUrl),
        keep(card['main_idea'], data.theme),
        data.criteria.isEmpty ? card['criteria_table'] : encodeCriteria(data.criteria),
        data.prizes.isEmpty ? card['prizes_table'] : encodePrizes(data.prizes),
        userId, now, cardId,
      ]);

      final stageIds = <String, String>{};
      if (data.stages.isNotEmpty) {
        if (replaceStages) {
          await tx.execute('UPDATE tasks SET stage_id = NULL WHERE card_id = ?', [cardId]);
          await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
        }
        final existing = await tx.getAll('SELECT id, title FROM card_stages WHERE card_id = ?', [cardId]);
        var position = (await tx.get('SELECT COALESCE(MAX(position), -1) + 1 AS p FROM card_stages WHERE card_id = ?', [cardId]))['p'] as int? ?? 0;
        for (final s in data.stages) {
          final due = s.due?.toUtc().toIso8601String();
          final start = s.start?.toUtc().toIso8601String();
          final match = existing.where((e) => (e['title'] as String? ?? '').toLowerCase() == s.title.toLowerCase());
          final criteria = s.criteria.isEmpty ? null : encodeCriteria(s.criteria);
          if (match.isNotEmpty) {
            final id = match.first['id'] as String;
            stageIds[s.title.toLowerCase()] = id;
            if (due != null) {
              await tx.execute('UPDATE card_stages SET starts_at = ?, due_at = ?, updated_at = ? WHERE id = ?',
                  [start, due, now, id]);
            }
            if (criteria != null) {
              await tx.execute('UPDATE card_stages SET criteria_table = ?, updated_at = ? WHERE id = ?', [criteria, now, id]);
            }
          } else {
            final id = (await tx.get('SELECT uuid() AS id'))['id'] as String;
            stageIds[s.title.toLowerCase()] = id;
            await tx.execute('''
              INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, criteria_table, created_at, updated_at)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''', [id, cardId, teamId, s.title, start, due, position++, criteria, now, now]);
          }
        }
      }

      Future<String?> category(String name) async {
        final row = await tx.getOptional(
            'SELECT id FROM task_categories WHERE card_id = ? AND lower(name) = lower(?) LIMIT 1', [cardId, name]);
        if (row != null) return row['id'] as String;
        final id = (await tx.get('SELECT uuid() AS id'))['id'] as String;
        final pos = (await tx.get('SELECT COALESCE(MAX(position), -1) + 1 AS p FROM task_categories WHERE card_id = ?', [cardId]))['p'];
        await tx.execute('''
          INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)
        ''', [id, cardId, teamId, name, pos, now, now]);
        return id;
      }

      Future<void> addRequirements(List<String> titles, String categoryName, {String? stageId}) async {
        if (titles.isEmpty) return;
        final categoryId = await category(categoryName);
        final existing = (await tx.getAll('SELECT title FROM tasks WHERE card_id = ? AND deleted_at IS NULL', [cardId]))
            .map((r) => (r['title'] as String? ?? '').toLowerCase())
            .toSet();
        for (final title in titles) {
          if (existing.contains(title.toLowerCase())) continue;
          await tx.execute('''
            INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, requires_attachment, created_by, updated_by, created_at, updated_at)
            VALUES (uuid(), ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)
          ''', [cardId, teamId, categoryId, stageId, title.length > 200 ? title.substring(0, 200) : title, userId, userId, now, now]);
        }
      }

      await addRequirements(data.requirements, 'Administrasi');
      await addRequirements(data.deliverables, 'Berkas wajib');
      // Berkas wajib per tahap: tertaut ke tahapnya supaya cek kesiapan dan
      // fokus To-do mengikuti tahap.
      for (final st in data.stages) {
        await addRequirements(st.deliverables, 'Berkas wajib', stageId: stageIds[st.title.toLowerCase()]);
      }

      if (data.notes.isNotEmpty) {
        final body = 'Catatan penting dari guidebook:\n${data.notes.map((n) => '• $n').join('\n')}';
        await tx.execute('''
          INSERT INTO notes (id, card_id, team_id, kind, body, author_id, created_at, updated_at)
          VALUES (uuid(), ?, ?, 'catatan', ?, ?, ?, ?)
        ''', [cardId, teamId, body.length > 10000 ? body.substring(0, 10000) : body, userId, now, now]);
      }
    });
  }

  /// Menugaskan semua tugas yang belum ada PJ di satu kategori ke satu orang.
  Future<void> assignCategory({required String cardId, required String categoryId, required String userId}) => db.execute('''
        UPDATE tasks SET assignee_id = ?, updated_by = ?, updated_at = ?
        WHERE card_id = ? AND category_id = ? AND assignee_id IS NULL AND deleted_at IS NULL AND done_at IS NULL
      ''', [userId, currentUserId, nowIso(), cardId, categoryId]);
}

int asIntValue(Object? v) => v is int ? v : (v is num ? v.toInt() : (v == true ? 1 : 0));

// ---------------------------------------------------------------------------
// Beranda: aktivitas terbaru dan tugas tanpa PJ
// ---------------------------------------------------------------------------

class ActivityRepository {
  /// Catatan, tugas selesai, dan berkas baru dari semua lomba yang terlihat.
  Stream<Rows> watchRecent({int days = 4, int limit = 8}) {
    final since = DateTime.now().toUtc().subtract(Duration(days: days)).toIso8601String();
    return _watch('''
      SELECT * FROM (
        SELECT 'catatan' AS type, n.id, n.card_id, c.title AS card_title, n.kind AS sub,
               substr(n.body, 1, 140) AS text, p.display_name AS who, n.author_id AS who_id, n.created_at AS at
        FROM notes n JOIN cards c ON c.id = n.card_id LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.deleted_at IS NULL AND c.deleted_at IS NULL AND julianday(n.created_at) >= julianday(?1)
        UNION ALL
        SELECT 'selesai', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.done_by, t.done_at
        FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.done_by
        WHERE t.deleted_at IS NULL AND t.done_at IS NOT NULL AND c.deleted_at IS NULL AND julianday(t.done_at) >= julianday(?1)
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, c.title, f.kind, f.title, p.display_name, f.uploaded_by, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id LEFT JOIN profiles p ON p.id = f.uploaded_by
        WHERE f.deleted_at IS NULL AND c.deleted_at IS NULL AND julianday(f.created_at) >= julianday(?1)
      )
      ORDER BY julianday(at) DESC
      LIMIT ?2
    ''', [since, limit]);
  }

  /// Riwayat untuk layar Aktivitas (lonceng di Hari ini): apa yang dilakukan
  /// orang lain dan menyangkut aku, dari data yang sudah tersinkron (jalan offline).
  /// Jenis: ditugaskan, disebut, review, catatan, selesai, berkas.
  Stream<Rows> watchFeed({int days = 14, int limit = 80}) {
    final since = DateTime.now().toUtc().subtract(Duration(days: days)).toIso8601String();
    return _watch('''
      SELECT * FROM (
        SELECT 'ditugaskan' AS type, t.id, t.card_id, c.title AS card_title, NULL AS sub, t.title AS text,
               p.display_name AS who, COALESCE(t.updated_by, t.created_by) AS who_id, t.updated_at AS at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        LEFT JOIN profiles p ON p.id = COALESCE(t.updated_by, t.created_by)
        WHERE t.assignee_id = ?2 AND COALESCE(t.updated_by, t.created_by) != ?2
          AND t.done_at IS NULL AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.updated_at) >= julianday(?1)
        UNION ALL
        SELECT CASE WHEN n.mentions LIKE '%' || ?2 || '%' THEN 'disebut' ELSE 'catatan' END,
               n.id, n.card_id, c.title, n.kind, substr(n.body, 1, 160), p.display_name, n.author_id, n.created_at
        FROM notes n JOIN cards c ON c.id = n.card_id LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.author_id != ?2 AND n.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(n.created_at) >= julianday(?1)
        UNION ALL
        SELECT 'review', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.review_requested_by, t.review_requested_at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        JOIN card_access a ON a.card_id = t.card_id AND a.user_id = ?2 AND a.role = 'pembimbing'
        LEFT JOIN profiles p ON p.id = t.review_requested_by
        WHERE t.review_requested_at IS NOT NULL AND t.review_requested_by != ?2
          AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.review_requested_at) >= julianday(?1)
        UNION ALL
        SELECT 'selesai', t.id, t.card_id, c.title, NULL, t.title, p.display_name, t.done_by, t.done_at
        FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.done_by
        WHERE t.done_at IS NOT NULL AND t.done_by != ?2 AND t.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(t.done_at) >= julianday(?1)
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, c.title, f.kind, f.title, p.display_name, f.uploaded_by, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id LEFT JOIN profiles p ON p.id = f.uploaded_by
        WHERE f.uploaded_by != ?2 AND f.deleted_at IS NULL AND c.deleted_at IS NULL
          AND julianday(f.created_at) >= julianday(?1)
      )
      ORDER BY julianday(at) DESC
      LIMIT ?3
    ''', [since, currentUserId, limit]);
  }

  /// Lomba aktif di tim yang kuketuai yang masih punya tugas tanpa PJ
  /// (membagi tugas biasanya tugas ketua).
  Stream<Rows> watchUnassigned() => _watch('''
    SELECT c.id, c.title, COUNT(*) AS n
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif' AND m.role = 'ketua'
    WHERE t.assignee_id IS NULL AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
    GROUP BY c.id, c.title
    ORDER BY n DESC
  ''', [currentUserId]);

  /// Keputusan di semua lomba satu tim, terbaru dulu.
  Stream<Rows> watchTeamDecisions(String teamId) => _watch('''
    SELECT n.id, n.body, n.created_at, n.pinned_at, n.card_id, c.title AS card_title, p.display_name AS author_name
    FROM notes n
    JOIN cards c ON c.id = n.card_id
    LEFT JOIN profiles p ON p.id = n.author_id
    WHERE n.team_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL AND c.deleted_at IS NULL
    ORDER BY n.created_at DESC
  ''', [teamId]);
}

// ---------------------------------------------------------------------------
// Pencarian offline
// ---------------------------------------------------------------------------

class SearchRepository {
  Future<Rows> search(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    final like = '%${q.replaceAll('%', '').replaceAll('_', '')}%';
    final rows = await db.getAll('''
      SELECT * FROM (
        SELECT 'lomba' AS type, c.id AS id, c.id AS card_id, c.title AS title, COALESCE(c.organizer, '') AS detail, c.updated_at AS at
        FROM cards c WHERE c.deleted_at IS NULL AND (c.title LIKE ?1 OR c.organizer LIKE ?1)
        UNION ALL
        SELECT 'tugas', t.id, t.card_id, t.title, c.title, t.updated_at
        FROM tasks t JOIN cards c ON c.id = t.card_id
        WHERE t.deleted_at IS NULL AND c.deleted_at IS NULL AND t.title LIKE ?1
        UNION ALL
        SELECT 'catatan', n.id, n.card_id, substr(n.body, 1, 160), c.title, n.created_at
        FROM notes n JOIN cards c ON c.id = n.card_id
        WHERE n.deleted_at IS NULL AND c.deleted_at IS NULL AND n.body LIKE ?1
        UNION ALL
        SELECT 'berkas', f.id, f.card_id, f.title, c.title, f.created_at
        FROM files f JOIN cards c ON c.id = f.card_id
        WHERE f.deleted_at IS NULL AND c.deleted_at IS NULL AND f.title LIKE ?1
        UNION ALL
        SELECT 'folder', d.id, d.card_id, d.name, c.title, d.updated_at
        FROM file_folders d JOIN cards c ON c.id = d.card_id
        WHERE c.deleted_at IS NULL AND d.name LIKE ?1
      )
      ORDER BY julianday(at) DESC
      LIMIT 60
    ''', [like]);
    return rows.map((r) => Map<String, dynamic>.of(r)).toList();
  }
}

// ---------------------------------------------------------------------------
// Timeline (Gantt dan kalender)
// ---------------------------------------------------------------------------

class TimelineRepository {
  /// Tahap dan tugas bertanggal. [cardId] null = semua lomba aktif
  /// (tahapnya) ditambah tugasku.
  Stream<Rows> watch({String? cardId}) => _watch('''
    SELECT * FROM (
      SELECT 'tahap' AS type, s.id, s.card_id, c.title AS card_title, s.title, s.starts_at, s.due_at,
             NULL AS done_at, s.outcome, NULL AS assignee_name, NULL AS assignee_id, s.position AS position, s.created_at
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE c.deleted_at IS NULL AND s.due_at IS NOT NULL
        AND (?1 IS NOT NULL OR (c.archived_at IS NULL AND c.status != 'selesai'))
        AND (?1 IS NULL OR s.card_id = ?1)
      UNION ALL
      SELECT 'tugas', t.id, t.card_id, c.title, t.title, t.starts_at, t.due_at, t.done_at, NULL, p.display_name, t.assignee_id,
             0, t.created_at
      FROM tasks t JOIN cards c ON c.id = t.card_id LEFT JOIN profiles p ON p.id = t.assignee_id
      WHERE t.deleted_at IS NULL AND c.deleted_at IS NULL AND t.due_at IS NOT NULL
        AND ((?1 IS NOT NULL AND t.card_id = ?1) OR (?1 IS NULL AND t.assignee_id = ?2 AND c.archived_at IS NULL))
    )
    ORDER BY julianday(due_at), type DESC
  ''', [cardId, currentUserId]);
}

// ---------------------------------------------------------------------------
// Recap
// ---------------------------------------------------------------------------

class RecapRepository {
  /// Bahan recap paspor satu lomba: cap per tahap, halaman data, foto
  /// dokumentasi, keputusan yang disematkan, hari tersibuk, dan kontribusi.
  Future<Map<String, dynamic>> lomba(String cardId) async {
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name, t.logo_data AS team_logo FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?
    ''', [cardId]));
    final stages = await db.getAll('''
      SELECT id, title, starts_at, due_at, outcome, updated_at FROM card_stages
      WHERE card_id = ? ORDER BY position, due_at
    ''', [cardId]);
    final counts = await db.get('''
      SELECT
        (SELECT COUNT(*) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL) AS task_total,
        (SELECT COUNT(*) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL AND done_at IS NOT NULL) AS task_done,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind = 'catatan') AS notes,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind = 'keputusan') AS decisions,
        (SELECT COUNT(*) FROM notes WHERE card_id = ?1 AND deleted_at IS NULL AND kind IN ('masukan', 'komentar')) AS feedback,
        (SELECT COUNT(*) FROM files WHERE card_id = ?1 AND deleted_at IS NULL) AS files,
        (SELECT COUNT(*) FROM files WHERE card_id = ?1 AND deleted_at IS NULL AND mime_type LIKE 'image/%') AS photos,
        (SELECT MAX(done_at) FROM tasks WHERE card_id = ?1 AND deleted_at IS NULL) AS last_done
    ''', [cardId]);
    final people = await db.getAll('''
      SELECT t.done_by AS id, COALESCE(p.display_name, 'Anggota') AS name, COUNT(*) AS n
      FROM tasks t LEFT JOIN profiles p ON p.id = t.done_by
      WHERE t.card_id = ? AND t.deleted_at IS NULL AND t.done_at IS NOT NULL AND t.done_by IS NOT NULL
      GROUP BY t.done_by ORDER BY n DESC LIMIT 5
    ''', [cardId]);
    final members = await db.getAll('''
      SELECT COALESCE(p.display_name, 'Anggota') AS name, m.role FROM team_members m
      LEFT JOIN profiles p ON p.id = m.user_id
      WHERE m.team_id = ? AND m.status = 'aktif'
      ORDER BY m.role = 'ketua' DESC, m.joined_at LIMIT 8
    ''', [card['team_id']]);
    final decision = await db.getOptional('''
      SELECT n.body, n.created_at, n.pinned_at, COALESCE(p.display_name, 'Anggota') AS author
      FROM notes n LEFT JOIN profiles p ON p.id = n.author_id
      WHERE n.card_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL
      ORDER BY n.pinned_at IS NULL, n.created_at DESC LIMIT 1
    ''', [cardId]);
    final photos = await db.getAll('''
      SELECT thumb_data, title, created_at FROM files
      WHERE card_id = ? AND deleted_at IS NULL AND thumb_data IS NOT NULL
      ORDER BY category = 'dokumentasi' DESC, created_at DESC LIMIT 3
    ''', [cardId]);
    final busiest = await db.getOptional('''
      SELECT date(done_at, 'localtime') AS d, COUNT(*) AS n FROM tasks
      WHERE card_id = ? AND deleted_at IS NULL AND done_at IS NOT NULL
      GROUP BY d ORDER BY n DESC, d DESC LIMIT 1
    ''', [cardId]);
    return {
      ...card,
      ...Map<String, dynamic>.of(counts),
      'stages': stages.map((r) => Map<String, dynamic>.of(r)).toList(),
      'people': people.map((r) => Map<String, dynamic>.of(r)).toList(),
      'members': members.map((r) => Map<String, dynamic>.of(r)).toList(),
      'decision': decision?['body'],
      'decision_at': decision?['created_at'],
      'decision_by': decision?['author'],
      'decision_pinned': decision?['pinned_at'] != null,
      'photo_list': photos.map((r) => Map<String, dynamic>.of(r)).toList(),
      'busiest_day': busiest?['d'],
      'busiest_n': busiest?['n'],
    };
  }

  /// Tahun yang punya lomba (untuk pilihan recap tahunan).
  Future<List<int>> years() async {
    final rows = await db.getAll('''
      SELECT DISTINCT CAST(strftime('%Y', c.created_at) AS INTEGER) AS y
      FROM cards c JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
      WHERE c.deleted_at IS NULL ORDER BY y DESC
    ''', [currentUserId]);
    return rows.map((r) => (r['y'] as num? ?? 0).toInt()).where((y) => y > 2000).toList();
  }

  Future<Map<String, dynamic>> year(int year) async {
    final me = currentUserId;
    final start = DateTime.utc(year).toIso8601String();
    final end = DateTime.utc(year + 1).toIso8601String();
    final lomba = await db.getAll('''
      SELECT c.id, c.title, c.kind, c.status, c.result, c.result_rank, c.organizer, c.created_at, c.updated_at
      FROM cards c JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      WHERE c.deleted_at IS NULL AND julianday(c.created_at) >= julianday(?2) AND julianday(c.created_at) < julianday(?3)
      ORDER BY c.created_at
    ''', [me, start, end]);
    final months = await db.getAll('''
      SELECT CAST(strftime('%m', done_at) AS INTEGER) AS m, COUNT(*) AS n
      FROM tasks WHERE done_by = ?1 AND deleted_at IS NULL AND done_at IS NOT NULL
        AND julianday(done_at) >= julianday(?2) AND julianday(done_at) < julianday(?3)
      GROUP BY m
    ''', [me, start, end]);
    final mates = await db.getAll('''
      SELECT t.done_by AS id, COALESCE(p.display_name, 'Anggota') AS name, COUNT(*) AS n
      FROM tasks t
      JOIN cards c ON c.id = t.card_id
      JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      LEFT JOIN profiles p ON p.id = t.done_by
      WHERE t.deleted_at IS NULL AND t.done_at IS NOT NULL AND t.done_by IS NOT NULL AND t.done_by != ?1
        AND julianday(t.done_at) >= julianday(?2) AND julianday(t.done_at) < julianday(?3)
      GROUP BY t.done_by ORDER BY n DESC LIMIT 3
    ''', [me, start, end]);
    final stats = await db.get('''
      SELECT
        (SELECT COUNT(*) FROM card_stages s JOIN cards c ON c.id = s.card_id
          JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
          WHERE s.outcome = 'lolos' AND c.deleted_at IS NULL
            AND julianday(s.updated_at) >= julianday(?2) AND julianday(s.updated_at) < julianday(?3)) AS stages_passed,
        (SELECT COUNT(*) FROM notes n WHERE n.author_id = ?1 AND n.deleted_at IS NULL
            AND julianday(n.created_at) >= julianday(?2) AND julianday(n.created_at) < julianday(?3)) AS my_notes,
        (SELECT display_name FROM profiles WHERE id = ?1) AS my_name
    ''', [me, start, end]);
    final photos = await db.getAll('''
      SELECT f.thumb_data, f.title, c.title AS lomba FROM files f
      JOIN cards c ON c.id = f.card_id
      JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?1 AND m.status = 'aktif'
      WHERE f.deleted_at IS NULL AND f.thumb_data IS NOT NULL AND c.deleted_at IS NULL
        AND julianday(f.created_at) >= julianday(?2) AND julianday(f.created_at) < julianday(?3)
      ORDER BY f.category = 'dokumentasi' DESC, f.created_at DESC LIMIT 2
    ''', [me, start, end]);
    final perMonth = List<int>.filled(12, 0);
    for (final r in months) {
      final m = (r['m'] as num? ?? 0).toInt();
      if (m >= 1 && m <= 12) perMonth[m - 1] = (r['n'] as num? ?? 0).toInt();
    }
    return {
      'year': year,
      'lomba': lomba.map((r) => Map<String, dynamic>.of(r)).toList(),
      'per_month': perMonth,
      'mates': mates.map((r) => Map<String, dynamic>.of(r)).toList(),
      'photo_list': photos.map((r) => Map<String, dynamic>.of(r)).toList(),
      ...Map<String, dynamic>.of(stats),
    };
  }
}

// ---------------------------------------------------------------------------
// Profil anggota
// ---------------------------------------------------------------------------

/// Beban kerja satu anggota di satu tim.
class Workload {
  const Workload({
    required this.userId,
    required this.name,
    required this.open,
    required this.overdue,
    required this.thisWeek,
    required this.done,
  });

  final String userId;
  final String? name;

  /// Tugas aktif (belum selesai) di lomba yang masih berjalan.
  final int open;
  final int overdue;

  /// Tenggat dalam 7 hari ke depan.
  final int thisWeek;
  final int done;
}

class PeopleRepository {
  /// Beban kerja anggota aktif tim, terbanyak di atas.
  Stream<List<Workload>> watchWorkload(String teamId) => _watch('''
    SELECT m.user_id, p.display_name,
           (SELECT group_concat(COALESCE(t.due_at, '-'), '|') FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = m.user_id AND c.team_id = m.team_id AND t.done_at IS NULL AND t.deleted_at IS NULL
               AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai') AS dues,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = m.user_id AND c.team_id = m.team_id AND t.done_at IS NOT NULL
               AND t.deleted_at IS NULL AND c.deleted_at IS NULL) AS done_tasks
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ? AND m.status = 'aktif'
  ''', [teamId]).map((rows) {
        final now = DateTime.now();
        final week = now.add(const Duration(days: 7));
        final out = <Workload>[];
        for (final r in rows) {
          final dues = (r['dues'] as String?)?.split('|') ?? const <String>[];
          var overdue = 0;
          var soon = 0;
          for (final d in dues) {
            final t = parseTime(d);
            if (t == null) continue;
            if (t.isBefore(now)) {
              overdue++;
            } else if (t.isBefore(week)) {
              soon++;
            }
          }
          out.add(Workload(
            userId: r['user_id'] as String,
            name: r['display_name'] as String?,
            open: dues.length,
            overdue: overdue,
            thisWeek: soon,
            done: asIntValue(r['done_tasks']),
          ));
        }
        out.sort((a, b) => b.open != a.open ? b.open.compareTo(a.open) : (a.name ?? '').compareTo(b.name ?? ''));
        return out;
      });

  Stream<Map<String, dynamic>?> watchMember(String userId, String? teamId) => _watch('''
    SELECT p.id, p.display_name, p.avatar_url,
           (SELECT role FROM team_members WHERE team_id = ?2 AND user_id = ?1 AND status = 'aktif') AS team_role,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.assignee_id = ?1 AND t.done_at IS NULL AND t.deleted_at IS NULL
               AND c.deleted_at IS NULL AND c.archived_at IS NULL AND (?2 IS NULL OR c.team_id = ?2)) AS open_tasks,
           (SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE t.done_by = ?1 AND t.deleted_at IS NULL AND c.deleted_at IS NULL
               AND (?2 IS NULL OR c.team_id = ?2)) AS done_tasks,
           (SELECT COUNT(DISTINCT t.card_id) FROM tasks t JOIN cards c ON c.id = t.card_id
             WHERE (t.assignee_id = ?1 OR t.done_by = ?1) AND t.deleted_at IS NULL AND c.deleted_at IS NULL
               AND (?2 IS NULL OR c.team_id = ?2)) AS lomba_count
    FROM profiles p WHERE p.id = ?1
  ''', [userId, teamId]).map((r) => r.isEmpty ? null : r.first);

  /// Lomba juara/finalis tempat orang ini pernah memegang tugas.
  Stream<Rows> watchMemberWins(String userId, String? teamId) => _watch('''
    SELECT DISTINCT c.id, c.title, c.result, c.result_rank
    FROM cards c JOIN tasks t ON t.card_id = c.id
    WHERE (t.assignee_id = ?1 OR t.done_by = ?1) AND c.deleted_at IS NULL
      AND c.result IN ('juara', 'finalis') AND (?2 IS NULL OR c.team_id = ?2)
    ORDER BY c.updated_at DESC
  ''', [userId, teamId]);
}

/// Hapus akun: data tim tetap ada atas nama "Pengguna terhapus", akun login
/// dihapus oleh Edge Function "hapus-akun" (wajib online).
Future<void> deleteMyAccount() async {
  await supabase.functions.invoke('hapus-akun', body: const {'konfirmasi': true});
}

final folderRepo = FolderRepository();
final lombaExtras = LombaExtras();
final activityRepo = ActivityRepository();
final searchRepo = SearchRepository();
final timelineRepo = TimelineRepository();
final recapRepo = RecapRepository();
final peopleRepo = PeopleRepository();

// ---------------------------------------------------------------------------
// Cek kesiapan: persyaratan tanpa lampiran
// ---------------------------------------------------------------------------

/// Persyaratan (tugas wajib lampiran) yang belum selesai dan belum ada berkasnya.
class ReadinessItem {
  const ReadinessItem({
    required this.taskId,
    required this.title,
    required this.cardId,
    required this.cardTitle,
    required this.teamId,
    this.assigneeId,
    this.assigneeName,
    this.deadline,
  });

  final String taskId;
  final String title;
  final String cardId;
  final String cardTitle;
  final String teamId;
  final String? assigneeId;
  final String? assigneeName;

  /// Tenggat tugas, deadline tahapnya, atau tahap terdekat lomba.
  final DateTime? deadline;
}

class ReadinessRepository {
  static const _sql = '''
    SELECT t.id, t.title, t.card_id, t.team_id, t.assignee_id, p.display_name AS assignee_name,
           c.title AS card_title, t.due_at, st.due_at AS stage_due,
           (SELECT group_concat(s2.due_at, '|') FROM card_stages s2
             WHERE s2.card_id = t.card_id AND s2.outcome IS NULL AND s2.due_at IS NOT NULL) AS stage_dues
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    LEFT JOIN card_stages st ON st.id = t.stage_id
    LEFT JOIN profiles p ON p.id = t.assignee_id
    WHERE t.requires_attachment = 1 AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND NOT EXISTS (SELECT 1 FROM files f WHERE f.task_id = t.id AND f.deleted_at IS NULL)
      AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
  ''';

  static List<ReadinessItem> _items(Rows rows) {
    final out = <ReadinessItem>[];
    for (final r in rows) {
      final dues = ((r['stage_dues'] as String?) ?? '').split('|').map(parseTime).whereType<DateTime>();
      out.add(ReadinessItem(
        taskId: r['id'] as String,
        title: r['title'] as String? ?? 'Persyaratan',
        cardId: r['card_id'] as String,
        cardTitle: r['card_title'] as String? ?? 'Lomba',
        teamId: r['team_id'] as String,
        assigneeId: r['assignee_id'] as String?,
        assigneeName: r['assignee_name'] as String?,
        deadline: effectiveDeadline(taskDue: parseTime(r['due_at']), stageDue: parseTime(r['stage_due']), cardStageDues: dues),
      ));
    }
    out.sort((a, b) => (a.deadline ?? DateTime(9999)).compareTo(b.deadline ?? DateTime(9999)));
    return out;
  }

  Stream<List<ReadinessItem>> watchCard(String cardId) => _watch('$_sql AND t.card_id = ?', [cardId]).map(_items);

  /// Untuk pengingat di HP ini: persyaratan yang aku pegang, ditambah yang
  /// belum ada PJ di tim yang aku ketuai.
  Future<List<ReadinessItem>> mine() async {
    final rows = await db.getAll('''
      $_sql AND (t.assignee_id = ?1 OR (t.assignee_id IS NULL AND EXISTS (
        SELECT 1 FROM team_members m WHERE m.team_id = t.team_id AND m.user_id = ?1
          AND m.status = 'aktif' AND m.role = 'ketua')))
    ''', [currentUserId]);
    return _items(rows.map((r) => Map<String, dynamic>.of(r)).toList());
  }
}

final readinessRepo = ReadinessRepository();

/// Pesan WA "cek kesiapan" berisi persyaratan yang belum ada berkasnya per PJ.
String readinessMessage(String lomba, List<ReadinessItem> items) {
  final lines = <String>['Cek kesiapan $lomba:'];
  for (final i in items) {
    final when = i.deadline == null ? '' : ' (deadline ${formatDate(i.deadline)})';
    lines.add('- ${i.title}$when · ${i.assigneeName ?? 'belum ada PJ'}');
  }
  lines.add('Lampirkan berkasnya di app Hihu Lomba ya.');
  return lines.join('\n');
}

// ---------------------------------------------------------------------------
// Template lomba milik tim
// ---------------------------------------------------------------------------

class TemplateRepository {
  /// Template semua timku, terbaru di atas.
  Stream<Rows> watchMine() => _watch('''
    SELECT tt.id, tt.team_id, tt.name, tt.kind, tt.data, tt.created_by, tt.updated_at, t.name AS team_name
    FROM team_templates tt JOIN teams t ON t.id = tt.team_id
    ORDER BY tt.updated_at DESC
  ''');

  Stream<Rows> watchTeam(String teamId) => _watch(
      'SELECT id, team_id, name, kind, data, created_by, updated_at FROM team_templates WHERE team_id = ? ORDER BY name COLLATE NOCASE',
      [teamId]);

  static TeamTemplateData? parse(Map<String, dynamic> row) {
    try {
      return TeamTemplateData.fromJson(jsonDecode(row['data'] as String? ?? ''));
    } catch (_) {
      return null;
    }
  }

  /// Menyimpan struktur lomba [cardId] sebagai template timnya.
  Future<void> saveFromCard(String cardId, String name) async {
    final userId = _requireUser();
    final card = await db.get('SELECT * FROM cards WHERE id = ?', [cardId]);
    final categories = await db.getAll(
        'SELECT id, name FROM task_categories WHERE card_id = ? ORDER BY position', [cardId]);
    final categoryNames = {for (final c in categories) c['id'] as String: c['name'] as String? ?? 'Lainnya'};
    final stages = await db.getAll('SELECT title FROM card_stages WHERE card_id = ? ORDER BY position', [cardId]);
    final tasks = await db.getAll(
        'SELECT title, category_id, requires_attachment FROM tasks WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at',
        [cardId]);
    final folders = await db.getAll('SELECT id, parent_id, name, position FROM file_folders WHERE card_id = ? ORDER BY position', [cardId]);
    final byId = {for (final f in folders) f['id'] as String: f};
    String path(Map<String, dynamic> f, [int guard = 0]) {
      final parent = byId[f['parent_id']];
      final name = (f['name'] as String? ?? 'Folder').replaceAll('/', '-');
      return parent == null || guard > 12 ? name : '${path(parent, guard + 1)}/$name';
    }

    final data = TeamTemplateData(
      kind: card['kind'] as String? ?? 'lainnya',
      structure: CardTemplate(
        categories: [for (final c in categories) c['name'] as String? ?? 'Lainnya'],
        stages: [for (final st in stages) st['title'] as String? ?? 'Tahap'],
        tasks: [
          for (final t in tasks)
            TemplateTask(t['title'] as String? ?? 'Tugas', categoryNames[t['category_id']] ?? adminCategory,
                attachment: asIntValue(t['requires_attachment']) == 1),
        ],
        folders: [for (final f in folders) path(Map<String, dynamic>.of(f))],
      ),
      fields: {
        for (final key in TeamTemplateData.copiedFields)
          if ((card[key] as String? ?? '').isNotEmpty) key: card[key] as String,
      },
    );
    var json = jsonEncode(data.toJson());
    if (json.length > 60000) {
      // Tabel kriteria/hadiah yang sangat panjang tidak ikut.
      json = jsonEncode(TeamTemplateData(kind: data.kind, structure: data.structure).toJson());
    }
    final now = nowIso();
    await db.execute('''
      INSERT INTO team_templates (id, team_id, name, kind, data, created_by, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
    ''', [card['team_id'], name.trim(), data.kind, json, userId, now, now]);
  }

  Future<void> rename(String id, String name) =>
      db.execute('UPDATE team_templates SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), id]);

  Future<void> delete(String id) => db.execute('DELETE FROM team_templates WHERE id = ?', [id]);
}

final templateRepo = TemplateRepository();

// ---------------------------------------------------------------------------
// Data ekspor PDF (LPJ/SKPI, proposal bantuan dana)
// ---------------------------------------------------------------------------

class ReportRepository {
  /// Semua data lomba yang dibutuhkan laporan, dibaca dari HP (jalan offline).
  /// Lomba yang sudah ada hasilnya dari semua timku, untuk portofolio prestasi.
  Future<Rows> portfolio() async => (await db.getAll('''
    SELECT c.id, c.title, c.organizer, c.kind, c.result, c.result_rank, c.status, c.report_meta, c.updated_at,
           t.name AS team_name, m.role,
           (SELECT MAX(s.due_at) FROM card_stages s WHERE s.card_id = c.id) AS last_due
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ?
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.deleted_at IS NULL AND (c.status = 'selesai' OR c.result IS NOT NULL)
    ORDER BY COALESCE(last_due, c.updated_at) DESC
  ''', [currentUserId])).map((r) => Map<String, dynamic>.of(r)).toList();

  /// Kop dan penanda tangan bawaan tim (khusus ketua; aturan yang sama ada di server).
  Future<void> setTeamReport(String teamId, {String? institutionName, String? institutionLogo, List<Signer>? signers,
      bool clearLogo = false}) async {
    final fields = <String, Object?>{
      if (institutionName != null) 'institution_name': institutionName.trim().isEmpty ? null : institutionName.trim(),
      if (institutionLogo != null || clearLogo) 'institution_logo': clearLogo ? null : institutionLogo,
      if (signers != null) 'report_signers': encodeSigners(signers),
    };
    if (fields.isEmpty) return;
    final sets = fields.keys.map((k) => '$k = ?').join(', ');
    await db.execute('UPDATE teams SET $sets, updated_at = ? WHERE id = ?', [...fields.values, nowIso(), teamId]);
  }

  Future<Map<String, dynamic>> gather(String cardId) async {
    Rows all(Iterable<Map<String, dynamic>> r) => r.map((x) => Map<String, dynamic>.of(x)).toList();
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name, t.logo_data AS team_logo, t.institution_name, t.institution_logo,
             t.report_signers AS team_signers,
             EXISTS (SELECT 1 FROM team_members m WHERE m.team_id = c.team_id AND m.user_id = ?2
                       AND m.status = 'aktif' AND m.role = 'ketua') AS i_lead
      FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?1
    ''', [cardId, currentUserId]));
    final members = all(await db.getAll('''
      SELECT m.user_id AS id, p.display_name, m.role,
             EXISTS (SELECT 1 FROM card_participants cp WHERE cp.card_id = ?1 AND cp.user_id = m.user_id) AS ikut
      FROM team_members m LEFT JOIN profiles p ON p.id = m.user_id
      WHERE m.team_id = ?2 AND m.status = 'aktif'
      ORDER BY m.role = 'ketua' DESC, p.display_name COLLATE NOCASE
    ''', [cardId, card['team_id']]));
    final access = all(await db.getAll('''
      SELECT a.user_id AS id, a.role, p.display_name FROM card_access a
      LEFT JOIN profiles p ON p.id = a.user_id WHERE a.card_id = ? ORDER BY p.display_name COLLATE NOCASE
    ''', [cardId]));
    // Peserta lomba = yang ditandai ikut; tanpa tanda, seluruh anggota aktif.
    final ikut = members.where((m) => asIntValue(m['ikut']) == 1).toList();
    final team = [
      ...(ikut.isEmpty ? members : ikut).map((m) => {...m, 'peran': m['role'] == 'ketua' ? 'Ketua tim' : 'Anggota'}),
      ...access.where((a) => a['role'] == 'tamu').map((a) => {...a, 'peran': 'Anggota (luar tim)'}),
    ];
    return {
      'card': card,
      'team': team,
      'advisors': access.where((a) => a['role'] == 'pembimbing').toList(),
      'stages': all(await db.getAll(
          'SELECT title, starts_at, due_at, outcome, goal, criteria_table FROM card_stages WHERE card_id = ? ORDER BY position, due_at',
          [cardId])),
      'categories': all(await db.getAll('''
        SELECT c.name, COUNT(t.id) AS total, SUM(CASE WHEN t.done_at IS NOT NULL THEN 1 ELSE 0 END) AS done
        FROM task_categories c LEFT JOIN tasks t ON t.category_id = c.id AND t.deleted_at IS NULL
        WHERE c.card_id = ? GROUP BY c.id ORDER BY c.position
      ''', [cardId])),
      'requirements': all(await db.getAll(
          'SELECT title, done_at FROM tasks WHERE card_id = ? AND requires_attachment = 1 AND deleted_at IS NULL ORDER BY created_at',
          [cardId])),
      'decisions': all(await db.getAll('''
        SELECT n.body, n.created_at, p.display_name AS author FROM notes n LEFT JOIN profiles p ON p.id = n.author_id
        WHERE n.card_id = ? AND n.kind = 'keputusan' AND n.deleted_at IS NULL ORDER BY n.created_at
      ''', [cardId])),
      'files': all(await db.getAll(
          'SELECT title, kind, url, mime_type FROM files WHERE card_id = ? AND deleted_at IS NULL ORDER BY created_at', [cardId])),
    };
  }
}

final reportRepo = ReportRepository();
```

### `lib/data/repositories.dart`
```dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/report.dart';
import '../domain/schedule.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import 'backend.dart';

part 'repo_extra.dart';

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
         EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?1) AS pinned,
         EXISTS (SELECT 1 FROM team_members m WHERE m.team_id = c.team_id AND m.user_id = ?1
                   AND m.status = 'aktif' AND m.role = 'ketua') AS i_lead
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
    SELECT t.id, t.name, t.join_code, t.logo_data, m.role
    FROM teams t
    JOIN team_members m ON m.team_id = t.id
    WHERE m.user_id = ? AND m.status = 'aktif'
    ORDER BY t.name COLLATE NOCASE
  ''', [currentUserId]);

  /// Tim milikku beserta jumlah lomba aktif, prestasi, dan nama anggota.
  Stream<Rows> watchMyTeamsSummary() => _watch('''
    SELECT t.id, t.name, t.join_code, t.logo_data, m.role,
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

  /// Membubarkan tim beserta seluruh isinya. Hanya ketua; [confirmName] harus
  /// sama dengan nama tim (dicek juga di server).
  Future<void> disband(String teamId, String confirmName) =>
      supabase.rpc('disband_team', params: {'p_team_id': teamId, 'p_confirm': confirmName.trim()});

  /// Ganti nama tim (ketua). Lewat database lokal, jadi jalan offline.
  Future<void> rename(String teamId, String name) =>
      db.execute('UPDATE teams SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), teamId]);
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
    SELECT c.*, t.name AS team_name, t.logo_data AS team_logo,
           EXISTS (SELECT 1 FROM card_pins p WHERE p.card_id = c.id AND p.user_id = ?) AS pinned
    FROM cards c
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.id = ?
  ''', [currentUserId, cardId]).map((rows) => rows.isEmpty ? null : rows.first);

  /// Membuat card beserta kategori, tahapan, persyaratan, dan berkas dari
  /// template jenis lomba. Satu transaksi lokal: semua tersimpan sekaligus,
  /// lalu dikirim berurutan saat online.
  /// Lomba baru dari template bawaan jenisnya, atau dari template tim [custom].
  Future<String> createCard({
    required String teamId,
    required String title,
    required String kind,
    TeamTemplateData? custom,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    final template = custom?.structure ?? templateFor(kind);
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

      if (custom != null && custom.fields.isNotEmpty) {
        final columns = custom.fields.keys.map((k) => '$k = ?').join(', ');
        await tx.execute('UPDATE cards SET $columns WHERE id = ?', [...custom.fields.values, cardId]);
      }

      // Folder berkas awal (atau struktur folder template tim); bisa diganti
      // nama, ditambah, atau dihapus.
      final paths = (custom?.structure.folders.isNotEmpty ?? false) ? custom!.structure.folders : defaultFolders;
      final folderIds = <String, String>{};
      for (var i = 0; i < paths.length; i++) {
        final parts = paths[i].split('/').map((x) => x.trim()).where((x) => x.isNotEmpty).toList();
        if (parts.isEmpty || parts.length > 12) continue;
        String? parent;
        for (var depth = 0; depth < parts.length; depth++) {
          final key = parts.sublist(0, depth + 1).join('/');
          var id = folderIds[key];
          if (id == null) {
            id = await newId();
            folderIds[key] = id;
            await tx.execute('''
              INSERT INTO file_folders (id, card_id, team_id, parent_id, name, position, created_by, created_at, updated_at)
              VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
            ''', [id, cardId, teamId, parent, parts[depth], i, userId, now, now]);
          }
          parent = id;
        }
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
      throw ArgumentError('Lomba yang selesai wajib punya hasil');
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

  Future<void> rename(String cardId, String title) => updateFields(cardId, {'title': title.trim()});

  /// Apakah lomba ini punya pembimbing (untuk tombol "Minta review").
  Future<bool> hasAdvisor(String cardId) async =>
      (await db.getOptional(
        "SELECT 1 AS x FROM card_access WHERE card_id = ? AND role = 'pembimbing' LIMIT 1",
        [cardId],
      )) !=
      null;

  /// Pindah ke tempat sampah (khusus ketua; server memeriksa hal yang sama).
  /// Dihapus permanen otomatis setelah 30 hari.
  Future<void> moveToTrash(String cardId) => updateFields(cardId, {'deleted_at': nowIso()});

  Future<void> restoreFromTrash(String cardId) => updateFields(cardId, {'deleted_at': null});

  /// Hapus permanen (khusus ketua, hanya dari tempat sampah). Berkas unggahan
  /// dihapus dari Storage lebih dulu, jadi butuh internet.
  Future<void> deletePermanently(String cardId) async {
    final rows = await db.getAll(
      "SELECT storage_path FROM files WHERE card_id = ? AND kind = 'upload' AND storage_path IS NOT NULL",
      [cardId],
    );
    final paths = [for (final r in rows) r['storage_path'] as String];
    if (paths.isNotEmpty) await supabase.storage.from(fileBucket).remove(paths);
    await offlineFiles.removeForCard(cardId);
    await db.execute('DELETE FROM cards WHERE id = ?', [cardId]);
  }

  /// Lomba di tempat sampah milik satu tim.
  Stream<Rows> watchTrash(String teamId) => _watch('''
    SELECT id, title, kind, deleted_at FROM cards
    WHERE team_id = ? AND deleted_at IS NOT NULL
    ORDER BY deleted_at DESC
  ''', [teamId]);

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
    SELECT t.*, p.display_name AS assignee_name, s.title AS stage_title, s.due_at AS stage_due
    FROM tasks t
    LEFT JOIN profiles p ON p.id = t.assignee_id
    LEFT JOIN card_stages s ON s.id = t.stage_id
    WHERE t.card_id = ? AND t.deleted_at IS NULL
    ORDER BY t.done_at IS NOT NULL, t.due_at IS NULL, t.due_at, t.created_at
  ''', [cardId]);

  /// Orang yang bisa ditugaskan di card ini: anggota aktif tim + tamu card.
  /// Orang yang bisa ditugaskan, dengan jumlah tugas aktifnya (beban kerja).
  Stream<Rows> watchAssignable(String cardId, String teamId) => _watch('''
    SELECT m.user_id, p.display_name, 'anggota' AS kind, $_openTasks AS open_tasks
    FROM team_members m
    LEFT JOIN profiles p ON p.id = m.user_id
    WHERE m.team_id = ? AND m.status = 'aktif'
    UNION
    SELECT a.user_id, p.display_name, 'tamu' AS kind, $_openTasksGuest AS open_tasks
    FROM card_access a
    LEFT JOIN profiles p ON p.id = a.user_id
    WHERE a.card_id = ? AND a.role = 'tamu'
    ORDER BY display_name COLLATE NOCASE
  ''', [teamId, cardId]);

  static const _openTasks = '''(SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = m.user_id AND t.done_at IS NULL AND t.deleted_at IS NULL
        AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai')''';
  static const _openTasksGuest = '''(SELECT COUNT(*) FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = a.user_id AND t.done_at IS NULL AND t.deleted_at IS NULL
        AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai')''';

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

  /// Jadwal tahap: [start] null = satu tanggal saja.
  Future<void> setStageSchedule(String stageId, DateTime? start, DateTime? dueAt) => db.execute(
      'UPDATE card_stages SET starts_at = ?, due_at = ?, updated_at = ? WHERE id = ?',
      [start?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), nowIso(), stageId]);

  Future<void> addStage({
    required String cardId,
    required String teamId,
    required String title,
    DateTime? dueAt,
    DateTime? startsAt,
  }) async {
    final now = nowIso();
    await db.execute('''
      INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?,
              (SELECT COALESCE(MAX(position), -1) + 1 FROM card_stages WHERE card_id = ?), ?, ?)
    ''', [cardId, teamId, title.trim(), startsAt?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), cardId, now, now]);
  }

  Future<void> setStageGoal(String stageId, String? goal) => db.execute(
      'UPDATE card_stages SET goal = ?, updated_at = ? WHERE id = ?',
      [goal == null || goal.trim().isEmpty ? null : goal.trim(), nowIso(), stageId]);

  Future<void> setStageCriteria(String stageId, List<CriteriaRow> rows) => db.execute(
      'UPDATE card_stages SET criteria_table = ?, updated_at = ? WHERE id = ?', [encodeCriteria(rows), nowIso(), stageId]);

  /// Tahap aktif pilihan manual; null = kembali otomatis dari tanggal.
  Future<void> setCurrentStage(String cardId, String? stageId) => db.execute(
      'UPDATE cards SET current_stage_id = ?, updated_at = ? WHERE id = ?', [stageId, nowIso(), cardId]);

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
    DateTime? startsAt,
    String? description,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    final text = title.trim();
    await db.execute('''
      INSERT INTO tasks (id, card_id, team_id, category_id, stage_id, title, description, assignee_id, starts_at, due_at,
                         requires_attachment, created_by, updated_by, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?, ?, ?, ?)
    ''', [
      cardId, teamId, categoryId, stageId, text.length > 200 ? text.substring(0, 200) : text,
      description == null || description.trim().isEmpty ? null : description.trim(), assigneeId,
      startsAt?.toUtc().toIso8601String(), dueAt?.toUtc().toIso8601String(), userId, userId, now, now,
    ]);
  }

  Future<void> renameTask(String taskId, String title) => db.execute(
      'UPDATE tasks SET title = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [title.trim(), currentUserId, nowIso(), taskId]);

  Future<void> setCategory(String taskId, String? categoryId) => db.execute(
      'UPDATE tasks SET category_id = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [categoryId, currentUserId, nowIso(), taskId]);

  /// Minta (atau batalkan) review pembimbing untuk satu tugas.
  Future<void> setReviewRequested(String taskId, bool requested) => db.execute(
      'UPDATE tasks SET review_requested_at = ?, review_requested_by = ?, updated_by = ?, updated_at = ? WHERE id = ?',
      [requested ? nowIso() : null, requested ? currentUserId : null, currentUserId, nowIso(), taskId]);

  Future<void> renameStage(String stageId, String title) => db.execute(
      'UPDATE card_stages SET title = ?, updated_at = ? WHERE id = ?', [title.trim(), nowIso(), stageId]);

  /// Menghapus tahap. Tugas yang terhubung tetap ada, hanya lepas dari tahap itu.
  Future<void> deleteStage(String stageId) => db.writeTransaction((tx) async {
        await tx.execute('UPDATE tasks SET stage_id = NULL, updated_at = ? WHERE stage_id = ?', [nowIso(), stageId]);
        await tx.execute('DELETE FROM card_stages WHERE id = ?', [stageId]);
      });

  /// Menukar urutan tahap dengan tetangganya (delta -1 = naik, +1 = turun).
  Future<void> moveStage(String cardId, String stageId, int delta) =>
      _move('card_stages', cardId, stageId, delta);

  Future<void> addCategory({required String cardId, required String teamId, required String name}) {
    final now = nowIso();
    return db.execute('''
      INSERT INTO task_categories (id, card_id, team_id, name, position, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?,
              (SELECT COALESCE(MAX(position), -1) + 1 FROM task_categories WHERE card_id = ?), ?, ?)
    ''', [cardId, teamId, name.trim(), cardId, now, now]);
  }

  Future<void> renameCategory(String categoryId, String name) => db.execute(
      'UPDATE task_categories SET name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), categoryId]);

  /// Menghapus kategori. Tugasnya tetap ada, pindah ke "Tanpa kategori".
  Future<void> deleteCategory(String categoryId) => db.writeTransaction((tx) async {
        await tx.execute(
            'UPDATE tasks SET category_id = NULL, updated_at = ? WHERE category_id = ?', [nowIso(), categoryId]);
        await tx.execute('DELETE FROM task_categories WHERE id = ?', [categoryId]);
      });

  Future<void> moveCategory(String cardId, String categoryId, int delta) =>
      _move('task_categories', cardId, categoryId, delta);

  /// Urutan dirapikan ulang (0, 1, 2, ...) lalu baris ditukar dengan tetangganya.
  Future<void> _move(String table, String cardId, String id, int delta) => db.writeTransaction((tx) async {
        final rows = await tx.getAll('SELECT id FROM $table WHERE card_id = ? ORDER BY position, created_at', [cardId]);
        final ids = [for (final r in rows) r['id'] as String];
        final from = ids.indexOf(id);
        final to = from + delta;
        if (from < 0 || to < 0 || to >= ids.length) return;
        ids
          ..removeAt(from)
          ..insert(to, id);
        final now = nowIso();
        for (var i = 0; i < ids.length; i++) {
          await tx.execute('UPDATE $table SET position = ?, updated_at = ? WHERE id = ? AND position IS NOT ?',
              [i, now, ids[i], i]);
        }
      });

  /// Tugas yang dimintakan review di satu lomba, beserta masukan terbaru
  /// pembimbing yang ditulis setelah permintaan (jika sudah ada).
  Stream<Rows> watchReviews(String cardId) => _watch('''
    SELECT t.id, t.title, t.review_requested_at, rp.display_name AS requester_name,
           (SELECT n.body FROM notes n
             WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
               AND julianday(n.created_at) >= julianday(t.review_requested_at)
             ORDER BY n.created_at DESC LIMIT 1) AS feedback,
           (SELECT ap.display_name FROM notes n LEFT JOIN profiles ap ON ap.id = n.author_id
             WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
               AND julianday(n.created_at) >= julianday(t.review_requested_at)
             ORDER BY n.created_at DESC LIMIT 1) AS reviewer_name
    FROM tasks t
    LEFT JOIN profiles rp ON rp.id = t.review_requested_by
    WHERE t.card_id = ? AND t.deleted_at IS NULL AND t.review_requested_at IS NOT NULL
    ORDER BY feedback IS NOT NULL, t.review_requested_at DESC
  ''', [cardId]);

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
    String? taskId,
    List<String> mentions = const [],
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.execute('''
      INSERT INTO notes (id, card_id, team_id, task_id, kind, body, mentions, author_id, created_at, updated_at)
      VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''', [cardId, teamId, taskId, kind, body.trim(), mentions.isEmpty ? null : jsonEncode(mentions), userId, now, now]);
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
// Berkas: link atau unggahan ke Supabase Storage, bisa disimpan offline
// ---------------------------------------------------------------------------

/// Bucket privat di Supabase Storage (lihat migration storage).
const fileBucket = 'card-files';

/// Batas ukuran unggahan, sama dengan batas bucket di server.
const maxUploadBytes = 20 * 1024 * 1024;

class FileRepository {
  Stream<Rows> watchFiles(String cardId) => _watch('''
    SELECT f.*, o.local_path, p.display_name AS uploader_name
    FROM files f
    LEFT JOIN offline_files o ON o.id = f.id
    LEFT JOIN profiles p ON p.id = f.uploaded_by
    WHERE f.card_id = ? AND f.deleted_at IS NULL
    ORDER BY f.category, f.created_at DESC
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
    String? folderId,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    url = normalizeUrl(url);
    await db.writeTransaction((tx) async {
      await tx.execute('''
        INSERT INTO files (id, card_id, team_id, task_id, category, folder_id, title, kind, url, uploaded_by,
                           created_at, updated_at)
        VALUES (uuid(), ?, ?, ?, ?, ?, ?, 'link', ?, ?, ?, ?)
      ''', [cardId, teamId, taskId, category, folderId, title.trim(), url.trim(), userId, now, now]);
      await _completeRequirement(tx, taskId, userId, now);
    });
  }

  /// Mengunggah file ke Storage (wajib online), lalu mencatatnya di lomba.
  /// Jalur: `<team_id>/<card_id>/<id>-<nama>`, sesuai aturan bucket.
  Future<void> upload({
    required String cardId,
    required String teamId,
    required String title,
    required String fileName,
    required Uint8List bytes,
    String? mimeType,
    String category = 'lampiran',
    String? taskId,
    String? folderId,
    String? thumbData,
  }) async {
    if (bytes.length > maxUploadBytes) {
      throw StateError('File lebih dari 20 MB. Simpan di Google Drive lalu tempel link-nya.');
    }
    final userId = _requireUser();
    final id = (await db.get('SELECT uuid() AS id'))['id'] as String;
    final path = '$teamId/$cardId/$id-${_safeName(fileName)}';
    await supabase.storage.from(fileBucket).uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: mimeType, upsert: false),
        );
    final now = nowIso();
    await db.writeTransaction((tx) async {
      await tx.execute('''
        INSERT INTO files (id, card_id, team_id, task_id, category, folder_id, title, kind, storage_path, size_bytes,
                           mime_type, thumb_data, uploaded_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'upload', ?, ?, ?, ?, ?, ?, ?)
      ''', [id, cardId, teamId, taskId, category, folderId, title.trim(), path, bytes.length, mimeType, thumbData, userId, now, now]);
      await _completeRequirement(tx, taskId, userId, now);
    });
  }

  Future<void> _completeRequirement(dynamic tx, String? taskId, String userId, String now) async {
    if (taskId == null) return;
    await tx.execute('''
      UPDATE tasks SET done_at = ?, done_by = ?, updated_at = ?
      WHERE id = ? AND requires_attachment = 1 AND done_at IS NULL
    ''', [now, userId, now, taskId]);
  }

  /// Isi berkas unggahan, untuk pratinjau di dalam app.
  Future<Uint8List> download(String storagePath) => supabase.storage.from(fileBucket).download(storagePath);

  Future<void> rename(String fileId, String title) => db.execute(
      'UPDATE files SET title = ?, updated_at = ? WHERE id = ?', [title.trim(), nowIso(), fileId]);

  /// Link sementara (10 menit) untuk membuka berkas unggahan lewat browser.
  Future<String> signedUrl(String storagePath) =>
      supabase.storage.from(fileBucket).createSignedUrl(storagePath, 600);

  /// Menghapus berkas dari lomba. Berkas unggahan juga dihapus dari Storage
  /// bila sedang online (kalau gagal, cukup barisnya yang hilang dari app).
  Future<void> delete(Map<String, dynamic> file) async {
    final id = file['id'] as String;
    final path = file['storage_path'] as String?;
    if (file['kind'] == 'upload' && path != null) {
      try {
        await supabase.storage.from(fileBucket).remove([path]);
      } catch (_) {
        // Offline atau sudah terhapus: lanjutkan.
      }
    }
    await offlineFiles.remove(id);
    await db.execute('UPDATE files SET deleted_at = ?, updated_at = ? WHERE id = ?', [nowIso(), nowIso(), id]);
  }

  String _safeName(String name) {
    final cleaned = name.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
    final trimmed = cleaned.length > 80 ? cleaned.substring(cleaned.length - 80) : cleaned;
    return trimmed.isEmpty ? 'berkas' : trimmed;
  }
}

/// Salinan berkas di HP untuk dibuka tanpa sinyal. Dibersihkan saat lombanya
/// diarsipkan, dihapus, atau berkasnya dihapus.
class OfflineFiles {
  Future<Directory> _dir() async {
    final base = await getApplicationSupportDirectory();
    final dir = Directory(p.join(base.path, 'berkas'));
    if (!dir.existsSync()) await dir.create(recursive: true);
    return dir;
  }

  /// Mengunduh berkas unggahan ke HP (wajib online). Mengembalikan jalurnya.
  Future<String> save(Map<String, dynamic> file) async {
    final id = file['id'] as String;
    final storagePath = file['storage_path'] as String?;
    if (storagePath == null) throw StateError('Hanya berkas unggahan yang bisa disimpan offline.');
    final bytes = await supabase.storage.from(fileBucket).download(storagePath);
    final dir = await _dir();
    final name = storagePath.split('/').last;
    final target = File(p.join(dir.path, name));
    await target.writeAsBytes(bytes, flush: true);
    await db.execute('''
      INSERT OR REPLACE INTO offline_files (id, card_id, local_path, size_bytes, saved_at)
      VALUES (?, ?, ?, ?, ?)
    ''', [id, file['card_id'], target.path, bytes.length, nowIso()]);
    return target.path;
  }

  Future<void> remove(String fileId) async {
    final row = await db.getOptional('SELECT local_path FROM offline_files WHERE id = ?', [fileId]);
    final path = row?['local_path'] as String?;
    if (path != null) {
      final f = File(path);
      if (f.existsSync()) await f.delete();
    }
    await db.execute('DELETE FROM offline_files WHERE id = ?', [fileId]);
  }

  Future<void> removeForCard(String cardId) async {
    final rows = await db.getAll('SELECT id FROM offline_files WHERE card_id = ?', [cardId]);
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Membersihkan salinan milik lomba yang diarsipkan/dihapus atau berkas yang
  /// sudah dihapus. Dipanggil saat app dibuka dan setelah lomba diarsipkan.
  Future<void> cleanUp() async {
    final rows = await db.getAll('''
      SELECT o.id FROM offline_files o
      LEFT JOIN files f ON f.id = o.id
      LEFT JOIN cards c ON c.id = o.card_id
      WHERE f.id IS NULL OR f.deleted_at IS NOT NULL OR c.id IS NULL
         OR c.archived_at IS NOT NULL OR c.deleted_at IS NOT NULL
    ''');
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Menghapus semua salinan offline di HP ini (berkas aslinya tetap di server).
  Future<void> removeAll() async {
    final rows = await db.getAll('SELECT id FROM offline_files');
    for (final r in rows) {
      await remove(r['id'] as String);
    }
  }

  /// Total ukuran salinan offline (untuk layar Akun).
  Stream<int> watchTotalBytes() => _watch('SELECT COALESCE(SUM(size_bytes), 0) AS n FROM offline_files')
      .map((rows) => rows.isEmpty ? 0 : (rows.first['n'] as num? ?? 0).toInt());
}

// ---------------------------------------------------------------------------
// Ajakan ketemu: polling waktu per lomba (khusus anggota tim)
// ---------------------------------------------------------------------------

class PollRepository {
  Stream<Rows> watchPolls(String cardId) => _watch('''
    SELECT q.*, p.display_name AS creator_name,
           (SELECT o.starts_at FROM meeting_poll_options o WHERE o.id = q.decided_option_id) AS decided_at
    FROM meeting_polls q
    LEFT JOIN profiles p ON p.id = q.created_by
    WHERE q.card_id = ?
    ORDER BY q.decided_option_id IS NOT NULL, q.created_at DESC
  ''', [cardId]);

  /// Pilihan waktu satu polling, dengan jumlah suara, pemilih, dan suaraku.
  Stream<Rows> watchOptions(String pollId) => _watch('''
    SELECT o.id, o.starts_at,
           (SELECT COUNT(*) FROM meeting_poll_votes v WHERE v.option_id = o.id) AS votes,
           (SELECT group_concat(COALESCE(p.display_name, '?'), ', ')
              FROM meeting_poll_votes v LEFT JOIN profiles p ON p.id = v.user_id
             WHERE v.option_id = o.id) AS voters,
           EXISTS (SELECT 1 FROM meeting_poll_votes v WHERE v.option_id = o.id AND v.user_id = ?) AS mine
    FROM meeting_poll_options o
    WHERE o.poll_id = ?
    ORDER BY o.starts_at
  ''', [currentUserId, pollId]);

  Future<void> create({
    required String cardId,
    required String teamId,
    required String title,
    required List<DateTime> options,
  }) async {
    final userId = _requireUser();
    final now = nowIso();
    await db.writeTransaction((tx) async {
      final pollId = (await tx.get('SELECT uuid() AS id'))['id'] as String;
      await tx.execute('''
        INSERT INTO meeting_polls (id, team_id, card_id, title, created_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?)
      ''', [pollId, teamId, cardId, title.trim(), userId, now, now]);
      for (final start in options) {
        await tx.execute('''
          INSERT INTO meeting_poll_options (id, poll_id, team_id, starts_at, created_at)
          VALUES (uuid(), ?, ?, ?, ?)
        ''', [pollId, teamId, start.toUtc().toIso8601String(), now]);
      }
    });
  }

  Future<void> toggleVote({required String pollId, required String optionId, required String teamId}) async {
    final userId = _requireUser();
    final existing =
        await db.getOptional('SELECT id FROM meeting_poll_votes WHERE option_id = ? AND user_id = ?', [optionId, userId]);
    if (existing != null) {
      await db.execute('DELETE FROM meeting_poll_votes WHERE id = ?', [existing['id']]);
    } else {
      await db.execute('''
        INSERT INTO meeting_poll_votes (id, poll_id, option_id, team_id, user_id, created_at)
        VALUES (uuid(), ?, ?, ?, ?, ?)
      ''', [pollId, optionId, teamId, userId, nowIso()]);
    }
  }

  Future<void> decide(String pollId, String? optionId) => db.execute(
      'UPDATE meeting_polls SET decided_option_id = ?, updated_at = ? WHERE id = ?', [optionId, nowIso(), pollId]);

  Future<void> delete(String pollId) => db.writeTransaction((tx) async {
        await tx.execute('DELETE FROM meeting_poll_votes WHERE poll_id = ?', [pollId]);
        await tx.execute('DELETE FROM meeting_poll_options WHERE poll_id = ?', [pollId]);
        await tx.execute('DELETE FROM meeting_polls WHERE id = ?', [pollId]);
      });
}

// ---------------------------------------------------------------------------
// Akun: profil, tim, prestasi, dan pengaturan di HP ini
// ---------------------------------------------------------------------------

class AccountRepository {
  Future<void> rename(String name) {
    final userId = _requireUser();
    return db.execute('UPDATE profiles SET display_name = ?, updated_at = ? WHERE id = ?', [name.trim(), nowIso(), userId]);
  }

  /// Foto profil: [photo] = JPEG base64 dari galeri, [preset] = "semi:lime"
  /// (karakter) atau "inisial:nama". Keduanya null = foto akun Google (jika ada).
  Future<void> setAvatar({String? photo, String? preset}) {
    final userId = _requireUser();
    return db.execute('UPDATE profiles SET avatar_data = ?, avatar_preset = ?, updated_at = ? WHERE id = ?',
        [photo, preset, nowIso(), userId]);
  }

  /// Semua profil yang tersinkron (aku, rekan setim, tamu) untuk foto profil.
  Stream<Rows> watchAvatars() =>
      _watch('SELECT id, display_name, avatar_url, avatar_data, avatar_preset FROM profiles');

  Stream<Rows> watchMyProfile() => _watch(
      'SELECT id, display_name, avatar_url, avatar_data, avatar_preset FROM profiles WHERE id = ?', [currentUserId]);

  /// Lomba juara dan finalis dari semua timku.
  Stream<Rows> watchAchievements() => _watch('''
    SELECT c.id, c.title, c.result, c.result_rank, t.name AS team_name
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
    LEFT JOIN teams t ON t.id = c.team_id
    WHERE c.deleted_at IS NULL AND c.result IN ('juara', 'finalis')
    ORDER BY c.updated_at DESC
  ''', [currentUserId]);

  Stream<String?> watchSetting(String key) => _watch('SELECT value FROM app_settings WHERE id = ?', [key])
      .map((rows) => rows.isEmpty ? null : rows.first['value'] as String?);

  Future<String?> getSetting(String key) async =>
      (await db.getOptional('SELECT value FROM app_settings WHERE id = ?', [key]))?['value'] as String?;

  Future<void> setSetting(String key, String? value) => value == null
      ? db.execute('DELETE FROM app_settings WHERE id = ?', [key])
      : db.execute('INSERT OR REPLACE INTO app_settings (id, value) VALUES (?, ?)', [key, value]);
}

// ---------------------------------------------------------------------------
// Beranda "Hari ini" (lintas tim dan card)
// ---------------------------------------------------------------------------

class TodayRepository {
  /// Tugas terbuka milikku dari semua card aktif.
  Stream<Rows> watchMyOpenTasks() => _watch('''
    SELECT t.id, t.title, t.due_at, t.card_id, t.team_id, t.requires_attachment, t.stage_id,
           c.title AS card_title, tm.name AS team_name, s.title AS stage_title, s.due_at AS stage_due
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    LEFT JOIN teams tm ON tm.id = c.team_id
    LEFT JOIN card_stages s ON s.id = t.stage_id
    WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
      AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ORDER BY t.due_at IS NULL, t.due_at, t.created_at
  ''', [currentUserId]);

  /// Semua tahapan lomba berjalan di timku (untuk kartu "Tahap sekarang"),
  /// lengkap dengan jumlah tugas per tahap. Tahap aktif dipilih di Dart.
  Stream<Rows> watchStageNow() => _watch('''
    SELECT c.id AS card_id, c.title AS card_title, c.kind, c.logo_data, c.current_stage_id, c.team_id,
           s.id, s.title, s.starts_at, s.due_at, s.position, s.outcome, s.goal,
           (SELECT COUNT(*) FROM tasks t WHERE t.stage_id = s.id AND t.deleted_at IS NULL) AS total,
           (SELECT COUNT(*) FROM tasks t WHERE t.stage_id = s.id AND t.deleted_at IS NULL
              AND t.done_at IS NOT NULL) AS done
    FROM cards c
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
    JOIN card_stages s ON s.card_id = c.id
    WHERE c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
    ORDER BY c.updated_at DESC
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

  /// Untuk pembimbing: tugas yang diminta direview dan belum diberi masukan
  /// sejak permintaan itu.
  Stream<Rows> watchReviewQueue() => _watch('''
    SELECT t.id, t.title, t.card_id, c.title AS card_title, t.review_requested_at,
           rp.display_name AS requester_name
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    JOIN card_access a ON a.card_id = t.card_id AND a.user_id = ? AND a.role = 'pembimbing'
    LEFT JOIN profiles rp ON rp.id = t.review_requested_by
    WHERE t.deleted_at IS NULL AND t.review_requested_at IS NOT NULL
      AND c.deleted_at IS NULL AND c.archived_at IS NULL
      AND NOT EXISTS (
        SELECT 1 FROM notes n
        WHERE n.task_id = t.id AND n.kind = 'masukan' AND n.deleted_at IS NULL
          AND julianday(n.created_at) >= julianday(t.review_requested_at))
    ORDER BY t.review_requested_at
  ''', [currentUserId]);

  Stream<Rows> watchPinnedCards() => _watch(
      _cardSummarySql(
          'c.archived_at IS NULL AND EXISTS (SELECT 1 FROM card_pins q WHERE q.card_id = c.id AND q.user_id = ?1)'),
      [currentUserId]);

  /// Jumlah lomba yang masih berjalan (belum selesai, tidak diarsipkan).
  Stream<int> watchActiveCount() => _watch(
        "SELECT COUNT(*) AS n FROM cards WHERE deleted_at IS NULL AND archived_at IS NULL AND status != 'selesai'",
      ).map((rows) => rows.isEmpty ? 0 : (rows.first['n'] as num? ?? 0).toInt());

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

/// Folder awal setiap lomba baru.
const defaultFolders = ['Administrasi', 'Referensi', 'Data primer', 'Data sekunder', 'Deliverable', 'Dokumentasi'];

final teamRepo = TeamRepository();
final cardRepo = CardRepository();
final taskRepo = TaskRepository();
final noteRepo = NoteRepository();
final fileRepo = FileRepository();
final offlineFiles = OfflineFiles();
final pollRepo = PollRepository();
final accountRepo = AccountRepository();
final todayRepo = TodayRepository();
final rejectedRepo = RejectedChangesRepository();
final shareTargetRepo = ShareTargetRepository();
```

### `lib/services/device_status.dart`
```dart
import 'package:flutter/services.dart';

/// Membaca setelan HP lewat kode native (channel "hihu/sistem" di MainActivity).
const _channel = MethodChannel('hihu/sistem');

/// true = app dikecualikan dari penghemat baterai, jadi pengingat tidak ditunda.
/// null = tidak bisa dibaca di HP ini.
Future<bool?> batteryUnrestricted() async {
  try {
    return await _channel.invokeMethod<bool>('baterai');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}
```

### `lib/services/links.dart`
```dart
import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../update/update_check.dart';
import 'app_events.dart';

/// Link undangan.
///
/// Link yang dibagikan berbentuk halaman GitHub Pages
///   https://<pemilik>.github.io/<repo>/gabung/?k=<kode atau token>
/// (dari docs/gabung/index.html). Halaman itu membuka app lewat
///   hihulomba://gabung?k=<kode>
/// dan tetap menampilkan kodenya untuk diketik manual. GitHub Pages perlu
/// dinyalakan sekali (lihat README); tanpanya, kode tetap bisa diketik.

/// Alamat halaman undangan, atau null jika repo tidak diketahui saat build.
String? inviteLink(String codeOrToken) {
  final parts = githubRepo.split('/');
  if (parts.length != 2 || parts.any((s) => s.isEmpty)) return null;
  return Uri.https('${parts[0].toLowerCase()}.github.io', '/${parts[1]}/gabung/', {'k': codeOrToken}).toString();
}

/// Halaman kebijakan privasi di GitHub Pages (docs/privasi/index.html).
String? privacyLink() {
  final parts = githubRepo.split('/');
  if (parts.length != 2 || parts.any((s) => s.isEmpty)) return null;
  return Uri.https('${parts[0].toLowerCase()}.github.io', '/${parts[1]}/privasi/').toString();
}

/// Teks siap kirim ke grup WA: link (jika ada) + kode untuk diketik manual.
String inviteMessage({required String what, required String codeOrToken}) {
  final link = inviteLink(codeOrToken);
  return [
    'Gabung $what di Hihu Lomba.',
    if (link != null) 'Buka: $link',
    'Atau di app: tombol + > Gabung, lalu masukkan $codeOrToken',
  ].join('\n');
}

/// Membuka WhatsApp (atau pilihan app) dengan teks undangan.
Future<bool> shareToWhatsApp(String text) =>
    launchUrl(Uri.https('wa.me', '/', {'text': text}), mode: LaunchMode.externalApplication);

StreamSubscription<Uri>? _links;

/// Mendengarkan link `hihulomba://gabung?k=...` (termasuk link yang membuka
/// app). Kodenya diteruskan ke [pendingJoinCode] untuk dikonfirmasi pengguna.
/// Link `hihulomba://lomba?id=...` dari widget membuka lomba itu.
void startLinkListener() {
  if (_links != null) return;
  try {
    _links = AppLinks().uriLinkStream.listen(
      (uri) {
        final code = uri.queryParameters['k'];
        if (uri.scheme == 'hihulomba' && uri.host == 'gabung' && code != null && code.trim().isNotEmpty) {
          pendingJoinCode.value = code.trim();
        }
        // Dari widget layar utama: hihulomba://lomba?id=CARD&tugas=TASK (hanya dari app sendiri).
        final cardId = uri.queryParameters['id'];
        if (uri.scheme == 'hihulomba' && uri.host == 'lomba' && cardId != null && cardId.isNotEmpty) {
          final task = uri.queryParameters['tugas'];
          pendingOpenCard.value = OpenTarget(cardId, taskId: task == null || task.isEmpty ? null : task).encode();
        }
      },
      onError: (Object e) => debugPrint('Link undangan gagal dibaca: $e'),
    );
  } catch (e) {
    debugPrint('Link undangan tidak aktif: $e');
  }
}
```

### `lib/services/photo_picker.dart`
```dart
import 'dart:io';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/services.dart';

/// Memilih foto lewat kode native (tool/android/kotlin/Foto.kt).
///
/// [PhotoSource.galeri] membuka Photo Picker bawaan Android (Android 13+,
/// tanpa izin); [PhotoSource.appLain] membuka daftar app seperti Google
/// Photos, Galeri, atau Files.
const _channel = MethodChannel('hihu/foto');

enum PhotoSource { galeri, appLain }

class PickedPhoto {
  const PickedPhoto(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Daftar kosong berarti dibatalkan.
Future<List<PickedPhoto>> pickPhotos({PhotoSource source = PhotoSource.galeri, int max = 20}) async {
  try {
    final raw = await _channel.invokeListMethod<Object?>(
      source == PhotoSource.galeri ? 'galeri' : 'appLain',
      {'maks': max},
    );
    final out = <PickedPhoto>[];
    for (final item in raw ?? const <Object?>[]) {
      if (item is! Map) continue;
      final path = item['path'];
      if (path is! String) continue;
      final file = File(path);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      try {
        file.deleteSync();
      } catch (_) {}
      if (bytes.isEmpty) continue;
      final name = item['nama'];
      out.add(PickedPhoto(name is String && name.isNotEmpty ? name : 'foto.jpg', bytes));
    }
    return out;
  } on PlatformException catch (e) {
    throw StateError(e.message ?? 'Foto tidak bisa dipilih');
  } on MissingPluginException {
    // Versi app tanpa kode native ini: pakai pemilih file biasa.
    final files = await fs.openFiles(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Foto', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'], mimeTypes: ['image/*']),
    ]);
    return [for (final f in files) PickedPhoto(f.name, await f.readAsBytes())];
  }
}
```

### `lib/services/push.dart`
```dart
import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../app_config.dart';
import '../data/backend.dart';
import 'app_events.dart';
import 'reminders.dart';

/// Notifikasi push lewat Firebase Cloud Messaging.
///
/// Aktif hanya jika Variables FIREBASE_* diisi saat build (lihat README).
/// Tanpa itu, fungsi di sini diam-diam tidak melakukan apa-apa.
///
/// Alur: token perangkat disimpan di tabel device_tokens. Setelah perubahan
/// terkirim ke server (lihat SupabaseConnector), app memanggil Edge Function
/// "kirim-notifikasi" untuk kejadian: ditugaskan, masukan pada tugas, dan
/// permintaan review. Function itu yang mengirim push ke HP penerima.

bool _started = false;
StreamSubscription<String>? _tokenSub;
String? _token;

/// Untuk layar Cek notifikasi: token sudah tersimpan di server, dan error terakhir.
bool pushTokenSaved = false;
String? lastPushError;

bool get pushAvailable => AppConfig.pushConfigured;

/// Push sudah tersambung di HP ini (izin diberikan dan token tersimpan).
bool get pushActive => _started;

Future<void> startPush() async {
  if (!pushAvailable || _started) return;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: AppConfig.firebaseApiKey,
          appId: AppConfig.firebaseAppId,
          messagingSenderId: AppConfig.firebaseSenderId,
          projectId: AppConfig.firebaseProjectId,
        ),
      );
    }
    final messaging = FirebaseMessaging.instance;
    // Izin notifikasi diminta sekali lewat dialog penjelasan (reminder_prompt.dart),
    // bukan di sini, supaya dialog sistem tidak muncul tanpa alasan saat app dibuka.
    _started = true;

    final token = await messaging.getToken();
    if (token != null) await _saveToken(token);
    _tokenSub = messaging.onTokenRefresh.listen(_saveToken);

    // Saat app terbuka, push tidak tampil otomatis; tampilkan sebagai notifikasi lokal.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      unawaited(showActivityNotification(
        title: n.title ?? 'Hihu Lomba',
        body: n.body ?? '',
        target: _target(message),
        kind: message.data['jenis'] as String?,
      ));
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_open);
    final initial = await messaging.getInitialMessage();
    if (initial != null) _open(initial);
  } catch (e) {
    lastPushError = '$e';
    debugPrint('Push tidak aktif: $e');
  }
}

/// Push membawa card_id, dan task_id/note_id kalau ada, supaya notifikasi
/// membuka tugas atau catatan yang dimaksud, bukan hanya lombanya.
OpenTarget? _target(RemoteMessage message) {
  final cardId = message.data['card_id'] as String?;
  if (cardId == null || cardId.isEmpty) return null;
  final task = message.data['task_id'] as String?;
  final note = message.data['note_id'] as String?;
  return OpenTarget(cardId, taskId: task == null || task.isEmpty ? null : task, noteId: note == null || note.isEmpty ? null : note);
}

void _open(RemoteMessage message) {
  final target = _target(message);
  if (target != null) pendingOpenCard.value = target.encode();
}

Future<void> _saveToken(String token) async {
  _token = token;
  final userId = currentUserId;
  if (userId == null) return;
  try {
    await supabase.rpc('register_device_token', params: {'p_token': token, 'p_platform': 'android'});
    pushTokenSaved = true;
  } catch (e) {
    lastPushError = '$e';
    debugPrint('Token push belum tersimpan (dicoba lagi saat app dibuka): $e');
  }
}

/// Saat logout: HP ini tidak lagi menerima push untuk akun itu.
Future<void> stopPush() async {
  if (!_started) return;
  final token = _token;
  try {
    if (token != null) await supabase.from('device_tokens').delete().eq('token', token);
    await FirebaseMessaging.instance.deleteToken();
  } catch (e) {
    debugPrint('Gagal melepas token push: $e');
  }
  await _tokenSub?.cancel();
  _tokenSub = null;
  _token = null;
  _started = false;
  pushTokenSaved = false;
}

/// Meminta server mengirim push ke HP ini sendiri. Mengembalikan pesan untuk pengguna.
Future<String> sendTestPush() async {
  if (!pushAvailable) return 'Push belum diatur di build ini.';
  if (!_started) await startPush();
  if (!_started) return 'Push belum tersambung di HP ini. Coba lagi saat online.';
  final token = _token;
  if (!pushTokenSaved && token != null) await _saveToken(token);
  try {
    final res = await supabase.functions.invoke('kirim-notifikasi', body: {
      'events': [
        {'type': 'tes'},
      ],
    });
    final data = res.data;
    final sent = data is Map ? data['sent'] : null;
    if (sent is num && sent > 0) return 'Push tes dikirim. Notifikasinya muncul dalam beberapa detik.';
    final reason = data is Map ? data['reason'] : null;
    return reason is String ? 'Push tidak terkirim: $reason.' : 'Push tidak terkirim. Coba lagi sebentar lagi.';
  } catch (e) {
    lastPushError = '$e';
    return 'Server belum bisa dihubungi. Pastikan sedang online, lalu coba lagi.';
  }
}

/// Meminta server mengirim push untuk kejadian yang baru terkirim.
/// Tidak pernah menggagalkan sinkron: error hanya dicatat.
void notifyEvents(List<Map<String, String>> events) {
  if (!pushAvailable || events.isEmpty) return;
  unawaited(() async {
    try {
      await supabase.functions.invoke('kirim-notifikasi', body: {'events': events});
    } catch (e) {
      debugPrint('Push tidak terkirim: $e');
    }
  }());
}
```

### `lib/services/widget_sync.dart`
```dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backend.dart';
import '../domain/labels.dart';

/// Widget layar utama "Tugasku" (kode Android-nya di tool/android, dipasang
/// oleh tool/patch_android.py). App menulis data ke files/widget_tugas.json
/// lalu meminta widget menggambar ulang lewat channel. Label hari ("Besok",
/// "Lewat 2 hari") dihitung widget sendiri dari waktu tenggat, jadi tetap
/// benar setelah tengah malam walau app belum dibuka.
const _channel = MethodChannel('hihu/widget');
const _fileName = 'widget_tugas.json';

Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, _fileName));

int? _ms(Object? iso) => parseTime(iso)?.millisecondsSinceEpoch;

Future<void> updateHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final userId = currentUserId;
    final now = DateTime.now();
    // Awal hari ini menurut jam HP (bukan UTC), untuk "lewat tenggat".
    final todayStart = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final List<Map<String, dynamic>> rows = userId == null
        ? const <Map<String, dynamic>>[]
        : await db.getAll('''
            SELECT t.id, t.title, t.due_at, t.card_id, c.title AS card_title
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
            ORDER BY t.due_at IS NULL, julianday(t.due_at), t.created_at
            LIMIT 3
          ''', [userId]);
    final counts = userId == null
        ? const <String, dynamic>{}
        : await db.get('''
            SELECT COUNT(*) AS n,
                   SUM(CASE WHEN t.due_at IS NOT NULL AND julianday(t.due_at) < julianday(?) THEN 1 ELSE 0 END) AS late
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
          ''', [todayStart, userId]);
    // Tahap terdekat yang belum lewat, dari lomba berjalan di tim-timku.
    final stage = userId == null
        ? null
        : (await db.getAll('''
            SELECT s.title, s.due_at, s.card_id, c.title AS card_title
            FROM card_stages s
            JOIN cards c ON c.id = s.card_id
            JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
            WHERE s.due_at IS NOT NULL AND julianday(s.due_at) >= julianday(?)
              AND s.outcome IS NULL AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
            ORDER BY julianday(s.due_at)
            LIMIT 1
          ''', [userId, todayStart]))
            .firstOrNull;
    final total = ((counts['n'] as num?) ?? 0).toInt();
    final late = ((counts['late'] as num?) ?? 0).toInt();
    final data = {
      'judul': total == 0 ? 'Tugasku' : 'Tugasku · $total',
      'terlambat': late,
      'kosong': userId == null ? 'Masuk ke Hihu Lomba dulu' : 'Tidak ada tugas untukmu.',
      if (stage != null)
        'tahap': {
          'judul': stage['title'] ?? '',
          'lomba': stage['card_title'] ?? '',
          'tenggat': _ms(stage['due_at']),
          'lombaId': stage['card_id'],
        },
      'tugas': [
        for (final r in rows)
          {
            'judul': r['title'] ?? '',
            'lomba': r['card_title'] ?? '',
            'tenggat': _ms(r['due_at']),
            'lombaId': r['card_id'],
            'id': r['id'],
          },
      ],
    };
    await (await _file()).writeAsString(jsonEncode(data), flush: true);
    await _channel.invokeMethod<void>('refresh');
  } on MissingPluginException {
    // Build tanpa kode widget (mis. dijalankan di luar CI).
  } catch (e) {
    debugPrint('Widget tidak diperbarui: $e');
  }
}

/// Saat logout: widget tidak lagi menampilkan tugas akun sebelumnya.
Future<void> clearHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final f = await _file();
    if (f.existsSync()) await f.delete();
    await _channel.invokeMethod<void>('refresh');
  } catch (_) {}
}
```

### `lib/ui/account_screen.dart`
```dart
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../services/push.dart';
import '../services/links.dart';
import '../services/pdf_export.dart';
import '../services/reminders.dart';
import '../services/upload_queue.dart';
import '../update/update_check.dart';
import 'battery_guide.dart';
import 'export_pdf.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'lomba_files.dart';
import 'notif_check.dart';
import 'mascot.dart';
import 'personalize.dart';
import 'recap.dart';
import 'sync_sheet.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'tutorial.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kunci pengaturan tampilan: 'sistem' (bawaan), 'terang', atau 'gelap'.
const settingTheme = 'tema';

ThemeMode themeModeOf(String? value) => switch (value) {
      'terang' => ThemeMode.light,
      'gelap' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

/// Layar Akun: profil, tim, prestasi, pengaturan di HP ini, dan keluar.
/// Pengaturan dikelompokkan per topik (Law of Common Region) dan setiap
/// pilihan langsung tersimpan tanpa tombol Simpan.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.onUpdate});

  /// Dipanggil saat cek pembaruan menemukan versi baru.
  final ValueChanged<AvailableUpdate>? onUpdate;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> with WidgetsBindingObserver {
  bool? _notifAllowed;
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari Pengaturan HP: status izin mungkin berubah.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final allowed = await notificationsAllowed();
    if (mounted) setState(() => _notifAllowed = allowed);
  }

  Future<void> _rename(String? current) async {
    final name = await askText(
      context,
      title: 'Nama tampilan',
      message: 'Nama ini dilihat anggota tim, pembimbing, dan tamu.',
      initial: current,
      capitalization: TextCapitalization.words,
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    await runAction(context, () => accountRepo.rename(name), success: 'Nama diganti');
  }

  Future<void> _setReminder(String key, String value) async {
    await accountRepo.setSetting(key, value);
    await rescheduleReminders();
  }

  Future<void> _askPermission() async {
    final granted = await requestNotificationPermission();
    if (!granted) await openNotificationSettings();
    await _refreshPermission();
    await rescheduleReminders();
  }

  Future<void> _pickHour(int current) async {
    final picked = await showOptionsSheet<int>(
      context,
      title: 'Jam pengingat',
      message: 'Pengingat dikirim pada jam ini, H-sekian dan di hari deadline.',
      options: [
        for (final h in const [6, 7, 9, 12, 16, 19, 21])
          SheetOption(h, _hourLabel(h), Icons.schedule_rounded, tone: h == current ? Tone.lime : Tone.neutral),
      ],
    );
    if (picked != null) await _setReminder(settingReminderHour, '$picked');
  }

  Future<void> _pickSummary(String? current) async {
    final picked = await showOptionsSheet<String>(
      context,
      title: 'Ringkasan pagi',
      message: 'Satu notifikasi tenang berisi tenggat hari itu, tugas yang lewat, dan tahap yang dekat. '
          'Hari tanpa apa-apa tidak dikirim.',
      options: [
        for (final h in const ['5', '6', '7', '8'])
          SheetOption(h, 'Jam ${_hourLabel(int.parse(h))}', Icons.wb_sunny_rounded,
              tone: (current ?? '6') == h ? Tone.lime : Tone.neutral),
        SheetOption('mati', 'Matikan ringkasan', Icons.notifications_off_rounded, tone: current == 'mati' ? Tone.lime : Tone.neutral),
      ],
    );
    if (picked != null) await _setReminder(settingMorningSummary, picked);
  }

  Future<void> _checkUpdate() async {
    if (githubRepo.isEmpty || appBuild == 0) {
      showMessage(context, 'Cek pembaruan hanya ada di APK dari GitHub Releases.');
      return;
    }
    setState(() => _checkingUpdate = true);
    final update = await checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    if (update == null) {
      showMessage(context, 'Sudah versi terbaru (build $appBuild).');
      return;
    }
    if (widget.onUpdate != null) {
      widget.onUpdate!(update);
    } else {
      await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    }
  }

  /// Laporan masalah lewat WA, email, atau app lain (lewat menu bagikan HP),
  /// lengkap dengan info diagnosa. Tidak perlu akun GitHub.
  Future<void> _report() async {
    final what = await askText(
      context,
      title: 'Laporkan masalah',
      message: 'Ceritakan apa yang terjadi dan langkah sebelum masalah muncul. Info diagnosa ditambahkan otomatis.',
      hint: 'Mis. RAB tidak tersimpan setelah menekan Simpan',
      maxLines: 5,
      confirm: 'Lanjut kirim',
    );
    if (what == null || !mounted) return;
    final status = db.currentStatus;
    final pending = await pendingUploadCount();
    final text = [
      'Laporan masalah Hihu Lomba',
      what.trim(),
      '',
      '--- Info diagnosa ---',
      'Build: $appBuild',
      'Sinkron: ${status.connected ? 'tersambung' : 'tidak tersambung'}${status.anyError == null ? '' : ' (error: ${status.anyError})'}',
      'Perubahan belum terkirim: $pending',
      'Antrean unggah: ${uploadQueue.jobs.value.length}',
      if (lastUiError != null) 'Error tampilan terakhir: $lastUiError',
    ].join('\n');
    await SharePlus.instance.share(ShareParams(text: text, subject: 'Laporan masalah Hihu Lomba'));
  }

  Future<void> _portfolio() async {
    final name = await todayRepo.watchMyName().first;
    final rows = await reportRepo.portfolio();
    if (!mounted) return;
    if (rows.isEmpty) {
      showMessage(context, 'Belum ada lomba yang selesai. Tandai hasil lomba dulu di halaman lombanya.');
      return;
    }
    File? file;
    final ok = await runAction(context, () async => file = await buildPortfolioPdf(name: name ?? 'Saya', rows: rows));
    if (ok && file != null && mounted) await showPdfReady(context, file!);
  }

  Future<void> _privacy() async {
    final link = privacyLink();
    if (link == null) {
      showMessage(context, 'Halaman privasi belum tersedia di build ini');
      return;
    }
    final ok = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka halaman privasi');
  }

  Future<void> _clearOffline() async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus semua salinan offline?',
      message: 'Berkas aslinya tetap aman di server. Kamu perlu internet untuk membukanya lagi.',
      confirm: 'Hapus salinan',
    );
    if (ok && mounted) await runAction(context, offlineFiles.removeAll, success: 'Salinan offline dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final email = supabase.auth.currentUser?.email ?? '';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 48),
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
            Text('Profil & pengaturan', style: context.tt.displayLarge),
            const SizedBox(height: 16),

            // Profil
            Live<Rows>(
              stream: accountRepo.watchMyProfile,
              builder: (context, rows) {
                final profile = rows.isEmpty ? <String, dynamic>{'id': currentUserId} : rows.first;
                final name = profile['display_name'] as String?;
                return FlatCard(
                color: hc.anchor,
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  Pressable(
                    onTap: () => changeAvatarFlow(context, profile),
                    semanticLabel: 'Ganti foto profil',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Avatar(name ?? email, userId: currentUserId, size: 64),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: Brand.lime, shape: BoxShape.circle, border: Border.all(color: hc.anchor, width: 2)),
                          child: const Icon(Icons.photo_camera_rounded, size: 14, color: Brand.ink),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        name ?? 'Tanpa nama',
                        style: context.tt.titleLarge?.copyWith(color: hc.onAnchor),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(email, style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                    ]),
                  ),
                  CircleIconButton(
                    icon: Icons.edit_rounded,
                    tooltip: 'Ganti nama',
                    size: 44,
                    background: hc.onAnchor.withValues(alpha: 0.12),
                    foreground: hc.onAnchor,
                    onPressed: () => _rename(name),
                  ),
                ]),
              );
              },
            ),

            // Tim
            Live<Rows>(
              stream: teamRepo.watchMyTeams,
              builder: (context, teams) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SectionTitle('Timku', count: teams.isEmpty ? null : teams.length),
                if (teams.isEmpty)
                  Text('Belum gabung tim. Buat atau gabung dari tombol + di bawah.',
                      style: context.tt.bodyMedium?.copyWith(color: hc.ink3))
                else
                  FlatCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      for (var i = 0; i < teams.length; i++)
                        _Row(
                          icon: Icons.groups_rounded,
                          tone: toneFor(teams[i]['name'] as String?),
                          leading: TeamAvatar(
                              name: teams[i]['name'] as String?, logo: teams[i]['logo_data'] as String?, size: 40, radius: 12),
                          title: teams[i]['name'] as String? ?? 'Tim',
                          subtitle: teams[i]['role'] == 'ketua' ? 'Ketua' : 'Anggota',
                          divider: i > 0,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teams[i]['id'] as String)),
                          ),
                        ),
                    ]),
                  ),
              ]),
            ),

            // Recap tahunan
            const SizedBox(height: 18),
            FlatCard(
              color: hc.anchor,
              padding: const EdgeInsets.all(16),
              onTap: () => openYearRecap(context),
              child: Row(children: [
                const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Recap tahunan', style: context.tt.titleMedium?.copyWith(color: hc.onAnchor)),
                    Text('Lomba, hasil, tugas, dan rekan terbaik tahun ini dalam animasi.',
                        style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                  ]),
                ),
                const Icon(Icons.play_circle_fill_rounded, color: Brand.lime, size: 36),
              ]),
            ),

            // Prestasi
            Live<Rows>(
              stream: accountRepo.watchAchievements,
              builder: (context, wins) {
                if (wins.isEmpty) return const SizedBox.shrink();
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SectionTitle('Prestasi', count: wins.length),
                  SizedBox(
                    height: 170,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: wins.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final w = wins[i];
                        final juara = w['result'] == 'juara';
                        return Stamp(
                          // Peringkat disimpan sebagai angka (INTEGER), jadi jangan dibaca sebagai teks.
                          label: juara ? resultText('juara', w['result_rank']) : 'Finalis',
                          caption: w['title'] as String? ?? '',
                          icon: juara ? Icons.emoji_events_rounded : Icons.military_tech_rounded,
                          tone: juara ? Tone.lime : Tone.lavender,
                        );
                      },
                    ),
                  ),
                ]);
              },
            ),

            // Tampilan
            const SizedBox(height: 10),
            FlatCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.workspace_premium_rounded,
                tone: Tone.lime,
                title: 'Portofolio prestasi (PDF)',
                subtitle: 'Semua lomba selesai milikmu, untuk SKPI, beasiswa, atau CV',
                onTap: _portfolio,
              ),
            ),
            const SectionTitle('Tampilan'),
            Live<String?>(
              stream: () => accountRepo.watchSetting(settingTheme),
              builder: (context, theme) => Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (value, label, icon) in const [
                  ('sistem', 'Ikut HP', Icons.brightness_auto_rounded),
                  ('terang', 'Terang', Icons.light_mode_rounded),
                  ('gelap', 'Gelap', Icons.dark_mode_rounded),
                ])
                  ChoicePill(
                    label: label,
                    icon: icon,
                    selected: (theme ?? 'sistem') == value,
                    onTap: () => accountRepo.setSetting(settingTheme, value == 'sistem' ? null : value),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _Row(
                  icon: Icons.face_retouching_natural_rounded,
                  tone: Tone.lime,
                  title: 'Foto profil',
                  subtitle: 'Dari galeri, karakter trio, atau foto Google',
                  onTap: () async {
                    final rows = await accountRepo.watchMyProfile().first;
                    if (context.mounted && rows.isNotEmpty) await changeAvatarFlow(context, rows.first);
                  },
                ),
                _Row(
                  icon: Icons.apps_rounded,
                  tone: Tone.blue,
                  title: 'Ikon app',
                  subtitle: 'Semi, Heksa, Koko, atau Trio di layar utama',
                  divider: true,
                  onTap: () => changeAppIconFlow(context),
                ),
              ]),
            ),

            // Pengingat
            const SectionTitle('Pengingat deadline'),
            Live<String?>(
              stream: () => accountRepo.watchSetting(settingReminders),
              builder: (context, onValue) => Live<String?>(
                stream: () => accountRepo.watchSetting(settingReminderHour),
                builder: (context, hourValue) => Live<String?>(
                  stream: () => accountRepo.watchSetting(settingReminderDays),
                  builder: (context, daysValue) {
                    final on = onValue != 'mati';
                    final hour = int.tryParse(hourValue ?? '') ?? 7;
                    final days = int.tryParse(daysValue ?? '') ?? 1;
                    return FlatCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        _Row(
                          icon: on ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                          tone: on ? Tone.lime : Tone.neutral,
                          title: on ? 'Pengingat nyala' : 'Pengingat mati',
                          subtitle: on
                              ? 'Tugasmu dan tahap lomba, H-$days dan di hari-H'
                              : 'Tidak ada pengingat dari HP ini',
                          trailing: Switch(
                            value: on,
                            onChanged: (v) => _setReminder(settingReminders, v ? 'nyala' : 'mati'),
                          ),
                        ),
                        if (on) ...[
                          _Row(
                            icon: Icons.schedule_rounded,
                            tone: Tone.blue,
                            title: 'Jam pengingat',
                            subtitle: _hourLabel(hour),
                            divider: true,
                            onTap: () => _pickHour(hour),
                          ),
                          Live<String?>(
                            stream: () => accountRepo.watchSetting(settingMorningSummary),
                            builder: (context, summary) => _Row(
                              icon: Icons.wb_sunny_rounded,
                              tone: summary == 'mati' ? Tone.neutral : Tone.lime,
                              title: 'Ringkasan pagi',
                              subtitle: summary == 'mati'
                                  ? 'Mati'
                                  : 'Jam ${_hourLabel(int.tryParse(summary ?? '') ?? 6)}, hanya di hari yang ada tenggat',
                              divider: true,
                              onTap: () => _pickSummary(summary),
                            ),
                          ),
                          _Row(
                            icon: Icons.event_repeat_rounded,
                            tone: Tone.blue,
                            title: 'Ingatkan lebih awal',
                            divider: true,
                            below: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Wrap(spacing: 8, runSpacing: 8, children: [
                                for (final d in const [1, 2, 3, 7])
                                  ChoicePill(
                                    label: 'H-$d',
                                    selected: days == d,
                                    onTap: () => _setReminder(settingReminderDays, '$d'),
                                  ),
                              ]),
                            ),
                          ),
                          _Row(
                            icon: Icons.battery_alert_rounded,
                            tone: Tone.coral,
                            title: 'Pengingat sering telat?',
                            subtitle: 'Panduan untuk Xiaomi, OPPO, vivo, Samsung',
                            divider: true,
                            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const BatteryGuideScreen())),
                          ),
                          if (_notifAllowed == false)
                            _Row(
                              icon: Icons.warning_amber_rounded,
                              tone: Tone.coral,
                              title: 'Notifikasi diblokir',
                              subtitle: 'Pengingat tidak akan muncul sampai diizinkan',
                              divider: true,
                              trailing: PillButton(label: 'Izinkan', kind: PillKind.primary, onPressed: _askPermission),
                            ),
                        ],
                      ]),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            FlatCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.fact_check_rounded,
                tone: pushAvailable && !pushActive ? Tone.coral : Tone.blue,
                title: 'Cek notifikasi',
                subtitle: pushAvailable
                    ? (pushActive ? 'Izin, baterai, dan kirim tes. Kabar dari tim tersambung' : 'Kabar dari tim belum tersambung. Cek di sini')
                    : 'Izin, baterai, dan kirim notifikasi tes',
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NotifCheckScreen()));
                  unawaited(_refreshPermission());
                },
              ),
            ),

            // Data
            const SectionTitle('Data dan sinkron'),
            Live<int>(
              stream: offlineFiles.watchTotalBytes,
              builder: (context, bytes) => FlatCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  _Row(
                    icon: Icons.sync_rounded,
                    tone: Tone.blue,
                    title: 'Status sinkron',
                    subtitle: 'Cek koneksi ke server dan salin info diagnosa',
                    onTap: () => showSyncSheet(context),
                  ),
                  _Row(
                    icon: Icons.download_done_rounded,
                    tone: bytes > offlineWarnBytes ? Tone.coral : Tone.lavender,
                    title: 'Berkas offline',
                    subtitle: bytes == 0
                        ? 'Belum ada berkas yang disimpan di HP'
                        : '${formatBytes(bytes)} tersimpan di HP${bytes > offlineWarnBytes ? '. Sudah besar, hapus yang tidak perlu' : ''}',
                    divider: true,
                    trailing: bytes == 0
                        ? null
                        : PillButton(label: 'Hapus', kind: PillKind.soft, onPressed: _clearOffline),
                  ),
                ]),
              ),
            ),

            // Tentang
            const SectionTitle('Tentang'),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _Row(
                  icon: Icons.system_update_rounded,
                  tone: Tone.lime,
                  title: 'Cek pembaruan',
                  subtitle: appBuild == 0 ? 'Build lokal' : 'Versi terpasang: build $appBuild',
                  trailing: _checkingUpdate
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : null,
                  onTap: _checkingUpdate ? null : _checkUpdate,
                ),
                _Row(
                  icon: Icons.bug_report_rounded,
                  tone: Tone.coral,
                  title: 'Laporkan masalah',
                  subtitle: 'Kirim lewat WA, email, atau app lain',
                  divider: true,
                  onTap: _report,
                ),
                _Row(
                  icon: Icons.swipe_rounded,
                  tone: Tone.blue,
                  title: 'Tips gestur',
                  subtitle: 'Geser tugas, tahan lama, dan tombol +',
                  divider: true,
                  onTap: () => showGestureTutorial(context),
                ),
                _Row(
                  icon: Icons.privacy_tip_rounded,
                  tone: Tone.lavender,
                  title: 'Kebijakan privasi',
                  subtitle: 'Data apa yang disimpan dan siapa yang bisa melihat',
                  divider: true,
                  onTap: _privacy,
                ),
              ]),
            ),
            const SizedBox(height: 28),
            PillButton(
              label: 'Keluar dari akun',
              icon: Icons.logout_rounded,
              kind: PillKind.danger,
              large: true,
              expand: true,
              onPressed: () => confirmSignOut(context),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => _deleteAccount(context),
                child: Text('Hapus akun', style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.coral).ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _hourLabel(int h) => '${h.toString().padLeft(2, '0')}.00';

/// Satu baris pengaturan: ikon, judul, keterangan, dan kontrol di kanan.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tone,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.divider = false,
    this.leading,
  });

  /// Pengganti ubin ikon, mis. avatar tim.
  final Widget? leading;
  final IconData icon;
  final Tone tone;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        leading ?? IconTile(icon, tone: tone, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleSmall),
              if (subtitle != null)
                Text(subtitle!, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              if (below != null) below!,
            ]),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!]
        else if (onTap != null) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Icon(Icons.chevron_right_rounded, color: hc.ink3),
        ),
      ]),
    );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (divider) Divider(height: 1, indent: 66, color: hc.line),
      onTap == null
          ? content
          : Pressable(onTap: onTap, semanticLabel: title, child: content),
    ]);
  }
}

/// Konfirmasi keluar. Memperingatkan jika masih ada perubahan yang belum
/// terkirim, karena data di HP dihapus saat keluar.
Future<void> confirmSignOut(BuildContext context) async {
  final pending = await pendingUploadCount();
  if (!context.mounted) return;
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
  if (!ok) return;
  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  await signOut();
}

/// Hapus akun: dua kali konfirmasi, wajib online, lalu keluar.
Future<void> _deleteAccount(BuildContext context) async {
  final first = await confirmDialog(
    context,
    title: 'Hapus akun?',
    message: 'Kamu keluar dari semua tim dan lomba. Tugas dan catatanmu tetap ada untuk tim, '
        'atas nama "Pengguna terhapus". Akun tidak bisa dipulihkan.',
    confirm: 'Lanjut',
    pose: Pose.panik,
    who: Cast.semi,
  );
  if (!first || !context.mounted) return;
  final typed = await askText(
    context,
    title: 'Ketik HAPUS untuk konfirmasi',
    hint: 'HAPUS',
    confirm: 'Hapus akun',
    capitalization: TextCapitalization.characters,
  );
  if (typed?.trim().toUpperCase() != 'HAPUS' || !context.mounted) return;
  final ok = await runAction(context, deleteMyAccount);
  if (!ok || !context.mounted) return;
  Navigator.of(context).popUntil((r) => r.isFirst);
  await signOut();
}
```

### `lib/ui/action_panel.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';
import 'theme.dart';

/// Isi panel tombol +: delapan aksi dalam kotak 4 kolom. Urutan mengikuti
/// seberapa sering dipakai (tugas dan berkas di baris pertama).
const actionPanelItems = <(String, String, IconData)>[
  ('tugas', 'Tugas', Icons.add_task_rounded),
  ('unggah', 'Unggah', Icons.upload_file_rounded),
  ('catatan', 'Catatan', Icons.sticky_note_2_rounded),
  ('todo_ai', 'To-do AI', Icons.auto_awesome_rounded),
  ('lomba', 'Lomba', Icons.emoji_events_rounded),
  ('guidebook', 'Guidebook', Icons.menu_book_rounded),
  ('tim', 'Buat tim', Icons.group_add_rounded),
  ('gabung', 'Gabung', Icons.login_rounded),
];

const _actionHints = {
  'tugas': 'Tugas baru di lomba pilihanmu',
  'unggah': 'Unggah berkas ke lomba',
  'catatan': 'Tulis catatan atau keputusan',
  'todo_ai': 'Susun to-do dengan AI',
  'lomba': 'Lomba baru',
  'guidebook': 'Lomba baru dari guidebook dengan AI',
  'tim': 'Buat tim baru',
  'gabung': 'Gabung tim atau lomba dengan kode',
};

/// Isi panel tombol + di dalam wadah tab bar (lihat _MorphBar di home_shell.dart).
/// Ubin muncul berurutan saat [visible] menjadi true, dan memudar bersama
/// saat false (sebelum wadahnya menyusut).
class ActionPanel extends StatefulWidget {
  const ActionPanel({super.key, required this.onPick, required this.visible});

  final ValueChanged<String> onPick;
  final bool visible;

  @override
  State<ActionPanel> createState() => _ActionPanelState();
}

class _ActionPanelState extends State<ActionPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    reverseDuration: const Duration(milliseconds: 140),
  );

  @override
  void initState() {
    super.initState();
    if (widget.visible) _c.forward();
  }

  @override
  void didUpdateWidget(ActionPanel old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) widget.visible ? _c.forward() : _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Ubin ke-[i]: masuk 20 ms setelah ubin sebelumnya, naik sedikit sambil muncul.
  Widget _staggered(int i, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = (0.15 + i * 0.06).clamp(0.0, 0.7);
    final anim = CurvedAnimation(parent: _c, curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _staggered(
          0,
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Text('Buat atau tambah', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
          ),
        ),
        for (var row = 0; row < actionPanelItems.length; row += 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              for (final (i, item) in actionPanelItems.indexed.skip(row).take(4))
                Expanded(
                  child: _staggered(
                    i + 1,
                    _Tile(id: item.$1, label: item.$2, icon: item.$3, onTap: () => widget.onPick(item.$1)),
                  ),
                ),
            ]),
          ),
        Divider(height: 14, color: hc.onAnchor.withValues(alpha: 0.12)),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.id, required this.label, required this.icon, required this.onTap});

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Semantics(
      button: true,
      label: _actionHints[id] ?? label,
      excludeSemantics: true,
      child: Pressable(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        scale: 0.92,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: hc.onAnchor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: hc.onAnchor, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted),
            ),
          ]),
        ),
      ),
    );
  }
}
```

### `lib/ui/activity_screen.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/backend.dart' show currentUserId;
import '../data/repositories.dart';
import '../domain/labels.dart';
import 'card_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kapan layar Aktivitas terakhir dibuka (untuk titik merah di lonceng).
const settingActivitySeen = 'aktivitas_dilihat';

/// Item yang lebih baru dari waktu ini dianggap belum dilihat.
/// Belum pernah dibuka: hanya dua hari terakhir yang dihitung.
DateTime _seenOrDefault(String? seen) =>
    parseTime(seen) ?? DateTime.now().subtract(const Duration(days: 2));

bool _isNew(Map<String, dynamic> row, DateTime seen) => parseTime(row['at'])?.isAfter(seen) ?? false;

/// Lonceng di kanan atas Hari ini, dengan jumlah kabar yang belum dilihat.
class ActivityBell extends StatefulWidget {
  const ActivityBell({super.key});

  @override
  State<ActivityBell> createState() => _ActivityBellState();
}

class _ActivityBellState extends State<ActivityBell> {
  late final Stream<Rows> _feed = activityRepo.watchFeed();
  late final Stream<String?> _seen = accountRepo.watchSetting(settingActivitySeen);

  @override
  Widget build(BuildContext context) {
    // Error di sini cukup membuat lonceng tanpa angka; tidak perlu kartu error di header.
    return StreamBuilder<String?>(
      stream: _seen,
      builder: (context, seenSnap) => StreamBuilder<Rows>(
        stream: _feed,
        builder: (context, feedSnap) {
          final seen = _seenOrDefault(seenSnap.data);
          final unseen = (feedSnap.data ?? const []).where((r) => _isNew(r, seen)).length;
          return CircleIconButton(
            icon: unseen > 0 ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
            tooltip: unseen > 0 ? 'Aktivitas, $unseen baru' : 'Aktivitas',
            size: 44,
            badge: unseen,
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ActivityScreen())),
          );
        },
      ),
    );
  }
}

/// Riwayat kabar yang menyangkut aku: ditugaskan, disebut, review, catatan,
/// tugas selesai, dan berkas baru. Dari data di HP, jadi tetap terbuka offline.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  DateTime? _seenBefore;

  @override
  void initState() {
    super.initState();
    unawaited(_markSeen());
  }

  Future<void> _markSeen() async {
    final before = _seenOrDefault(await accountRepo.getSetting(settingActivitySeen));
    if (mounted) setState(() => _seenBefore = before);
    await accountRepo.setSetting(settingActivitySeen, DateTime.now().toUtc().toIso8601String());
  }

  Future<void> _open(Map<String, dynamic> r) {
    final cardId = r['card_id'] as String;
    final id = r['id'] as String?;
    return switch (r['type']) {
      'ditugaskan' || 'review' || 'selesai' => openCard(context, cardId, tab: cardTabTodo, focusTaskId: id),
      'disebut' || 'catatan' => openCard(context, cardId, tab: cardTabNotes),
      'berkas' => openCard(context, cardId, tab: cardTabFiles),
      _ => openCard(context, cardId),
    };
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: activityRepo.watchFeed,
          builder: (context, rows) {
            final seen = _seenBefore;
            final groups = <String, List<Map<String, dynamic>>>{};
            for (final r in rows) {
              groups.putIfAbsent(_dayLabel(parseTime(r['at'])), () => []).add(r);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleIconButton(
                      icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                ),
                const SizedBox(height: 10),
                Text('Aktivitas', style: context.tt.displayLarge),
                const SizedBox(height: 6),
                Text(
                  'Kabar dari tim selama 14 hari terakhir: tugas untukmu, sebutan, review, catatan, dan berkas.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
                ),
                if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: EmptyState(
                      pose: Pose.tidur,
                      who: Cast.koko,
                      title: 'Belum ada kabar',
                      message: 'Saat rekan menugaskanmu, menyebut namamu, atau menambah berkas, kabarnya muncul di sini.',
                    ),
                  ),
                for (final entry in groups.entries) ...[
                  SectionTitle(entry.key, top: 20),
                  FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Column(children: [
                      for (var i = 0; i < entry.value.length; i++) ...[
                        if (i > 0) Divider(height: 1, indent: 58, color: hc.line),
                        _ActivityRow(
                          row: entry.value[i],
                          isNew: seen != null && _isNew(entry.value[i], seen),
                          onTap: () => _open(entry.value[i]),
                        ),
                      ],
                    ]),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Jam kejadian (mis. "21.30"); tanggalnya sudah ada di judul kelompok.
String _clock(DateTime? t) {
  if (t == null) return '';
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}.${l.minute.toString().padLeft(2, '0')}';
}

String _dayLabel(DateTime? t) {
  if (t == null) return 'Lainnya';
  final now = DateTime.now();
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Hari ini';
  if (diff == 1) return 'Kemarin';
  return longDate(t);
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.row, required this.isNew, required this.onTap});

  final Map<String, dynamic> row;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Avatar(row['who'] as String?, userId: row['who_id'] as String?, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                activityLine(row),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: isNew ? context.tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : context.tt.bodyMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${row['card_title'] ?? ''} · ${_clock(parseTime(row['at']))}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
              ),
            ]),
          ),
          if (isNew)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 6),
              child: Semantics(label: 'Baru', child: Dot(hc.tone(Tone.coral).strong)),
            ),
        ]),
      ),
    );
  }
}

/// Satu kalimat untuk satu kabar, dengan nama pelakunya.
String activityLine(Map<String, dynamic> r) {
  final who = r['who_id'] == currentUserId ? 'Kamu' : (r['who'] as String? ?? 'Seseorang');
  final text = (r['text'] as String? ?? '').replaceAll('\n', ' ').trim();
  return switch (r['type']) {
    'ditugaskan' => '$who memberimu tugas "$text"',
    'disebut' => '$who menyebutmu: $text',
    'review' => '$who minta kamu me-review "$text"',
    'catatan' => switch (r['sub']) {
        'keputusan' => '$who memutuskan: $text',
        'masukan' => '$who memberi masukan: $text',
        'komentar' => '$who berkomentar: $text',
        _ => '$who menulis: $text',
      },
    'selesai' => '$who menyelesaikan "$text"',
    'berkas' => '$who menambah berkas "$text"',
    _ => text,
  };
}
```

### `lib/ui/card_screen.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/progress.dart';
import '../domain/schedule.dart';
import '../domain/stages.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import '../services/device_actions.dart';
import '../services/links.dart';
import 'calendar_picker.dart';
import 'budget_screen.dart';
import 'export_pdf.dart';
import 'flows.dart';
import 'import_ai.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'lomba_files.dart';
import 'todo_ai.dart';
import 'manage.dart';
import 'mascot.dart';
import 'parts.dart';
import 'polls.dart';
import 'recap.dart';
import 'timeline_screen.dart';
import 'reminder_prompt.dart';
import 'sync_sheet.dart';
import 'task_sheet.dart';
import 'selection.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Card lomba: Ringkasan, To-do, dan Catatan dalam tab berbentuk pil.
///
/// Peran menentukan apa yang bisa dilakukan:
///  * anggota tim  : semuanya, termasuk mengundang pembimbing/tamu
///  * tamu         : menulis di card ini (to-do, catatan, tahap), tanpa mengundang
///  * pembimbing   : membaca + komentar/masukan
/// Urutan tab halaman lomba.
const cardTabSummary = 0, cardTabTodo = 1, cardTabFiles = 2, cardTabNotes = 3;

class CardScreen extends StatelessWidget {
  const CardScreen({super.key, required this.cardId, this.initialTab = cardTabSummary, this.focusTaskId});

  final String cardId;
  final int initialTab;

  /// Tugas yang langsung ditampilkan (dari notifikasi).
  final String? focusTaskId;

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
                      title: 'Lomba ini belum ada di HP',
                      message: 'Tunggu sinkron sebentar, atau lombanya sudah dihapus.',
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
          builder: (context, role) {
            // Data tim belum sampai di HP (sinkron belum berhasil). Lomba yang
            // dibuat sendiri tetap bisa diisi; server memeriksa izinnya saat
            // perubahan dikirim.
            final waitingSync = role == null && card['team_name'] == null;
            final mine = card['created_by'] == currentUserId;
            return Live<String?>(
              stream: () => teamRepo.watchMyRole(teamId),
              builder: (context, teamRole) => _CardView(
                card: card,
                initialTab: initialTab,
                focusTaskId: focusTaskId,
                role: role ?? (waitingSync && mine ? 'anggota' : null),
                waitingSync: waitingSync,
                isLeader: teamRole == 'ketua',
              ),
            );
          },
        );
      },
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({
    required this.card,
    required this.role,
    this.waitingSync = false,
    this.isLeader = false,
    this.initialTab = cardTabSummary,
    this.focusTaskId,
  });

  final Map<String, dynamic> card;
  final int initialTab;
  final String? focusTaskId;

  /// Ketua tim: boleh memindahkan lomba ke tempat sampah.
  final bool isLeader;

  /// Data tim lomba ini belum tersinkron ke HP.
  final bool waitingSync;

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
      title: card['title'] as String? ?? 'Lomba',
      message: 'Berkas, jadwal, dana, ekspor, dan undangan ada di baris pintasan di bawah judul.',
      options: [
        const SheetOption('recap', 'Putar recap', Icons.auto_awesome_rounded, subtitle: 'Animasi perjalanan lomba ini', tone: Tone.lavender),
        if (guidebook != null && guidebook.isNotEmpty)
          const SheetOption('guidebook', 'Buka guidebook', Icons.open_in_new_rounded, tone: Tone.blue),
        if (_canWrite)
          const SheetOption('import', 'Isi dari guidebook (AI)', Icons.auto_fix_high_rounded,
              subtitle: 'Tahapan, persyaratan, kriteria, hadiah', tone: Tone.lime),
        if (_canWrite)
          const SheetOption('rename', 'Ganti nama lomba', Icons.edit_rounded, tone: Tone.blue),
        if (_canWrite) const SheetOption('logo', 'Logo lomba', Icons.image_rounded),
        if (_isMember) const SheetOption('duplicate', 'Duplikat lomba', Icons.copy_all_rounded, subtitle: 'Untuk lomba yang diikuti lagi'),
        if (_isMember)
          const SheetOption('template', 'Simpan sebagai template tim', Icons.bookmark_add_rounded,
              subtitle: 'Struktur lomba ini bisa dipakai saat membuat lomba baru'),
        if (_isMember || role == 'tamu')
          SheetOption(
            'archive',
            _archived ? 'Pulihkan dari arsip' : 'Arsipkan lomba',
            _archived ? Icons.unarchive_rounded : Icons.inventory_2_rounded,
            subtitle: _archived ? null : 'Jadi baca-saja, bisa dipulihkan kapan saja',
          ),
        if (isLeader && !waitingSync)
          const SheetOption('trash', 'Hapus lomba', Icons.delete_outline_rounded,
              subtitle: 'Ke tempat sampah, terhapus permanen setelah 30 hari', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'summary':
        await shareLombaSummary(context, _cardId);
      case 'timeline':
        await openTimeline(context, cardId: _cardId, title: card['title'] as String?);
      case 'recap':
        await openLombaRecap(context, _cardId);
      case 'import':
        await Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => ImportGuidebookScreen(cardId: _cardId, teamId: _teamId)),
        );
      case 'logo':
        await logoFlow(context, hasLogo: card['logo_data'] != null, save: (data) => lombaExtras.setCardLogo(_cardId, data));
      case 'duplicate':
        final id = await duplicateLombaFlow(context, cardId: _cardId, title: card['title'] as String? ?? 'Lomba');
        if (id != null && context.mounted) await openCard(context, id);
      case 'template':
        final suggested = (card['title'] as String? ?? 'Template').replaceAll(RegExp(r'\s*\b(19|20)\d{2}\b'), '').trim();
        final name = await askText(
          context,
          title: 'Nama template',
          message: 'Tahapan, kategori, tugas, persyaratan, folder, dan tabel kriteria ikut tersimpan. '
              'Tanggal, orang, catatan, dan berkas tidak.',
          initial: suggested.isEmpty ? card['title'] as String? : suggested,
          confirm: 'Simpan template',
        );
        if (name != null && context.mounted) {
          await runAction(context, () => templateRepo.saveFromCard(_cardId, name),
              success: 'Template "$name" tersimpan. Pakai lewat + > Lomba baru.');
        }
      case 'calendar':
        await addToPhoneCalendarFlow(context, cardId: _cardId);
      case 'pdf':
        await openExportPdf(context, cardId: _cardId, canSave: _canWrite);
      case 'guidebook':
        await _openUrl(context, guidebook!);
      case 'invite_pembimbing':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'pembimbing');
      case 'invite_tamu':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'tamu');
      case 'rename':
        final title = await askText(context, title: 'Ganti nama lomba', initial: card['title'] as String?, confirm: 'Simpan');
        if (title != null && context.mounted) await runAction(context, () => cardRepo.rename(_cardId, title));
      case 'archive':
        final ok = await runAction(
          context,
          () => cardRepo.setArchived(_cardId, !_archived),
          success: _archived ? 'Lomba dipulihkan' : 'Lomba diarsipkan',
        );
        // Salinan berkas offline lomba yang diarsipkan dibersihkan.
        if (ok && !_archived) await offlineFiles.cleanUp();
      case 'trash':
        final moved = await moveToTrashFlow(context, cardId: _cardId, title: card['title'] as String? ?? 'lomba ini');
        if (moved && context.mounted) Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pinned = asInt(card['pinned']) == 1;
    return DefaultTabController(
      length: 4,
      initialIndex: initialTab.clamp(0, 3),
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
              child: Row(children: [
                if (card['logo_data'] != null) ...[
                  Pressable(
                    onTap: _canWrite
                        ? () => logoFlow(context, hasLogo: true, save: (data) => lombaExtras.setCardLogo(_cardId, data))
                        : null,
                    semanticLabel: 'Logo lomba',
                    child: LogoBadge(data: card['logo_data'] as String?, size: 48, fallback: const SizedBox.shrink()),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(card['title'] as String? ?? '', style: context.tt.displaySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            // Pintasan: aksi yang sering dipakai, selalu terlihat di semua tab.
            Builder(builder: (context) => _Shortcuts(
                  card: card,
                  role: role,
                  canWrite: _canWrite,
                  isMember: _isMember && !_archived,
                  onFiles: () => DefaultTabController.of(context).animateTo(cardTabFiles),
                )),
            if (_archived || role == 'pembimbing' || role == null || role == 'tamu' || waitingSync)
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 12, hPage, 0),
                child: _RoleNote(
                  archived: _archived,
                  role: role,
                  waitingSync: waitingSync,
                  onRestore: _archived && (_isMember || role == 'tamu')
                      ? () => runAction(context, () => cardRepo.setArchived(_cardId, false), success: 'Lomba dipulihkan')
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
                          return Text(open == 0 ? 'Tugas' : 'Tugas · $open');
                        },
                      ),
                    ),
                    const Tab(height: 42, text: 'Berkas'),
                    const Tab(height: 42, text: 'Catatan'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(children: [
                _SummaryTab(
                  card: card,
                  readOnly: !_canWrite,
                  canManagePeople: _isMember && !_archived,
                  isMember: _isMember && !_archived,
                  isAdvisor: role == 'pembimbing' && !_archived,
                ),
                _TasksTab(
                  cardId: _cardId,
                  teamId: _teamId,
                  readOnly: !_canWrite,
                  currentStageId: card['current_stage_id'] as String?,
                  focusTaskId: focusTaskId,
                ),
                FilesBrowser(cardId: _cardId, teamId: _teamId, readOnly: !_canWrite, embedded: true),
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

/// Baris pintasan di bawah judul lomba (terlihat di semua tab).
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.card,
    required this.role,
    required this.canWrite,
    required this.isMember,
    required this.onFiles,
  });

  final Map<String, dynamic> card;
  final String? role;
  final bool canWrite;
  final bool isMember;
  final VoidCallback onFiles;

  String get _id => card['id'] as String;
  String get _teamId => card['team_id'] as String;

  Future<void> _invite(BuildContext context) async {
    final kind = await showOptionsSheet<String>(
      context,
      title: 'Undang ke lomba ini',
      options: const [
        SheetOption('pembimbing', 'Pembimbing', Icons.school_rounded,
            subtitle: 'Bisa membaca dan memberi masukan', tone: Tone.lavender),
        SheetOption('tamu', 'Tamu', Icons.person_add_alt_1_rounded,
            subtitle: 'Orang luar tim yang ikut lomba ini saja', tone: Tone.lavender),
      ],
    );
    if (kind != null && context.mounted) await inviteToCard(context, teamId: _teamId, cardId: _id, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String label, VoidCallback onTap) =>
        PillButton(label: label, icon: icon, kind: PillKind.soft, onPressed: onTap);
    return PillRow(children: [
      chip(Icons.folder_rounded, 'Berkas', onFiles),
      if (canWrite) chip(Icons.auto_awesome_rounded, 'To-do AI', () => openTodoAi(context, _id)),
      chip(Icons.view_timeline_rounded, 'Jadwal', () => openTimeline(context, cardId: _id, title: card['title'] as String?)),
      if (role != null) chip(Icons.payments_rounded, 'Dana', () => openBudget(context, cardId: _id, canEdit: canWrite)),
      if (role != null)
        chip(Icons.picture_as_pdf_rounded, 'Ekspor PDF', () => openExportPdf(context, cardId: _id, canSave: canWrite)),
      if (isMember) chip(Icons.person_add_alt_1_rounded, 'Undang', () => _invite(context)),
      chip(Icons.event_available_rounded, 'Kalender HP', () => addToPhoneCalendarFlow(context, cardId: _id)),
      chip(Icons.send_rounded, 'Bagikan', () => shareLombaSummary(context, _id)),
    ]);
  }
}

class _RoleNote extends StatelessWidget {
  const _RoleNote({required this.archived, required this.role, this.waitingSync = false, this.onRestore});

  final bool archived;
  final String? role;
  final bool waitingSync;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Tone tone, String text) = archived
        ? (Icons.inventory_2_rounded, Tone.neutral, 'Lomba ini diarsipkan dan hanya bisa dibaca.')
        : waitingSync
            ? (
                Icons.sync_problem_rounded,
                Tone.blue,
                role == null
                    ? 'Data tim lomba ini belum sampai di HP. Tunggu sinkron berhasil.'
                    : 'Data tim belum sampai di HP. Isian lomba ini tersimpan di HP dan terkirim setelah sinkron berhasil.',
              )
            : role == 'pembimbing'
                ? (Icons.school_rounded, Tone.lavender, 'Kamu pembimbing lomba ini: bisa membaca dan memberi masukan di Catatan.')
                : role == 'tamu'
                    ? (Icons.person_add_alt_1_rounded, Tone.lavender, 'Kamu tamu di lomba ini: bisa mengisi lomba ini saja.')
                    : (Icons.lock_clock_rounded, Tone.coral, 'Aksesmu ke lomba ini sudah tidak aktif.');
    final t = context.hc.tone(tone);
    return FlatCard(
      color: t.soft,
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      onTap: waitingSync ? () => showSyncSheet(context) : null,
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
          step(1, 'Kirim undangan ini ke $who lewat WA.'),
          step(2, 'Dia memasang Hihu Lomba dan masuk dengan Gmail-nya.'),
          step(3, 'Dia membuka link-nya, atau menempel token di tombol + > Gabung. Berlaku 7 hari, untuk satu orang.'),
        ],
        actions: [
          PillButton(
            label: 'Kirim lewat WA',
            icon: Icons.send_rounded,
            kind: PillKind.accent,
            large: true,
            expand: true,
            onPressed: () async {
              final ok = await shareToWhatsApp(inviteMessage(what: 'sebagai $who lomba', codeOrToken: token!));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
            },
          ),
          PillButton(
            label: 'Salin undangan',
            icon: Icons.content_copy_rounded,
            kind: PillKind.soft,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: inviteMessage(what: 'sebagai $who lomba', codeOrToken: token!)));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              if (context.mounted) showMessage(context, 'Undangan disalin');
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
  const _SummaryTab({
    required this.card,
    required this.readOnly,
    required this.canManagePeople,
    required this.isMember,
    required this.isAdvisor,
  });

  final Map<String, dynamic> card;
  final bool readOnly;
  final bool canManagePeople;

  /// Anggota tim (ajakan ketemu khusus anggota).
  final bool isMember;

  /// Pembimbing lomba ini (bisa menjawab permintaan review).
  final bool isAdvisor;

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
        showMessage(context, 'Lomba ditandai selesai.');
    }
  }

  Future<void> _addStage(BuildContext context) async {
    final title = await askText(context, title: 'Tahap baru', hint: 'Mis. Pengumpulan abstrak', confirm: 'Lanjut');
    if (title == null || !context.mounted) return;
    final when = await pickStageSchedule(context, title: title);
    if (!context.mounted) return;
    await runAction(
      context,
      () => taskRepo.addStage(
        cardId: _cardId,
        teamId: card['team_id'] as String,
        title: title,
        dueAt: when?.$2,
        startsAt: when?.$1,
      ),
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
            final progress = computeProgress(
              stages: stages,
              tasks: tasks,
              currentStageId: card['current_stage_id'] as String?,
            );
            final kind = kindVisual(card['kind'] as String?);
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 40),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    Tag(cardKindLabels[card['kind']] ?? 'Lomba', tone: kind.tone, icon: kind.icon),
                    Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone, icon: statusVisual(status).icon),
                    if (card['team_name'] != null)
                      Tag(card['team_name'] as String,
                          leading: TeamAvatar(name: card['team_name'] as String?, logo: card['team_logo'] as String?, size: 18, radius: 9)),
                  ]),
                ),
                Appear(
                  index: 0,
                  child: _ProgressHero(card: card, progress: progress, tasks: tasks, readOnly: readOnly),
                ),
                _CurrentStageCard(card: card, stages: stages, tasks: tasks, readOnly: readOnly),
                _ReadinessCard(
                  cardId: _cardId,
                  teamId: card['team_id'] as String,
                  lomba: card['title'] as String? ?? 'Lomba',
                  readOnly: readOnly,
                ),
                if (status == 'selesai') ...[
                  const SizedBox(height: 12),
                  FlatCard(
                    color: context.hc.anchor,
                    padding: const EdgeInsets.all(16),
                    onTap: () => openLombaRecap(context, _cardId),
                    child: Row(children: [
                      const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Recap lomba ini', style: context.tt.titleMedium?.copyWith(color: context.hc.onAnchor)),
                          Text('Putar animasi perjalanan tim, lalu bagikan.',
                              style: context.tt.bodySmall?.copyWith(color: context.hc.onAnchorMuted)),
                        ]),
                      ),
                      Icon(Icons.play_circle_fill_rounded, color: Brand.lime, size: 36),
                    ]),
                  ),
                ],
                SectionTitle(
                  'Timeline',
                  count: stages.isEmpty ? null : stages.length,
                  action: readOnly ? 'Gantt' : '+ Tahap',
                  onAction: readOnly
                      ? () => openTimeline(context, cardId: _cardId, title: card['title'] as String?)
                      : () => _addStage(context),
                ),
                if (stages.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PillButton(
                        label: 'Lihat Gantt dan kalender',
                        icon: Icons.view_timeline_rounded,
                        kind: PillKind.soft,
                        onPressed: () => openTimeline(context, cardId: _cardId, title: card['title'] as String?),
                      ),
                    ),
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
                                cardTitle: card['title'] as String? ?? 'Lomba',
                                first: i == 0,
                                last: i == stages.length - 1,
                                current: stages[i]['id'] == progress.stageId,
                                readOnly: readOnly,
                              ),
                          ]),
                        ),
                ),
                const SectionTitle('Status'),
                Appear(
                  index: 1,
                  child: _StatusStepper(
                    status: status,
                    onChange: readOnly ? null : (s) => _changeStatus(context, s),
                  ),
                ),
                const SectionTitle('Detail lomba'),
                Appear(
                  index: 2,
                  child: FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(children: [
                      _FieldRow(card: card, column: 'target', label: 'Target', hint: 'Mis. lolos final, juara 1',
                          icon: Icons.flag_rounded, tone: Tone.lime, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'main_idea', label: 'Ide atau judul utama', hint: 'Satu kalimat',
                          icon: Icons.lightbulb_rounded, tone: Tone.lavender, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'criteria', label: 'Catatan kriteria', hint: 'Hal penting dari juri',
                          icon: Icons.checklist_rounded, tone: Tone.blue, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'organizer', label: 'Penyelenggara', hint: 'Mis. BEM Universitas X',
                          icon: Icons.apartment_rounded, tone: Tone.neutral, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'guidebook_url', label: 'Link guidebook', hint: 'Tempel link PDF/Drive',
                          icon: Icons.link_rounded, tone: Tone.coral, onEdit: readOnly ? null : _editField, last: true),
                    ]),
                  ),
                ),
                ObjectiveTables(card: card, canEdit: !readOnly),
                _ReviewSection(cardId: _cardId, teamId: card['team_id'] as String, isAdvisor: isAdvisor),
                if (isMember) PollsSection(cardId: _cardId, teamId: card['team_id'] as String, canEdit: true),
                _PeopleSection(cardId: _cardId, teamId: card['team_id'] as String, canManage: canManagePeople),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Fokus tahap aktif: goal, kriteria penilaian khusus tahap, dan berkas
/// wajibnya. Tahap aktif dipilih otomatis dari tanggal, bisa diganti manual.
class _CurrentStageCard extends StatelessWidget {
  const _CurrentStageCard({required this.card, required this.stages, required this.tasks, required this.readOnly});

  final Map<String, dynamic> card;
  final Rows stages;
  final Rows tasks;
  final bool readOnly;

  String get _cardId => card['id'] as String;

  Future<void> _choose(BuildContext context, CurrentStage pick) async {
    final choice = await showOptionsSheet<String>(
      context,
      title: 'Tahap aktif',
      message: 'Tahap aktif menentukan fokus To-do, kartu Tahap sekarang di Hari ini, dan cek kesiapan.',
      options: [
        SheetOption('', 'Otomatis dari tanggal', Icons.auto_mode_rounded,
            subtitle: pick.manual ? null : 'Sedang dipakai', tone: Tone.blue),
        for (final s in orderStages(stages))
          SheetOption(
            s['id'] as String,
            s['title'] as String? ?? 'Tahap',
            Icons.flag_rounded,
            subtitle: stageStateLabels[stageState(s)],
            tone: s['id'] == pick.id ? Tone.lime : Tone.neutral,
          ),
      ],
    );
    if (choice == null || !context.mounted) return;
    await runAction(context, () => taskRepo.setCurrentStage(_cardId, choice.isEmpty ? null : choice));
  }

  Future<void> _editGoal(BuildContext context, Map<String, dynamic> stage) async {
    final value = await askText(
      context,
      title: 'Goal tahap ${stage['title'] ?? ''}',
      message: 'Target tim untuk tahap ini, mis. "Abstrak lolos 50 besar" atau "Slide final siap H-2".',
      initial: stage['goal'] as String?,
      maxLines: 3,
    );
    if (value != null && context.mounted) {
      await runAction(context, () => taskRepo.setStageGoal(stage['id'] as String, value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pick = pickCurrentStage(stages, manualId: card['current_stage_id'] as String?);
    final stage = pick.stage;
    if (stage == null) return const SizedBox.shrink();
    final id = stage['id'] as String;
    final goal = (stage['goal'] as String? ?? '').trim();
    final due = parseTime(stage['due_at']);
    final reqs = tasks.where((t) => t['stage_id'] == id && asInt(t['requires_attachment']) == 1).toList();
    final attached = reqs.where((t) => t['done_at'] != null).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(
        'Tahap sekarang',
        action: readOnly || stages.length < 2 ? null : 'Ganti',
        onAction: readOnly || stages.length < 2 ? null : () => _choose(context, pick),
      ),
      FlatCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(pick.manual ? 'Dipilih manual' : 'Otomatis dari tanggal', icon: pick.manual ? Icons.push_pin_rounded : Icons.auto_mode_rounded),
            if (pick.waiting) const Tag('Menunggu hasil', tone: Tone.coral, strong: true),
            if (due != null && !pick.waiting) Tag('${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}', tone: dueTone(due)),
          ]),
          const SizedBox(height: 10),
          Text(stage['title'] as String? ?? 'Tahap', style: context.tt.titleLarge),
          if (pick.waiting)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Deadline sudah lewat. Tandai lolos atau gugur di Timeline begitu hasilnya diumumkan.',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
            ),
          const SizedBox(height: 12),
          Pressable(
            onTap: readOnly ? null : () => _editGoal(context, stage),
            semanticLabel: 'Goal tahap',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: hc.tone(Tone.lime).soft, borderRadius: BorderRadius.circular(16)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.flag_rounded, size: 20, color: hc.tone(Tone.lime).ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Goal tahap ini', style: context.tt.labelMedium?.copyWith(color: hc.tone(Tone.lime).ink)),
                    const SizedBox(height: 2),
                    Text(
                      goal.isNotEmpty ? goal : (readOnly ? 'Belum diisi' : 'Ketuk untuk menulis target tim di tahap ini'),
                      style: context.tt.bodyMedium?.copyWith(color: goal.isNotEmpty ? hc.ink : hc.ink3),
                    ),
                  ]),
                ),
                if (!readOnly) Icon(Icons.edit_rounded, size: 18, color: hc.tone(Tone.lime).ink),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Text('Kriteria penilaian tahap ini', style: context.tt.titleSmall),
          const SizedBox(height: 6),
          CriteriaTable(
            title: 'Kriteria penilaian tahap ini',
            raw: stage['criteria_table'] as String?,
            canEdit: !readOnly,
            withTitle: false,
            emptyText: 'Tahap ini dinilai dengan kriteria berbeda? Tambahkan di sini supaya tidak tercampur dengan tahap lain.',
            onSave: (rows) => taskRepo.setStageCriteria(id, rows),
          ),
          if (reqs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Berkas wajib tahap ini · $attached/${reqs.length} terlampir', style: context.tt.titleSmall),
            const SizedBox(height: 6),
            for (final t in reqs)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [
                  Icon(
                    t['done_at'] != null ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: t['done_at'] != null ? hc.tone(Tone.lime).strong : hc.ink3,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t['title'] as String? ?? '', style: context.tt.bodyMedium)),
                  if (t['done_at'] == null && !readOnly)
                    TextButton(
                      onPressed: () => attachFlow(
                        context,
                        cardId: _cardId,
                        teamId: card['team_id'] as String,
                        taskId: t['id'] as String,
                        title: t['title'] as String? ?? '',
                      ),
                      child: const Text('Lampirkan'),
                    ),
                ]),
              ),
          ],
        ]),
      ),
    ]);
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

/// Jadwal tahap: satu tanggal (deadline) atau periode beberapa hari
/// (mis. pendaftaran 7–14 Sep). Hasil (mulai, deadline); mulai null = satu tanggal.
/// Null jika dibatalkan.
Future<(DateTime?, DateTime)?> pickStageSchedule(
  BuildContext context, {
  required String title,
  DateTime? start,
  DateTime? due,
}) async {
  final mode = await showOptionsSheet<String>(
    context,
    title: title,
    message: 'Tahap ini satu tanggal atau berlangsung beberapa hari?',
    options: const [
      SheetOption('range', 'Periode beberapa hari', Icons.date_range_rounded,
          subtitle: 'Mis. pendaftaran 7–14 Sep. Tampil sebagai batang panjang.', tone: Tone.lime),
      SheetOption('due', 'Satu tanggal', Icons.event_rounded, subtitle: 'Mis. deadline pengumpulan abstrak', tone: Tone.blue),
    ],
  );
  if (mode == null || !context.mounted) return null;
  if (mode == 'due') {
    final picked = await pickDeadline(context, help: 'Deadline "$title"', initial: due);
    return picked == null ? null : (null, picked);
  }
  final now = DateTime.now();
  final first = DateTime(now.year - 1, now.month, now.day);
  final last = DateTime(now.year + 2, now.month, now.day);
  DateTimeRange? initial;
  if (due != null && !due.isBefore(first) && !due.isAfter(last)) {
    final s = start != null && !start.isBefore(first) && !start.isAfter(due) ? start : due;
    initial = DateTimeRange(start: DateTime(s.year, s.month, s.day), end: DateTime(due.year, due.month, due.day));
  }
  final range = await showDateRangePicker(
    context: context,
    firstDate: first,
    lastDate: last,
    initialDateRange: initial,
    helpText: 'Periode "$title"',
    saveText: 'Simpan',
    fieldStartLabelText: 'Mulai',
    fieldEndLabelText: 'Selesai',
  );
  if (range == null) return null;
  final s = DateTime(range.start.year, range.start.month, range.start.day);
  final keepTime = due != null && due.year == range.end.year && due.month == range.end.month && due.day == range.end.day;
  final e = keepTime ? due : DateTime(range.end.year, range.end.month, range.end.day, 23, 59);
  final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
  return (sameDay ? null : s, e);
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
    required this.cardTitle,
    required this.first,
    required this.last,
    required this.current,
    required this.readOnly,
  });

  final Map<String, dynamic> stage;
  final String cardTitle;
  final bool first;
  final bool last;
  final bool current;
  final bool readOnly;

  Future<void> _actions(BuildContext context) async {
    final id = stage['id'] as String;
    final cardId = stage['card_id'] as String;
    final title = stage['title'] as String? ?? 'Tahap';
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      message: due == null ? 'Belum bertanggal' : '${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}',
      options: [
        SheetOption('date', due == null ? 'Atur tanggal' : 'Ubah tanggal', Icons.date_range_rounded,
            subtitle: 'Satu tanggal atau periode (mis. 7–14 Sep)', tone: Tone.blue),
        if (!current) const SheetOption('active', 'Jadikan tahap aktif', Icons.my_location_rounded,
            subtitle: 'Fokus To-do dan kartu Hari ini pindah ke tahap ini', tone: Tone.lime),
        const SheetOption('goal', 'Atur goal tahap', Icons.flag_rounded, subtitle: 'Target tim untuk tahap ini'),
        if (outcome != 'lolos') const SheetOption('lolos', 'Tandai lolos', Icons.check_circle_rounded, tone: Tone.lime),
        if (outcome != 'gugur') const SheetOption('gugur', 'Tandai gugur', Icons.cancel_rounded, tone: Tone.coral),
        if (outcome != null) const SheetOption('reset', 'Belum ada hasil', Icons.radio_button_unchecked_rounded),
        if (due != null && due.isAfter(DateTime.now()))
          const SheetOption('calendar', 'Tambah ke kalender', Icons.event_available_rounded, tone: Tone.lavender),
        if (due != null && canSetAlarmFor(due))
          const SheetOption('alarm', 'Pasang alarm', Icons.alarm_rounded,
              subtitle: 'Satu jam sebelum deadline', tone: Tone.lavender),
        const SheetOption('rename', 'Ganti nama tahap', Icons.edit_rounded),
        if (!first) const SheetOption('up', 'Naikkan', Icons.arrow_upward_rounded),
        if (!last) const SheetOption('down', 'Turunkan', Icons.arrow_downward_rounded),
        const SheetOption('delete', 'Hapus tahap', Icons.delete_outline_rounded,
            subtitle: 'Tugasnya tetap ada', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'date':
        final picked = await pickStageSchedule(context, title: title, start: parseTime(stage['starts_at']), due: due);
        if (picked != null && context.mounted) {
          final ok = await runAction(context, () => taskRepo.setStageSchedule(id, picked.$1, picked.$2));
          if (ok && context.mounted) await askReminderPermissionOnce(context);
        }
      case 'active':
        await runAction(context, () => taskRepo.setCurrentStage(cardId, id), success: '"$title" jadi tahap aktif');
      case 'goal':
        final goal = await askText(context, title: 'Goal tahap $title', initial: stage['goal'] as String?, maxLines: 3);
        if (goal != null && context.mounted) await runAction(context, () => taskRepo.setStageGoal(id, goal));
      case 'calendar':
        await runAction(context, () => addToCalendar(title: '$title · $cardTitle', start: due!, details: 'Deadline tahap lomba'));
      case 'alarm':
        await runAction(context, () => setAlarmBefore(due!, 'Deadline: $title'));
      case 'rename':
        final name = await askText(context, title: 'Ganti nama tahap', initial: title, confirm: 'Simpan');
        if (name != null && context.mounted) await runAction(context, () => taskRepo.renameStage(id, name));
      case 'up':
        await runAction(context, () => taskRepo.moveStage(cardId, id, -1));
      case 'down':
        await runAction(context, () => taskRepo.moveStage(cardId, id, 1));
      case 'delete':
        final ok = await confirmDialog(context,
            title: 'Hapus tahap "$title"?', message: 'Tugas yang terhubung tetap ada.', confirm: 'Hapus tahap');
        if (ok && context.mounted) await runAction(context, () => taskRepo.deleteStage(id), success: 'Tahap dihapus');
      case 'lolos':
        final ok = await runAction(context, () => taskRepo.setStageOutcome(id, 'lolos'));
        if (ok && context.mounted) {
          HapticFeedback.mediumImpact();
          showMessage(context, 'Lolos! Lanjut ke tahap berikutnya.');
        }
      case 'gugur':
        await runAction(context, () => taskRepo.setStageOutcome(id, 'gugur'),
            success: 'Tercatat. Jangan lupa tandai hasil akhir lomba ini.');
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
                if ((stage['goal'] as String? ?? '').trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('Goal: ${(stage['goal'] as String).trim()}',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
                  ),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  if (due != null)
                    Tag('${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}',
                        tone: outcome == null ? dueTone(due) : Tone.neutral)
                  else if (!readOnly)
                    const Tag('Atur tanggal', tone: Tone.blue, icon: Icons.event_rounded)
                  else
                    const Tag('Belum bertanggal'),
                  if (outcome != null)
                    Tag(stageOutcomeLabels[outcome] ?? outcome, tone: outcome == 'lolos' ? Tone.lime : Tone.coral, strong: true),
                  if (current && outcome == null) const Tag('Sekarang', tone: Tone.blue, strong: true),
                  if (stageState(stage) == StageState.menungguHasil) const Tag('Menunggu hasil', tone: Tone.coral),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Permintaan review pembimbing. Pembimbing menjawab dengan masukan yang
/// ditautkan ke tugasnya; anggota melihat jawabannya di sini.
class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.cardId, required this.teamId, required this.isAdvisor});

  final String cardId;
  final String teamId;
  final bool isAdvisor;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => taskRepo.watchReviews(cardId),
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        final waiting = rows.where((r) => r['feedback'] == null).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Minta review', count: waiting == 0 ? null : waiting),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FlatCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(r['title'] as String? ?? 'Tugas', style: context.tt.titleSmall)),
                    r['feedback'] == null
                        ? const Tag('Menunggu', tone: Tone.lavender, icon: Icons.hourglass_top_rounded)
                        : const Tag('Sudah direview', tone: Tone.lime, icon: Icons.check_rounded, strong: true),
                  ]),
                  Text(
                    'Diminta ${r['requester_name'] ?? 'anggota'} · ${formatDate(parseTime(r['review_requested_at']))}',
                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                  ),
                  if (r['feedback'] != null) ...[
                    const SizedBox(height: 8),
                    Text('"${r['feedback']}"', style: context.tt.bodyMedium),
                    if (r['reviewer_name'] != null)
                      Text('— ${r['reviewer_name']}', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
                  ],
                  if (isAdvisor) ...[
                    const SizedBox(height: 10),
                    PillButton(
                      label: r['feedback'] == null ? 'Beri masukan' : 'Tambah masukan',
                      icon: Icons.rate_review_rounded,
                      kind: r['feedback'] == null ? PillKind.accent : PillKind.soft,
                      onPressed: () async {
                        final body = await askText(
                          context,
                          title: 'Masukan untuk "${r['title']}"',
                          hint: 'Tulis masukanmu',
                          confirm: 'Kirim',
                          maxLines: 5,
                        );
                        if (body == null || !context.mounted) return;
                        await runAction(
                          context,
                          () => noteRepo.addNote(
                            cardId: cardId,
                            teamId: teamId,
                            kind: 'masukan',
                            body: body,
                            taskId: r['id'] as String,
                          ),
                          success: 'Masukan terkirim',
                        );
                      },
                    ),
                  ],
                ]),
              ),
            ),
        ]);
      },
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
                      Avatar(p['display_name'] as String?, userId: p['user_id'] as String?, size: 40),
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
                              message: 'Dia tidak bisa membuka lomba ini lagi. Tugas tamu yang belum selesai menjadi belum ditugaskan.',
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
  const _TasksTab({required this.cardId, required this.teamId, required this.readOnly, this.currentStageId, this.focusTaskId});

  final String cardId;
  final String teamId;
  final bool readOnly;

  /// Tahap aktif pilihan manual (cards.current_stage_id).
  final String? currentStageId;

  /// Tugas dari notifikasi: semua tahap ditampilkan dan pilihannya langsung dibuka.
  final String? focusTaskId;

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  _TaskFilter _filter = _TaskFilter.semua;

  /// Saringan tahap: 'aktif' (bawaan, tahap aktif lomba), 'semua', atau id tahap.
  late String _stageFilter = widget.focusTaskId == null ? 'aktif' : 'semua';
  String? _stageId;
  bool _focused = false;
  final _selection = SelectionController<Map<String, dynamic>>();
  Rows _tasks = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  /// Aksi untuk tugas terpilih (tahan lama sebuah tugas).
  List<BulkAction<Map<String, dynamic>>> _bulkActions(Rows categories, Rows members) {
    Future<bool> each(List<Map<String, dynamic>> items, Future<void> Function(String id) action, {String? success}) =>
        runAction(context, () async {
          for (final t in items) {
            await action(t['id'] as String);
          }
        }, success: success);
    String what(List<Map<String, dynamic>> items) => items.length == 1 ? '"${items.first['title']}"' : '${items.length} tugas';
    return [
      BulkAction(
        label: 'Tandai selesai',
        icon: Icons.check_circle_rounded,
        tone: Tone.lime,
        when: (items) => items.any((t) => t['done_at'] == null),
        run: (context, items) async {
          final open = items.where((t) => t['done_at'] == null).toList();
          final ok = await each(open, (id) => taskRepo.setDone(id, true));
          if (ok && context.mounted) {
            showMessage(context, '${what(open)} selesai', actionLabel: 'Batal', onAction: () async {
              for (final t in open) {
                await taskRepo.setDone(t['id'] as String, false);
              }
            });
          }
          return ok;
        },
      ),
      BulkAction(
        label: 'Tandai belum selesai',
        icon: Icons.radio_button_unchecked_rounded,
        when: (items) => items.every((t) => t['done_at'] != null),
        run: (context, items) => each(items, (id) => taskRepo.setDone(id, false)),
      ),
      BulkAction(
        label: 'Hapus',
        icon: Icons.delete_outline_rounded,
        danger: true,
        run: (context, items) async {
          final ok = await each(items, taskRepo.softDelete);
          if (ok && context.mounted) {
            showMessage(context, '${what(items)} dihapus', actionLabel: 'Batal', onAction: () async {
              for (final t in items) {
                await taskRepo.restore(t['id'] as String);
              }
            });
          }
          return ok;
        },
      ),
      BulkAction(
        label: 'Atur penanggung jawab',
        icon: Icons.person_rounded,
        tone: Tone.blue,
        run: (context, items) async {
          final picked = await showOptionsSheet<String>(
            context,
            title: 'Siapa yang pegang ${what(items)}?',
            options: [
              for (final m in members)
                SheetOption(m['user_id'] as String, personLabel(m), Icons.person_rounded,
                    subtitle: loadLabel(m), tone: toneFor(m['display_name'] as String?)),
              const SheetOption('', 'Belum ada penanggung jawab', Icons.person_off_rounded),
            ],
          );
          if (picked == null || !context.mounted) return false;
          return each(items, (id) => taskRepo.assign(id, picked.isEmpty ? null : picked));
        },
      ),
      BulkAction(
        label: 'Atur tenggat',
        icon: Icons.schedule_rounded,
        tone: Tone.lime,
        run: (context, items) async {
          final due = await pickDeadline(context, help: 'Tenggat ${what(items)}', initial: parseTime(items.first['due_at']));
          if (due == null || !context.mounted) return false;
          return each(items, (id) => taskRepo.setDue(id, due), success: 'Tenggat diatur ke ${formatDate(due)}');
        },
      ),
      if (categories.isNotEmpty)
        BulkAction(
          label: 'Pindah kategori',
          icon: Icons.folder_rounded,
          run: (context, items) async {
            final picked = await showOptionsSheet<String>(
              context,
              title: 'Pindahkan ${what(items)} ke',
              options: [
                for (final c in categories) SheetOption(c['id'] as String, c['name'] as String? ?? 'Kategori', Icons.folder_rounded),
                const SheetOption('', 'Tanpa kategori', Icons.folder_off_rounded),
              ],
            );
            if (picked == null || !context.mounted) return false;
            return each(items, (id) => taskRepo.setCategory(id, picked.isEmpty ? null : picked));
          },
        ),
      BulkAction(
        label: 'Ganti judul',
        icon: Icons.edit_rounded,
        single: true,
        run: (context, items) async {
          final t = items.first;
          final name = await askText(context, title: 'Ganti judul tugas', initial: t['title'] as String?, confirm: 'Simpan');
          if (name == null || !context.mounted) return false;
          return runAction(context, () => taskRepo.renameTask(t['id'] as String, name));
        },
      ),
    ];
  }

  /// Kategori yang tugas selesainya sedang dibuka (bawaannya tersembunyi:
  /// yang belum selesai lebih diingat dan diperhatikan, Zeigarnik Effect).
  final Set<String> _showDone = {};

  bool _passes(Map<String, dynamic> t) =>
      taskInStage(t, _stageId) &&
      switch (_filter) {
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
          title: 'Semua tugas beres!', message: 'Lomba ini tidak punya tugas terbuka lagi.', who: Cast.koko);
    } else {
      showMessage(context, 'Tugas selesai', actionLabel: 'Batal', onAction: () => taskRepo.setDone(id, false));
    }
  }

  Future<void> _actions(Map<String, dynamic> t, Rows members) async {
    final categories = await taskRepo.watchCategories(widget.cardId).first;
    if (!mounted) return;
    final id = t['id'] as String;
    final title = t['title'] as String? ?? 'Tugas';
    final needs = asInt(t['requires_attachment']) == 1 && t['done_at'] == null;
    final due = parseTime(t['due_at']);
    final reviewRequested = t['review_requested_at'] != null;
    final hasAdvisor = await cardRepo.hasAdvisor(widget.cardId);
    if (!mounted) return;
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      options: [
        if (needs) const SheetOption('attach', 'Lampirkan berkas', Icons.attach_file_rounded, subtitle: 'Unggah file atau tempel link; persyaratan langsung selesai', tone: Tone.lavender),
        SheetOption('assign', 'Penanggung jawab', Icons.person_rounded, subtitle: t['assignee_name'] as String? ?? 'Belum ada', tone: Tone.blue),
        SheetOption('due', 'Tenggat', Icons.schedule_rounded, subtitle: due == null ? 'Belum ada' : '${formatDate(due)} · ${relativeDays(due)}', tone: Tone.lime),
        if (due != null && due.isAfter(DateTime.now()) && t['done_at'] == null)
          const SheetOption('calendar', 'Tambah ke kalender', Icons.event_available_rounded, tone: Tone.lavender),
        if (due != null && t['done_at'] == null && canSetAlarmFor(due))
          const SheetOption('alarm', 'Pasang alarm', Icons.alarm_rounded, subtitle: 'Satu jam sebelum tenggat', tone: Tone.lavender),
        if (hasAdvisor)
          SheetOption('review', reviewRequested ? 'Batalkan permintaan review' : 'Minta review pembimbing', Icons.rate_review_rounded,
              subtitle: reviewRequested ? null : 'Pembimbing menjawab lewat masukan', tone: Tone.lavender),
        const SheetOption('rename', 'Ganti judul', Icons.edit_rounded),
        if (categories.isNotEmpty) const SheetOption('category', 'Pindah kategori', Icons.folder_rounded),
        const SheetOption('delete', 'Hapus tugas', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'attach':
        await attachFlow(context, cardId: widget.cardId, teamId: widget.teamId, taskId: id, title: title);
      case 'calendar':
        await runAction(context, () => addToCalendar(title: title, start: due!, details: 'Tenggat tugas lomba'));
      case 'alarm':
        await runAction(context, () => setAlarmBefore(due!, 'Tenggat: $title'));
      case 'review':
        await runAction(
          context,
          () => taskRepo.setReviewRequested(id, !reviewRequested),
          success: reviewRequested ? 'Permintaan review dibatalkan' : 'Review diminta. Pembimbing akan melihatnya di Ringkasan.',
        );
      case 'rename':
        final name = await askText(context, title: 'Ganti judul tugas', initial: title, confirm: 'Simpan');
        if (name != null && mounted) await runAction(context, () => taskRepo.renameTask(id, name));
      case 'category':
        final picked = await showOptionsSheet<String>(
          context,
          title: 'Pindah ke kategori',
          options: [
            for (final c in categories)
              SheetOption(c['id'] as String, c['name'] as String? ?? 'Kategori', Icons.folder_rounded,
                  tone: c['id'] == t['category_id'] ? Tone.lime : Tone.neutral),
            const SheetOption('', 'Tanpa kategori', Icons.folder_off_rounded),
          ],
        );
        if (picked != null && mounted) await runAction(context, () => taskRepo.setCategory(id, picked.isEmpty ? null : picked));
      case 'assign':
        final pickedUser = await showOptionsSheet<String>(
          context,
          title: 'Siapa yang pegang?',
          options: [
            for (final m in members)
              SheetOption(
                m['user_id'] as String,
                personLabel(m),
                Icons.person_rounded,
                subtitle: loadLabel(m),
                tone: toneFor(m['display_name'] as String?),
              ),
            const SheetOption('', 'Belum ada penanggung jawab', Icons.person_off_rounded),
          ],
        );
        if (pickedUser == null || !mounted) return;
        await runAction(context, () => taskRepo.assign(id, pickedUser.isEmpty ? null : pickedUser));
      case 'due':
        final pickedDue = await pickDeadline(context, help: 'Tenggat "$title"', initial: due);
        if (pickedDue != null && mounted) {
          final ok = await runAction(context, () => taskRepo.setDue(id, pickedDue));
          if (ok && mounted) await askReminderPermissionOnce(context);
        }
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
      builder: (_) => NewTaskSheet(
        cardId: widget.cardId,
        teamId: widget.teamId,
        categories: categories,
        members: members,
        stages: stages,
        categoryId: categoryId,
        stageId: _stageId,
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
              _tasks = tasks;
              _selection.sync({for (final t in tasks) t['id'] as String: t});
              // To-do fokus ke tahap aktif; tugas tanpa tahap tetap terlihat.
              final active = pickCurrentStage(stages, manualId: widget.currentStageId);
              final focus = widget.focusTaskId;
              if (focus != null && !_focused) {
                for (final t in tasks) {
                  if (t['id'] == focus) {
                    _focused = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _actions(t, members);
                    });
                  }
                }
              }
              _stageId = switch (_stageFilter) {
                'aktif' => active.id,
                'semua' => null,
                final id => stages.any((s) => s['id'] == id) ? id : active.id,
              };
              final done = tasks.where((t) => t['done_at'] != null).length;
              final openInCard = tasks.length - done;
              final groups = <String?, List<Map<String, dynamic>>>{};
              for (final t in tasks) {
                groups.putIfAbsent(t['category_id'] as String?, () => []).add(t);
              }
              int openCount(_TaskFilter f) => tasks.where((t) {
                    if (t['done_at'] != null || !taskInStage(t, _stageId)) return false;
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

              return SelectionScope<Map<String, dynamic>>(
                controller: _selection,
                actions: _bulkActions(categories, members),
                noun: 'tugas',
                all: () => {for (final t in _tasks.where(_passes)) t['id'] as String: t},
                child: Stack(children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 110),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Row(children: [
                        Expanded(child: ProgressSegments(done: done, total: tasks.length)),
                        const SizedBox(width: 12),
                        Text(progressLine(done, tasks.length), style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
                        const SizedBox(width: 6),
                        PickButton<Map<String, dynamic>>(controller: _selection),
                        if (!widget.readOnly) ...[
                          const SizedBox(width: 6),
                          CircleIconButton(
                            icon: Icons.tune_rounded,
                            tooltip: 'Atur kategori',
                            size: 40,
                            onPressed: () => showCategoryManager(context, cardId: widget.cardId, teamId: widget.teamId),
                          ),
                        ],
                      ]),
                    ),
                    if (stages.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      PillRow(children: [
                        for (final st in orderStages(stages))
                          ChoicePill(
                            label: st['id'] == active.id ? '${st['title'] ?? 'Tahap'} (aktif)' : st['title'] as String? ?? 'Tahap',
                            icon: st['id'] == active.id ? Icons.my_location_rounded : null,
                            selected: _stageId == st['id'],
                            onTap: () => setState(() {
                              _selection.clear();
                              _stageFilter = st['id'] == active.id ? 'aktif' : st['id'] as String;
                            }),
                          ),
                        ChoicePill(
                          label: 'Semua tahap',
                          selected: _stageId == null,
                          onTap: () => setState(() {
                            _selection.clear();
                            _stageFilter = 'semua';
                          }),
                        ),
                      ]),
                    ],
                    const SizedBox(height: 8),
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
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (!widget.readOnly && tasks.isNotEmpty) ...[const SizedBox(height: 12), const SwipeTip()],
                        ...sections,
                      ]),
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
              ]),
              );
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
    final showDone = _showDone.contains(key);
    if (_filter != _TaskFilter.semua && open.isEmpty && closed.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: context.tt.titleMedium)),
          Text('${closed.length}/${visible.length}', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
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
    return BulkItem<Map<String, dynamic>>(
      controller: _selection,
      id: t['id'] as String,
      item: t,
      enabled: !widget.readOnly,
      row: true,
      radius: 18,
      child: SwipeTask(
      id: t['id'] as String,
      onRight: widget.readOnly
          ? null
          : (needs && !done
              ? () => attachFlow(
                    context,
                    cardId: widget.cardId,
                    teamId: widget.teamId,
                    taskId: t['id'] as String,
                    title: t['title'] as String? ?? '',
                  )
              : () => _toggle(t, !done, openInCard)),
      rightLabel: needs && !done ? 'Lampirkan' : (done ? 'Belum selesai' : 'Selesai'),
      rightIcon: needs && !done ? Icons.attach_file_rounded : (done ? Icons.undo_rounded : Icons.check_rounded),
      onLeft: widget.readOnly || done ? null : () => postponeTaskFlow(context, t),
      leftLabel: postponeLabel(due),
      child: TaskRow(
      title: t['title'] as String? ?? '',
      done: done,
      needsAttachment: needs,
      onToggle: widget.readOnly ? null : (v) => _toggle(t, v, openInCard),
      onAttach: widget.readOnly
          ? null
          : () => attachFlow(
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
            Avatar(assignee, userId: t['assignee_id'] as String?, size: 20),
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
        if (t['review_requested_at'] != null) const Tag('Minta review', tone: Tone.lavender, icon: Icons.rate_review_rounded),
      ],
      ),
      ),
    );
  }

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
  final _selection = SelectionController<Map<String, dynamic>>();
  late final _bulk = <BulkAction<Map<String, dynamic>>>[
    BulkAction(
      label: 'Salin teks',
      icon: Icons.content_copy_rounded,
      run: (context, items) async {
        await Clipboard.setData(ClipboardData(text: items.map((n) => n['body'] as String? ?? '').join('\n\n')));
        if (context.mounted) showMessage(context, items.length == 1 ? 'Teks disalin' : '${items.length} catatan disalin');
        return true;
      },
    ),
    if (!widget.advisorMode && !widget.readOnly)
      BulkAction(
        label: 'Sematkan / lepas',
        icon: Icons.push_pin_rounded,
        tone: Tone.lime,
        run: (context, items) => runAction(context, () async {
          final pin = items.any((n) => n['pinned_at'] == null);
          for (final n in items) {
            await noteRepo.setPinned(n['id'] as String, pin);
          }
        }),
      ),
    if (!widget.readOnly)
      BulkAction(
        label: 'Hapus catatanku',
        icon: Icons.delete_outline_rounded,
        danger: true,
        when: (items) => items.every((n) => n['author_id'] == currentUserId),
        run: (context, items) async {
          final ok = await runAction(context, () async {
            for (final n in items) {
              await noteRepo.softDelete(n['id'] as String);
            }
          });
          if (ok && context.mounted) {
            showMessage(context, '${items.length} catatan dihapus', actionLabel: 'Batal', onAction: () async {
              for (final n in items) {
                await noteRepo.restore(n['id'] as String);
              }
            });
          }
          return ok;
        },
      ),
  ];
  late String _kind = _kinds.first;
  String _filter = 'semua';

  /// Orang yang bisa disebut (@nama): anggota tim dan tamu lomba ini.
  Map<String, String> _people = const {};

  /// Kata setelah "@" yang sedang diketik, atau null.
  String? get _mentionQuery {
    final text = _body.text;
    final sel = _body.selection;
    final end = sel.isValid && sel.baseOffset <= text.length ? sel.baseOffset : text.length;
    final before = text.substring(0, end);
    final at = before.lastIndexOf('@');
    if (at < 0) return null;
    if (at > 0 && before[at - 1].trim().isNotEmpty) return null;
    final query = before.substring(at + 1);
    if (query.contains('\n') || query.length > 30) return null;
    return query;
  }

  void _insertMention(String name) {
    final text = _body.text;
    final sel = _body.selection;
    final end = sel.isValid && sel.baseOffset <= text.length ? sel.baseOffset : text.length;
    final at = text.substring(0, end).lastIndexOf('@');
    if (at < 0) return;
    final next = '${text.substring(0, at)}@$name ${text.substring(end)}';
    _body.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: at + name.length + 2));
  }

  List<String> get _kinds => widget.advisorMode ? const ['masukan', 'komentar'] : const ['catatan', 'keputusan'];

  @override
  void initState() {
    super.initState();
    _body.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _body.dispose();
    _selection.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    final mentions = mentionedIds(body, _people).where((id) => id != currentUserId).toList();
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: widget.cardId, teamId: widget.teamId, kind: _kind, body: body, mentions: mentions),
    );
    if (ok && mounted) {
      _body.clear();
      if (_kind == 'keputusan') showMessage(context, 'Keputusan tercatat. Sematkan jika penting untuk semua.');
      setState(() => _kind = _kinds.first);
    }
  }

  /// Tahan lama = pilih (sama seperti daftar lain); menu satu catatan lewat ⋯.
  Widget _bubble(Map<String, dynamic> n) => BulkItem<Map<String, dynamic>>(
        controller: _selection,
        id: n['id'] as String,
        item: n,
        row: true,
        radius: 20,
        child: _NoteBubble(note: n, onMore: () => _noteActions(n)),
      );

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
              _selection.sync({for (final n in notes) n['id'] as String: n});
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
              final shown = notes.where((n) => switch (_filter) {
                    'keputusan' => n['kind'] == 'keputusan',
                    'catatan' => n['kind'] == 'catatan',
                    'masukan' => n['kind'] == 'masukan' || n['kind'] == 'komentar',
                    _ => true,
                  }).toList();
              final pinned = shown.where((n) => n['pinned_at'] != null).toList();
              final rest = shown.where((n) => n['pinned_at'] == null).toList();
              int count(String f) => notes.where((n) => switch (f) {
                    'keputusan' => n['kind'] == 'keputusan',
                    'catatan' => n['kind'] == 'catatan',
                    'masukan' => n['kind'] == 'masukan' || n['kind'] == 'komentar',
                    _ => true,
                  }).length;
              return SelectionScope<Map<String, dynamic>>(
                controller: _selection,
                actions: _bulk,
                noun: 'catatan',
                all: () => {for (final n in shown) n['id'] as String: n},
                child: ListView(
                padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 16),
                children: [
                  PillRow(padding: EdgeInsets.zero, children: [
                    for (final (key, label) in const [('semua', 'Semua'), ('keputusan', 'Keputusan'), ('catatan', 'Catatan'), ('masukan', 'Masukan')])
                      if (key == 'semua' || count(key) > 0)
                        ChoicePill(label: label, count: count(key), selected: _filter == key, onTap: () => setState(() => _filter = key)),
                  ]),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    Text('Belum ada di kategori ini.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
                  if (pinned.isNotEmpty) ...[
                    Row(children: [
                      Icon(Icons.push_pin_rounded, size: 16, color: hc.ink3),
                      const SizedBox(width: 6),
                      Text('Disematkan', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
                    ]),
                    const SizedBox(height: 8),
                    for (final n in pinned) _bubble(n),
                    const SizedBox(height: 14),
                  ],
                  for (final n in rest) _bubble(n),
                ],
                ),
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
                  Live<Rows>(
                    stream: () => taskRepo.watchAssignable(widget.cardId, widget.teamId),
                    builder: (context, people) {
                      _people = {
                        for (final m in people)
                          if ((m['display_name'] as String? ?? '').isNotEmpty) m['user_id'] as String: m['display_name'] as String,
                      };
                      final query = _mentionQuery;
                      if (query == null) return const SizedBox.shrink();
                      final matches = _people.entries
                          .where((e) => e.key != currentUserId && e.value.toLowerCase().contains(query.toLowerCase()))
                          .take(6)
                          .toList();
                      if (matches.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: PillRow(padding: EdgeInsets.zero, children: [
                          for (final m in matches)
                            ChoicePill(label: '@${m.value}', icon: Icons.alternate_email_rounded, selected: false, onTap: () => _insertMention(m.value)),
                        ]),
                      );
                    },
                  ),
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
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(note['author_name'] as String?, userId: note['author_id'] as String?, size: 24),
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

/// Cek kesiapan: persyaratan tanpa berkas yang deadline-nya tinggal 3 hari
/// atau kurang. Tampil hanya jika ada.
class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.cardId, required this.teamId, required this.lomba, required this.readOnly});

  final String cardId;
  final String teamId;
  final String lomba;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Live<List<ReadinessItem>>(
      stream: () => readinessRepo.watchCard(cardId),
      builder: (context, items) {
        final soon = items.where((i) => i.deadline != null && daysUntil(i.deadline!) <= 3).toList();
        if (soon.isEmpty) return const SizedBox.shrink();
        final hc = context.hc;
        final tone = hc.tone(Tone.coral);
        final d = daysUntil(soon.first.deadline!);
        final rel = d < 0 ? 'deadline sudah lewat' : (d == 0 ? 'deadline hari ini' : 'deadline $d hari lagi');
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FlatCard(
            color: tone.soft,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const IconTile(Icons.fact_check_rounded, tone: Tone.coral, size: 40, strong: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Cek kesiapan', style: context.tt.titleMedium?.copyWith(color: tone.ink)),
                    Text('${soon.length} persyaratan belum ada berkas · $rel',
                        style: context.tt.bodySmall?.copyWith(color: tone.ink)),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              for (final i in soon.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(i.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                        Text(
                          '${i.assigneeId == currentUserId ? 'Kamu' : (i.assigneeName ?? 'Belum ada PJ')}'
                          '${i.deadline == null ? '' : ' · ${formatDate(i.deadline)}'}',
                          style: context.tt.bodySmall?.copyWith(color: hc.ink2),
                        ),
                      ]),
                    ),
                    if (!readOnly)
                      TextButton.icon(
                        onPressed: () => attachFlow(context, cardId: cardId, teamId: teamId, taskId: i.taskId, title: i.title),
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: const Text('Lampirkan'),
                      ),
                  ]),
                ),
              if (soon.length > 5)
                Text('+${soon.length - 5} lainnya di tab Tugas', style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: PillButton(
                  label: 'Ingatkan lewat WA',
                  icon: Icons.send_rounded,
                  kind: PillKind.soft,
                  onPressed: () async {
                    final ok = await shareToWhatsApp(readinessMessage(lomba, soon));
                    if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                  },
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}
```

### `lib/ui/cards_screen.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'bulk_actions.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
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
  final _selection = SelectionController<Rec>();
  final _actions = lombaActions();
  Rows _visible = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  Widget _card(Map<String, dynamic> c) => BulkItem<Rec>(
        controller: _selection,
        id: c['id'] as String,
        item: c,
        radius: 28,
        child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String)),
      );

  @override
  Widget build(BuildContext context) {
    return SelectionScope<Rec>(
      controller: _selection,
      actions: _actions,
      noun: 'lomba',
      all: () => {for (final c in _visible) c['id'] as String: c},
      child: SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: cardRepo.watchAllCards,
          builder: (context, all) {
            final active = all.where((c) => _matches(c, _Filter.aktif)).length;
            final teams = all.map((c) => c['team_id']).toSet().length;
            final list = all.where((c) => _matches(c, _filter)).toList();
            _visible = list;
            _selection.sync({for (final c in all) c['id'] as String: c});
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
                    child: Appear(index: children.length, child: _card(c)),
                  ));
                }
              }
            } else {
              children.add(const SizedBox(height: 14));
              for (final c in list) {
                children.add(Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Appear(index: children.length, child: _card(c)),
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
                      trailing: [if (all.isNotEmpty) PickButton<Rec>(controller: _selection), const ProfileButton()],
                      subtitle: all.isEmpty ? 'Belum ada lomba' : '$active aktif dari $teams tim · tahan lama untuk memilih',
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
                        onTap: () {
                          _selection.clear();
                          setState(() => _filter = f);
                        },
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
                            label: 'Lomba baru',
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
      ),
    );
  }

  /// Tahap bertanggal paling dekat di atas; tanpa tanggal di bawah.
  String _dueKey(Map<String, dynamic> c) => (c['next_due'] as String?) ?? '9999';
}
```

### `lib/ui/home_shell.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../services/app_events.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import '../services/upload_queue.dart';
import '../update/update_check.dart';
import 'account_screen.dart';
import 'action_panel.dart';
import 'card_screen.dart';
import 'cards_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'reminder_prompt.dart';
import 'parts.dart';
import 'share_intake.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import 'tutorial.dart';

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
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    checkForUpdate().then((update) {
      if (mounted && update != null) setState(() => _update = update);
    });
    pendingOpenCard.addListener(_handleOpenCard);
    pendingJoinCode.addListener(_handleJoinCode);
    openProfileHook = _openAccount;
    onReminderAction = showGlobalMessage;
    AvatarBook.listen(accountRepo.watchAvatars());
    unawaited(_startServices());
    // Notifikasi atau link yang membuka app sebelum layar ini siap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleOpenCard();
      _handleJoinCode();
      unawaited(_firstPrompts());
    });
  }

  /// Setelah masuk: izin notifikasi (dengan penjelasan, sekali saja), baru
  /// push disambungkan, lalu tips gestur. Berurutan supaya dialog tidak bertumpuk.
  Future<void> _firstPrompts() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted && ModalRoute.of(context)?.isCurrent == true) await askReminderPermissionOnce(context);
    await startPush();
    if (mounted && ModalRoute.of(context)?.isCurrent == true) await showGestureTutorialOnce(context);
  }

  @override
  void dispose() {
    pendingOpenCard.removeListener(_handleOpenCard);
    pendingJoinCode.removeListener(_handleJoinCode);
    if (openProfileHook == _openAccount) openProfileHook = null;
    super.dispose();
  }

  /// Layanan yang butuh login: pengingat, push, dan pembersihan berkas offline.
  Future<void> _startServices() async {
    startReminderSync();
    unawaited(rescheduleReminders());
    unawaited(offlineFiles.cleanUp());
    // Antrean unggah: hasilnya diumumkan walau layar asalnya sudah ditutup.
    uploadQueue.onFinished = (job, error) => showGlobalMessage(error == null
        ? (job.taskId == null ? 'Terunggah: ${job.title}' : 'Terunggah: ${job.title}. Persyaratan ditandai selesai.')
        : 'Gagal mengunggah ${job.title}. Buka Berkas lomba untuk mencoba lagi.');
    unawaited(uploadQueue.start());
    // Push disambungkan di _firstPrompts, setelah izin notifikasi ditanyakan.
  }

  /// Notifikasi diketuk: buka lomba di tab yang tepat, dan tugas yang
  /// dimaksud langsung ditampilkan.
  void _handleOpenCard() {
    final target = OpenTarget.decode(pendingOpenCard.value);
    if (target == null || !mounted) return;
    pendingOpenCard.value = null;
    unawaited(openCard(
      context,
      target.cardId,
      tab: target.taskId != null ? cardTabTodo : (target.noteId != null ? cardTabNotes : cardTabSummary),
      focusTaskId: target.taskId,
    ));
  }

  void _handleJoinCode() {
    final code = pendingJoinCode.value;
    if (code == null || !mounted) return;
    pendingJoinCode.value = null;
    unawaited(joinFromLink(context, code));
  }

  void _openAccount() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AccountScreen(
            onUpdate: (update) {
              setState(() => _update = update);
              unawaited(_openUpdate(update));
            },
          ),
        ),
      );

  Future<void> _openUpdate(AvailableUpdate update) async {
    final ok = await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka link unduhan');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeMenu();
      },
      child: ShareIntake(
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
                    onProfile: _openAccount,
                  ),
                  const CardsScreen(),
                  const TeamsScreen(),
                ],
              ),
            ),
            // Layar diredupkan saat panel + terbuka; ketuk di luar untuk menutup.
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: AnimatedOpacity(
                  opacity: _menuOpen ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: GestureDetector(
                    onTap: _closeMenu,
                    child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
                  ),
                ),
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
                  child: LayoutBuilder(builder: (context, box) {
                    final panelWidth = (box.maxWidth - 74).clamp(240.0, 420.0);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Satu wadah gelap: tab bar yang sama tumbuh ke atas menjadi
                        // panel aksi, jadi mata mengikuti satu benda (opsi A).
                        _MorphBar(
                          open: _menuOpen,
                          panelWidth: panelWidth,
                          onPick: _pick,
                          nav: _FloatingNav(current: _tab, onSelect: (t) => setState(() => _tab = t)),
                        ),
                        const SizedBox(width: 10),
                        // Satu-satunya elemen lime di bar: aksi utama mudah ditemukan (Von Restorff).
                        // Tombol + berputar menjadi × selama panel terbuka.
                        AnimatedRotation(
                          turns: _menuOpen ? 0.125 : 0,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutBack,
                          child: CircleIconButton(
                            icon: Icons.add_rounded,
                            tooltip: _menuOpen ? 'Tutup' : 'Tambah',
                            size: 64,
                            background: Brand.lime,
                            foreground: Brand.ink,
                            onPressed: () => setState(() => _menuOpen = !_menuOpen),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _closeMenu() {
    if (_menuOpen) setState(() => _menuOpen = false);
  }

  Future<void> _pick(String action) async {
    _closeMenu();
    await runPanelAction(context, action);
  }
}

/// Wadah gelap tab bar. Saat tombol + ditekan, wadah yang sama melebar dan
/// meninggi; ubin aksi muncul berurutan di atas baris tab. Saat ditutup, ubin
/// memudar dulu, lalu wadah menyusut kembali.
class _MorphBar extends StatefulWidget {
  const _MorphBar({required this.open, required this.panelWidth, required this.onPick, required this.nav});

  final bool open;
  final double panelWidth;
  final ValueChanged<String> onPick;
  final Widget nav;

  @override
  State<_MorphBar> createState() => _MorphBarState();
}

class _MorphBarState extends State<_MorphBar> {
  static const _grow = Duration(milliseconds: 320);
  static const _fadeOut = Duration(milliseconds: 140);

  late bool _panel = widget.open;
  Timer? _hide;

  @override
  void didUpdateWidget(_MorphBar old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    _hide?.cancel();
    if (widget.open) {
      setState(() => _panel = true);
    } else {
      // Ubin memudar dulu, baru wadahnya menyusut.
      _hide = Timer(_fadeOut, () {
        if (mounted) setState(() => _panel = false);
      });
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(_panel ? 30 : 99)),
      child: AnimatedSize(
        duration: reduce ? Duration.zero : _grow,
        curve: Curves.easeOutCubic,
        alignment: Alignment.bottomCenter,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_panel)
            SizedBox(
              width: widget.panelWidth - 12,
              child: ActionPanel(visible: widget.open, onPick: widget.onPick),
            ),
          widget.nav,
        ]),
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
    // Layar sempit atau huruf diperbesar: label disembunyikan supaya bar tidak meluber.
    final compact = MediaQuery.sizeOf(context).width < 370 || MediaQuery.textScalerOf(context).scale(14) > 16;
    return Row(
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
```

### `lib/ui/kit.dart`
```dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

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
  const Tag(this.text, {super.key, this.tone = Tone.neutral, this.icon, this.strong = false, this.leading});

  final String text;
  final Tone tone;
  final IconData? icon;
  final bool strong;

  /// Pengganti ikon, mis. avatar tim kecil.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    final bg = strong ? t.strong : t.soft;
    final fg = strong ? t.onStrong : t.ink;
    return Container(
      padding: EdgeInsets.fromLTRB(leading != null ? 4 : (icon == null ? 10 : 8), 4, 10, 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null)
            ...[leading!, const SizedBox(width: 5)]
          else if (icon != null)
            ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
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
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;
  final IconData? icon;

  /// Pengganti ikon, mis. avatar tim kecil.
  final Widget? leading;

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
        padding: EdgeInsets.fromLTRB(leading != null ? 8 : 16, 9, 16, 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? hc.ink : hc.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null)
              ...[leading!, const SizedBox(width: 8)]
            else if (icon != null)
              ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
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
          // Judul + jumlah mengisi semua sisa ruang, jadi tombol aksi selalu
          // menempel di kanan. (Flexible + Spacer membagi ruang separuh-separuh
          // sehingga tombol jatuh ke tengah.)
          Expanded(
            child: Row(children: [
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
            ]),
          ),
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

/// Tampilan foto profil satu orang.
class AvatarLook {
  const AvatarLook({this.photo, this.cast, this.tone, this.googleUrl});

  /// Foto dari galeri (JPEG).
  final Uint8List? photo;

  /// Karakter trio dengan warna latar.
  final Cast? cast;
  final Tone? tone;

  /// Foto akun Google (butuh internet).
  final String? googleUrl;
}

/// Warna latar yang boleh dipilih untuk foto profil karakter.
const avatarTones = [Tone.lime, Tone.blue, Tone.lavender, Tone.coral];

/// Foto profil semua orang yang tersinkron. Diisi dari tabel profiles lewat
/// [listen] setelah login; dipakai [Avatar] di seluruh app.
abstract final class AvatarBook {
  static final ValueNotifier<int> version = ValueNotifier(0);
  static final Map<String, AvatarLook> _byId = {};

  /// Nama -> tampilan, hanya untuk nama yang unik (null = dipakai >1 orang).
  static final Map<String, AvatarLook?> _byName = {};
  static final Map<String, Uint8List> _decoded = {};
  static StreamSubscription<List<Map<String, dynamic>>>? _sub;

  static void listen(Stream<List<Map<String, dynamic>>> profiles) {
    _sub?.cancel();
    _sub = profiles.listen(_update, onError: (Object _) {});
  }

  static AvatarLook? parse({String? photo, String? preset, String? googleUrl}) {
    if (photo != null && photo.isNotEmpty) {
      var bytes = _decoded[photo];
      if (bytes == null) {
        bytes = _safeDecode(photo);
        if (bytes != null) _decoded[photo] = bytes;
      }
      if (bytes != null) return AvatarLook(photo: bytes);
    }
    // Belum memilih apa pun: foto akun Google jika ada. "inisial:nama" = inisial.
    if (preset == null || preset.isEmpty || preset == 'google:foto') {
      return googleUrl != null && googleUrl.startsWith('http') ? AvatarLook(googleUrl: googleUrl) : null;
    }
    final parts = preset.split(':');
    if (parts.length == 2) {
      final cast = Cast.values.where((c) => c.name == parts[0]).firstOrNull;
      final tone = avatarTones.where((t) => t.name == parts[1]).firstOrNull;
      if (cast != null) return AvatarLook(cast: cast, tone: tone ?? Tone.lime);
    }
    return null;
  }

  static Uint8List? _safeDecode(String data) {
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  static void _update(List<Map<String, dynamic>> rows) {
    _byId.clear();
    _byName.clear();
    final used = <String>{};
    for (final r in rows) {
      final look = parse(
        photo: r['avatar_data'] as String?,
        preset: r['avatar_preset'] as String?,
        googleUrl: r['avatar_url'] as String?,
      );
      final name = (r['display_name'] as String? ?? '').trim().toLowerCase();
      if (name.isNotEmpty) {
        _byName[name] = _byName.containsKey(name) ? null : look;
      }
      if (look == null) continue;
      final id = r['id'] as String?;
      if (id != null) _byId[id] = look;
      if (r['avatar_data'] is String) used.add(r['avatar_data'] as String);
    }
    _decoded.removeWhere((k, _) => !used.contains(k));
    version.value++;
  }

  static AvatarLook? find({String? userId, String? name}) {
    if (userId != null) return _byId[userId];
    final key = (name ?? '').trim().toLowerCase();
    return key.isEmpty ? null : _byName[key];
  }
}

/// Foto profil bulat: foto galeri, karakter trio, foto Google, atau inisial.
/// [userId] paling tepat; tanpa itu dicari dari [name] jika namanya unik.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 40, this.ring, this.userId, this.look});

  final String? name;
  final double size;
  final Color? ring;
  final String? userId;

  /// Paksa tampilan tertentu (pratinjau di pemilih foto profil).
  final AvatarLook? look;

  @override
  Widget build(BuildContext context) {
    if (look != null) return _build(context, look);
    return ValueListenableBuilder<int>(
      valueListenable: AvatarBook.version,
      builder: (context, _, __) => _build(context, AvatarBook.find(userId: userId, name: name)),
    );
  }

  Widget _initials(BuildContext context) {
    final t = context.hc.tone(toneFor(name));
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: t.strong,
      child: Text(
        initials(name),
        style: context.tt.labelLarge?.copyWith(color: t.onStrong, fontSize: size * 0.36, height: 1),
      ),
    );
  }

  Widget _build(BuildContext context, AvatarLook? look) {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final Widget face;
    if (look?.photo != null) {
      face = Image.memory(look!.photo!, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: px);
    } else if (look?.cast != null) {
      face = AvatarCharacter(cast: look!.cast!, tone: look.tone ?? Tone.lime, size: size);
    } else if (look?.googleUrl != null) {
      face = Image.network(
        look!.googleUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        errorBuilder: (context, _, __) => _initials(context),
      );
    } else {
      face = _initials(context);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: ClipOval(child: face),
    );
  }
}

/// Karakter trio di dalam lingkaran berwarna (foto profil karakter).
class AvatarCharacter extends StatelessWidget {
  const AvatarCharacter({super.key, required this.cast, required this.tone, required this.size});

  final Cast cast;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    final mascot = size * 1.25;
    return Container(
      width: size,
      height: size,
      color: t.strong,
      child: OverflowBox(
        maxWidth: mascot,
        maxHeight: mascot,
        alignment: const Alignment(0, -0.1),
        child: Transform.translate(
          offset: Offset(0, size * 0.12),
          child: Mascot(Pose.normal, who: cast, size: mascot, animate: false, props: false, interactive: false, onDark: t.strong.computeLuminance() < 0.4),
        ),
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
  const SheetOption(this.value, this.label, this.icon, {this.subtitle, this.tone = Tone.neutral, this.danger = false, this.leading});

  final T value;
  final String label;
  final IconData icon;
  final String? subtitle;
  final Tone tone;
  final bool danger;

  /// Pengganti ubin ikon, mis. avatar tim.
  final Widget? leading;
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
                o.leading ?? IconTile(o.icon, tone: o.danger ? Tone.coral : o.tone, size: 40),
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

/// Pesan yang tetap muncul walau layar asalnya sudah ditutup (mis. hasil
/// unggahan yang selesai di latar).
final appMessenger = GlobalKey<ScaffoldMessengerState>();

void showGlobalMessage(String message, {String? actionLabel, VoidCallback? onAction}) {
  appMessenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: Duration(milliseconds: onAction == null ? 3200 : 5000),
      action: onAction == null ? null : SnackBarAction(label: actionLabel ?? 'Buka', onPressed: onAction),
    ));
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

### `lib/ui/lomba_extras.dart`
```dart
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import '../services/image_tools.dart';
import '../services/links.dart';
import 'kit.dart';
import 'theme.dart';
import 'widgets.dart';

// ---------------------------------------------------------------------------
// Logo lomba dan tim
// ---------------------------------------------------------------------------

/// Logo dari base64 di database (tampil offline), atau [fallback] jika kosong.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, required this.data, required this.fallback, this.size = 44, this.radius = 14});

  final String? data;
  final Widget fallback;
  final double size;
  final double radius;

  static final _cache = <String, Uint8List>{};

  static Uint8List? _bytes(String? data) {
    if (data == null || data.isEmpty) return null;
    final hit = _cache[data];
    if (hit != null) return hit;
    final bytes = logoBytes(data);
    if (bytes != null) {
      if (_cache.length > 40) _cache.clear();
      _cache[data] = bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes(data);
    if (bytes == null) return SizedBox(width: size, height: size, child: fallback);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: Colors.white,
        child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => fallback),
      ),
    );
  }
}

/// Avatar tim: logo jika ada, kalau belum ada inisial berwarna dari nama tim.
/// Dipakai di semua tempat tim tampil, supaya tim selalu dikenali dari gambarnya.
class TeamAvatar extends StatelessWidget {
  const TeamAvatar({super.key, required this.name, this.logo, this.size = 40, this.radius});

  final String? name;
  final String? logo;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.3;
    final t = context.hc.tone(toneFor(name));
    final clean = (name ?? '').trim();
    final initial = clean.isEmpty ? '?' : clean.characters.first.toUpperCase();
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.soft, borderRadius: BorderRadius.circular(r)),
      child: Text(
        initial,
        style: context.tt.labelLarge?.copyWith(fontSize: size * 0.44, fontWeight: FontWeight.w800, color: t.ink, height: 1),
      ),
    );
    return LogoBadge(data: logo, size: size, radius: r, fallback: fallback);
  }
}

/// Memilih gambar lalu mengecilkannya menjadi logo. null = batal atau gagal.
Future<String?> pickLogo(BuildContext context) async {
  final fs.XFile? file;
  try {
    file = await fs.openFile(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Gambar', extensions: ['jpg', 'jpeg', 'png', 'webp'], mimeTypes: ['image/*']),
    ]);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return null;
  }
  if (file == null) return null;
  final logo = await makeLogo(await file.readAsBytes());
  if (logo == null && context.mounted) showMessage(context, 'Gambar tidak bisa dibaca. Coba JPG atau PNG lain.');
  return logo;
}

/// Ganti/hapus logo lewat lembar pilihan.
Future<void> logoFlow(
  BuildContext context, {
  required bool hasLogo,
  required Future<void> Function(String? data) save,
}) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: 'Logo',
    options: [
      SheetOption('pick', hasLogo ? 'Ganti logo' : 'Pilih logo', Icons.image_rounded, tone: Tone.blue),
      if (hasLogo) const SheetOption('remove', 'Hapus logo', Icons.hide_image_rounded, danger: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'remove') {
    await runAction(context, () => save(null), success: 'Logo dihapus');
    return;
  }
  final logo = await pickLogo(context);
  if (logo != null && context.mounted) await runAction(context, () => save(logo), success: 'Logo tersimpan');
}

// ---------------------------------------------------------------------------
// Tabel objektif: kriteria penilaian dan hadiah
// ---------------------------------------------------------------------------


/// Tabel kriteria penilaian, untuk lomba (kriteria umum) maupun per tahap.
class CriteriaTable extends StatelessWidget {
  const CriteriaTable({
    super.key,
    required this.title,
    required this.raw,
    required this.canEdit,
    required this.onSave,
    this.emptyText,
    this.withTitle = true,
  });

  final String title;
  final String? raw;
  final bool canEdit;
  final Future<void> Function(List<CriteriaRow> rows) onSave;
  final String? emptyText;
  final bool withTitle;

  @override
  Widget build(BuildContext context) {
    final criteria = decodeCriteria(raw);
    final total = criteria.fold<double>(0, (s, r) => s + (r.weight ?? 0));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (withTitle)
        SectionTitle(
          title,
          count: criteria.isEmpty ? null : criteria.length,
          action: canEdit ? '+ Kriteria' : null,
          onAction: canEdit ? () => editCriteriaRow(context, criteria, null, onSave) : null,
        ),
      if (criteria.isEmpty)
        _EmptyLine(canEdit
            ? (emptyText ?? 'Salin kriteria dan bobot dari guidebook supaya tim tahu bagian mana yang paling dinilai.')
            : 'Belum ada kriteria.')
      else
        _Table(
          headers: const ['Kriteria', 'Bobot', 'Catatan'],
          flex: const [5, 2, 5],
          rows: [
            for (final r in criteria) [r.name, r.weight == null ? '–' : '${formatWeight(r.weight)}%', r.note],
          ],
          footer: total > 0 ? ['Total', '${formatWeight(total)}%', total == 100 ? '' : 'Belum 100%'] : null,
          onTapRow: canEdit ? (i) => editCriteriaRow(context, criteria, i, onSave) : null,
        ),
      if (!withTitle && canEdit)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => editCriteriaRow(context, criteria, null, onSave),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Kriteria'),
          ),
        ),
    ]);
  }
}

Future<void> editCriteriaRow(
BuildContext context,
List<CriteriaRow> rows,
int? index,
Future<void> Function(List<CriteriaRow> rows) save,
) async {
  final current = index == null ? null : rows[index];
  final result = await showHihuSheet<(String, CriteriaRow?)>(
    context,
    builder: (_) => _RowSheet<CriteriaRow>(
      title: index == null ? 'Kriteria baru' : 'Ubah kriteria',
      fields: const [('Kriteria', 'Mis. Orisinalitas ide'), ('Bobot (%)', 'Mis. 30'), ('Catatan', 'Opsional')],
      initial: current == null ? null : [current.name, formatWeight(current.weight), current.note],
      numericIndex: 1,
      canDelete: index != null,
      canMove: index != null && rows.length > 1,
      onResult: (values) => values == null
          ? null
          : CriteriaRow(name: values[0], weight: double.tryParse(values[1].replaceAll(',', '.')), note: values[2]),
    ),
  );
  if (result == null || !context.mounted) return;
  final next = [...rows];
  final i = index ?? -1;
  final (action, row) = result;
  switch (action) {
    case 'save':
      if (row == null) return;
      if (index == null) {
        next.add(row);
      } else {
        next[index] = row;
      }
    case 'delete':
      if (i >= 0) next.removeAt(i);
    case 'up':
      if (i > 0) next.insert(i - 1, next.removeAt(i));
    case 'down':
      if (i >= 0 && i < next.length - 1) next.insert(i + 1, next.removeAt(i));
  }
  if (context.mounted) await runAction(context, () => save(next));
}


class ObjectiveTables extends StatelessWidget {
  const ObjectiveTables({super.key, required this.card, required this.canEdit});

  final Map<String, dynamic> card;
  final bool canEdit;

  String get _cardId => card['id'] as String;

  @override
  Widget build(BuildContext context) {
    final prizes = decodePrizes(card['prizes_table'] as String?);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CriteriaTable(
        title: 'Kriteria umum',
        raw: card['criteria_table'] as String?,
        canEdit: canEdit,
        emptyText: 'Kriteria yang berlaku untuk semua tahap. Kriteria khusus tiap tahap diisi di tahapnya.',
        onSave: (rows) => lombaExtras.setCriteria(_cardId, rows),
      ),
      SectionTitle(
        'Hadiah',
        count: prizes.isEmpty ? null : prizes.length,
        action: canEdit ? '+ Hadiah' : null,
        onAction: canEdit ? () => _editPrize(context, prizes, null) : null,
      ),
      if (prizes.isEmpty)
        _EmptyLine(canEdit ? 'Catat hadiah tiap peringkat, mis. Juara 1, Juara 2, Best Paper.' : 'Belum ada data hadiah.')
      else
        _Table(
          headers: const ['Peringkat', 'Hadiah'],
          flex: const [4, 7],
          rows: [for (final r in prizes) [r.rank, r.prize]],
          onTapRow: canEdit ? (i) => _editPrize(context, prizes, i) : null,
        ),
    ]);
  }

  Future<void> _editPrize(BuildContext context, List<PrizeRow> rows, int? index) async {
    final current = index == null ? null : rows[index];
    final result = await showHihuSheet<(String, PrizeRow?)>(
      context,
      builder: (_) => _RowSheet<PrizeRow>(
        title: index == null ? 'Hadiah baru' : 'Ubah hadiah',
        fields: const [('Peringkat', 'Mis. Juara 1'), ('Hadiah', 'Mis. Rp5.000.000 + sertifikat')],
        initial: current == null ? null : [current.rank, current.prize],
        canDelete: index != null,
        canMove: index != null && rows.length > 1,
        onResult: (values) => values == null ? null : PrizeRow(rank: values[0], prize: values[1]),
      ),
    );
    if (result == null || !context.mounted) return;
    final next = [...rows];
    final i = index ?? -1;
    final (action, row) = result;
    switch (action) {
      case 'save':
        if (row == null) return;
        if (index == null) {
          next.add(row);
        } else {
          next[index] = row;
        }
      case 'delete':
        if (i >= 0) next.removeAt(i);
      case 'up':
        if (i > 0) next.insert(i - 1, next.removeAt(i));
      case 'down':
        if (i >= 0 && i < next.length - 1) next.insert(i + 1, next.removeAt(i));
    }
    if (context.mounted) await runAction(context, () => lombaExtras.setPrizes(_cardId, next));
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.tt.bodyMedium?.copyWith(color: context.hc.ink3));
}

/// Tabel sederhana yang muat di layar HP: kolom proporsional, teks membungkus.
class _Table extends StatelessWidget {
  const _Table({required this.headers, required this.flex, required this.rows, this.footer, this.onTapRow});

  final List<String> headers;
  final List<int> flex;
  final List<List<String>> rows;
  final List<String>? footer;
  final ValueChanged<int>? onTapRow;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    Widget line(List<String> cells, {TextStyle? style, Color? color, VoidCallback? onTap}) {
      final content = Container(
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(flex: flex[i], child: Text(cells[i], style: style)),
          ],
        ]),
      );
      return onTap == null ? content : InkWell(onTap: onTap, child: content);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(color: hc.card, border: Border.all(color: hc.line), borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          line(headers, style: context.tt.labelMedium?.copyWith(color: hc.ink3), color: hc.muted),
          for (var i = 0; i < rows.length; i++) ...[
            Divider(height: 1, color: hc.line),
            line(rows[i], style: context.tt.bodyMedium, onTap: onTapRow == null ? null : () => onTapRow!(i)),
          ],
          if (footer != null) ...[
            Divider(height: 1, color: hc.line),
            line(footer!, style: context.tt.labelLarge, color: hc.muted),
          ],
        ]),
      ),
    );
  }
}

/// Lembar isian satu baris tabel. Hasil: ('save', baris) / ('delete'|'up'|'down', null).
class _RowSheet<T> extends StatefulWidget {
  const _RowSheet({
    required this.title,
    required this.fields,
    required this.onResult,
    this.initial,
    this.numericIndex,
    this.canDelete = false,
    this.canMove = false,
  });

  final String title;
  final List<(String, String)> fields;
  final List<String>? initial;
  final int? numericIndex;
  final bool canDelete;
  final bool canMove;
  final T? Function(List<String>? values) onResult;

  @override
  State<_RowSheet<T>> createState() => _RowSheetState<T>();
}

class _RowSheetState<T> extends State<_RowSheet<T>> {
  late final _controllers = [
    for (var i = 0; i < widget.fields.length; i++) TextEditingController(text: widget.initial?[i] ?? ''),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final values = _controllers.map((c) => c.text.trim()).toList();
    if (values.first.isEmpty) {
      showMessage(context, '${widget.fields.first.$1} wajib diisi');
      return;
    }
    Navigator.pop(context, ('save', widget.onResult(values)));
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: widget.title,
      children: [
        for (var i = 0; i < widget.fields.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _controllers[i],
              autofocus: i == 0 && widget.initial == null,
              keyboardType: i == widget.numericIndex ? const TextInputType.numberWithOptions(decimal: true) : null,
              textCapitalization: TextCapitalization.sentences,
              maxLines: i == widget.fields.length - 1 ? 3 : 1,
              minLines: 1,
              style: context.tt.bodyLarge,
              decoration: fieldDecoration(context, label: widget.fields[i].$1, hint: widget.fields[i].$2),
            ),
          ),
        if (widget.canMove || widget.canDelete)
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (widget.canMove) ...[
              PillButton(label: 'Naikkan', icon: Icons.arrow_upward_rounded, kind: PillKind.soft, onPressed: () => Navigator.pop(context, ('up', null))),
              PillButton(label: 'Turunkan', icon: Icons.arrow_downward_rounded, kind: PillKind.soft, onPressed: () => Navigator.pop(context, ('down', null))),
            ],
            if (widget.canDelete)
              PillButton(label: 'Hapus', icon: Icons.delete_outline_rounded, kind: PillKind.danger, onPressed: () => Navigator.pop(context, ('delete', null))),
          ]),
      ],
      actions: [PillButton(label: 'Simpan', icon: Icons.check_rounded, kind: PillKind.accent, large: true, expand: true, onPressed: _save)],
    );
  }
}

// ---------------------------------------------------------------------------
// Ringkasan lomba untuk grup WA
// ---------------------------------------------------------------------------

Future<String> buildLombaSummary(String cardId) async {
  final card = await cardRepo.watchCard(cardId).first;
  final stages = await taskRepo.watchStages(cardId).first;
  final tasks = await taskRepo.watchTasks(cardId).first;
  final notes = await noteRepo.watchNotes(cardId).first;
  if (card == null) return '';
  final open = tasks.where((t) => t['done_at'] == null).toList();
  final done = tasks.length - open.length;
  final next = stages.where((s) => s['outcome'] == null).toList();
  final decision = notes.where((n) => n['kind'] == 'keputusan').toList();
  final buffer = StringBuffer()
    ..writeln('*${card['title']}*')
    ..writeln('${cardKindLabels[card['kind']] ?? 'Lomba'} · ${cardStatusLabels[card['status']] ?? ''}');
  if (next.isNotEmpty) {
    final due = parseTime(next.first['due_at']);
    buffer.writeln('Tahap sekarang: ${next.first['title']}${due == null ? '' : ' (${formatDate(due)}, ${relativeDays(due).toLowerCase()})'}');
  }
  buffer.writeln('Progres: $done/${tasks.length} tugas selesai');
  if (open.isNotEmpty) {
    buffer.writeln('\nBelum selesai:');
    for (final t in open.take(10)) {
      final due = parseTime(t['due_at']);
      buffer.writeln('• ${t['title']} — ${t['assignee_name'] ?? 'belum ada PJ'}${due == null ? '' : ' (${formatDate(due)})'}');
    }
    if (open.length > 10) buffer.writeln('• +${open.length - 10} tugas lain');
  }
  if (decision.isNotEmpty) {
    final body = (decision.first['body'] as String? ?? '').replaceAll('\n', ' ');
    buffer.writeln('\nKeputusan terbaru: "${body.length > 160 ? '${body.substring(0, 160)}…' : body}"');
  }
  buffer.write('\n— dari Hihu Lomba');
  return buffer.toString();
}

Future<void> shareLombaSummary(BuildContext context, String cardId) async {
  final text = await buildLombaSummary(cardId);
  if (text.isEmpty || !context.mounted) return;
  final ok = await shareToWhatsApp(text);
  if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
}

// ---------------------------------------------------------------------------
// Duplikat lomba
// ---------------------------------------------------------------------------

/// Menyalin lomba ke tim pilihan. Mengembalikan id lomba baru.
Future<String?> duplicateLombaFlow(BuildContext context, {required String cardId, required String title}) async {
  final teams = (await teamRepo.watchMyTeams().first).where((t) => t['id'] != null).toList();
  if (!context.mounted) return null;
  if (teams.isEmpty) {
    showMessage(context, 'Kamu perlu jadi anggota tim untuk menduplikat lomba');
    return null;
  }
  String? teamId = teams.length == 1 ? teams.first['id'] as String : null;
  teamId ??= await showOptionsSheet<String>(
    context,
    title: 'Salin "$title" ke tim',
    message: 'Tahapan, tugas, kategori, folder, dan tabel objektif ikut tersalin. Tanggal, penugasan, catatan, dan berkas tidak.',
    options: [
      for (final t in teams)
        SheetOption(t['id'] as String, t['name'] as String? ?? 'Tim', Icons.groups_rounded,
            tone: toneFor(t['name'] as String?),
            leading: TeamAvatar(name: t['name'] as String?, logo: t['logo_data'] as String?)),
    ],
  );
  if (teamId == null || !context.mounted) return null;
  String? newId;
  final target = teamId;
  final ok = await runAction(
    context,
    () async => newId = await lombaExtras.duplicate(sourceCardId: cardId, teamId: target),
    success: 'Lomba disalin. Atur tanggal tahapan yang baru.',
  );
  return ok ? newId : null;
}
```

### `lib/ui/lomba_files.dart`
```dart
import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import '../services/camera.dart';
import '../services/image_tools.dart';
import '../services/photo_picker.dart';
import '../services/upload_queue.dart';
import 'file_preview.dart';
import 'gallery.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
import 'theme.dart';
import 'widgets.dart';

/// Berkas lomba dalam folder bertingkat seperti Drive: tampilan daftar atau
/// kotak, thumbnail gambar, dan pratinjau gambar/PDF di dalam app. Unggahan
/// masuk antrean: tetap jalan walau layar ditutup dan menunggu saat offline.
/// Unggahan bisa disimpan offline per berkas; salinannya dibersihkan saat
/// lomba diarsipkan atau dihapus.

/// Batas yang memicu peringatan berkas offline di HP.
const offlineWarnBytes = 500 * 1024 * 1024;

const _settingView = 'tampilan_berkas';

String formatBytes(num bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

IconData fileIcon(Map<String, dynamic> f) {
  if (f['kind'] == 'link') return Icons.link_rounded;
  final mime = f['mime_type'] as String? ?? '';
  if (mime.startsWith('image/')) return Icons.image_rounded;
  if (mime.contains('pdf')) return Icons.picture_as_pdf_rounded;
  if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_rounded;
  if (mime.contains('presentation') || mime.contains('powerpoint')) return Icons.slideshow_rounded;
  return Icons.description_rounded;
}


// ---------------------------------------------------------------------------
// Penjelajah berkas (tab Berkas dan layar folder)
// ---------------------------------------------------------------------------

/// Layar satu folder (dibuka dari tab Berkas).
class FolderScreen extends StatelessWidget {
  const FolderScreen({super.key, required this.cardId, required this.teamId, this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;

  /// null = akar lomba.
  final String? folderId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: FilesBrowser(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
      ),
    );
  }
}

/// Isi satu folder: folder dan berkas dalam tampilan daftar atau kotak,
/// ditambah berkas yang masih di antrean unggah. Tahan lama (atau tombol
/// Pilih) untuk memilih folder maupun berkas, lalu jalankan aksi sekaligus.
class FilesBrowser extends StatefulWidget {
  const FilesBrowser({
    super.key,
    required this.cardId,
    required this.teamId,
    this.folderId,
    required this.readOnly,
    this.embedded = false,
  });

  final String cardId;
  final String teamId;
  final String? folderId;
  final bool readOnly;

  /// Di dalam tab halaman lomba: tanpa tombol kembali dan judul besar.
  final bool embedded;

  @override
  State<FilesBrowser> createState() => _FilesBrowserState();
}

class _FilesBrowserState extends State<FilesBrowser> {
  String get cardId => widget.cardId;
  String get teamId => widget.teamId;
  String? get folderId => widget.folderId;
  bool get readOnly => widget.readOnly;

  final _selection = SelectionController<Map<String, dynamic>>();
  late final _actions = _bulkActions();
  Map<String, Map<String, dynamic>> _all = const {};

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  static bool _isFolder(Map<String, dynamic> item) => item['_type'] == 'folder';

  List<BulkAction<Map<String, dynamic>>> _bulkActions() {
    String what(List<Map<String, dynamic>> items) {
      if (items.length == 1) return '"${items.first['title'] ?? items.first['name']}"';
      final folders = items.where(_isFolder).length;
      final files = items.length - folders;
      return [if (folders > 0) '$folders folder', if (files > 0) '$files berkas'].join(' dan ');
    }

    return [
      BulkAction(
        label: 'Buka',
        icon: Icons.open_in_new_rounded,
        single: true,
        run: (context, items) async {
          final item = items.first;
          if (_isFolder(item)) {
            await _openFolder(context, item['id'] as String);
          } else {
            await openLombaFile(context, item);
          }
          return true;
        },
      ),
      if (!readOnly)
        BulkAction(
          label: 'Pindahkan',
          icon: Icons.drive_file_move_rounded,
          tone: Tone.blue,
          run: (context, items) async {
            final excluded = <String>{};
            for (final f in items.where(_isFolder)) {
              excluded
                ..add(f['id'] as String)
                ..addAll(await folderRepo.descendants(f['id'] as String));
            }
            if (!context.mounted) return false;
            final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan ${what(items)} ke', excluded: excluded);
            if (target == null || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                if (_isFolder(f)) {
                  await folderRepo.moveFolder(f['id'] as String, target.isEmpty ? null : target);
                } else {
                  await folderRepo.moveFile(f['id'] as String, target.isEmpty ? null : target);
                }
              }
            }, success: '${what(items)} dipindahkan');
          },
        ),
      if (!readOnly)
        BulkAction(
          label: 'Ganti nama',
          icon: Icons.edit_rounded,
          single: true,
          run: (context, items) async {
            final item = items.first;
            final folder = _isFolder(item);
            final current = (folder ? item['name'] : item['title']) as String? ?? '';
            final value = await askText(context, title: folder ? 'Ganti nama folder' : 'Ganti nama berkas', initial: current);
            if (value == null || value.trim().isEmpty || !context.mounted) return false;
            return runAction(
              context,
              () => folder ? folderRepo.rename(item['id'] as String, value) : fileRepo.rename(item['id'] as String, value),
            );
          },
        ),
      BulkAction(
        label: 'Simpan offline',
        icon: Icons.download_for_offline_rounded,
        tone: Tone.lime,
        when: (items) => items.any((f) => !_isFolder(f) && f['kind'] == 'upload' && f['local_path'] == null),
        run: (context, items) async {
          for (final f in items.where((f) => !_isFolder(f) && f['kind'] == 'upload' && f['local_path'] == null)) {
            if (!context.mounted) break;
            await saveOffline(context, f);
          }
          return true;
        },
      ),
      BulkAction(
        label: 'Hapus salinan offline',
        icon: Icons.cloud_off_rounded,
        when: (items) => items.every((f) => !_isFolder(f) && f['local_path'] != null),
        run: (context, items) => runAction(context, () async {
          for (final f in items) {
            await offlineFiles.remove(f['id'] as String);
          }
        }, success: 'Salinan offline dihapus'),
      ),
      if (!readOnly)
        BulkAction(
          label: 'Hapus',
          icon: Icons.delete_outline_rounded,
          danger: true,
          run: (context, items) async {
            final hasFolder = items.any(_isFolder);
            final ok = await confirmDialog(
              context,
              title: 'Hapus ${what(items)}?',
              message: [
                if (items.any((f) => !_isFolder(f))) 'Berkas unggahan dihapus untuk semua anggota tim; link dihapus dari lomba.',
                if (hasFolder) 'Isi folder yang dihapus pindah ke folder di atasnya, tidak ikut terhapus.',
              ].join(' '),
              confirm: 'Hapus',
            );
            if (!ok || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                if (_isFolder(f)) {
                  await folderRepo.delete(f['id'] as String);
                } else {
                  await fileRepo.delete(f);
                }
              }
            }, success: '${what(items)} dihapus');
          },
        ),
    ];
  }

  Future<void> _openFolder(BuildContext context, String id) => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: id, readOnly: readOnly)),
      );

  @override
  Widget build(BuildContext context) {
    return SelectionScope<Map<String, dynamic>>(
      controller: _selection,
      actions: _actions,
      noun: 'item',
      all: () => _all,
      child: Live<String?>(
        stream: () => accountRepo.watchSetting(_settingView),
        builder: (context, view) => Live<Rows>(
          stream: () => folderRepo.watchChildren(cardId, folderId),
          builder: (context, folderRows) => Live<Rows>(
            stream: () => folderRepo.watchFiles(cardId, folderId),
            builder: (context, files) {
              final folders = [for (final f in folderRows) {...f, '_type': 'folder', 'title': f['name']}];
              _all = {
                for (final f in folders) 'folder:${f['id']}': f,
                for (final f in files) 'file:${f['id']}': f,
              };
              _selection.sync(_all);
              final grid = view == 'kotak';
              return ValueListenableBuilder<List<UploadJob>>(
                valueListenable: uploadQueue.jobs,
                builder: (context, jobs, _) {
                  final pending = jobs.where((j) => j.cardId == cardId && j.folderId == folderId).toList();
                  return ListView(
                    padding: EdgeInsets.fromLTRB(hPage, widget.embedded ? 12 : 4, hPage, widget.embedded ? 120 : 40),
                    children: [
                      _header(context, grid),
                      const SizedBox(height: 14),
                      if (folders.isEmpty && files.isEmpty && pending.isEmpty)
                        EmptyState(
                          pose: Pose.baca,
                          who: Cast.koko,
                          compact: true,
                          title: folderId == null ? 'Belum ada berkas' : 'Folder kosong',
                          message: readOnly
                              ? 'Belum ada isi.'
                              : 'Tekan + untuk membuat folder, memotret, mengunggah, atau menempel link Drive.',
                        ),
                      for (final job in pending) _PendingRow(job: job),
                      if (grid)
                        _grid(context, folders, files)
                      else ...[
                        for (final f in folders)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: BulkItem<Map<String, dynamic>>(
                              controller: _selection,
                              id: 'folder:${f['id']}',
                              item: f,
                              radius: 20,
                              child: _FolderRow(folder: f, onTap: () => _openFolder(context, f['id'] as String)),
                            ),
                          ),
                        if (files.isNotEmpty)
                          FlatCard(
                            padding: const EdgeInsets.all(6),
                            child: Column(children: [
                              for (final f in files)
                                BulkItem<Map<String, dynamic>>(
                                  controller: _selection,
                                  id: 'file:${f['id']}',
                                  item: f,
                                  row: true,
                                  radius: 18,
                                  child: FileRow(file: f, readOnly: readOnly, selectable: true),
                                ),
                            ]),
                          ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context, bool grid) {
    final hc = context.hc;
    final buttons = <Widget>[
      CircleIconButton(
        icon: grid ? Icons.view_list_rounded : Icons.grid_view_rounded,
        tooltip: grid ? 'Tampilan daftar' : 'Tampilan kotak',
        onPressed: () => accountRepo.setSetting(_settingView, grid ? 'daftar' : 'kotak'),
      ),
      const SizedBox(width: 8),
      PickButton<Map<String, dynamic>>(controller: _selection),
      const SizedBox(width: 8),
      CircleIconButton(
        icon: Icons.photo_library_rounded,
        tooltip: 'Galeri foto',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => GalleryScreen(cardId: cardId, teamId: teamId, canUpload: !readOnly)),
        ),
      ),
      if (!readOnly) ...[
        const SizedBox(width: 8),
        CircleIconButton(
          icon: Icons.add_rounded,
          tooltip: 'Tambah',
          background: Brand.lime,
          foreground: Brand.ink,
          onPressed: () => addFileFlow(context, cardId: cardId, teamId: teamId, folderId: folderId),
        ),
      ],
    ];
    if (widget.embedded && folderId == null) {
      return Row(children: [
        Expanded(
          child: Text('Tahan lama untuk memilih', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
        ),
        ...buttons,
      ]);
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        if (!widget.embedded)
          CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
        const Spacer(),
        ...buttons,
      ]),
      const SizedBox(height: 12),
      _Breadcrumb(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
    ]);
  }

  Widget _grid(BuildContext context, List<Map<String, dynamic>> folders, Rows files) {
    return LayoutBuilder(builder: (context, box) {
      final columns = box.maxWidth >= 720 ? 5 : (box.maxWidth >= 520 ? 4 : (box.maxWidth >= 340 ? 3 : 2));
      final items = [...folders, ...files];
      return GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 0.78,
        ),
        itemCount: items.length,
        itemBuilder: (context, i) {
          final item = items[i];
          final folder = _isFolder(item);
          return BulkItem<Map<String, dynamic>>(
            controller: _selection,
            id: folder ? 'folder:${item['id']}' : 'file:${item['id']}',
            item: item,
            radius: 20,
            child: folder
                ? _FolderTile(folder: item, onTap: () => _openFolder(context, item['id'] as String))
                : FileTile(file: item),
          );
        },
      );
    });
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      radius: 20,
      onTap: onTap,
      semanticLabel: 'Folder ${folder['name']}',
      child: Row(children: [
        IconTile(Icons.folder_rounded, tone: toneFor(folder['name'] as String?), size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(folder['name'] as String? ?? '', style: context.tt.titleSmall),
            Text(_folderMeta(folder), style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
          ]),
        ),
        Icon(Icons.chevron_right_rounded, color: hc.ink3),
      ]),
    );
  }
}

String _folderMeta(Map<String, dynamic> f) => [
      if (asInt(f['folder_count']) > 0) '${asInt(f['folder_count'])} folder',
      '${asInt(f['file_count'])} berkas',
    ].join(' · ');

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final tone = toneFor(folder['name'] as String?);
    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(10),
      radius: 20,
      semanticLabel: 'Folder ${folder['name']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(color: hc.tone(tone).soft, borderRadius: BorderRadius.circular(14)),
            child: Center(child: Icon(Icons.folder_rounded, size: 40, color: hc.tone(tone).strong)),
          ),
        ),
        const SizedBox(height: 8),
        Text(folder['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
        Text(_folderMeta(folder), maxLines: 1, overflow: TextOverflow.ellipsis,
            style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
      ]),
    );
  }
}

/// Berkas di antrean unggah: menunggu internet, sedang diunggah, atau gagal.
class _PendingRow extends StatelessWidget {
  const _PendingRow({required this.job});

  final UploadJob job;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final failed = job.error != null;
    final status = failed
        ? 'Gagal: ${job.error}'
        : (job.running ? 'Mengunggah… ${formatBytes(job.size)}' : 'Menunggu internet · terunggah otomatis');
    final thumb = job.thumb;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FlatCard(
        padding: const EdgeInsets.fromLTRB(10, 8, 6, 8),
        radius: 20,
        color: failed ? hc.tone(Tone.coral).soft : null,
        child: Row(children: [
          SizedBox(
            width: 40,
            height: 40,
            child: thumb != null
                ? ClipRRect(borderRadius: BorderRadius.circular(12), child: base64Image(thumb, fit: BoxFit.cover))
                : IconTile(Icons.upload_file_rounded, tone: failed ? Tone.coral : Tone.blue, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(job.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              Text(status, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: failed ? hc.tone(Tone.coral).ink : hc.ink3)),
            ]),
          ),
          if (job.running)
            const Padding(
              padding: EdgeInsets.all(10),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.4)),
            )
          else ...[
            if (failed)
              IconButton(tooltip: 'Coba lagi', icon: const Icon(Icons.refresh_rounded), onPressed: () => uploadQueue.retry(job.id)),
            IconButton(tooltip: 'Batalkan unggahan', icon: const Icon(Icons.close_rounded), onPressed: () => uploadQueue.cancel(job.id)),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Baris dan kotak berkas
// ---------------------------------------------------------------------------

String _fileMeta(Map<String, dynamic> file) {
  final size = file['size_bytes'];
  return [
    if (file['kind'] == 'link') Uri.tryParse(file['url'] as String? ?? '')?.host ?? 'link',
    if (size is num) formatBytes(size),
    if (file['local_path'] != null) 'offline',
  ].join(' · ');
}

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.file, required this.readOnly, this.selectable = false});

  final Map<String, dynamic> file;
  final bool readOnly;

  /// Di dalam daftar yang bisa dipilih: tahan lama untuk memilih (diatur
  /// BulkItem), menu satu berkas lewat tombol ⋯.
  final bool selectable;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final offline = file['local_path'] != null;
    final meta = _fileMeta(file);
    final thumb = file['thumb_data'] as String?;
    return Pressable(
      onTap: () => openLombaFile(context, file),
      semanticLabel: 'Buka ${file['title']}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          SizedBox(
            width: 40,
            height: 40,
            child: thumb != null
                ? ClipRRect(borderRadius: BorderRadius.circular(12), child: base64Image(thumb, fit: BoxFit.cover))
                : IconTile(fileIcon(file), tone: offline ? Tone.lime : Tone.lavender, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(file['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              if (meta.isNotEmpty)
                Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          CircleIconButton(
            icon: Icons.more_horiz_rounded,
            tooltip: 'Pilihan berkas',
            size: 40,
            onPressed: () => _fileOptions(context, file, readOnly),
          ),
        ]),
      ),
    );
  }
}

/// Berkas dalam tampilan kotak: thumbnail untuk gambar, ikon untuk lainnya.
class FileTile extends StatelessWidget {
  const FileTile({super.key, required this.file});

  final Map<String, dynamic> file;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final thumb = file['thumb_data'] as String?;
    final offline = file['local_path'] != null;
    final tone = offline ? Tone.lime : Tone.lavender;
    return FlatCard(
      onTap: () => openLombaFile(context, file),
      padding: const EdgeInsets.all(8),
      radius: 20,
      semanticLabel: 'Buka ${file['title']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: thumb != null
                ? SizedBox.expand(child: base64Image(thumb, fit: BoxFit.cover))
                : Container(
                    color: hc.tone(tone).soft,
                    child: Center(child: Icon(fileIcon(file), size: 34, color: hc.tone(tone).strong)),
                  ),
          ),
        ),
        const SizedBox(height: 8),
        Text(file['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.labelLarge),
      ]),
    );
  }
}

/// Membuka berkas. Gambar dan PDF tampil di dalam app; link dibuka di app
/// yang sesuai (mis. Google Drive); berkas lain diunduh lalu dibuka dengan
/// app yang terpasang, bukan lewat browser.
Future<void> openLombaFile(BuildContext context, Map<String, dynamic> file) async {
  try {
    if (file['kind'] == 'link') {
      final ok = await launchUrl(Uri.parse(normalizeUrl(file['url'] as String? ?? '')), mode: LaunchMode.externalApplication);
      if (!ok && context.mounted) showMessage(context, 'Link tidak bisa dibuka');
      return;
    }
    if (canPreview(file)) {
      await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => FilePreviewScreen(file: file)));
      return;
    }
    if (file['local_path'] == null) showMessage(context, 'Mengunduh ${file['title'] ?? 'berkas'}…');
    final path = await fileLocalCopy(file);
    final result = await OpenFilex.open(path);
    if (result.type != ResultType.done && context.mounted) {
      showMessage(context, result.type == ResultType.noAppToOpen ? 'Tidak ada app untuk membuka berkas ini' : result.message);
    }
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
  }
}

/// Jalur folder: Berkas › Deliverable › Draf. Ketuk bagian jalur untuk naik.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.cardId, required this.teamId, required this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;
  final String? folderId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final id = folderId;
    if (id == null) return Text('Berkas', style: context.tt.displayLarge);
    return FutureBuilder<Rows>(
      future: folderRepo.path(id),
      builder: (context, snap) {
        final path = snap.data ?? const <Map<String, dynamic>>[];
        final name = path.isEmpty ? 'Folder' : path.last['name'] as String? ?? 'Folder';
        final parents = path.length > 1 ? path.sublist(0, path.length - 1) : const <Map<String, dynamic>>[];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text('Berkas', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
            for (final p in parents) ...[
              Icon(Icons.chevron_right_rounded, size: 16, color: hc.ink3),
              Text(p['name'] as String? ?? '', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
            ],
          ]),
          const SizedBox(height: 4),
          Text(name, style: context.tt.displayLarge),
        ]);
      },
    );
  }

}

/// Menyimpan salinan offline, lalu mengingatkan jika total salinan sudah besar.
Future<void> saveOffline(BuildContext context, Map<String, dynamic> file) async {
  showMessage(context, 'Mengunduh…');
  final ok = await runAction(context, () => offlineFiles.save(file), success: 'Tersimpan offline');
  if (!ok || !context.mounted) return;
  final total = await offlineFiles.watchTotalBytes().first;
  if (total > offlineWarnBytes && context.mounted) {
    showMessage(context, 'Berkas offline sudah ${formatBytes(total)}. Hapus yang tidak perlu di Akun > Data dan sinkron.');
  }
}

Future<void> _fileOptions(BuildContext context, Map<String, dynamic> file, bool readOnly) async {
  final offline = file['local_path'] != null;
  final upload = file['kind'] == 'upload';
  final choice = await showOptionsSheet<String>(
    context,
    title: file['title'] as String? ?? 'Berkas',
    message: file['uploader_name'] == null
        ? null
        : 'Ditambahkan oleh ${file['uploader_name']} · ${formatDate(parseTime(file['created_at']))}',
    options: [
      SheetOption('open', canPreview(file) ? 'Lihat' : 'Buka', Icons.visibility_rounded, tone: Tone.blue),
      if (upload && !offline)
        const SheetOption('offline', 'Simpan offline', Icons.download_for_offline_rounded,
            subtitle: 'Bisa dibuka tanpa sinyal di HP ini', tone: Tone.lime),
      if (offline) const SheetOption('unoffline', 'Hapus salinan offline', Icons.cloud_off_rounded),
      if (!readOnly) const SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
      if (!readOnly) const SheetOption('move', 'Pindahkan ke folder', Icons.drive_file_move_rounded),
      if (!readOnly) const SheetOption('delete', 'Hapus berkas', Icons.delete_outline_rounded, danger: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'open':
      await openLombaFile(context, file);
    case 'offline':
      await saveOffline(context, file);
    case 'unoffline':
      await runAction(context, () => offlineFiles.remove(file['id'] as String), success: 'Salinan offline dihapus');
    case 'rename':
      final value = await askText(context, title: 'Ganti nama berkas', initial: file['title'] as String?);
      if (value != null && value.trim().isNotEmpty && context.mounted) {
        await runAction(context, () => fileRepo.rename(file['id'] as String, value));
      }
    case 'move':
      final target = await pickFolder(context, cardId: file['card_id'] as String, title: 'Pindahkan ke folder');
      if (target != null && context.mounted) {
        await runAction(context, () => folderRepo.moveFile(file['id'] as String, target.isEmpty ? null : target),
            success: 'Berkas dipindahkan');
      }
    case 'delete':
      final ok = await confirmDialog(
        context,
        title: 'Hapus berkas?',
        message: upload ? 'Berkas dihapus untuk semua anggota tim.' : 'Link ini dihapus dari lomba.',
        confirm: 'Hapus',
      );
      if (ok && context.mounted) await runAction(context, () => fileRepo.delete(file), success: 'Berkas dihapus');
  }
}

// ---------------------------------------------------------------------------
// Menambah isi
// ---------------------------------------------------------------------------

/// Tombol + di folder: subfolder, kamera, foto, unggah file, atau link.
Future<void> addFileFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) =>
    uploadChoiceFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, withFolder: true);

/// Pilihan cara menambah berkas (juga dipakai panel tombol +).
Future<void> uploadChoiceFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  bool withFolder = false,
}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Tambah berkas',
    options: [
      if (withFolder) const SheetOption('folder', 'Folder baru', Icons.create_new_folder_rounded, tone: Tone.blue),
      const SheetOption('camera', 'Kamera', Icons.photo_camera_rounded,
          subtitle: 'Potret dokumen atau momen, langsung dikecilkan', tone: Tone.coral),
      const SheetOption('photo', 'Galeri', Icons.add_photo_alternate_rounded,
          subtitle: 'Pilih beberapa foto sekaligus, dikecilkan otomatis', tone: Tone.lime),
      const SheetOption('photo_app', 'Google Photos atau app lain', Icons.photo_library_rounded,
          subtitle: 'Untuk foto yang hanya ada di cloud', tone: Tone.lime),
      const SheetOption('upload', 'Unggah file', Icons.upload_file_rounded,
          subtitle: 'PDF, Word, dan lainnya. Maks. 20 MB', tone: Tone.lime),
      const SheetOption('link', 'Tempel link', Icons.link_rounded,
          subtitle: 'Google Drive atau link lain, cocok untuk file besar', tone: Tone.lavender),
    ],
  );
  if (how == null || !context.mounted) return;
  switch (how) {
    case 'folder':
      final name = await askText(context, title: 'Folder baru', hint: 'Mis. Deliverable', confirm: 'Buat');
      if (name != null && name.trim().isNotEmpty && context.mounted) {
        await runAction(context, () => folderRepo.create(cardId: cardId, teamId: teamId, parentId: folderId, name: name));
      }
    case 'camera':
      await cameraUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'photo':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, source: PhotoSource.galeri);
    case 'photo_app':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, source: PhotoSource.appLain);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'link':
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
  }
}

/// Pesan setelah berkas masuk antrean: online = sedang diunggah, offline =
/// terunggah otomatis nanti. Hasil akhirnya diumumkan lewat pesan global.
void _queuedMessage(BuildContext context, String what) {
  final online = db.currentStatus.connected;
  showMessage(
    context,
    online ? 'Mengunggah $what. Boleh tinggalkan layar ini.' : 'Belum ada internet. $what terunggah otomatis saat online.',
  );
}

/// Memilih lalu mengunggah satu file lewat antrean. Untuk persyaratan,
/// [taskId] diisi dan persyaratannya selesai begitu unggahan berhasil.
Future<void> uploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final fs.XFile? picked;
  try {
    picked = await fs.openFile();
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked == null || !context.mounted) return;
  final file = picked;
  final size = await file.length();
  if (!context.mounted) return;
  if (size > maxUploadBytes) {
    showMessage(context, 'File ${formatBytes(size)}, lebih dari 20 MB. Simpan di Drive lalu tempel link-nya.');
    return;
  }
  final ok = await runAction(
    context,
    () async => uploadQueue.enqueue(
      cardId: cardId,
      teamId: teamId,
      title: title ?? file.name,
      fileName: file.name,
      bytes: await file.readAsBytes(),
      mimeType: file.mimeType,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
  );
  if (ok && context.mounted) _queuedMessage(context, file.name);
}

Future<void> _enqueuePhoto(
  Uint8List original,
  String name, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
  String category = 'dokumentasi',
}) async {
  final small = await compressPhoto(original);
  final bytes = small ?? original;
  final base = name.contains('.') ? name.substring(0, name.lastIndexOf('.')) : name;
  await uploadQueue.enqueue(
    cardId: cardId,
    teamId: teamId,
    title: title ?? base,
    fileName: small == null ? name : '$base.jpg',
    bytes: bytes,
    mimeType: 'image/jpeg',
    category: category,
    taskId: taskId,
    folderId: folderId,
  );
}

/// Memilih beberapa foto, mengecilkannya (sisi terpanjang 1600 px), lalu
/// memasukkannya ke antrean unggah. Tanpa [source], pengguna memilih dulu:
/// galeri HP atau Google Photos/app lain.
Future<void> photoUploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  PhotoSource? source,
}) async {
  final from = source ??
      await showOptionsSheet<PhotoSource>(
        context,
        title: 'Ambil foto dari',
        options: const [
          SheetOption(PhotoSource.galeri, 'Galeri', Icons.add_photo_alternate_rounded,
              subtitle: 'Pilih beberapa foto sekaligus', tone: Tone.lime),
          SheetOption(PhotoSource.appLain, 'Google Photos atau app lain', Icons.photo_library_rounded,
              subtitle: 'Untuk foto yang hanya ada di cloud', tone: Tone.lime),
        ],
      );
  if (from == null || !context.mounted) return;
  final List<PickedPhoto> picked;
  try {
    picked = await pickPhotos(source: from);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked.isEmpty) return;
  if (context.mounted) showMessage(context, 'Menyiapkan ${picked.length} foto…');
  var failed = 0;
  for (final photo in picked) {
    try {
      await _enqueuePhoto(photo.bytes, photo.name, cardId: cardId, teamId: teamId, folderId: folderId);
    } catch (_) {
      failed++;
    }
  }
  if (context.mounted) {
    _queuedMessage(context, failed == 0 ? '${picked.length} foto' : '${picked.length - failed} foto ($failed tidak terbaca)');
  }
}

/// Memotret langsung dari kamera. Untuk persyaratan (mis. foto KTM),
/// [taskId] diisi dan persyaratannya selesai begitu unggahan berhasil.
Future<void> cameraUploadFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final Uint8List? bytes;
  try {
    bytes = await takePhoto();
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (bytes == null || !context.mounted) return;
  final stamp = DateTime.now();
  final name = 'Foto ${formatDate(stamp)} ${stamp.hour.toString().padLeft(2, '0')}.${stamp.minute.toString().padLeft(2, '0')}';
  final ok = await runAction(
    context,
    () => _enqueuePhoto(
      bytes!,
      '$name.jpg',
      cardId: cardId,
      teamId: teamId,
      folderId: folderId,
      taskId: taskId,
      title: title ?? name,
      category: taskId == null ? 'dokumentasi' : 'administrasi',
    ),
  );
  if (ok && context.mounted) _queuedMessage(context, 'foto');
}

/// Pemilih folder tujuan. Mengembalikan id folder, '' untuk akar, atau null jika batal.
Future<String?> pickFolder(
  BuildContext context, {
  required String cardId,
  required String title,
  Set<String> excluded = const {},
}) async {
  final all = await folderRepo.watchAll(cardId).first;
  if (!context.mounted) return null;
  final byParent = <String?, List<Map<String, dynamic>>>{};
  for (final f in all) {
    byParent.putIfAbsent(f['parent_id'] as String?, () => []).add(f);
  }
  final known = all.map((f) => f['id'] as String).toSet();
  // Folder yang induknya belum tersinkron ditampilkan di akar.
  for (final f in all) {
    final parent = f['parent_id'] as String?;
    if (parent != null && !known.contains(parent)) byParent.putIfAbsent(null, () => []).add(f);
  }
  final ordered = <(Map<String, dynamic>, int)>[];
  void walk(String? parent, int depth) {
    for (final f in byParent[parent] ?? const <Map<String, dynamic>>[]) {
      if (excluded.contains(f['id'])) continue;
      ordered.add((f, depth));
      if (depth < 12) walk(f['id'] as String, depth + 1);
    }
  }

  walk(null, 0);
  return showOptionsSheet<String>(
    context,
    title: title,
    options: [
      const SheetOption('', 'Berkas (akar lomba)', Icons.home_rounded, tone: Tone.blue),
      for (final (f, depth) in ordered)
        SheetOption(
          f['id'] as String,
          '${'   ' * depth}${depth > 0 ? '└ ' : ''}${f['name']}',
          Icons.folder_rounded,
          tone: toneFor(f['name'] as String?),
        ),
    ],
  );
}

Future<void> linkFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? folderId,
  String? taskId,
  String? title,
}) async {
  final url = await askText(
    context,
    title: taskId == null ? 'Tempel link' : 'Lampirkan link',
    message: '${title == null ? '' : '"$title". '}Pastikan aksesnya dibuka untuk tim.',
    hint: 'drive.google.com/...',
    confirm: 'Lanjut',
    capitalization: TextCapitalization.none,
    keyboardType: TextInputType.url,
  );
  if (url == null || url.trim().isEmpty || !context.mounted) return;
  final name = title ?? await askText(context, title: 'Nama berkas', hint: 'Mis. Proposal final', confirm: 'Simpan');
  if (name == null || name.trim().isEmpty || !context.mounted) return;
  await runAction(
    context,
    () => fileRepo.attachLink(
      cardId: cardId,
      teamId: teamId,
      title: name,
      url: url,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
    success: taskId == null ? 'Link tersimpan' : 'Terlampir. Persyaratan ditandai selesai.',
  );
}

/// Melampirkan berkas ke persyaratan: foto dari kamera, unggah file, atau
/// tempel link. Berkasnya masuk folder "Administrasi" jika ada.
Future<void> attachFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  required String taskId,
  required String title,
}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Lampirkan',
    message: title,
    options: const [
      SheetOption('camera', 'Foto dengan kamera', Icons.photo_camera_rounded,
          subtitle: 'Cocok untuk KTM, surat, atau bukti bayar', tone: Tone.coral),
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded, subtitle: 'Google Drive atau link lain', tone: Tone.blue),
    ],
  );
  if (how == null || !context.mounted) return;
  final folderId = await folderRepo.findRoot(cardId, 'Administrasi');
  if (!context.mounted) return;
  switch (how) {
    case 'camera':
      await cameraUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
    default:
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  }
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
    this.interactive = true,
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

  /// false = maskot tidak menangkap ketukan (dipakai di dalam tombol, avatar,
  /// dan kartu yang bisa diketuk, supaya ketukan sampai ke tombolnya).
  final bool interactive;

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
        // Tanpa onTap, maskot tidak ikut berebut ketukan dengan tombol di luarnya.
        onTap: widget.interactive && _alive ? _onTap : null,
        behavior: widget.interactive && _alive ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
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

### `lib/ui/notif_check.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../services/device_status.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import 'battery_guide.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Satu layar untuk menjawab "kenapa notifikasinya tidak muncul?": izin,
/// pengingat, penghemat baterai, push dari tim, dan tombol kirim tes.
class NotifCheckScreen extends StatefulWidget {
  const NotifCheckScreen({super.key});

  @override
  State<NotifCheckScreen> createState() => _NotifCheckScreenState();
}

class _NotifCheckScreenState extends State<NotifCheckScreen> with WidgetsBindingObserver {
  bool? _allowed;
  bool? _battery;
  String? _reminder;
  bool _sendingPush = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari setelan HP: baca ulang statusnya.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  Future<void> _load() async {
    final allowed = await notificationsAllowed();
    final battery = await batteryUnrestricted();
    final on = await accountRepo.getSetting(settingReminders);
    final hour = int.tryParse(await accountRepo.getSetting(settingReminderHour) ?? '') ?? 7;
    final days = int.tryParse(await accountRepo.getSetting(settingReminderDays) ?? '') ?? 1;
    if (!mounted) return;
    setState(() {
      _allowed = allowed;
      _battery = battery;
      _reminder = on == 'mati' ? null : 'Jam ${hour.toString().padLeft(2, '0')}.00, H-$days dan di hari-H';
    });
  }

  Future<void> _allow() async {
    final ok = await requestNotificationPermission();
    if (!ok) await openNotificationSettings();
    await _load();
  }

  Future<void> _testLocal() async {
    if (_allowed != true) {
      showMessage(context, 'Izinkan notifikasi dulu, lalu coba lagi.');
      return;
    }
    await showActivityNotification(
      title: 'Notifikasi tes',
      body: 'Pengingat tenggat akan muncul seperti ini.',
      kind: 'deadline',
    );
    if (mounted) showMessage(context, 'Terkirim. Lihat bilah notifikasi di atas layar.');
  }

  Future<void> _testPush() async {
    setState(() => _sendingPush = true);
    final message = await sendTestPush();
    if (!mounted) return;
    setState(() => _sendingPush = false);
    showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pushState = !pushAvailable
        ? _Check.off
        : (pushActive && pushTokenSaved ? _Check.ok : _Check.problem);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
            ),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text('Cek notifikasi', style: context.tt.displayLarge)),
              const Mascot(Pose.mikir, who: Cast.heksa, size: 76),
            ]),
            const SizedBox(height: 6),
            Text(
              'Kalau ada baris merah, notifikasi bisa tidak muncul atau telat. Perbaiki dari atas ke bawah.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
            ),
            const SizedBox(height: 16),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _StatusRow(
                  state: _allowed == null ? _Check.unknown : (_allowed! ? _Check.ok : _Check.problem),
                  title: 'Izin notifikasi',
                  detail: _allowed == false ? 'Diblokir. Semua pengingat dan kabar tim tidak muncul.' : 'Diizinkan',
                  action: _allowed == false ? PillButton(label: 'Izinkan', onPressed: _allow) : null,
                ),
                _StatusRow(
                  state: _reminder == null ? _Check.off : _Check.ok,
                  title: 'Pengingat tenggat',
                  detail: _reminder ?? 'Mati. Nyalakan di Profil > Pengingat deadline.',
                  divider: true,
                ),
                _StatusRow(
                  state: _battery == null ? _Check.unknown : (_battery! ? _Check.ok : _Check.problem),
                  title: 'Penghemat baterai',
                  detail: _battery == true
                      ? 'Tidak dibatasi'
                      : (_battery == false
                          ? 'Dibatasi. Pengingat bisa telat sampai HP dibuka.'
                          : 'Tidak bisa dibaca di HP ini.'),
                  divider: true,
                  action: _battery == true
                      ? null
                      : PillButton(
                          label: 'Panduan',
                          kind: PillKind.soft,
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => const BatteryGuideScreen()),
                          ),
                        ),
                ),
                _StatusRow(
                  state: pushState,
                  title: 'Kabar dari tim',
                  detail: switch (pushState) {
                    _Check.ok => 'Tersambung: ditugaskan, disebut, dan review dikirim ke HP ini.',
                    _Check.off => 'Belum diatur di versi app ini. Pengingat tenggat tetap jalan.',
                    _ => 'Belum tersambung. Buka ulang app saat online.',
                  },
                  divider: true,
                ),
              ]),
            ),
            const SizedBox(height: 16),
            PillButton(
              label: 'Kirim notifikasi tes',
              icon: Icons.notifications_active_rounded,
              kind: PillKind.soft,
              expand: true,
              onPressed: _testLocal,
            ),
            if (pushAvailable) ...[
              const SizedBox(height: 10),
              PillButton(
                label: 'Kirim push tes dari server',
                icon: Icons.cloud_done_rounded,
                kind: PillKind.soft,
                expand: true,
                busy: _sendingPush,
                onPressed: _sendingPush ? null : _testPush,
              ),
              const SizedBox(height: 6),
              Text(
                'Push tes dikirim ke HP ini sendiri, jadi bisa dicoba tanpa HP kedua.',
                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
              ),
            ],
            const SizedBox(height: 10),
            PillButton(
              label: 'Atur per jenis notifikasi',
              icon: Icons.tune_rounded,
              kind: PillKind.ghost,
              expand: true,
              onPressed: openNotificationSettings,
            ),
          ],
        ),
      ),
    );
  }
}

enum _Check { ok, problem, off, unknown }

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.state, required this.title, required this.detail, this.action, this.divider = false});

  final _Check state;
  final String title;
  final String detail;
  final Widget? action;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final (icon, tone, label) = switch (state) {
      _Check.ok => (Icons.check_circle_rounded, Tone.lime, 'Beres'),
      _Check.problem => (Icons.error_rounded, Tone.coral, 'Perlu diperbaiki'),
      _Check.off => (Icons.remove_circle_rounded, Tone.neutral, 'Mati'),
      _Check.unknown => (Icons.help_rounded, Tone.neutral, 'Belum diketahui'),
    };
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (divider) Divider(height: 1, indent: 66, color: hc.line),
      Semantics(
        label: '$title: $label. $detail',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(icon, tone: tone, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.tt.titleSmall),
                const SizedBox(height: 2),
                Text(detail, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ]),
        ),
      ),
    ]);
  }
}
```

### `lib/ui/recap.dart`
```dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart' show base64Image;
import 'theme.dart';
import 'widgets.dart';

/// Recap per lomba dan per tahun: slide penuh layar seperti story.
///
/// Gaya sengaja tenang supaya enak dibagikan: latar warna polos (tanpa
/// gumpalan atau kilau), satu gagasan per slide, angka besar dengan satu
/// kalimat dari data, dan gerak singkat (memudar sambil naik sedikit, angka
/// menghitung). Tanpa huruf berjatuhan, kartu berputar, efek ketik, atau konfeti.
/// Poster terakhir bisa dibagikan sebagai story 9:16 atau kotak 1:1.
/// Jika "Hapus animasi" aktif di HP, slide tampil diam dan maju dengan ketukan.

// ---------------------------------------------------------------------------
// Pintu masuk
// ---------------------------------------------------------------------------

Future<void> openLombaRecap(BuildContext context, String cardId) async {
  final Map<String, dynamic> data;
  try {
    data = await recapRepo.lomba(cardId);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (!context.mounted) return;
  await Navigator.push(
    context,
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => RecapScreen(slides: _lombaSlides(data), shareName: 'recap-lomba'),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ),
  );
}

Future<void> openYearRecap(BuildContext context) async {
  final years = await recapRepo.years();
  if (!context.mounted) return;
  if (years.isEmpty) {
    showMessage(context, 'Belum ada lomba di timmu untuk dibuat recap.');
    return;
  }
  final year = years.length == 1
      ? years.first
      : await showOptionsSheet<int>(
          context,
          title: 'Recap tahun berapa?',
          options: [for (final y in years) SheetOption(y, 'Recap $y', Icons.auto_awesome_rounded, tone: Tone.lime)],
        );
  if (year == null || !context.mounted) return;
  final data = await recapRepo.year(year);
  if (!context.mounted) return;
  await Navigator.push(
    context,
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => RecapScreen(slides: _yearSlides(data), shareName: 'recap-$year'),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ),
  );
}

// ---------------------------------------------------------------------------
// Pemutar
// ---------------------------------------------------------------------------

class RecapSlide {
  const RecapSlide({required this.background, required this.ink, this.seconds = 5.5, this.poster = false, required this.build});

  final Color background;
  final Color ink;
  final double seconds;

  /// Slide terakhir: kartu ringkasan yang bisa dibagikan sebagai gambar.
  final bool poster;
  final Widget Function(BuildContext context, double t) build;
}

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key, required this.slides, required this.shareName});

  final List<RecapSlide> slides;
  final String shareName;

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> with TickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(vsync: this);
  final _posterKey = GlobalKey();
  bool _square = false;
  int _index = 0;
  bool _paused = false;
  bool _still = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _slide.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_still && _index < widget.slides.length - 1) _go(_index + 1);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (still != _still || !_slide.isAnimating && _slide.value == 0) {
      _still = still;
      _start();
    }
  }

  void _start() {
    final s = widget.slides[_index];
    _slide.duration = Duration(milliseconds: (s.seconds * 1000).round());
    if (_still) {
      _slide.value = 1;
    } else {
      _slide.forward(from: 0);
    }
    HapticFeedback.selectionClick();
  }

  void _go(int index) {
    if (index < 0 || index >= widget.slides.length) return;
    setState(() {
      _index = index;
      _paused = false;
    });
    _start();
  }

  void _pause(bool paused) {
    if (_still) return;
    setState(() => _paused = paused);
    if (paused) {
      _slide.stop();
    } else {
      _slide.forward();
    }
  }

  Future<void> _share() async {
    final boundary = _posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _sharing = true);
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('Gambar recap gagal dibuat');
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, '${widget.shareName}.png'));
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(files: [fs.XFile(file.path, mimeType: 'image/png')], text: 'Recap dari Hihu Lomba'));
    } catch (e) {
      if (mounted) showMessage(context, errorMessage(e));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = widget.slides[_index];
    final last = _index == widget.slides.length - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: slide.background.computeLuminance() > 0.5 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: slide.background,
        // SizedBox.expand: body Scaffold hanya diberi batas longgar, jadi tanpa ini
        // Stack menyusut setinggi baris progres dan isi slide tidak kelihatan.
        body: SizedBox.expand(
          child: Stack(children: [
          Positioned.fill(
            child: AnimatedContainer(duration: const Duration(milliseconds: 300), color: slide.background),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final w = MediaQuery.sizeOf(context).width;
                d.localPosition.dx < w / 3 ? _go(_index - 1) : _go(_index + 1);
              },
              onLongPressStart: (_) => _pause(true),
              onLongPressEnd: (_) => _pause(false),
              child: SafeArea(
                child: Padding(
                  // Slide poster diberi ruang bawah untuk pilihan format dan tombol Bagikan.
                  padding: EdgeInsets.fromLTRB(24, 56, 24, slide.poster ? 150 : 24),
                  child: _PosterScope(
                    square: _square,
                    boundary: _posterKey,
                    child: AnimatedBuilder(
                      animation: _slide,
                      builder: (context, _) => slide.build(context, _slide.value),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 0),
              child: Row(children: [
                Expanded(
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, _) => Row(children: [
                      for (var i = 0; i < widget.slides.length; i++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(color: slide.ink.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(2)),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: i < _index ? 1 : (i == _index ? _slide.value : 0),
                              child: Container(decoration: BoxDecoration(color: slide.ink, borderRadius: BorderRadius.circular(2))),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Tutup recap',
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(Icons.close_rounded, color: slide.ink),
                ),
              ]),
            ),
            ),
          ),
          if (_paused)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(child: Icon(Icons.pause_circle_filled_rounded, size: 72, color: slide.ink.withValues(alpha: 0.5))),
              ),
            ),
          if (last)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: SafeArea(
                top: false,
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    ChoicePill(label: 'Story 9:16', selected: !_square, onTap: () => setState(() => _square = false)),
                    const SizedBox(width: 8),
                    ChoicePill(label: 'Kotak 1:1', selected: _square, onTap: () => setState(() => _square = true)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                  Expanded(
                    child: PillButton(
                      label: 'Bagikan',
                      icon: Icons.ios_share_rounded,
                      kind: PillKind.accent,
                      large: true,
                      expand: true,
                      busy: _sharing,
                      onPressed: _share,
                    ),
                  ),
                  const SizedBox(width: 10),
                  CircleIconButton(icon: Icons.replay_rounded, tooltip: 'Putar ulang', size: 56, onPressed: () => _go(0)),
                  ]),
                ]),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bahan tampilan
// ---------------------------------------------------------------------------

/// Kemajuan 0..1 dari bagian [a]..[b] di garis waktu slide.
double seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

int asIntOf(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

const _ink = Brand.ink;
const _lime = Brand.lime;
const _blue = Brand.blue;
const _lavender = Brand.lavender;
const _paper = Color(0xFFF3F3F7);
const _coral = Color(0xFFFF7B67);
const _white = Colors.white;

/// Muncul: memudar masuk sambil naik 14 px. [i] = urutan, jedanya kecil.
Widget _rise(double t, int i, Widget child) {
  final v = seg(t, 0.03 + i * 0.07, 0.28 + i * 0.07);
  return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: child));
}

TextStyle _big(BuildContext context, Color color, double size) =>
    (context.tt.displayLarge ?? const TextStyle()).copyWith(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.02,
      letterSpacing: -size * 0.03,
    );

TextStyle _text(BuildContext context, Color color, {double size = 18, FontWeight weight = FontWeight.w600}) =>
    (context.tt.bodyLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: 1.35);

TextStyle _label(BuildContext context, Color color) => (context.tt.labelMedium ?? const TextStyle())
    .copyWith(color: color, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.6);

/// Label kecil berhuruf kapital di atas tiap slide.
Widget _eyebrow(BuildContext context, double t, String text, Color color) =>
    _rise(t, 0, Text(text.toUpperCase(), style: _label(context, color)));

/// Angka yang menghitung naik dengan pelan lalu berhenti.
class _Count extends StatelessWidget {
  const _Count(this.value, {required this.t, required this.style, this.a = 0.05, this.b = 0.5});

  final int value;
  final double t;
  final TextStyle style;
  final double a;
  final double b;

  @override
  Widget build(BuildContext context) => Text('${(value * seg(t, a, b)).round()}', style: style);
}

/// Angka besar yang mengecil sendiri kalau layarnya sempit.
Widget _hero(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);

Widget _photo(String data, {double radius = 16}) =>
    ClipRRect(borderRadius: BorderRadius.circular(radius), child: SizedBox.expand(child: base64Image(data)));

String _resultWord(Object? result, Object? rank) => switch (result) {
      'juara' => rank is num ? 'Juara ${rank.toInt()}' : 'Juara',
      'finalis' => 'Finalis',
      'tidak_lolos' => 'Belum lolos',
      'batal' => 'Batal',
      _ => 'Masih berjalan',
    };

// ---------------------------------------------------------------------------
// Recap per lomba
// ---------------------------------------------------------------------------

List<RecapSlide> _lombaSlides(Map<String, dynamic> d) {
  final title = d['title'] as String? ?? 'Lomba';
  final team = (d['team_name'] as String? ?? 'Tim').trim();
  final created = parseTime(d['created_at']) ?? DateTime.now();
  final finishedCard = d['status'] == 'selesai';
  final finished = finishedCard ? (parseTime(d['updated_at']) ?? DateTime.now()) : DateTime.now();
  final days = math.max(1, finished.difference(created).inDays + 1);
  final stages = (d['stages'] as List).cast<Map<String, dynamic>>();
  final people = (d['people'] as List).cast<Map<String, dynamic>>();
  final done = asIntOf(d['task_done']);
  final total = asIntOf(d['task_total']);
  final win = d['result'] == 'juara' || d['result'] == 'finalis';
  final kind = cardKindLabels[d['kind']] ?? 'Lomba';
  final decision = (d['decision'] as String?)?.trim();
  final decisionBy = d['decision_by'] as String?;
  final decisionAt = parseTime(d['decision_at']);
  final photos = ((d['photo_list'] as List?) ?? const [])
      .cast<Map<String, dynamic>>()
      .map((p) => p['thumb_data'] as String?)
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .toList();
  final busiest = DateTime.tryParse(d['busiest_day'] as String? ?? '');
  final busiestN = asIntOf(d['busiest_n']);
  final decisions = asIntOf(d['decisions']);
  final passed = stages.where((s) => s['outcome'] == 'lolos').length;
  final stoppedAt = stages.where((s) => s['outcome'] == 'gugur').map((s) => s['title'] as String?).whereType<String>().firstOrNull;
  final now = DateTime.now();
  final next = stages.where((s) => s['outcome'] == null && (parseTime(s['due_at'])?.isAfter(now) ?? false)).firstOrNull;
  final word = _resultWord(d['result'], d['result_rank']);
  final range = '${formatDate(created)} sampai ${finishedCard ? formatDate(finished) : 'hari ini'}';

  // Kalimat penutup dari data lomba ini.
  final closing = switch (d['result']) {
    'juara' || 'finalis' => '$done tugas dan $decisions keputusan dalam $days hari.',
    'tidak_lolos' => stoppedAt != null
        ? 'Berhenti di tahap $stoppedAt. Catatan dan berkasnya tetap tersimpan untuk lomba berikutnya.'
        : 'Catatan dan berkasnya tetap tersimpan untuk lomba berikutnya.',
    'batal' => 'Dibatalkan setelah $days hari, dengan $done tugas sempat selesai.',
    _ => next != null
        ? 'Berikutnya ${next['title']}, ${formatDate(parseTime(next['due_at']))}.'
        : (passed > 0 ? '$passed tahap sudah lolos sejauh ini.' : 'Lomba ini masih berjalan.'),
  };

  return [
    // 1. Sampul.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Recap · $kind', _lime),
        const SizedBox(height: 18),
        _rise(t, 1, Text(title, maxLines: 4, overflow: TextOverflow.ellipsis, style: _big(context, _white, 40))),
        const SizedBox(height: 14),
        _rise(t, 2, Text(team, style: _text(context, _white.withValues(alpha: 0.7), size: 18))),
        const SizedBox(height: 24),
        if (photos.isNotEmpty) Expanded(child: _rise(t, 3, _photo(photos.first, radius: 22))) else const Spacer(),
        const SizedBox(height: 20),
        _rise(
          t,
          4,
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Text(range, style: _text(context, _white.withValues(alpha: 0.7), size: 16))),
            if (photos.isEmpty)
              const Mascot(Pose.halo, who: Cast.koko, size: 88, animate: false, interactive: false, props: false, onDark: true),
          ]),
        ),
      ]),
    ),
    // 2. Durasi.
    RecapSlide(
      background: _blue,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Durasi', _white.withValues(alpha: 0.8)),
        const Spacer(),
        _rise(t, 1, _hero(_Count(days, t: t, style: _big(context, _white, 168)))),
        _rise(t, 1, Text('hari', style: _big(context, _white, 44))),
        const SizedBox(height: 24),
        _rise(t, 2, Text('$range.', style: _text(context, _white, size: 18))),
        if (busiest != null && busiestN > 0) ...[
          const SizedBox(height: 6),
          _rise(
            t,
            3,
            Text('Hari tersibuk ${formatDate(busiest)}: $busiestN tugas beres.',
                style: _text(context, _lime, size: 18, weight: FontWeight.w800)),
          ),
        ],
        const Spacer(flex: 2),
      ]),
    ),
    // 3. Tahapan.
    RecapSlide(
      background: _paper,
      ink: _ink,
      build: (context, t) {
        final shown = stages.take(6).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Tahapan', _ink.withValues(alpha: 0.55)),
          const SizedBox(height: 14),
          _rise(
            t,
            1,
            Text(
              shown.isEmpty ? 'Belum ada tahapan tercatat' : '$passed dari ${stages.length} tahap lolos',
              style: _big(context, _ink, 36),
            ),
          ),
          const SizedBox(height: 26),
          for (var i = 0; i < shown.length; i++)
            _rise(
              t,
              i + 2,
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.12)))),
                child: Row(children: [
                  _StageChip(shown[i]['outcome'] as String?),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(shown[i]['title'] as String? ?? '',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 10),
                  Text(formatDate(parseTime(shown[i]['due_at'])), style: _text(context, _ink.withValues(alpha: 0.55), size: 14)),
                ]),
              ),
            ),
        ]);
      },
    ),
    // 4. Tugas dan kontribusi.
    RecapSlide(
      background: _lime,
      ink: _ink,
      build: (context, t) {
        final top = people.isEmpty ? 1 : math.max(1, asIntOf(people.first['n']));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Tugas', _ink.withValues(alpha: 0.6)),
          const SizedBox(height: 10),
          _rise(
            t,
            1,
            _hero(Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              _Count(done, t: t, style: _big(context, _ink, 120)),
              Text(' / $total', style: _big(context, _ink.withValues(alpha: 0.45), 44)),
            ])),
          ),
          _rise(t, 1, Text('tugas selesai', style: _text(context, _ink, size: 20, weight: FontWeight.w800))),
          const SizedBox(height: 30),
          if (people.isEmpty)
            _rise(t, 2, Text('Tandai tugas selesai supaya kontribusi tiap orang terlihat di sini.', style: _text(context, _ink)))
          else
            for (var i = 0; i < people.length && i < 5; i++)
              _rise(
                t,
                i + 2,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(people[i]['name'] as String? ?? '',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w800)),
                      ),
                      Text('${asIntOf(people[i]['n'])}', style: _text(context, _ink, size: 17, weight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, box) => Container(
                        height: 8,
                        width: box.maxWidth * (asIntOf(people[i]['n']) / top) * seg(t, 0.25 + i * 0.07, 0.7 + i * 0.07),
                        decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ]),
                ),
              ),
        ]);
      },
    ),
    // 5. Jejak: catatan, keputusan, berkas, foto.
    RecapSlide(
      background: _ink,
      ink: _white,
      seconds: 6,
      build: (context, t) {
        Widget stat(int i, int value, String label) => Expanded(
              child: _rise(
                t,
                i,
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Count(value, t: t, a: 0.08 + i * 0.05, b: 0.45 + i * 0.05, style: _big(context, _lime, 44)),
                  const SizedBox(height: 2),
                  Text(label, style: _text(context, _white.withValues(alpha: 0.65), size: 15)),
                ]),
              ),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Jejak tim', _lime),
          const SizedBox(height: 20),
          Row(children: [stat(1, asIntOf(d['notes']), 'catatan'), stat(2, decisions, 'keputusan')]),
          const SizedBox(height: 18),
          Row(children: [stat(3, asIntOf(d['files']), 'berkas'), stat(4, asIntOf(d['photos']), 'foto')]),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 24),
            _rise(
              t,
              5,
              SizedBox(
                height: 104,
                child: Row(children: [
                  for (var i = 0; i < photos.length && i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _photo(photos[i], radius: 14)),
                  ],
                ]),
              ),
            ),
          ],
          const SizedBox(height: 28),
          if (decision != null && decision.isNotEmpty)
            _rise(
              t,
              6,
              Container(
                padding: const EdgeInsets.only(left: 14),
                decoration: const BoxDecoration(border: Border(left: BorderSide(color: _lime, width: 3))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('KEPUTUSAN', style: _label(context, _lime)),
                  const SizedBox(height: 6),
                  Text(decision, maxLines: photos.isEmpty ? 5 : 3, overflow: TextOverflow.ellipsis, style: _text(context, _white, size: 18)),
                  if (decisionBy != null) ...[
                    const SizedBox(height: 6),
                    Text('$decisionBy${decisionAt == null ? '' : ', ${formatDate(decisionAt)}'}',
                        style: _text(context, _white.withValues(alpha: 0.6), size: 14)),
                  ],
                ]),
              ),
            ),
          const Spacer(),
        ]);
      },
    ),
    // 6. Hasil.
    RecapSlide(
      background: win ? _lime : _lavender,
      ink: _ink,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Hasil', _ink.withValues(alpha: 0.6)),
        const Spacer(),
        _rise(t, 1, _hero(Text(word, style: _big(context, _ink, 76)))),
        const SizedBox(height: 18),
        _rise(t, 2, Text(closing, style: _text(context, _ink, size: 20, weight: FontWeight.w700))),
        const Spacer(),
        Align(
          alignment: Alignment.bottomRight,
          child: _rise(
            t,
            3,
            Mascot(win ? Pose.juara : Pose.senang, who: Cast.koko, size: 104, animate: false, interactive: false, props: false, onDark: false),
          ),
        ),
      ]),
    ),
    // 7. Poster untuk dibagikan.
    RecapSlide(
      background: _paper,
      ink: _ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _rise(
        t,
        0,
        _Poster(
          eyebrow: '$team · $kind',
          title: title,
          badge: word,
          win: win,
          photo: photos.firstOrNull,
          stats: [('$days', 'hari'), ('$done', 'tugas'), ('$decisions', 'keputusan')],
        ),
      ),
    ),
  ];
}

/// Status tahap dalam pil kecil: Lolos, Gugur, atau Menanti.
class _StageChip extends StatelessWidget {
  const _StageChip(this.outcome);

  final String? outcome;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (outcome) {
      'lolos' => ('Lolos', _lime, _ink),
      'gugur' => ('Gugur', _coral, _ink),
      _ => ('Menanti', _white, _ink),
    };
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: outcome == null ? Border.all(color: _ink.withValues(alpha: 0.2)) : null,
      ),
      child: Text(label, style: _text(context, fg, size: 13, weight: FontWeight.w800)),
    );
  }
}

// ---------------------------------------------------------------------------
// Recap per tahun
// ---------------------------------------------------------------------------

List<RecapSlide> _yearSlides(Map<String, dynamic> d) {
  final year = d['year'] as int;
  final lomba = (d['lomba'] as List).cast<Map<String, dynamic>>();
  final perMonth = (d['per_month'] as List).cast<int>();
  final mates = (d['mates'] as List).cast<Map<String, dynamic>>();
  final name = (d['my_name'] as String? ?? '').trim().split(' ').first;
  final tasks = perMonth.fold<int>(0, (a, b) => a + b);
  final wins = lomba.where((l) => l['result'] == 'juara').toList();
  final finalis = lomba.where((l) => l['result'] == 'finalis').length;
  final lost = lomba.where((l) => l['result'] == 'tidak_lolos' || l['result'] == 'batal').length;
  final running = lomba.where((l) => l['status'] != 'selesai').length;
  final peak = perMonth.isEmpty ? 0 : perMonth.reduce(math.max);
  final bestMonth = tasks == 0 ? -1 : perMonth.indexOf(peak);
  final photos = ((d['photo_list'] as List?) ?? const [])
      .cast<Map<String, dynamic>>()
      .map((p) => p['thumb_data'] as String?)
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .toList();
  const months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
  const longMonths = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  final kinds = <String, int>{};
  for (final l in lomba) {
    kinds.update(l['kind'] as String? ?? 'lainnya', (v) => v + 1, ifAbsent: () => 1);
  }
  final badge = wins.isNotEmpty ? '${wins.length}× juara' : (finalis > 0 ? '$finalis× finalis' : '${lomba.length} lomba');

  return [
    // 1. Sampul.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Recap tahunan', _lime),
        const Spacer(),
        _rise(t, 1, _hero(Text('$year', style: _big(context, _lime, 150)))),
        const SizedBox(height: 10),
        _rise(t, 2, Text(name.isEmpty ? 'Lomba-lombamu tahun ini' : 'Lomba-lomba $name tahun ini', style: _text(context, _white, size: 22, weight: FontWeight.w700))),
        const Spacer(),
        _rise(
          t,
          3,
          const Align(
            alignment: Alignment.bottomRight,
            child: MascotGroup([(Cast.semi, Pose.halo), (Cast.heksa, Pose.senang), (Cast.koko, Pose.senang)], size: 120, onDark: true, animate: false),
          ),
        ),
      ]),
    ),
    // 2. Jumlah lomba dan jenisnya.
    RecapSlide(
      background: _blue,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Lomba', _white.withValues(alpha: 0.8)),
        const Spacer(),
        _rise(t, 1, _hero(_Count(lomba.length, t: t, style: _big(context, _white, 168)))),
        _rise(t, 1, Text('lomba diikuti bersama tim', style: _text(context, _white, size: 20, weight: FontWeight.w800))),
        const SizedBox(height: 24),
        for (final (i, e) in kinds.entries.indexed)
          _rise(
            t,
            i + 2,
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: _white.withValues(alpha: 0.2)))),
              child: Row(children: [
                Expanded(child: Text(cardKindLabels[e.key] ?? e.key, style: _text(context, _white, size: 18))),
                Text('${e.value}', style: _text(context, _lime, size: 18, weight: FontWeight.w800)),
              ]),
            ),
          ),
        const Spacer(),
      ]),
    ),
    // 3. Hasil.
    RecapSlide(
      background: _lime,
      ink: _ink,
      build: (context, t) {
        final rows = [('Juara', wins.length), ('Finalis', finalis), ('Belum lolos', lost), ('Masih berjalan', running)];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Hasil', _ink.withValues(alpha: 0.6)),
          const SizedBox(height: 14),
          _rise(t, 1, Text(badge[0].toUpperCase() + badge.substring(1), style: _big(context, _ink, 52))),
          const SizedBox(height: 24),
          for (final (i, r) in rows.indexed)
            _rise(
              t,
              i + 2,
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.15)))),
                child: Row(children: [
                  Expanded(child: Text(r.$1, style: _text(context, _ink, size: 18))),
                  Text('${r.$2}', style: _text(context, _ink, size: 18, weight: FontWeight.w800)),
                ]),
              ),
            ),
          const SizedBox(height: 18),
          for (final (i, w) in wins.take(3).indexed)
            _rise(
              t,
              i + 6,
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${w['title']}${w['result_rank'] is num ? ', juara ${(w['result_rank'] as num).toInt()}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(context, _ink, size: 16, weight: FontWeight.w700),
                ),
              ),
            ),
        ]);
      },
    ),
    // 4. Tugas per bulan.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Tugas', _lime),
        const SizedBox(height: 10),
        _rise(t, 1, _hero(_Count(tasks, t: t, style: _big(context, _lime, 120)))),
        _rise(t, 1, Text('tugas kamu selesaikan', style: _text(context, _white, size: 20, weight: FontWeight.w800))),
        const Spacer(),
        SizedBox(
          height: 170,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var m = 0; m < 12; m++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Container(
                      height: 4 + 130 * (peak == 0 ? 0 : perMonth[m] / peak) * seg(t, 0.2 + m * 0.025, 0.6 + m * 0.025),
                      decoration: BoxDecoration(
                        color: m == bestMonth ? _lime : _white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(months[m], style: _text(context, _white.withValues(alpha: 0.6), size: 12, weight: FontWeight.w700)),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        if (bestMonth >= 0)
          _rise(t, 3, Text('Paling sibuk di ${longMonths[bestMonth]}: $peak tugas.', style: _text(context, _white, size: 18, weight: FontWeight.w700))),
      ]),
    ),
    // 5. Rekan setim.
    RecapSlide(
      background: _lavender,
      ink: _ink,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Rekan setim', _ink.withValues(alpha: 0.6)),
        const SizedBox(height: 14),
        _rise(
          t,
          1,
          Text(mates.isEmpty ? 'Belum ada tugas rekan yang tercatat selesai' : 'Yang paling banyak membereskan tugas',
              style: _big(context, _ink, 32)),
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < mates.length && i < 5; i++)
          _rise(
            t,
            i + 2,
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.12)))),
              child: Row(children: [
                SizedBox(width: 28, child: Text('${i + 1}', style: _text(context, _ink.withValues(alpha: 0.5), size: 16, weight: FontWeight.w800))),
                Avatar(mates[i]['name'] as String?, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(mates[i]['name'] as String? ?? '',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w700)),
                ),
                Text('${asIntOf(mates[i]['n'])} tugas', style: _text(context, _ink, size: 15, weight: FontWeight.w800)),
              ]),
            ),
          ),
      ]),
    ),
    // 6. Poster.
    RecapSlide(
      background: _paper,
      ink: _ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _rise(
        t,
        0,
        _Poster(
          eyebrow: name.isEmpty ? 'Recap tahunan' : 'Recap tahunan $name',
          title: 'Tahun $year',
          badge: badge[0].toUpperCase() + badge.substring(1),
          win: wins.isNotEmpty || finalis > 0,
          photo: photos.firstOrNull,
          stats: [('${lomba.length}', 'lomba'), ('$tasks', 'tugas'), ('${asIntOf(d['stages_passed'])}', 'tahap lolos')],
        ),
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Poster
// ---------------------------------------------------------------------------

/// Format poster (9:16 atau 1:1) dan kunci gambar untuk dibagikan, diteruskan
/// dari layar recap ke poster di slide terakhir.
class _PosterScope extends InheritedWidget {
  const _PosterScope({required this.square, required this.boundary, required super.child});

  final bool square;
  final GlobalKey boundary;

  static _PosterScope? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_PosterScope>();

  @override
  bool updateShouldNotify(_PosterScope old) => old.square != square || old.boundary != boundary;
}

/// Kartu ringkasan yang dibagikan: judul, hasil, foto dokumentasi (atau trio
/// maskot), dan tiga angka. Rapi di story 9:16 maupun kotak 1:1.
class _Poster extends StatelessWidget {
  const _Poster({required this.eyebrow, required this.title, required this.badge, required this.win, required this.stats, this.photo});

  final String eyebrow;
  final String title;
  final String badge;
  final bool win;
  final List<(String, String)> stats;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final scope = _PosterScope.of(context);
    final square = scope?.square ?? false;
    final image = photo;
    return Center(
      child: AspectRatio(
        aspectRatio: square ? 1 : 9 / 16,
        child: RepaintBoundary(
          key: scope?.boundary,
          child: Container(
            padding: EdgeInsets.all(square ? 18 : 22),
            decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(28)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('HIHU LOMBA', style: _label(context, _lime)),
                const Spacer(),
                Text('RECAP', style: _label(context, _white.withValues(alpha: 0.5))),
              ]),
              SizedBox(height: square ? 12 : 20),
              Text(title, maxLines: square ? 2 : 3, overflow: TextOverflow.ellipsis, style: _big(context, _white, square ? 24 : 30)),
              const SizedBox(height: 6),
              Text(eyebrow, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _white.withValues(alpha: 0.6), size: 13)),
              SizedBox(height: square ? 10 : 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: win ? _lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: win ? null : Border.all(color: _white.withValues(alpha: 0.4)),
                ),
                child: Text(badge, style: _big(context, win ? _ink : _white, square ? 18 : 22)),
              ),
              SizedBox(height: square ? 12 : 18),
              Expanded(
                child: image != null
                    ? _photo(image, radius: 18)
                    : const Center(
                        child: MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)],
                            size: 110, onDark: true, animate: false),
                      ),
              ),
              SizedBox(height: square ? 12 : 18),
              Row(children: [
                for (final (value, label) in stats)
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(value, style: _big(context, _lime, square ? 22 : 28)),
                      const SizedBox(height: 2),
                      Text(label, style: _text(context, _white.withValues(alpha: 0.6), size: 12)),
                    ]),
                  ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}
```

### `lib/ui/reminder_prompt.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../services/reminders.dart';
import 'mascot.dart';
import 'widgets.dart';

const _askedKey = 'izin_notifikasi_ditanya';

/// Meminta izin notifikasi sekali saja, dengan alasan yang jelas: setelah
/// masuk (home_shell.dart), atau saat memasang deadline kalau sebelumnya terlewat.
Future<void> askReminderPermissionOnce(BuildContext context) async {
  if ((await accountRepo.getSetting(settingReminders)) == 'mati') return;
  if ((await accountRepo.getSetting(_askedKey)) == '1') return;
  if (await notificationsAllowed()) return;
  await accountRepo.setSetting(_askedKey, '1');
  if (!context.mounted) return;
  final ok = await confirmDialog(
    context,
    title: 'Nyalakan notifikasi?',
    message: 'Supaya kamu tahu saat ditugaskan, disebut di catatan, dan sehari sebelum tenggat. '
        'Tiap jenis bisa dimatikan sendiri di Profil > Cek notifikasi.',
    confirm: 'Nyalakan',
    danger: false,
    pose: Pose.halo,
    who: Cast.heksa,
  );
  if (!ok) return;
  await requestNotificationPermission();
  await rescheduleReminders();
}
```

### `lib/ui/steppers.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import '../services/links.dart';
import 'card_screen.dart';
import 'import_ai.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kerangka stepper layar penuh: progres di atas, satu pertanyaan per langkah,
/// tombol utama di jangkauan jempol (Hick's Law, Goal-Gradient Effect).
class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.step,
    required this.total,
    required this.title,
    required this.subtitle,
    required this.mascot,
    required this.child,
    required this.nextLabel,
    required this.onNext,
    this.onBack,
    this.busy = false,
    this.secondary,
  });

  final int step;
  final int total;
  final String title;
  final String subtitle;
  final Widget mascot;
  final Widget child;
  final String nextLabel;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final bool busy;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
            child: Row(children: [
              CircleIconButton(
                icon: onBack == null ? Icons.close_rounded : Icons.arrow_back_rounded,
                tooltip: onBack == null ? 'Tutup' : 'Kembali',
                onPressed: onBack ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 14),
              Expanded(child: ProgressSegments(done: step + 1, total: total)),
              const SizedBox(width: 12),
              Text('${step + 1}/$total', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(step),
                padding: const EdgeInsets.fromLTRB(hPage, 18, hPage, 24),
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(child: Text(title, style: context.tt.displayLarge)),
                    mascot,
                  ]),
                  const SizedBox(height: 6),
                  Text(subtitle, style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
                  const SizedBox(height: 20),
                  child,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (secondary != null) ...[secondary!, const SizedBox(height: 8)],
              PillButton(
                label: nextLabel,
                icon: Icons.arrow_forward_rounded,
                kind: PillKind.accent,
                large: true,
                expand: true,
                busy: busy,
                onPressed: onNext,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buat tim: nama → logo → undang
// ---------------------------------------------------------------------------

class CreateTeamStepper extends StatefulWidget {
  const CreateTeamStepper({super.key});

  @override
  State<CreateTeamStepper> createState() => _CreateTeamStepperState();
}

class _CreateTeamStepperState extends State<CreateTeamStepper> {
  final _name = TextEditingController();
  int _step = 0;
  String? _logo;
  String? _teamId;
  String? _code;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    String? id;
    final ok = await runAction(context, () async => id = await teamRepo.createTeam(_name.text.trim()));
    if (!mounted) return;
    if (!ok || id == null) {
      setState(() => _busy = false);
      return;
    }
    final teamId = id!;
    if (_logo != null) {
      try {
        await lombaExtras.setTeamLogo(teamId, _logo);
      } catch (_) {
        // Logo bisa dipasang lagi dari halaman tim.
      }
    }
    String? code;
    try {
      code = await lombaExtras.joinCode(teamId);
    } catch (_) {}
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = false;
      _teamId = teamId;
      _code = code;
      _step = 2;
    });
  }

  void _finish() {
    final teamId = _teamId;
    if (teamId == null) return;
    Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final name = _name.text.trim();
    switch (_step) {
      case 0:
        return _StepFrame(
          step: 0,
          total: 3,
          title: 'Nama tim',
          subtitle: 'Nama yang dikenal anggota. Satu tim bisa ikut banyak lomba.',
          mascot: const Mascot(Pose.halo, who: Cast.semi, size: 76),
          nextLabel: 'Lanjut',
          onNext: name.isEmpty ? null : () => setState(() => _step = 1),
          child: TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            style: context.tt.titleLarge,
            decoration: fieldDecoration(context, hint: 'Mis. Tim Riset Kampus'),
            onSubmitted: (_) {
              if (_name.text.trim().isNotEmpty) setState(() => _step = 1);
            },
          ),
        );
      case 1:
        return _StepFrame(
          step: 1,
          total: 3,
          title: 'Logo tim',
          subtitle: 'Opsional. Muncul di halaman tim dan recap. Bisa diganti kapan saja.',
          mascot: const Mascot(Pose.senang, who: Cast.semi, size: 76),
          nextLabel: _logo == null ? 'Lewati dan buat tim' : 'Buat tim',
          busy: _busy,
          onBack: _busy ? null : () => setState(() => _step = 0),
          onNext: _busy ? null : _create,
          child: Center(
            child: Column(children: [
              Pressable(
                onTap: () async {
                  final logo = await pickLogo(context);
                  if (logo != null && mounted) setState(() => _logo = logo);
                },
                semanticLabel: 'Pilih logo tim',
                child: LogoBadge(
                  data: _logo,
                  size: 140,
                  radius: 36,
                  fallback: Container(
                    decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(36), border: Border.all(color: hc.line)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.add_photo_alternate_rounded, size: 36, color: hc.ink3),
                      const SizedBox(height: 6),
                      Text('Pilih gambar', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(name, style: context.tt.titleLarge),
              if (_logo != null)
                TextButton(onPressed: () => setState(() => _logo = null), child: const Text('Hapus logo')),
            ]),
          ),
        );
      default:
        final code = _code;
        final message = code == null ? null : inviteMessage(what: 'tim $name', codeOrToken: code);
        return _StepFrame(
          step: 2,
          total: 3,
          title: 'Ajak anggota',
          subtitle: 'Kirim undangan ke grup WA tim. Anggota memasang app, masuk, lalu membuka link-nya.',
          mascot: const MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)], size: 96),
          nextLabel: 'Selesai, buka tim',
          onNext: _finish,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FlatCard(
              color: hc.anchor,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Kode tim', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
                const SizedBox(height: 4),
                Text(
                  code == null ? 'Menunggu…' : (code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code),
                  style: context.tt.displayMedium?.copyWith(color: Brand.lime, letterSpacing: 4),
                ),
                const SizedBox(height: 4),
                Text(
                  code == null ? 'Kode tampil di halaman tim setelah tersinkron.' : 'Berlaku sampai ketua menggantinya.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            if (message != null)
              Wrap(spacing: 8, runSpacing: 8, children: [
                PillButton(
                  label: 'Kirim lewat WA',
                  icon: Icons.send_rounded,
                  kind: PillKind.primary,
                  onPressed: () async {
                    final ok = await shareToWhatsApp(message);
                    if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                  },
                ),
                PillButton(
                  label: 'Salin undangan',
                  icon: Icons.content_copy_rounded,
                  kind: PillKind.soft,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: message));
                    if (context.mounted) showMessage(context, 'Undangan disalin');
                  },
                ),
              ]),
          ]),
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Lomba baru: jenis → detail → tahapan → bagi tugas → cek
// ---------------------------------------------------------------------------

class NewLombaStepper extends StatefulWidget {
  const NewLombaStepper({super.key, required this.teams, this.teamId, this.withImport = false});

  /// Tim yang bisa dipilih (anggota aktif).
  final Rows teams;
  final String? teamId;

  /// Langsung membuka bedah guidebook dengan AI.
  final bool withImport;

  @override
  State<NewLombaStepper> createState() => _NewLombaStepperState();
}

class _NewLombaStepperState extends State<NewLombaStepper> {
  static const _total = 5;
  final _title = TextEditingController();
  final _organizer = TextEditingController();
  final _link = TextEditingController();
  final _target = TextEditingController();
  int _step = 0;
  late String? _teamId = widget.teamId ?? (widget.teams.length == 1 ? widget.teams.first['id'] as String : null);
  String _kind = 'karya_tulis';
  GuidebookImport? _imported;
  List<ImportedStage> _stages = templateFor('karya_tulis').stages.map((s) => ImportedStage(s, null)).toList();
  final Map<String, String> _assign = {};
  bool _busy = false;

  /// Template tim yang dipakai (null = template bawaan jenis lomba).
  String? _templateId;
  TeamTemplateData? _template;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    if (widget.withImport) WidgetsBinding.instance.addPostFrameCallback((_) => _importGuidebook());
  }

  @override
  void dispose() {
    _title.dispose();
    _organizer.dispose();
    _link.dispose();
    _target.dispose();
    super.dispose();
  }

  void _setKind(String kind) {
    setState(() {
      _kind = kind;
      _templateId = null;
      _template = null;
      if (_imported == null || _imported!.stages.isEmpty) {
        _stages = templateFor(kind).stages.map((s) => ImportedStage(s, null)).toList();
      }
    });
  }

  void _useTemplate(Map<String, dynamic> row) {
    final data = TemplateRepository.parse(row);
    if (data == null) {
      showMessage(context, 'Template ini rusak. Hapus lalu simpan ulang dari lombanya.');
      return;
    }
    setState(() {
      _templateId = row['id'] as String;
      _template = data;
      _kind = data.kind;
      if (_imported == null || _imported!.stages.isEmpty) {
        _stages = data.structure.stages.map((s) => ImportedStage(s, null)).toList();
      }
      if (_organizer.text.trim().isEmpty) _organizer.text = data.fields['organizer'] ?? '';
      if (_link.text.trim().isEmpty) _link.text = data.fields['guidebook_url'] ?? '';
    });
  }

  Future<void> _templateOptions(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final choice = await showOptionsSheet<String>(
      context,
      title: row['name'] as String? ?? 'Template',
      options: const [
        SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
        SheetOption('delete', 'Hapus template', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    if (choice == 'rename') {
      final name = await askText(context, title: 'Nama template', initial: row['name'] as String?, confirm: 'Simpan');
      if (name != null && mounted) await runAction(context, () => templateRepo.rename(id, name));
    } else {
      final ok = await confirmDialog(context,
          title: 'Hapus template "${row['name']}"?', message: 'Lomba yang sudah dibuat dari template ini tidak berubah.', confirm: 'Hapus');
      if (!ok || !mounted) return;
      if (await runAction(context, () => templateRepo.delete(id), success: 'Template dihapus') && _templateId == id && mounted) {
        _setKind(_kind);
      }
    }
  }

  Future<void> _importGuidebook() async {
    final result = await Navigator.push<GuidebookImport>(
      context,
      MaterialPageRoute(builder: (_) => const ImportGuidebookScreen()),
    );
    if (result == null || !mounted) return;
    setState(() {
      _imported = result;
      if (result.kind != null) _kind = result.kind!;
      if ((result.title ?? '').isNotEmpty) _title.text = result.title!;
      if ((result.organizer ?? '').isNotEmpty) _organizer.text = result.organizer!;
      if ((result.guidebookUrl ?? '').isNotEmpty) _link.text = result.guidebookUrl!;
      _stages = result.stages.isNotEmpty
          ? List.of(result.stages)
          : templateFor(_kind).stages.map((s) => ImportedStage(s, null)).toList();
      _step = 1;
    });
    showMessage(context, 'Terisi dari guidebook. Cek lagi tiap langkah.');
  }

  Future<void> _create() async {
    final teamId = _teamId;
    if (teamId == null) return;
    setState(() => _busy = true);
    String? cardId;
    final ok = await runAction(context, () async {
      final id = await cardRepo.createCard(teamId: teamId, title: _title.text.trim(), kind: _kind, custom: _template);
      cardId = id;
      await lombaExtras.setupNewLomba(
        cardId: id,
        teamId: teamId,
        stages: _stages,
        fields: {
          if (_organizer.text.trim().isNotEmpty) 'organizer': _organizer.text.trim(),
          if (_link.text.trim().isNotEmpty) 'guidebook_url': _link.text.trim(),
          if (_target.text.trim().isNotEmpty) 'target': _target.text.trim(),
        },
        imported: _imported,
        assignments: _assign,
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final id = cardId;
    if (ok && id != null) {
      HapticFeedback.mediumImpact();
      Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: id)));
    }
  }

  void _back() => setState(() => _step--);

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => _kindStep(context),
      1 => _detailStep(context),
      2 => _stageStep(context),
      3 => _assignStep(context),
      _ => _reviewStep(context),
    };
  }

  Widget _kindStep(BuildContext context) {
    final hc = context.hc;
    return _StepFrame(
      step: 0,
      total: _total,
      title: 'Lomba apa?',
      subtitle: 'Jenisnya menentukan tahapan, tugas, dan persyaratan awal.',
      mascot: const Mascot(Pose.mikir, who: Cast.koko, size: 76),
      nextLabel: 'Lanjut',
      onNext: _teamId == null ? null : () => setState(() => _step = 1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onTap: _importGuidebook,
          semanticLabel: 'Isi otomatis dari guidebook dengan AI',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(hRadius)),
            child: Row(children: [
              const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Punya guidebook?', style: context.tt.titleMedium?.copyWith(color: hc.onAnchor)),
                  Text('Isi otomatis pakai AI: tahapan, tanggal, persyaratan, kriteria.',
                      style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: hc.onAnchor),
            ]),
          ),
        ),
        if (_imported != null) ...[
          const SizedBox(height: 8),
          const Tag('Terisi dari guidebook', tone: Tone.lime, icon: Icons.check_rounded, strong: true),
        ],
        if (widget.teamId == null && widget.teams.length > 1) ...[
          const SizedBox(height: 20),
          Text('Untuk tim', style: context.tt.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in widget.teams)
              ChoicePill(
                label: t['name'] as String? ?? 'Tim',
                leading: TeamAvatar(name: t['name'] as String?, logo: t['logo_data'] as String?, size: 22, radius: 11),
                selected: _teamId == t['id'],
                onTap: () => setState(() => _teamId = t['id'] as String),
              ),
          ]),
        ],
        Live<Rows>(
          stream: templateRepo.watchMine,
          builder: (context, templates) {
            if (templates.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 20),
              Text('Template tim', style: context.tt.titleSmall),
              Text('Ketuk ⋯ untuk ganti nama atau hapus.', style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
              const SizedBox(height: 8),
              for (final t in templates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Expanded(
                    child: _ChoiceCard(
                      title: t['name'] as String? ?? 'Template',
                      subtitle: [
                        if (widget.teams.length > 1) t['team_name'] as String? ?? '',
                        (TemplateRepository.parse(t)?.structure.stages ?? const <String>[]).join(' → '),
                      ].where((x) => x.isNotEmpty).join(' · '),
                      visual: kindVisual(t['kind'] as String?),
                      selected: _templateId == t['id'],
                      onTap: () => _useTemplate(t),
                    ),
                    ),
                    IconButton(
                      tooltip: 'Pilihan template',
                      icon: const Icon(Icons.more_horiz_rounded),
                      onPressed: () => _templateOptions(t),
                    ),
                  ]),
                ),
            ]);
          },
        ),
        const SizedBox(height: 20),
        Text(_templateId == null ? 'Jenis lomba' : 'Atau pakai template bawaan', style: context.tt.titleSmall),
        const SizedBox(height: 8),
        for (final e in cardKindLabels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ChoiceCard(
              title: e.value,
              subtitle: templateFor(e.key).stages.join(' → '),
              visual: kindVisual(e.key),
              selected: _templateId == null && _kind == e.key,
              onTap: () => _setKind(e.key),
            ),
          ),
      ]),
    );
  }

  Widget _detailStep(BuildContext context) {
    return _StepFrame(
      step: 1,
      total: _total,
      title: 'Detail lomba',
      subtitle: 'Cukup nama dulu; sisanya bisa dilengkapi nanti.',
      mascot: const Mascot(Pose.baca, who: Cast.koko, size: 76),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: _title.text.trim().isEmpty ? null : () => setState(() => _step = 2),
      busy: _busy,
      // Jalur cepat: tahapan bawaan tanpa tanggal, bisa dilengkapi di halaman lomba.
      secondary: TextButton.icon(
        onPressed: _title.text.trim().isEmpty || _busy ? null : _create,
        icon: const Icon(Icons.bolt_rounded),
        label: const Text('Buat sekarang, lengkapi nanti'),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _title,
          onChanged: (_) => setState(() {}),
          autofocus: _title.text.isEmpty,
          textCapitalization: TextCapitalization.sentences,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Nama lomba', hint: 'Mis. LKTI OLIVIA 2027'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _organizer,
          textCapitalization: TextCapitalization.words,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Penyelenggara', hint: 'Opsional'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Link guidebook', hint: 'Opsional'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _target,
          textCapitalization: TextCapitalization.sentences,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Target tim', hint: 'Mis. Lolos final'),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in const ['Lolos final', 'Juara 1', 'Juara 1–3', 'Belajar dulu'])
            ChoicePill(label: t, selected: _target.text == t, onTap: () => setState(() => _target.text = t)),
        ]),
      ]),
    );
  }

  Widget _stageStep(BuildContext context) {
    final hc = context.hc;
    return _StepFrame(
      step: 2,
      total: _total,
      title: 'Tahapan',
      subtitle: 'Isi tanggal dari guidebook supaya pengingat dan timeline jalan. Tahap bisa satu tanggal atau periode (mis. 7–14 Sep). Yang belum tahu boleh dikosongkan.',
      mascot: const Mascot(Pose.mikir, who: Cast.heksa, size: 76),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: () => setState(() => _step = 3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < _stages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              radius: 20,
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: hc.tone(Tone.blue).soft, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: context.tt.labelMedium?.copyWith(color: hc.tone(Tone.blue).ink)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_stages[i].title, style: context.tt.titleSmall),
                    Text(
                      _stages[i].due == null
                          ? 'Belum bertanggal'
                          : (_stages[i].start != null
                              ? formatPeriod(_stages[i].start, _stages[i].due)
                              : formatDate(_stages[i].due, withTime: _stages[i].due!.hour != 23)),
                      style: context.tt.bodySmall?.copyWith(color: _stages[i].due == null ? hc.ink3 : hc.tone(Tone.blue).ink),
                    ),
                  ]),
                ),
                CircleIconButton(
                  icon: Icons.date_range_rounded,
                  tooltip: 'Atur tanggal atau periode',
                  size: 40,
                  onPressed: () async {
                    final s = _stages[i];
                    final picked = await pickStageSchedule(context, title: s.title, start: s.start, due: s.due);
                    if (picked != null && mounted) {
                      setState(() => _stages[i] = ImportedStage(s.title, picked.$2, start: picked.$1, criteria: s.criteria, deliverables: s.deliverables));
                    }
                  },
                ),
                CircleIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Hapus tahap',
                  size: 40,
                  onPressed: () => setState(() => _stages.removeAt(i)),
                ),
              ]),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            label: 'Tambah tahap',
            icon: Icons.add_rounded,
            kind: PillKind.soft,
            onPressed: () async {
              final name = await askText(context, title: 'Tahap baru', hint: 'Mis. Technical meeting', confirm: 'Tambah');
              if (name != null && name.trim().isNotEmpty && mounted) setState(() => _stages.add(ImportedStage(name.trim(), null)));
            },
          ),
        ),
      ]),
    );
  }

  Widget _assignStep(BuildContext context) {
    final teamId = _teamId;
    final categories = [
      ...(_template?.structure ?? templateFor(_kind)).categories,
      if (_imported != null && _imported!.deliverables.isNotEmpty) 'Berkas wajib',
    ];
    return _StepFrame(
      step: 3,
      total: _total,
      title: 'Bagi tugas',
      subtitle: 'Pilih penanggung jawab tiap kategori. Semua tugas di kategori itu langsung jadi miliknya.',
      mascot: const MascotGroup([(Cast.semi, Pose.senang), (Cast.koko, Pose.halo)], size: 84),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: () => setState(() => _step = 4),
      secondary: TextButton(
        onPressed: () => setState(() {
          _assign.clear();
          _step = 4;
        }),
        child: const Text('Nanti saja'),
      ),
      child: teamId == null
          ? const SizedBox.shrink()
          : Live<Rows>(
              stream: () => teamRepo.watchMembers(teamId),
              builder: (context, all) {
                final members = all.where((m) => m['status'] == 'aktif').toList();
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < categories.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          IconTile(categoryVisual(categories[i], i).icon, tone: categoryVisual(categories[i], i).tone, size: 30),
                          const SizedBox(width: 8),
                          Text(categories[i], style: context.tt.titleSmall),
                        ]),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final m in members)
                            ChoicePill(
                              label: m['user_id'] == currentUserId ? 'Aku' : (m['display_name'] as String? ?? 'Anggota'),
                              selected: _assign[categories[i]] == m['user_id'],
                              onTap: () => setState(() {
                                final id = m['user_id'] as String;
                                if (_assign[categories[i]] == id) {
                                  _assign.remove(categories[i]);
                                } else {
                                  _assign[categories[i]] = id;
                                }
                              }),
                            ),
                        ]),
                      ]),
                    ),
                  if (members.length <= 1)
                    Text('Anggota lain muncul di sini setelah bergabung ke tim.',
                        style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
                ]);
              },
            ),
    );
  }

  Widget _reviewStep(BuildContext context) {
    final hc = context.hc;
    final template = _template?.structure ?? templateFor(_kind);
    final team = widget.teams.where((t) => t['id'] == _teamId).toList();
    final dated = _stages.where((s) => s.due != null).length;
    final imported = _imported;
    final extra = imported == null ? 0 : imported.requirements.length + imported.deliverables.length;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Icon(icon, size: 20, color: hc.ink2),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: context.tt.bodyLarge)),
          ]),
        );
    return _StepFrame(
      step: 4,
      total: _total,
      title: 'Siap?',
      subtitle: 'Semua bisa diubah lagi di halaman lomba.',
      mascot: const MascotGroup([(Cast.heksa, Pose.juara), (Cast.semi, Pose.senang), (Cast.koko, Pose.juara)], size: 96),
      nextLabel: 'Buat lomba',
      busy: _busy,
      onBack: _busy ? null : _back,
      onNext: _busy ? null : _create,
      child: FlatCard(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_title.text.trim(), style: context.tt.titleLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(cardKindLabels[_kind] ?? 'Lomba', tone: kindVisual(_kind).tone, icon: kindVisual(_kind).icon),
            if (team.isNotEmpty)
              Tag(team.first['name'] as String? ?? '',
                  leading: TeamAvatar(
                      name: team.first['name'] as String?, logo: team.first['logo_data'] as String?, size: 18, radius: 9)),
          ]),
          const SizedBox(height: 16),
          line(Icons.flag_rounded, '${_stages.length} tahap, $dated sudah bertanggal'),
          line(Icons.checklist_rounded, '${template.tasks.length + extra} tugas dan persyaratan dari template${imported == null ? '' : ' + guidebook'}'),
          line(Icons.person_rounded, _assign.isEmpty ? 'Penanggung jawab diatur nanti' : '${_assign.length} kategori sudah ada PJ'),
          if (imported != null && imported.criteria.isNotEmpty) line(Icons.table_chart_rounded, '${imported.criteria.length} kriteria penilaian'),
          if (_target.text.trim().isNotEmpty) line(Icons.emoji_events_rounded, 'Target: ${_target.text.trim()}'),
        ]),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.title, required this.subtitle, required this.visual, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final Visual visual;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: title,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 42, strong: selected),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleSmall),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          if (selected) Icon(Icons.check_circle_rounded, color: hc.ink),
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
import '../services/links.dart';
import 'bulk_actions.dart';
import 'flows.dart';
import 'kit.dart';
import 'decisions_screen.dart';
import 'gallery.dart';
import 'lomba_extras.dart';
import 'manage.dart';
import 'member_card.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
import 'sync_sheet.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Tab "Tim": tim milikku sebagai map berwarna (model mental: tim = map berisi
/// lomba), plus lomba dari tim lain tempat aku tamu atau pembimbing.
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _selection = SelectionController<Rec>();
  final _actions = teamActions();
  Rows _teams = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionScope<Rec>(
      controller: _selection,
      actions: _actions,
      noun: 'tim',
      all: () => {for (final t in _teams) t['id'] as String: t},
      child: SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: teamRepo.watchMyTeamsSummary,
          builder: (context, teams) {
            _teams = teams;
            _selection.sync({for (final t in teams) t['id'] as String: t});
            return ListView(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
            children: [
              Appear(
                index: 0,
                child: ScreenTitle('Tim', subtitle: teams.isEmpty ? null : '${teams.length} tim', trailing: [if (teams.isNotEmpty) PickButton<Rec>(controller: _selection), const ProfileButton()]),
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
                    for (final t in teams)
                      BulkItem<Rec>(
                        controller: _selection,
                        id: t['id'] as String,
                        item: t,
                        radius: 26,
                        child: _TeamFolder(team: t),
                      ),
                  ]),
                ),
              if (teams.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Tahan lama sebuah tim untuk ganti nama, logo, keluar, atau bubarkan.',
                      style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
                ),
              const _SharedCards(),
            ],
          );
          },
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
        // Foto/logo tim selalu tampil di daftar; tanpa logo, inisial berwarna.
        TeamAvatar(name: name, logo: team['logo_data'] as String?, size: 40, radius: 12),
        const SizedBox(height: 10),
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
  final _selection = SelectionController<Rec>();
  final _actions = lombaActions();
  Rows _list = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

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
              if (team == null) return const _TeamWaiting();
              return Live<Rows>(
                stream: () => cardRepo.watchTeamCards(widget.teamId),
                builder: (context, cards) {
                  final list = cards.where(_matches).toList();
                  _list = list;
                  _selection.sync({for (final c in cards) c['id'] as String: c});
                  final wins = cards.where((c) => c['result'] == 'juara' || c['result'] == 'finalis').toList();
                  return SelectionScope<Rec>(
                    controller: _selection,
                    actions: _actions,
                    noun: 'lomba',
                    all: () => {for (final c in _list) c['id'] as String: c},
                    child: Stack(children: [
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
                            icon: Icons.gavel_rounded,
                            tooltip: 'Keputusan tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => TeamDecisionsScreen(teamId: widget.teamId)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleIconButton(
                            icon: Icons.photo_library_rounded,
                            tooltip: 'Galeri tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => GalleryScreen(teamId: widget.teamId, title: 'Galeri ${team['name'] ?? 'tim'}'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleIconButton(
                            icon: Icons.delete_outline_rounded,
                            tooltip: 'Tempat sampah',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => TrashScreen(teamId: widget.teamId)),
                            ),
                          ),
                          const SizedBox(width: 8),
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
                          child: Live<String?>(
                            stream: () => teamRepo.watchMyRole(widget.teamId),
                            builder: (context, role) {
                              final leader = role == 'ketua';
                              final logo = team['logo_data'] as String?;
                              return Row(children: [
                                if (logo != null || leader) ...[
                                  Pressable(
                                    onTap: leader
                                        ? () => logoFlow(context,
                                            hasLogo: logo != null, save: (data) => lombaExtras.setTeamLogo(widget.teamId, data))
                                        : null,
                                    semanticLabel: leader ? 'Atur logo tim' : 'Logo tim',
                                    child: LogoBadge(
                                      data: logo,
                                      size: 56,
                                      radius: 18,
                                      fallback: Container(
                                        decoration: BoxDecoration(
                                          color: hc.card,
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(color: hc.line),
                                        ),
                                        child: Icon(Icons.add_photo_alternate_rounded, color: hc.ink3),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Text(team['name'] as String? ?? 'Tim', style: context.tt.displayLarge, maxLines: 3),
                                ),
                              ]);
                            },
                          ),
                        ),
                        const SizedBox(height: 8),
                        Appear(index: 1, child: _JoinCodeChip(code: team['join_code'] as String? ?? '')),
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
                        _Workload(teamId: widget.teamId),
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
                              onTap: () {
                                _selection.clear();
                                setState(() => _filter = f);
                              },
                            ),
                        ]),
                        const SizedBox(height: 14),
                        if (cards.isEmpty)
                          const EmptyState(
                            pose: Pose.mikir,
                            who: Cast.semi,
                            title: 'Belum ada lomba',
                            message: 'Tambahkan lomba yang sedang diincar tim ini lewat tombol di bawah.',
                          )
                        else if (list.isEmpty)
                          EmptyState(
                            compact: true,
                            pose: Pose.tidur,
                            who: Cast.semi,
                            title: 'Kosong',
                            message: _filter == _TeamFilter.arsip ? 'Belum ada lomba yang diarsipkan.' : 'Belum ada lomba di sini.',
                          )
                        else
                          for (var i = 0; i < list.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Appear(
                                index: i + 2,
                                child: BulkItem<Rec>(
                                  controller: _selection,
                                  id: list[i]['id'] as String,
                                  item: list[i],
                                  radius: 28,
                                  child: CompetitionCard(
                                    card: list[i],
                                    showTeam: false,
                                    onTap: () => openCard(context, list[i]['id'] as String),
                                  ),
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
                          label: 'Lomba baru',
                          icon: Icons.add_rounded,
                          kind: PillKind.accent,
                          large: true,
                          expand: true,
                          onPressed: () => startNewCard(context, teamId: widget.teamId),
                        ),
                      ),
                    ),
                  ]),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Tim sudah dibuat di server, tapi datanya belum sampai di HP (sinkron
/// belum berhasil). Lebih jujur daripada halaman tim kosong tanpa nama.
class _TeamWaiting extends StatelessWidget {
  const _TeamWaiting();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        const SizedBox(height: 24),
        EmptyState(
          pose: Pose.mikir,
          who: Cast.semi,
          title: 'Data tim belum sampai',
          message: 'Timnya sudah tersimpan di server. Isinya muncul di sini setelah sinkron berhasil.',
          action: PillButton(
            label: 'Lihat status sinkron',
            icon: Icons.sync_problem_rounded,
            kind: PillKind.soft,
            onPressed: () => showSyncSheet(context),
          ),
        ),
      ],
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
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key, required this.teamId});

  final String teamId;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String get teamId => widget.teamId;
  final _selection = SelectionController<Rec>();
  late final _actions = memberActions(widget.teamId);
  Rows _manageable = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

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
      message: 'Kamu tidak bisa melihat lomba tim ini lagi sampai bergabung kembali.',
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
      body: SelectionScope<Rec>(
        controller: _selection,
        actions: _actions,
        noun: 'anggota',
        all: () => {for (final m in _manageable) m['user_id'] as String: m},
        child: SafeArea(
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
                        'Kirim link undangan ke anggota baru, atau minta mereka mengetik kode ini di tombol + > Gabung.',
                        style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
                      ),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        PillButton(
                          label: 'Kirim lewat WA',
                          icon: Icons.send_rounded,
                          kind: PillKind.accent,
                          onPressed: () async {
                            final name = rows.first['name'] as String? ?? 'tim';
                            final ok = await shareToWhatsApp(inviteMessage(what: 'tim $name', codeOrToken: code));
                            if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                          },
                        ),
                        PillButton(
                          label: 'Salin',
                          icon: Icons.content_copy_rounded,
                          kind: PillKind.onAnchor,
                          onPressed: () async {
                            final name = rows.first['name'] as String? ?? 'tim';
                            await Clipboard.setData(ClipboardData(text: inviteMessage(what: 'tim $name', codeOrToken: code)));
                            if (context.mounted) showMessage(context, 'Undangan disalin');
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
                  _manageable = myRole == 'ketua' ? activeMembers.where((m) => m['user_id'] != currentUserId).toList() : const [];
                  _selection.sync({for (final m in _manageable) m['user_id'] as String: m});
                  Widget row(Map<String, dynamic> m) {
                    final me = m['user_id'] == currentUserId;
                    final canManage = myRole == 'ketua' && m['status'] == 'aktif' && !me;
                    return BulkItem<Rec>(
                      controller: _selection,
                      id: m['user_id'] as String,
                      item: m,
                      enabled: canManage,
                      row: true,
                      radius: 16,
                      child: Pressable(
                      onTap: () => showMemberCard(context, userId: m['user_id'] as String, teamId: teamId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          Avatar(m['display_name'] as String?, userId: m['user_id'] as String?, size: 44),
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
                          if (canManage)
                            CircleIconButton(
                              icon: Icons.more_horiz_rounded,
                              tooltip: 'Kelola anggota',
                              size: 40,
                              onPressed: () => _memberActions(context, m),
                            ),
                        ]),
                      ),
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
              if (myRole == 'ketua') ...[
                const SizedBox(height: 10),
                PillButton(
                  label: 'Bubarkan tim',
                  icon: Icons.delete_forever_rounded,
                  kind: PillKind.soft,
                  expand: true,
                  onPressed: () async {
                    final rows = await teamRepo.watchTeam(teamId).first;
                    if (rows.isEmpty || !context.mounted) return;
                    final done = await disbandTeamFlow(context, teamId: teamId, name: rows.first['name'] as String? ?? '');
                    if (done && context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ],
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// Beban kerja anggota: tugas aktif, lewat tenggat, dan tenggat minggu ini.
/// Membantu ketua membagi tugas dengan adil.
class _Workload extends StatelessWidget {
  const _Workload({required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    return Live<List<Workload>>(
      stream: () => peopleRepo.watchWorkload(teamId),
      builder: (context, rows) {
        if (rows.length < 2 && (rows.isEmpty || rows.first.open == 0)) return const SizedBox.shrink();
        final hc = context.hc;
        final most = rows.map((r) => r.open).fold<int>(0, (a, b) => a > b ? a : b);
        final idle = rows.where((r) => r.open == 0).map((r) => r.name ?? 'Anggota').toList();
        final uneven = most >= 3 && idle.isNotEmpty;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SectionTitle('Beban kerja'),
          FlatCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final r in rows)
                Pressable(
                  onTap: () => showMemberCard(context, userId: r.userId, teamId: teamId),
                  semanticLabel: '${r.name ?? 'Anggota'}, ${r.open} tugas aktif',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Avatar(r.name, userId: r.userId, size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                              child: Text(r.userId == currentUserId ? 'Kamu' : (r.name ?? 'Anggota'),
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                            ),
                            Text('${r.open} aktif', style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
                          ]),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: Stack(children: [
                              Container(height: 8, color: hc.muted),
                              FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: most == 0 ? 0 : r.open / most,
                                child: Container(
                                  height: 8,
                                  color: r.overdue > 0 ? hc.tone(Tone.coral).strong : hc.tone(Tone.blue).strong,
                                ),
                              ),
                            ]),
                          ),
                          if (r.overdue > 0 || r.thisWeek > 0 || r.done > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (r.overdue > 0) '${r.overdue} lewat tenggat',
                                if (r.thisWeek > 0) '${r.thisWeek} tenggat minggu ini',
                                if (r.done > 0) '${r.done} selesai',
                              ].join(' · '),
                              style: context.tt.bodySmall?.copyWith(color: r.overdue > 0 ? hc.tone(Tone.coral).ink : hc.ink3),
                            ),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ),
              if (uneven) ...[
                const SizedBox(height: 6),
                Text(
                  'Belum rata: ${idle.take(2).join(', ')}${idle.length > 2 ? ' dan lainnya' : ''} belum pegang tugas aktif.',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink2),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}
```

### `lib/ui/today_screen.dart`
```dart
import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/schedule.dart';
import '../domain/stages.dart';
import '../update/update_check.dart';
import 'activity_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'parts.dart';
import 'search_screen.dart';
import 'timeline_screen.dart';
import 'task_sheet.dart';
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
          title: 'Tugasmu habis', message: 'Semua tugas yang dibagi ke kamu sudah selesai.', who: Cast.heksa);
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
            stream: teamRepo.watchMyTeams,
            builder: (context, teams) => Live<int>(
              stream: todayRepo.watchActiveCount,
              builder: (context, activeCount) => Live<Rows>(
            stream: todayRepo.watchMyOpenTasks,
            builder: (context, tasks) => Live<Rows>(
              stream: todayRepo.watchUpcomingStages,
              builder: (context, stages) {
                final shown = _allTasks ? tasks : tasks.take(_taskLimit).toList();
                final top = <Widget>[
                  Appear(index: 0, child: const _Header()),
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
                ];
                // Belum punya tim: satu sambutan saja, tanpa bagian kosong.
                if (teams.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
                    children: [...top, const _ReviewQueue(), const Appear(index: 1, child: _Welcome())],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
                  children: [
                    ...top,
                    Appear(index: 1, child: _Hero(name: name, tasks: tasks, stages: stages, activeCount: activeCount)),
                    // Belum ada lomba berjalan: satu ajakan, bukan tiga bagian kosong.
                    if (activeCount == 0) ...[
                      const SizedBox(height: 12),
                      const Appear(index: 2, child: _StartLomba()),
                    ],
                    if (tasks.isNotEmpty) ...[
                      Appear(
                        index: 2,
                        child: SectionTitle(
                          'Tugasku',
                          count: tasks.length,
                          action: tasks.length > _taskLimit ? (_allTasks ? 'Ringkas' : 'Semua') : null,
                          onAction: () => setState(() => _allTasks = !_allTasks),
                        ),
                      ),
                      const SwipeTip(),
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
                    ],
                    const _ReviewQueue(),
                    // Tahap aktif tiap lomba: fokus tahap langsung terlihat.
                    const _StageNow(),
                    const _Unassigned(),
                    // Bagian tanpa isi disembunyikan.
                    if (stages.isNotEmpty) ...[
                      Appear(index: 4, child: const SectionTitle('Deadline terdekat')),
                      Appear(index: 5, child: _Deadlines(stages: stages)),
                    ],
                    const Appear(index: 6, child: _Pinned()),
                    const _Activity(),
                  ],
                );
              },
            ),
          ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _myTaskRow(Map<String, dynamic> t, int openCount) {
    final needs = asInt(t['requires_attachment']) == 1;
    final attach = () => attachFlow(
          context,
          cardId: t['card_id'] as String,
          teamId: t['team_id'] as String,
          taskId: t['id'] as String,
          title: t['title'] as String? ?? '',
        );
    return SwipeTask(
      id: t['id'] as String,
      onRight: needs ? attach : () => _toggle(t, true, openCount),
      rightLabel: needs ? 'Lampirkan' : 'Selesai',
      rightIcon: needs ? Icons.attach_file_rounded : Icons.check_rounded,
      onLeft: () => postponeTaskFlow(context, t),
      leftLabel: postponeLabel(parseTime(t['due_at'])),
      child: TaskRow(
      title: t['title'] as String? ?? '',
      done: false,
      needsAttachment: needs,
      onToggle: (v) => _toggle(t, v, openCount),
      onAttach: attach,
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
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final now = DateTime.now();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('Hari ini', style: context.tt.displayLarge)),
        CircleIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Cari',
          size: 44,
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
        ),
        const SizedBox(width: 6),
        // Lonceng menggantikan ikon jadwal; jadwal dibuka dari judul "Tahap
        // sekarang" dan dari panel tombol +.
        const ActivityBell(),
        const SizedBox(width: 12),
        const ProfileButton(),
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
  const _Hero({required this.name, required this.tasks, required this.stages, required this.activeCount});

  final String? name;
  final Rows tasks;
  final Rows stages;

  /// Jumlah lomba yang masih berjalan.
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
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

    // Fakta paling mendesak dulu: jumlah tugas dan yang lewat tenggat, lalu
    // tahap terdekat di baris sendiri. Tanpa sapaan supaya cepat dibaca.
    final spans = <InlineSpan>[];
    if (open == 0 && next == null) {
      if (activeCount == 0) {
        spans.addAll([hi('Belum ada lomba berjalan.'), plain(' Tambah lomba lewat tombol +.')]);
      } else {
        spans.addAll([hi('Belum ada tugas untukmu.'), plain(' Tugas yang dibagi ke kamu muncul di sini.')]);
      }
    } else {
      if (open > 0) {
        spans.addAll([hi('$open tugas', Brand.lime), plain(' untukmu')]);
        if (overdue > 0) spans.addAll([plain(', '), hi('$overdue lewat tenggat', coral)]);
        spans.add(plain('.'));
      } else {
        spans.add(plain('Tugasmu sudah beres.'));
      }
      if (next != null && nextDue != null) {
        spans.addAll([
          plain('\n'),
          hi(next['title'] as String? ?? 'Tahap berikutnya'),
          plain(' · ${next['card_title'] as String? ?? 'lomba'}, '),
          hi(relativeDays(nextDue), nextDue.isBefore(now) ? coral : null),
          plain('.'),
        ]);
      }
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
    if (stages.isEmpty) return const SizedBox.shrink();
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

/// Lomba yang sedang berjalan, digeser ke samping: beranda tidak kosong
/// walau belum ada tugas yang ditugaskan ke kamu.
/// Kartu "Tahap sekarang": satu baris per lomba berjalan berisi tahap aktif,
/// goal-nya, sisa hari, dan progres tugas tahap itu. Menggantikan carousel
/// lomba yang tinggi supaya Tugasku tetap di atas.
class _StageNow extends StatelessWidget {
  const _StageNow();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: todayRepo.watchStageNow,
      builder: (context, rows) {
        final byCard = <String, List<Map<String, dynamic>>>{};
        for (final r in rows) {
          byCard.putIfAbsent(r['card_id'] as String, () => []).add(r);
        }
        final items = <CurrentStage>[];
        for (final stages in byCard.values) {
          final pick = pickCurrentStage(stages, manualId: stages.first['current_stage_id'] as String?);
          if (pick.stage != null) items.add(pick);
        }
        if (items.isEmpty) return const SizedBox.shrink();
        DateTime keyOf(CurrentStage c) => parseTime(c.stage!['due_at']) ?? DateTime(9999);
        items.sort((a, b) => keyOf(a).compareTo(keyOf(b)));
        final shown = items.take(4).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(
            'Tahap sekarang',
            count: items.length,
            action: 'Jadwal',
            onAction: () => openTimeline(context, title: 'Jadwalku'),
          ),
          FlatCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < shown.length; i++) ...[
                if (i > 0) Divider(height: 1, color: hc.line),
                _stageRow(context, shown[i]),
              ],
            ]),
          ),
        ]);
      },
    );
  }

  Widget _stageRow(BuildContext context, CurrentStage pick) {
    final hc = context.hc;
    final s = pick.stage!;
    final kind = kindVisual(s['kind'] as String?);
    final done = asInt(s['done']);
    final total = asInt(s['total']);
    final goal = (s['goal'] as String? ?? '').trim();
    final due = parseTime(s['due_at']);
    return Pressable(
      onTap: () => openCard(context, s['card_id'] as String),
      semanticLabel: '${s['card_title'] ?? 'Lomba'}, tahap ${s['title'] ?? ''}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(kind.icon, tone: kind.tone, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s['card_title'] as String? ?? 'Lomba',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              const SizedBox(height: 2),
              Text(
                pick.waiting ? '${s['title'] ?? 'Tahap'} · menunggu hasil' : '${s['title'] ?? 'Tahap'}${total > 0 ? ' · $done/$total tugas' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.bodySmall?.copyWith(color: hc.ink2),
              ),
              if (goal.isNotEmpty)
                Text('Goal: $goal', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              if (total > 0) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: done / total,
                    minHeight: 5,
                    backgroundColor: hc.muted,
                    color: hc.tone(kind.tone).strong,
                  ),
                ),
              ],
            ]),
          ),
          const SizedBox(width: 8),
          if (!pick.waiting && due != null) dueTag(due),
        ]),
      ),
    );
  }
}

/// Tugas yang belum punya penanggung jawab: ajakan membagi tugas.
class _Unassigned extends StatelessWidget {
  const _Unassigned();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<String?>(
      stream: () => accountRepo.watchSetting(_dismissKey),
      builder: (context, dismissedRaw) => Live<Rows>(
      stream: activityRepo.watchUnassigned,
      builder: (context, all) {
        // Ditutup per lomba; muncul lagi kalau jumlah tugas tanpa PJ bertambah.
        final dismissed = _decodeDismissed(dismissedRaw);
        final rows = all.where((r) => asInt(r['n']) > (dismissed[r['id']] ?? 0)).toList();
        if (rows.isEmpty) return const SizedBox.shrink();
        final total = rows.fold<int>(0, (s, r) => s + asInt(r['n']));
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FlatCard(
            color: hc.tone(Tone.coral).soft,
            padding: const EdgeInsets.all(14),
            onTap: () async {
              final cardId = rows.length == 1
                  ? rows.first['id'] as String
                  : await showOptionsSheet<String>(
                      context,
                      title: 'Bagi tugas di lomba mana?',
                      options: [
                        for (final r in rows)
                          SheetOption(r['id'] as String, r['title'] as String? ?? 'Lomba', Icons.emoji_events_rounded,
                              subtitle: '${asInt(r['n'])} tugas belum ada PJ', tone: Tone.coral),
                      ],
                    );
              if (cardId != null && context.mounted) await openCard(context, cardId);
            },
            child: Row(children: [
              const IconTile(Icons.person_search_rounded, tone: Tone.coral, size: 40, strong: true),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$total tugas belum ada penanggung jawab${rows.length > 1 ? ' di ${rows.length} lomba' : ''}. Bagi sekarang?',
                  style: context.tt.titleSmall?.copyWith(color: hc.tone(Tone.coral).ink),
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                icon: Icon(Icons.close_rounded, color: hc.tone(Tone.coral).ink),
                onPressed: () {
                  final next = {...dismissed, for (final r in rows) r['id'] as String: asInt(r['n'])};
                  accountRepo.setSetting(_dismissKey, jsonEncode(next));
                },
              ),
            ]),
          ),
        );
      },
      ),
    );
  }

  static const _dismissKey = 'tutup_tanpa_pj';

  static Map<String, int> _decodeDismissed(String? raw) {
    if (raw == null) return const {};
    try {
      final m = jsonDecode(raw);
      if (m is Map) return {for (final e in m.entries) '${e.key}': e.value is int ? e.value as int : 0};
    } catch (_) {}
    return const {};
  }
}

/// Apa yang baru di tim: catatan, tugas selesai, dan berkas dari beberapa hari terakhir.
class _Activity extends StatelessWidget {
  const _Activity();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: activityRepo.watchRecent,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(
            'Aktivitas terbaru',
            action: 'Semua',
            onAction: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ActivityScreen())),
          ),
          FlatCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 58, color: hc.line),
                InkWell(
                  onTap: () => openCard(context, rows[i]['card_id'] as String),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Avatar(rows[i]['who'] as String?, userId: rows[i]['who_id'] as String?, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_activityLine(rows[i]), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium),
                          Text(
                            '${rows[i]['card_title'] ?? ''} · ${relativeTime(parseTime(rows[i]['at']))}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}

String _activityLine(Map<String, dynamic> r) {
  final who = r['who_id'] == currentUserId ? 'Kamu' : (r['who'] as String? ?? 'Seseorang');
  final text = (r['text'] as String? ?? '').replaceAll('\n', ' ');
  return switch (r['type']) {
    'catatan' => switch (r['sub']) {
        'keputusan' => '$who memutuskan: $text',
        'masukan' => '$who memberi masukan: $text',
        _ => '$who menulis: $text',
      },
    'selesai' => '$who menyelesaikan "$text"',
    'berkas' => '$who menambah berkas "$text"',
    _ => text,
  };
}

/// "3 jam lalu", "kemarin", atau tanggal.
String relativeTime(DateTime? t) {
  if (t == null) return '';
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return 'baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays == 1) return 'kemarin';
  return '${diff.inDays} hari lalu';
}

/// Untuk pembimbing: tugas yang minta direview dan belum diberi masukan.
class _ReviewQueue extends StatelessWidget {
  const _ReviewQueue();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: todayRepo.watchReviewQueue,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Minta review', count: rows.length),
          FlatCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 66, color: context.hc.line),
                Pressable(
                  onTap: () => openCard(context, rows[i]['card_id'] as String),
                  semanticLabel: 'Review ${rows[i]['title']}',
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Row(children: [
                      const IconTile(Icons.rate_review_rounded, tone: Tone.lavender, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(rows[i]['title'] as String? ?? 'Tugas', style: context.tt.titleSmall),
                          Text(
                            '${rows[i]['card_title'] ?? 'Lomba'} · diminta ${rows[i]['requester_name'] ?? 'anggota'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
                          ),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: context.hc.ink3),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}

class _Pinned extends StatelessWidget {
  const _Pinned();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: todayRepo.watchPinnedCards,
      builder: (context, cards) {
        // Kosong = tidak ditampilkan sama sekali; pin dikenalkan lewat ikonnya
        // di halaman lomba.
        if (cards.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Di-pin', count: cards.length),
          TwoColumnGrid(children: [
            for (final c in cards) _PinnedFolder(card: c),
          ]),
        ]);
      },
    );
  }
}

/// Sambutan saat belum punya tim: satu ajakan dengan dua jalan.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(
          child: MascotGroup([(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)], size: 130),
        ),
        const SizedBox(height: 16),
        Text('Mulai dari tim', textAlign: TextAlign.center, style: context.tt.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Buat tim lalu bagikan kodenya, atau masukkan kode dari ketuamu. Lomba, tugas, dan deadline tim muncul di sini.',
          textAlign: TextAlign.center,
          style: context.tt.bodyLarge?.copyWith(color: context.hc.ink3),
        ),
        const SizedBox(height: 18),
        PillButton(
          label: 'Buat tim',
          icon: Icons.group_add_rounded,
          kind: PillKind.accent,
          large: true,
          expand: true,
          onPressed: () => createTeamFlow(context),
        ),
        const SizedBox(height: 10),
        PillButton(
          label: 'Gabung dengan kode',
          icon: Icons.key_rounded,
          kind: PillKind.soft,
          expand: true,
          onPressed: () => joinFlow(context),
        ),
      ]),
    );
  }
}

/// Sudah punya tim tapi belum ada lomba berjalan: satu tombol.
class _StartLomba extends StatelessWidget {
  const _StartLomba();

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Row(children: [
        const IconTile(Icons.emoji_events_rounded, tone: Tone.lime, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Tahap, tugas, dan persyaratannya dibuat otomatis dari jenis lomba.',
            style: context.tt.bodyMedium?.copyWith(color: context.hc.ink2),
          ),
        ),
        const SizedBox(width: 10),
        PillButton(label: 'Tambah lomba', kind: PillKind.accent, onPressed: () => startNewCard(context)),
      ]),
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
        message: 'Biasanya karena aksesmu berubah saat HP offline, atau lombanya sudah diarsipkan orang lain.',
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
  if (result == 'juara') {
    // Kolom result_rank bertipe INTEGER; nilai lama atau dari sumber lain bisa saja teks.
    if (rank is num) return 'Juara ${rank.toInt()}';
    if (rank is String && rank.trim().isNotEmpty) return 'Juara ${rank.trim()}';
  }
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

import '../data/backend.dart' show lastUiError;
import '../data/errors.dart';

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
  late Stream<T> _stream = widget.stream();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<T>(
      stream: _stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          // Simpan detailnya supaya ikut terkirim di Laporkan masalah.
          lastUiError = snapshot.error.toString();
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: EmptyState(
              compact: true,
              pose: Pose.panik,
              who: Cast.koko,
              title: 'Bagian ini gagal dimuat',
              message: '${friendlyError(snapshot.error!)} Datamu yang lain tetap aman di HP.',
              action: PillButton(
                label: 'Coba lagi',
                icon: Icons.refresh_rounded,
                kind: PillKind.soft,
                onPressed: () => setState(() => _stream = widget.stream()),
              ),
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

/// Pesan error yang bisa dibaca manusia (lihat data/errors.dart).
String errorMessage(Object error) => friendlyError(error);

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

### `supabase/functions/kirim-notifikasi/index.ts`
```
// Edge Function "kirim-notifikasi": mengirim push FCM untuk kejadian yang
// dilaporkan app setelah perubahannya sampai di server.
//
// Kejadian:
//   { type: "ditugaskan", task_id }  -> penanggung jawab tugas
//   { type: "review",     task_id }  -> pembimbing lomba itu
//   { type: "masukan",    note_id }  -> penanggung jawab tugas dan peminta review
//   { type: "catatan",    note_id }  -> orang yang disebut (@nama); untuk keputusan:
//                                       semua anggota aktif tim + tamu/pembimbing lomba
//   { type: "tes" }                  -> pemanggil sendiri (tombol "Kirim push tes" di
//                                       layar Cek notifikasi), supaya bisa dicoba dengan satu HP
//
// Keamanan: data dibaca lewat klien pengguna (RLS berlaku) dan pemanggil harus
// orang yang membuat perubahan itu. Token perangkat dibaca dengan service role.
// Pemeriksaan JWT bawaan gateway dimatikan (verify_jwt = false di config.toml)
// karena tidak cocok dengan kunci JWT asimetris; login diperiksa di sini lewat
// auth.getUser().
//
// Secret yang dibutuhkan (Supabase > Edge Functions > Secrets):
//   FCM_SERVICE_ACCOUNT = isi JSON service account Firebase
//                         (Firebase console > Project settings > Service accounts > Generate new private key)
// Tanpa secret itu, function menjawab sent: 0 dan tidak mengirim apa pun.

import { createClient } from "npm:@supabase/supabase-js@2";
import { importPKCS8, SignJWT } from "npm:jose@5";

type ServiceAccount = { project_id: string; client_email: string; private_key: string };
// jenis = id kanal notifikasi di app (tugas, review, sebutan); taskId/noteId
// dipakai app untuk membuka tugas atau catatan yang dimaksud.
type Message = { users: string[]; title: string; body: string; cardId: string; jenis: string; taskId?: string; noteId?: string };

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";

// Kunci baru (publishable/secret, JSON bernama) diutamakan; kunci lama
// (anon/service_role) dipakai jika project belum memakai kunci baru.
function namedKey(jsonVar: string, legacyVar: string): string {
  try {
    const parsed = JSON.parse(Deno.env.get(jsonVar) ?? "{}") as Record<string, string>;
    if (parsed["default"]) return parsed["default"];
  } catch {
    // Abaikan: pakai kunci lama.
  }
  return Deno.env.get(legacyVar) ?? "";
}

const ANON_KEY = namedKey("SUPABASE_PUBLISHABLE_KEYS", "SUPABASE_ANON_KEY");
const SERVICE_KEY = namedKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY");

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

function serviceAccount(): ServiceAccount | null {
  const raw = Deno.env.get("FCM_SERVICE_ACCOUNT");
  if (!raw) return null;
  try {
    return JSON.parse(raw) as ServiceAccount;
  } catch {
    return null;
  }
}

async function googleAccessToken(sa: ServiceAccount): Promise<string> {
  const now = Math.floor(Date.now() / 1000);
  const key = await importPKCS8(sa.private_key, "RS256");
  const assertion = await new SignJWT({ scope: "https://www.googleapis.com/auth/firebase.messaging" })
    .setProtectedHeader({ alg: "RS256", typ: "JWT" })
    .setIssuer(sa.client_email)
    .setSubject(sa.client_email)
    .setAudience("https://oauth2.googleapis.com/token")
    .setIssuedAt(now)
    .setExpirationTime(now + 3600)
    .sign(key);
  const res = await fetch("https://oauth2.googleapis.com/token", {
    method: "POST",
    headers: { "Content-Type": "application/x-www-form-urlencoded" },
    body: new URLSearchParams({ grant_type: "urn:ietf:params:oauth:grant-type:jwt-bearer", assertion }),
  });
  const data = await res.json();
  if (!data.access_token) throw new Error(`Token Google gagal: ${JSON.stringify(data)}`);
  return data.access_token as string;
}

function unique(ids: (string | null | undefined)[], except: string): string[] {
  return [...new Set(ids.filter((id): id is string => !!id && id !== except))];
}

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Gunakan POST" }, 405);
  const sa = serviceAccount();
  if (!sa) return json({ sent: 0, reason: "FCM_SERVICE_ACCOUNT belum diisi" });

  const authHeader = req.headers.get("Authorization") ?? "";
  const asUser = createClient(SUPABASE_URL, ANON_KEY, { global: { headers: { Authorization: authHeader } } });
  const admin = createClient(SUPABASE_URL, SERVICE_KEY);
  const { data: auth, error: authError } = await asUser.auth.getUser();
  const me = auth?.user;
  if (authError || !me) return json({ error: "Belum login" }, 401);

  let events: Array<Record<string, string>> = [];
  try {
    const body = await req.json();
    events = Array.isArray(body?.events) ? body.events.slice(0, 20) : [];
  } catch {
    return json({ error: "Isi permintaan tidak valid" }, 400);
  }

  const messages: Message[] = [];
  let wantsTest = false;
  for (const ev of events) {
    if (ev.type === "tes") {
      wantsTest = true;
      messages.push({ users: [me.id], title: "Push dari server sampai", body: "Notifikasi tim (ditugaskan, disebut, review) akan muncul seperti ini.", cardId: "", jenis: "tugas" });
    } else if ((ev.type === "ditugaskan" || ev.type === "review") && ev.task_id) {
      const { data: task } = await asUser
        .from("tasks")
        .select("id, title, card_id, assignee_id, updated_by, review_requested_by, cards(title)")
        .eq("id", ev.task_id)
        .maybeSingle();
      if (!task) continue;
      // deno-lint-ignore no-explicit-any
      const lomba = (task as any).cards?.title ?? "lomba";
      if (ev.type === "ditugaskan" && task.updated_by === me.id && task.assignee_id && task.assignee_id !== me.id) {
        messages.push({ users: [task.assignee_id], title: "Tugas baru untukmu", body: `${task.title} · ${lomba}`, cardId: task.card_id, jenis: "tugas", taskId: task.id });
      }
      if (ev.type === "review" && task.review_requested_by === me.id) {
        const { data: advisors } = await admin
          .from("card_access")
          .select("user_id")
          .eq("card_id", task.card_id)
          .eq("role", "pembimbing");
        const ids = unique((advisors ?? []).map((a) => a.user_id as string), me.id);
        if (ids.length) {
          messages.push({ users: ids, title: "Permintaan review", body: `${task.title} · ${lomba}`, cardId: task.card_id, jenis: "review", taskId: task.id });
        }
      }
    } else if (ev.type === "catatan" && ev.note_id) {
      const { data: note } = await asUser
        .from("notes")
        .select("id, kind, body, card_id, team_id, author_id, mentions, cards(title)")
        .eq("id", ev.note_id)
        .maybeSingle();
      if (!note || note.author_id !== me.id) continue;
      // deno-lint-ignore no-explicit-any
      const lomba = (note as any).cards?.title ?? "lomba";
      const text = String(note.body ?? "");
      const short = text.length > 120 ? `${text.slice(0, 117)}...` : text;
      // Hanya orang yang memang bisa melihat lomba ini yang boleh dikirimi.
      const { data: members } = await admin
        .from("team_members")
        .select("user_id")
        .eq("team_id", note.team_id)
        .eq("status", "aktif");
      const { data: access } = await admin.from("card_access").select("user_id").eq("card_id", note.card_id);
      const allowed = new Set([...(members ?? []), ...(access ?? [])].map((r) => r.user_id as string));
      let mentioned: string[] = [];
      try {
        const parsed = JSON.parse(String(note.mentions ?? "[]"));
        if (Array.isArray(parsed)) mentioned = parsed.filter((v) => typeof v === "string" && allowed.has(v));
      } catch {
        mentioned = [];
      }
      const mentionIds = unique(mentioned, me.id);
      if (mentionIds.length) {
        messages.push({ users: mentionIds, title: `Kamu disebut di ${lomba}`, body: short, cardId: note.card_id, jenis: "sebutan", noteId: note.id });
      }
      if (note.kind === "keputusan") {
        const rest = unique([...allowed].filter((id) => !mentionIds.includes(id)), me.id);
        if (rest.length) messages.push({ users: rest, title: `Keputusan baru · ${lomba}`, body: short, cardId: note.card_id, jenis: "sebutan", noteId: note.id });
      }
    } else if (ev.type === "masukan" && ev.note_id) {
      const { data: note } = await asUser
        .from("notes")
        .select("id, kind, body, card_id, author_id, tasks(title, assignee_id, review_requested_by)")
        .eq("id", ev.note_id)
        .maybeSingle();
      if (!note || note.author_id !== me.id) continue;
      // deno-lint-ignore no-explicit-any
      const task = (note as any).tasks;
      const ids = unique([task?.assignee_id, task?.review_requested_by], me.id);
      if (!ids.length) continue;
      const text = String(note.body ?? "");
      messages.push({
        users: ids,
        title: note.kind === "masukan" ? "Masukan pembimbing" : "Komentar baru",
        body: `${task?.title ?? "Tugas"}: ${text.length > 120 ? `${text.slice(0, 117)}...` : text}`,
        cardId: note.card_id,
        jenis: "review",
        noteId: note.id,
      });
    }
  }
  if (!messages.length) return json({ sent: 0 });
  if (wantsTest) {
    const { count } = await admin.from("device_tokens").select("token", { count: "exact", head: true }).eq("user_id", me.id);
    if (!count) return json({ sent: 0, reason: "Token HP ini belum tersimpan di server" });
  }

  const accessToken = await googleAccessToken(sa);
  let sent = 0;
  for (const m of messages) {
    const { data: tokens } = await admin.from("device_tokens").select("token").in("user_id", m.users);
    for (const row of tokens ?? []) {
      const token = row.token as string;
      const res = await fetch(`https://fcm.googleapis.com/v1/projects/${sa.project_id}/messages:send`, {
        method: "POST",
        headers: { Authorization: `Bearer ${accessToken}`, "Content-Type": "application/json" },
        body: JSON.stringify({
          message: {
            token,
            notification: { title: m.title, body: m.body },
            data: { card_id: m.cardId, task_id: m.taskId ?? "", note_id: m.noteId ?? "", jenis: m.jenis },
            // Satu tag per tugas/catatan: notifikasi yang sama tidak menumpuk.
            android: {
              priority: "high",
              notification: { channel_id: m.jenis, tag: m.taskId ?? m.noteId ?? (m.cardId || "tes") },
            },
          },
        }),
      });
      if (res.ok) {
        sent++;
      } else {
        const detail = await res.text();
        // Token yang sudah tidak berlaku (app dihapus, data dibersihkan) dibuang.
        if (res.status === 404 || detail.includes("UNREGISTERED")) {
          await admin.from("device_tokens").delete().eq("token", token);
        }
      }
    }
  }
  if (wantsTest && !sent) return json({ sent, reason: "Server Firebase menolak pengiriman. Cek FCM_SERVICE_ACCOUNT" });
  return json({ sent });
});
```

### `tool/android/kotlin/Foto.kt`
```
package com.hihu.hihu_lomba

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.OpenableColumns
import java.io.File

// Memilih foto untuk diunggah (channel "hihu/foto" di MainActivity).
// "galeri": Photo Picker bawaan Android 13+ (tanpa izin penyimpanan); HP yang
//           lebih lama memakai pemilih gambar sistem.
// "appLain": daftar app yang bisa memberi gambar (Google Photos, Galeri, Files).
// Hasilnya disalin ke cache app supaya Flutter bisa membacanya sebagai file biasa.
object Foto {
    fun galeriIntent(max: Int): Intent {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val intent = Intent(MediaStore.ACTION_PICK_IMAGES).setType("image/*")
            val limit = minOf(max, MediaStore.getPickImagesMaxLimit())
            if (limit > 1) intent.putExtra(MediaStore.EXTRA_PICK_IMAGES_MAX, limit)
            return intent
        }
        return contentIntent(max)
    }

    fun appLainIntent(max: Int): Intent = Intent.createChooser(contentIntent(max), "Ambil foto dari")

    private fun contentIntent(max: Int): Intent =
        Intent(Intent.ACTION_GET_CONTENT)
            .setType("image/*")
            .addCategory(Intent.CATEGORY_OPENABLE)
            .putExtra(Intent.EXTRA_ALLOW_MULTIPLE, max > 1)

    fun uris(data: Intent?): List<Uri> {
        if (data == null) return emptyList()
        val clip = data.clipData
        if (clip != null) return (0 until clip.itemCount).mapNotNull { clip.getItemAt(it).uri }
        val single = data.data ?: return emptyList()
        return listOf(single)
    }

    fun copy(context: Context, uris: List<Uri>, max: Int): List<Map<String, String>> {
        val dir = File(context.cacheDir, "foto").apply { mkdirs() }
        val out = mutableListOf<Map<String, String>>()
        val stamp = System.currentTimeMillis()
        for ((i, uri) in uris.take(max).withIndex()) {
            val name = displayName(context, uri) ?: "foto-$stamp-$i.jpg"
            val file = File(dir, "$stamp-$i-${name.replace('/', '_')}")
            val input = context.contentResolver.openInputStream(uri) ?: continue
            input.use { src -> file.outputStream().use { dst -> src.copyTo(dst) } }
            if (file.length() > 0) out.add(mapOf("path" to file.absolutePath, "nama" to name))
        }
        return out
    }

    private fun displayName(context: Context, uri: Uri): String? =
        try {
            context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use { c ->
                if (c.moveToFirst()) c.getString(0) else null
            }
        } catch (e: Exception) {
            null
        }
}
```

### `tool/android/kotlin/MainActivity.kt`
```
package com.hihu.hihu_lomba

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.provider.MediaStore
import androidx.core.content.FileProvider
import java.io.File
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
// Channel "hihu/icon" membaca dan mengganti ikon app (AppIcon.kt).
// Channel "hihu/kalender" menulis jadwal ke kalender HP (KalenderHp.kt).
// Channel "hihu/kamera" memotret lewat app kamera bawaan (tanpa izin kamera).
// Channel "hihu/pdf" merender halaman PDF untuk pratinjau (Berkas.kt).
// Channel "hihu/foto" memilih foto dari galeri atau app lain (Foto.kt).
// Channel "hihu/sistem" membaca setelan HP untuk layar Cek notifikasi.
class MainActivity : FlutterActivity() {
    private var pendingCalendarPermission: MethodChannel.Result? = null
    private var pendingPhoto: MethodChannel.Result? = null
    private var photoFile: File? = null
    private var pendingPick: MethodChannel.Result? = null
    private var pickMax = 20
    private val main = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "hihu/widget").setMethodCallHandler { call, result ->
            if (call.method == "refresh") {
                TugasWidget.refreshAll(applicationContext)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/icon").setMethodCallHandler { call, result ->
            when (call.method) {
                "current" -> result.success(AppIcon.current(applicationContext))
                "set" -> {
                    val key = call.argument<String>("key")
                    if (key == null || key !in AppIcon.KEYS) {
                        result.error("ikon", "Ikon tidak dikenal", null)
                    } else {
                        try {
                            AppIcon.set(applicationContext, key)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("ikon", e.message, null)
                        }
                    }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/kamera").setMethodCallHandler { call, result ->
            if (call.method != "ambil") {
                result.notImplemented()
            } else if (pendingPhoto != null) {
                result.error("kamera", "Kamera sedang terbuka", null)
            } else {
                try {
                    val dir = File(cacheDir, "kamera").apply { mkdirs() }
                    val file = File(dir, "foto-${System.currentTimeMillis()}.jpg")
                    val uri = FileProvider.getUriForFile(this, "$packageName.hihu_kamera", file)
                    val intent = Intent(MediaStore.ACTION_IMAGE_CAPTURE)
                        .putExtra(MediaStore.EXTRA_OUTPUT, uri)
                        .addFlags(Intent.FLAG_GRANT_WRITE_URI_PERMISSION or Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    photoFile = file
                    pendingPhoto = result
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, CAMERA_REQUEST)
                } catch (e: Exception) {
                    pendingPhoto = null
                    photoFile = null
                    result.error("kamera", "Tidak ada app kamera yang bisa dipakai", null)
                }
            }
        }
        MethodChannel(messenger, "hihu/foto").setMethodCallHandler { call, result ->
            val max = call.argument<Number>("maks")?.toInt() ?: 20
            val intent = when (call.method) {
                "galeri" -> Foto.galeriIntent(max)
                "appLain" -> Foto.appLainIntent(max)
                else -> null
            }
            if (intent == null) {
                result.notImplemented()
            } else if (pendingPick != null) {
                result.error("foto", "Pemilih foto sedang terbuka", null)
            } else {
                try {
                    pendingPick = result
                    pickMax = max
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, PHOTO_REQUEST)
                } catch (e: Exception) {
                    pendingPick = null
                    result.error("foto", "Tidak ada app untuk memilih foto", null)
                }
            }
        }
        MethodChannel(messenger, "hihu/sistem").setMethodCallHandler { call, result ->
            if (call.method == "baterai") {
                // true = app ini dikecualikan dari penghemat baterai (pengingat tidak ditunda).
                val power = getSystemService(Context.POWER_SERVICE) as PowerManager
                result.success(if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) power.isIgnoringBatteryOptimizations(packageName) else true)
            } else {
                result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/pdf").setMethodCallHandler { call, result ->
            val path = call.argument<String>("path")
            if (path == null) {
                result.error("pdf", "Berkas tidak ditemukan", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "jumlah" -> background(result, "pdf") { PdfHalaman.count(path) }
                "halaman" -> {
                    val index = call.argument<Number>("index")?.toInt() ?: 0
                    val width = call.argument<Number>("width")?.toInt() ?: 1200
                    background(result, "pdf") { PdfHalaman.render(path, index, width) }
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(messenger, "hihu/kalender").setMethodCallHandler { call, result ->
            when (call.method) {
                "izin" -> {
                    if (KalenderHp.granted(this)) {
                        result.success(true)
                    } else if (pendingCalendarPermission != null) {
                        result.error("kalender", "Permintaan izin sedang berjalan", null)
                    } else {
                        pendingCalendarPermission = result
                        requestPermissions(KalenderHp.PERMISSIONS, CALENDAR_REQUEST)
                    }
                }
                "daftar" -> background(result) { KalenderHp.calendars(applicationContext) }
                "tambah" -> {
                    val calendarId = (call.argument<Number>("kalender"))?.toLong()
                    val events = call.argument<List<Map<String, Any?>>>("acara")
                    if (calendarId == null || events == null) {
                        result.error("kalender", "Data acara tidak lengkap", null)
                    } else {
                        background(result) { KalenderHp.add(applicationContext, calendarId, events) }
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    // Kerja berat di luar UI thread; hasilnya dikirim balik di UI thread.
    private fun background(result: MethodChannel.Result, code: String = "kalender", work: () -> Any?) {
        Thread {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("izin", "Izin kalender belum diberikan", null) }
            } catch (e: Exception) {
                main.post { result.error(code, if (code == "pdf") "PDF tidak bisa dibaca" else e.message, null) }
            }
        }.start()
    }

    @Deprecated("Dipakai untuk hasil kamera dan pemilih foto")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == PHOTO_REQUEST) {
            val picked = pendingPick ?: return
            pendingPick = null
            if (resultCode != Activity.RESULT_OK) {
                picked.success(emptyList<Map<String, String>>())
                return
            }
            val uris = Foto.uris(data)
            val max = pickMax
            Thread {
                try {
                    val files = Foto.copy(applicationContext, uris, max)
                    main.post { picked.success(files) }
                } catch (e: Exception) {
                    main.post { picked.error("foto", "Foto tidak bisa dibaca", null) }
                }
            }.start()
            return
        }
        if (requestCode != CAMERA_REQUEST) return
        val result = pendingPhoto
        val file = photoFile
        pendingPhoto = null
        photoFile = null
        if (result == null) return
        if (resultCode == Activity.RESULT_OK && file != null && file.exists() && file.length() > 0) {
            result.success(file.absolutePath)
        } else {
            file?.delete()
            result.success(null)
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == CALENDAR_REQUEST) {
            val ok = grantResults.isNotEmpty() && grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            pendingCalendarPermission?.success(ok)
            pendingCalendarPermission = null
        }
    }

    companion object {
        private const val CALENDAR_REQUEST = 4711
        private const val CAMERA_REQUEST = 4712
        private const val PHOTO_REQUEST = 4713
    }
}
```

### `tool/android/kotlin/TugasWidget.kt`
```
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
```

### `tool/android/res/drawable/hihu_widget_pill_coral.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#FF7B67" />
    <corners android:radius="99dp" />
</shape>
```

### `tool/android/res/layout/hihu_widget.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<!-- Widget "Tugasku" (TugasWidget.kt): tahap terdekat, lalu tugasku.
     Tugas yang lewat tenggat berwarna coral. Tiap baris membuka lombanya. -->
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/hihu_widget_root"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/hihu_widget_bg"
    android:orientation="vertical"
    android:padding="14dp">

    <LinearLayout
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:gravity="center_vertical"
        android:orientation="horizontal">

        <TextView
            android:id="@+id/hihu_widget_title"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:background="@drawable/hihu_widget_pill"
            android:maxLines="1"
            android:paddingStart="10dp"
            android:paddingTop="3dp"
            android:paddingEnd="10dp"
            android:paddingBottom="3dp"
            android:text="Tugasku"
            android:textColor="#17161B"
            android:textSize="12sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/hihu_widget_late"
            android:layout_width="wrap_content"
            android:layout_height="wrap_content"
            android:layout_marginStart="6dp"
            android:background="@drawable/hihu_widget_pill_coral"
            android:maxLines="1"
            android:paddingStart="8dp"
            android:paddingTop="3dp"
            android:paddingEnd="8dp"
            android:paddingBottom="3dp"
            android:textColor="#17161B"
            android:textSize="11sp"
            android:textStyle="bold"
            android:visibility="gone" />
    </LinearLayout>

    <LinearLayout
        android:id="@+id/hihu_stage"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="10dp"
        android:orientation="vertical"
        android:visibility="gone">

        <TextView
            android:id="@+id/hihu_stage_title"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:ellipsize="end"
            android:maxLines="2"
            android:textColor="#FFFFFF"
            android:textSize="15sp"
            android:textStyle="bold" />

        <TextView
            android:id="@+id/hihu_stage_info"
            android:layout_width="match_parent"
            android:layout_height="wrap_content"
            android:ellipsize="end"
            android:maxLines="1"
            android:textColor="#B8B7C2"
            android:textSize="11sp" />
    </LinearLayout>

    <TextView
        android:id="@+id/hihu_widget_empty"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="10dp"
        android:text="Buka Hihu Lomba untuk memuat tugas"
        android:textColor="#B8B7C2"
        android:textSize="13sp" />

    <LinearLayout android:id="@+id/hihu_task1" style="@style/HihuWidgetRow">
        <TextView android:id="@+id/hihu_task1_title" style="@style/HihuWidgetTitle" />
        <TextView android:id="@+id/hihu_task1_info" style="@style/HihuWidgetInfo" />
    </LinearLayout>

    <LinearLayout android:id="@+id/hihu_task2" style="@style/HihuWidgetRow">
        <TextView android:id="@+id/hihu_task2_title" style="@style/HihuWidgetTitle" />
        <TextView android:id="@+id/hihu_task2_info" style="@style/HihuWidgetInfo" />
    </LinearLayout>

    <LinearLayout android:id="@+id/hihu_task3" style="@style/HihuWidgetRow">
        <TextView android:id="@+id/hihu_task3_title" style="@style/HihuWidgetTitle" />
        <TextView android:id="@+id/hihu_task3_info" style="@style/HihuWidgetInfo" />
    </LinearLayout>
</LinearLayout>
```

### `tool/android/res/values/hihu_widget_styles.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="HihuWidgetRow">
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
        <item name="android:layout_marginTop">8dp</item>
        <item name="android:orientation">vertical</item>
        <item name="android:visibility">gone</item>
    </style>
    <style name="HihuWidgetTitle">
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
        <item name="android:maxLines">1</item>
        <item name="android:ellipsize">end</item>
        <item name="android:textColor">#FFFFFF</item>
        <item name="android:textSize">14sp</item>
        <item name="android:textStyle">bold</item>
    </style>
    <style name="HihuWidgetInfo">
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
        <item name="android:maxLines">1</item>
        <item name="android:ellipsize">end</item>
        <item name="android:textColor">#D2FC59</item>
        <item name="android:textSize">11sp</item>
    </style>
    <string name="hihu_widget_label">Tugasku (Hihu Lomba)</string>
</resources>
```

### `tool/android/res/xml/hihu_widget_info.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<appwidget-provider xmlns:android="http://schemas.android.com/apk/res/android"
    android:initialLayout="@layout/hihu_widget"
    android:minWidth="110dp"
    android:minHeight="110dp"
    android:targetCellWidth="2"
    android:targetCellHeight="2"
    android:resizeMode="horizontal|vertical"
    android:updatePeriodMillis="1800000"
    android:widgetCategory="home_screen" />
```

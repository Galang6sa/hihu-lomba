# Gelombang besar + build tahan gangguan Maven

Dibuat dari commit 77c91df sampai 7383ec3. Upload file ini ke akar repo; workflow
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

Ikon app bisa diganti di `tool/mascot.py`: `IKON_APP = "semi"`, `"heksa"`, `"koko"`, atau `"trio"`, lalu commit.
Workflow **Terapkan update.md** menggambar ulang ikon dan pratinjaunya, lalu menjalankan build.

## Isi repo

| Folder / file | Isi |
| --- | --- |
| `.github/workflows/` | `android.yml` (build + rilis APK), `update.yml` (terapkan update.md), `database.yml` (tes DB), `deploy-supabase.yml` (deploy manual), `jaga-backend.yml` (pembersih berkas + penjaga backend) |
| `tool/android/` | Kode Kotlin (MainActivity, widget "Tugasku") dan resource widget, dipasang oleh `patch_android.py` |
| `tool/patch_android.py` | Menyesuaikan `android/` hasil `flutter create` (izin, terima share dari WA, link undangan, pengingat, nama app, minSdk) |
| `docs/gabung/` | Halaman link undangan (GitHub Pages) yang membuka app |
| `supabase/functions/` | Edge Function: `kirim-notifikasi` (push), `hapus-akun`, `bersihkan-berkas` |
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
| `lib/services/` | Pengingat lokal, push, link undangan, kalender dan alarm |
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
- **Layar Akun**: ganti nama, daftar tim, prestasi, tema terang/gelap, pengaturan pengingat, status sinkron,
  ukuran berkas offline, cek pembaruan, laporkan masalah, keluar

- **Stepper** untuk membuat tim (nama, logo, undang) dan lomba baru (jenis, detail, tahapan bertanggal, bagi tugas per kategori)
- **Bedah guidebook dengan AI**: salin prompt ke ChatGPT/Gemini/Claude, tempel jawabannya, app mengisi tahapan, tanggal,
  persyaratan, kriteria, dan hadiah (pratinjau dulu). Tanpa API key di app
- **Objektif dalam tabel**: kriteria penilaian (bobot %, total) dan hadiah per peringkat
- **Folder berkas bertingkat** seperti Drive (pindah, ganti nama, hapus tanpa kehilangan isi), **galeri foto** per lomba dan per tim,
  foto dikecilkan otomatis sebelum diunggah, peringatan jika berkas offline lewat 500 MB
- **Jadwal**: Gantt (batang per hari, tahap = berlian, akhir pekan diarsir, garis hari ini) dan kalender bulan, per lomba dan gabungan
- **Recap animasi** per lomba dan per tahun (gaya story, bisa dibagikan sebagai gambar)
- Beranda selalu terisi: lomba berjalan, tugas tanpa PJ, aktivitas terbaru; **pencarian** offline; **daftar keputusan** per lomba dan per tim
- **@mention** di catatan (notifikasi ke yang disebut), notifikasi keputusan baru; **kartu profil anggota**; **logo tim dan lomba**
- **Bagikan ringkasan lomba ke WA**, **duplikat lomba** lama, **perkenalan trio** saat pertama dibuka
- **Widget layar utama** "Tugasku" (3 tugas terdekat), **panduan penghemat baterai**, **hapus akun** dari dalam app
- Pembersih berkas Storage dan penjaga backend tetap aktif (workflow **Jaga backend**, lihat setup)

Belum ada: Google Drive Picker, web pembimbing.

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
| Kalender dan alarm | Diserahkan ke app bawaan lewat intent; alarm hanya untuk deadline dalam 24 jam | Tanpa izin kalender atau alarm tepat waktu |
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

### `lib/data/backend.dart`
```dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_config.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import '../services/widget_sync.dart';
import 'schema.dart';

/// Database lokal (satu instance untuk seluruh app).
late final PowerSyncDatabase db;

SupabaseClient get supabase => Supabase.instance.client;

/// Id pengguna yang sedang login. Tetap tersedia saat offline karena sesi
/// Supabase disimpan di HP.
String? get currentUserId => supabase.auth.currentUser?.id;

String nowIso() => DateTime.now().toUtc().toIso8601String();

Future<void> initBackend() async {
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseKey,
  );

  final dir = await getApplicationSupportDirectory();
  db = PowerSyncDatabase(schema: schema, path: join(dir.path, 'hihu_lomba.db'));
  await db.initialize();

  if (supabase.auth.currentSession != null) {
    unawaited(db.connect(connector: SupabaseConnector()));
  }

  supabase.auth.onAuthStateChange.listen(
    (state) async {
      if (state.event == AuthChangeEvent.signedIn) {
        await db.connect(connector: SupabaseConnector());
      } else if (state.event == AuthChangeEvent.signedOut) {
        await db.disconnectAndClear();
      }
    },
    onError: (Object error) => debugPrint('Auth error: $error'),
  );
}

/// Memutus lalu menyambung ulang sinkron (tombol "Sambung ulang" di lembar status).
Future<void> reconnectSync() async {
  await db.disconnect();
  if (supabase.auth.currentSession != null) {
    await db.connect(connector: SupabaseConnector());
  }
}

/// Error tampilan terakhir (layar yang gagal digambar), untuk info diagnosa.
String? lastUiError;

/// Jumlah perubahan lokal yang belum terkirim ke server.
Future<int> pendingUploadCount() async => (await db.getUploadQueueStats()).count;

/// Logout menghapus semua data lokal (termasuk antrian yang belum terkirim).
/// UI wajib memperingatkan pengguna dulu jika pendingUploadCount() > 0.
Future<void> signOut() async {
  // Lepas token push selagi sesi masih ada, lalu hapus jadwal pengingat.
  await stopPush();
  await stopReminders();
  await clearHomeWidget();
  try {
    await GoogleSignIn.instance.signOut();
  } catch (e) {
    debugPrint('Google signOut gagal (diabaikan): $e');
  }
  try {
    await supabase.auth.signOut();
  } catch (e) {
    // Saat offline panggilan ke server bisa gagal; data lokal tetap dibersihkan.
    debugPrint('Supabase signOut gagal (diabaikan): $e');
  }
  await db.disconnectAndClear();
}

/// Kode error Postgres yang tidak akan berhasil walau dicoba ulang:
/// data tidak valid (22xxx), melanggar aturan (23xxx), ditolak izin (42501),
/// atau struktur tabel tidak cocok (42703, PGRST204).
/// Perubahan seperti ini dibuang dari antrian dan dicatat di rejected_changes.
final List<RegExp> _fatalCodes = [
  RegExp(r'^22...$'),
  RegExp(r'^23...$'),
  RegExp(r'^42501$'),
  RegExp(r'^42703$'),
  RegExp(r'^PGRST204$'),
];

/// Kejadian yang layak dikirimi push: tugas diberikan ke orang lain, masukan
/// atau komentar pada tugas, dan permintaan review pembimbing.
void _collectPushEvent(CrudEntry op, List<Map<String, String>> events) {
  final data = op.opData;
  if (data == null || op.op == UpdateType.delete) return;
  if (op.table == 'tasks') {
    final assignee = data['assignee_id'];
    if (assignee is String && assignee != currentUserId) {
      events.add({'type': 'ditugaskan', 'task_id': op.id});
    }
    if (data['review_requested_at'] is String) {
      events.add({'type': 'review', 'task_id': op.id});
    }
  } else if (op.table == 'notes' && op.op == UpdateType.put) {
    final kind = data['kind'];
    final mentions = data['mentions'];
    if (data['task_id'] is String && (kind == 'masukan' || kind == 'komentar')) {
      events.add({'type': 'masukan', 'note_id': op.id});
    } else if (kind == 'keputusan' || (mentions is String && mentions.length > 2)) {
      // Keputusan baru, atau catatan yang menyebut @nama.
      events.add({'type': 'catatan', 'note_id': op.id});
    }
  }
}

class SupabaseConnector extends PowerSyncBackendConnector {
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    var session = supabase.auth.currentSession;
    if (session == null) return null;
    if (session.isExpired) {
      try {
        session = (await supabase.auth.refreshSession()).session ?? session;
      } catch (e) {
        // Offline: PowerSync akan mencoba lagi nanti.
        debugPrint('Gagal memperbarui sesi: $e');
        return null;
      }
    }
    return PowerSyncCredentials(
      endpoint: AppConfig.powersyncUrl,
      token: session.accessToken,
    );
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    final transaction = await database.getNextCrudTransaction();
    if (transaction == null) return;

    final rest = supabase.rest;
    CrudEntry? lastOp;
    final events = <Map<String, String>>[];
    try {
      for (final op in transaction.crud) {
        _collectPushEvent(op, events);
        lastOp = op;
        final table = rest.from(op.table);
        switch (op.op) {
          case UpdateType.put:
            final data = Map<String, dynamic>.of(op.opData ?? const {});
            data['id'] = op.id;
            await table.upsert(data);
          case UpdateType.patch:
            await table.update(op.opData ?? const {}).eq('id', op.id);
          case UpdateType.delete:
            await table.delete().eq('id', op.id);
        }
      }
      await transaction.complete();
      notifyEvents(events);
    } on PostgrestException catch (e) {
      final code = e.code;
      if (code != null && _fatalCodes.any((re) => re.hasMatch(code))) {
        debugPrint('Perubahan ditolak server ($code): ${e.message} — $lastOp');
        await database.execute(
          'INSERT INTO rejected_changes (id, table_name, row_id, operation, message, created_at) '
          'VALUES (uuid(), ?, ?, ?, ?, ?)',
          [lastOp?.table, lastOp?.id, lastOp?.op.name, e.message, nowIso()],
        );
        await transaction.complete();
      } else {
        // Error sementara (jaringan, token kedaluwarsa): biarkan PowerSync mencoba lagi.
        rethrow;
      }
    }
  }
}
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
    required List<(String, DateTime?)> stages,
    Map<String, Object?> fields = const {},
    GuidebookImport? imported,
    Map<String, String> assignments = const {},
  }) async {
    final now = nowIso();
    await db.writeTransaction((tx) async {
      await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
      for (var i = 0; i < stages.length; i++) {
        final (title, due) = stages[i];
        if (title.trim().isEmpty) continue;
        await tx.execute('''
          INSERT INTO card_stages (id, card_id, team_id, title, due_at, position, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
        ''', [cardId, teamId, title.trim(), due?.toUtc().toIso8601String(), i, now, now]);
      }
    });
    if (fields.isNotEmpty) await cardRepo.updateFields(cardId, fields);
    if (imported != null) {
      await applyImport(
        cardId: cardId,
        teamId: teamId,
        data: GuidebookImport(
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

      if (data.stages.isNotEmpty) {
        if (replaceStages) {
          await tx.execute('UPDATE tasks SET stage_id = NULL WHERE card_id = ?', [cardId]);
          await tx.execute('DELETE FROM card_stages WHERE card_id = ?', [cardId]);
        }
        final existing = await tx.getAll('SELECT id, title FROM card_stages WHERE card_id = ?', [cardId]);
        var position = (await tx.get('SELECT COALESCE(MAX(position), -1) + 1 AS p FROM card_stages WHERE card_id = ?', [cardId]))['p'] as int? ?? 0;
        for (final s in data.stages) {
          final due = s.due?.toUtc().toIso8601String();
          final match = existing.where((e) => (e['title'] as String? ?? '').toLowerCase() == s.title.toLowerCase());
          if (match.isNotEmpty) {
            if (due != null) {
              await tx.execute('UPDATE card_stages SET due_at = ?, updated_at = ? WHERE id = ?', [due, now, match.first['id']]);
            }
          } else {
            await tx.execute('''
              INSERT INTO card_stages (id, card_id, team_id, title, due_at, position, created_at, updated_at)
              VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
            ''', [cardId, teamId, s.title, due, position++, now, now]);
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

      Future<void> addRequirements(List<String> titles, String categoryName) async {
        if (titles.isEmpty) return;
        final categoryId = await category(categoryName);
        final existing = (await tx.getAll('SELECT title FROM tasks WHERE card_id = ? AND deleted_at IS NULL', [cardId]))
            .map((r) => (r['title'] as String? ?? '').toLowerCase())
            .toSet();
        for (final title in titles) {
          if (existing.contains(title.toLowerCase())) continue;
          await tx.execute('''
            INSERT INTO tasks (id, card_id, team_id, category_id, title, requires_attachment, created_by, updated_by, created_at, updated_at)
            VALUES (uuid(), ?, ?, ?, ?, 1, ?, ?, ?, ?)
          ''', [cardId, teamId, categoryId, title.length > 200 ? title.substring(0, 200) : title, userId, userId, now, now]);
        }
      }

      await addRequirements(data.requirements, 'Administrasi');
      await addRequirements(data.deliverables, 'Berkas wajib');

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

  /// Lomba aktif di timku yang masih punya tugas tanpa PJ.
  Stream<Rows> watchUnassigned() => _watch('''
    SELECT c.id, c.title, COUNT(*) AS n
    FROM tasks t
    JOIN cards c ON c.id = t.card_id
    JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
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
      SELECT 'tahap' AS type, s.id, s.card_id, c.title AS card_title, s.title, NULL AS starts_at, s.due_at,
             NULL AS done_at, s.outcome, NULL AS assignee_name, s.position AS position, s.created_at
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE c.deleted_at IS NULL AND s.due_at IS NOT NULL
        AND (?1 IS NOT NULL OR (c.archived_at IS NULL AND c.status != 'selesai'))
        AND (?1 IS NULL OR s.card_id = ?1)
      UNION ALL
      SELECT 'tugas', t.id, t.card_id, c.title, t.title, t.starts_at, t.due_at, t.done_at, NULL, p.display_name, 0, t.created_at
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
  Future<Map<String, dynamic>> lomba(String cardId) async {
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?
    ''', [cardId]));
    final stages = await db.getAll(
        'SELECT title, due_at, outcome FROM card_stages WHERE card_id = ? ORDER BY position, due_at', [cardId]);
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
    final decision = await db.getOptional('''
      SELECT body FROM notes WHERE card_id = ? AND kind = 'keputusan' AND deleted_at IS NULL
      ORDER BY pinned_at IS NULL, created_at DESC LIMIT 1
    ''', [cardId]);
    return {
      ...card,
      ...Map<String, dynamic>.of(counts),
      'stages': stages.map((r) => Map<String, dynamic>.of(r)).toList(),
      'people': people.map((r) => Map<String, dynamic>.of(r)).toList(),
      'decision': decision?['body'],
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
      SELECT c.id, c.title, c.kind, c.status, c.result, c.result_rank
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
      ...Map<String, dynamic>.of(stats),
    };
  }
}

// ---------------------------------------------------------------------------
// Profil anggota
// ---------------------------------------------------------------------------

class PeopleRepository {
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

      // Folder berkas awal; bisa diganti nama, ditambah, atau dihapus.
      for (var i = 0; i < defaultFolders.length; i++) {
        await tx.execute('''
          INSERT INTO file_folders (id, card_id, team_id, name, position, created_by, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?)
        ''', [cardId, teamId, defaultFolders[i], i, userId, now, now]);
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
                           mime_type, uploaded_by, created_at, updated_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, 'upload', ?, ?, ?, ?, ?, ?)
      ''', [id, cardId, teamId, taskId, category, folderId, title.trim(), path, bytes.length, mimeType, userId, now, now]);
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

### `lib/data/schema.dart`
```dart
import 'package:powersync/powersync.dart';

/// Skema database lokal di HP. Harus sejalan dengan tabel di
/// supabase/migrations dan aturan sinkron di powersync/sync-config.yaml.
///
/// Kolom `id` dibuat otomatis oleh PowerSync. Boolean disimpan sebagai
/// integer (0/1), waktu sebagai teks ISO 8601.
final schema = Schema([
  Table('profiles', [
    Column.text('display_name'),
    Column.text('avatar_url'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('teams', [
    Column.text('name'),
    Column.text('join_code'),
    Column.text('logo_data'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('team_members', [
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('role'),
    Column.text('status'),
    Column.text('joined_at'),
    Column.text('left_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('team_members_user', ['user_id']),
    Index.ascending('team_members_team', ['team_id']),
  ]),
  Table('invites', [
    Column.text('team_id'),
    Column.text('card_id'),
    Column.text('kind'),
    Column.text('token'),
    Column.text('created_by'),
    Column.text('expires_at'),
    Column.text('revoked_at'),
    Column.integer('used_count'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('cards', [
    Column.text('team_id'),
    Column.text('title'),
    Column.text('organizer'),
    Column.text('guidebook_url'),
    Column.text('kind'),
    Column.text('status'),
    Column.text('result'),
    Column.integer('result_rank'),
    Column.text('target'),
    Column.text('criteria'),
    Column.text('main_idea'),
    Column.text('criteria_table'),
    Column.text('prizes_table'),
    Column.text('logo_data'),
    Column.text('archived_at'),
    Column.text('deleted_at'),
    Column.text('created_by'),
    Column.text('updated_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('cards_team', ['team_id']),
  ]),
  Table('card_pins', [
    Column.text('user_id'),
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('created_at'),
  ]),
  Table('card_participants', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('created_at'),
  ]),
  // Akses khusus satu card: role 'pembimbing' (lihat + komentar) atau 'tamu'
  // (anggota khusus lomba ini, bisa menulis di card ini saja).
  Table('card_access', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('role'),
    Column.text('added_by'),
    Column.text('created_at'),
  ], indexes: [
    Index.ascending('card_access_user', ['user_id']),
  ]),
  Table('card_stages', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('title'),
    Column.text('due_at'),
    Column.integer('position'),
    Column.text('outcome'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('card_stages_card', ['card_id']),
  ]),
  Table('task_categories', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('name'),
    Column.integer('position'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('task_categories_card', ['card_id']),
  ]),
  Table('tasks', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('category_id'),
    Column.text('stage_id'),
    Column.text('title'),
    Column.text('description'),
    Column.text('assignee_id'),
    Column.text('starts_at'),
    Column.text('due_at'),
    Column.text('done_at'),
    Column.text('done_by'),
    Column.integer('requires_attachment'),
    Column.text('review_requested_at'),
    Column.text('review_requested_by'),
    Column.text('created_by'),
    Column.text('updated_by'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('tasks_card', ['card_id']),
    Index.ascending('tasks_assignee', ['assignee_id']),
  ]),
  Table('notes', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('task_id'),
    Column.text('kind'),
    Column.text('body'),
    Column.text('mentions'),
    Column.text('pinned_at'),
    Column.text('author_id'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('notes_card', ['card_id']),
  ]),
  Table('files', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('task_id'),
    Column.text('category'),
    Column.text('folder_id'),
    Column.text('title'),
    Column.text('kind'),
    Column.text('url'),
    Column.text('storage_path'),
    Column.integer('size_bytes'),
    Column.text('mime_type'),
    Column.text('uploaded_by'),
    Column.text('deleted_at'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('files_card', ['card_id']),
  ]),
  Table('file_folders', [
    Column.text('card_id'),
    Column.text('team_id'),
    Column.text('parent_id'),
    Column.text('name'),
    Column.integer('position'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('file_folders_card', ['card_id']),
  ]),
  Table('meeting_polls', [
    Column.text('team_id'),
    Column.text('card_id'),
    Column.text('title'),
    Column.text('closes_at'),
    Column.text('decided_option_id'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ]),
  Table('meeting_poll_options', [
    Column.text('poll_id'),
    Column.text('team_id'),
    Column.text('starts_at'),
    Column.text('ends_at'),
    Column.text('created_at'),
  ]),
  Table('meeting_poll_votes', [
    Column.text('poll_id'),
    Column.text('option_id'),
    Column.text('team_id'),
    Column.text('user_id'),
    Column.text('created_at'),
  ]),
  // Hanya di HP: perubahan yang ditolak server, supaya pengguna diberi tahu
  // alih-alih perubahannya hilang diam-diam.
  Table.localOnly('rejected_changes', [
    Column.text('table_name'),
    Column.text('row_id'),
    Column.text('operation'),
    Column.text('message'),
    Column.text('created_at'),
  ]),
  // Pengaturan di HP ini saja (tema, pengingat). id = nama pengaturan.
  Table.localOnly('app_settings', [
    Column.text('value'),
  ]),
  // Berkas yang disimpan offline di HP ini. id = id baris files.
  Table.localOnly('offline_files', [
    Column.text('card_id'),
    Column.text('local_path'),
    Column.integer('size_bytes'),
    Column.text('saved_at'),
  ]),
]);
```

### `lib/domain/guidebook_import.dart`
````dart
import 'dart:convert';

/// Bedah guidebook dengan AI tanpa API key di app: pengguna menyalin prompt
/// ini ke ChatGPT/Gemini bersama guidebook, lalu menempel hasil JSON-nya.
/// App membaca hasil itu dan menampilkan pratinjau sebelum disimpan.

const guidebookPrompt = '''Kamu membantu tim mahasiswa membedah guidebook lomba untuk aplikasi Hihu Lomba.
Baca guidebook yang kulampirkan atau kutempel di bawah, lalu jawab HANYA dengan satu blok JSON
(tanpa penjelasan lain) dengan bentuk persis seperti ini:

```json
{
  "nama_lomba": "Nama resmi lomba",
  "penyelenggara": "Kampus/instansi penyelenggara",
  "jenis": "karya_tulis | hackathon | bisnis | lainnya",
  "link_guidebook": "https://... (kosongkan jika tidak ada)",
  "tema": "Tema atau subtema lomba",
  "tahapan": [
    {"nama": "Pendaftaran & pengumpulan abstrak", "deadline": "2026-12-20", "jam": "23:59"}
  ],
  "persyaratan": ["KTM atau surat keterangan mahasiswa aktif", "Surat orisinalitas bermaterai"],
  "berkas_wajib": ["Abstrak", "Full paper", "Slide presentasi final"],
  "kriteria": [
    {"nama": "Orisinalitas ide", "bobot": 30, "catatan": "Belum pernah dilombakan"}
  ],
  "hadiah": [
    {"peringkat": "Juara 1", "hadiah": "Rp5.000.000 + sertifikat"}
  ],
  "catatan_penting": ["Maksimal 3 orang per tim", "Format PDF, maks. 10 MB"]
}
```

Aturan:
- Tanggal selalu YYYY-MM-DD dan jam HH:MM (WIB). Jika jam tidak disebut, tulis "23:59".
- Jangan mengarang. Jika informasi tidak ada di guidebook, kosongkan teksnya atau gunakan [].
- "bobot" berupa angka persen tanpa tanda %. Kosongkan (null) jika guidebook tidak menyebut bobot.
- Urutkan tahapan dari yang paling awal.
- "persyaratan" berisi dokumen administrasi peserta; "berkas_wajib" berisi karya yang dikumpulkan.

Guidebook:
''';

class ImportedStage {
  const ImportedStage(this.title, this.due);

  final String title;

  /// Waktu lokal. Jam 23.59 berarti hanya tanggal (deadline akhir hari).
  final DateTime? due;
}

class CriteriaRow {
  CriteriaRow({required this.name, this.weight, this.note = ''});

  String name;
  double? weight;
  String note;

  Map<String, dynamic> toJson() => {'nama': name, 'bobot': weight, 'catatan': note};

  static CriteriaRow? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final name = _text(raw['nama'] ?? raw['name']);
    if (name.isEmpty) return null;
    return CriteriaRow(name: name, weight: _number(raw['bobot'] ?? raw['weight']), note: _text(raw['catatan'] ?? raw['note']));
  }
}

class PrizeRow {
  PrizeRow({required this.rank, this.prize = ''});

  String rank;
  String prize;

  Map<String, dynamic> toJson() => {'peringkat': rank, 'hadiah': prize};

  static PrizeRow? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final rank = _text(raw['peringkat'] ?? raw['rank']);
    if (rank.isEmpty) return null;
    return PrizeRow(rank: rank, prize: _text(raw['hadiah'] ?? raw['prize']));
  }
}

class GuidebookImport {
  const GuidebookImport({
    this.title,
    this.organizer,
    this.kind,
    this.guidebookUrl,
    this.theme,
    this.stages = const [],
    this.requirements = const [],
    this.deliverables = const [],
    this.criteria = const [],
    this.prizes = const [],
    this.notes = const [],
  });

  final String? title;
  final String? organizer;

  /// Salah satu: karya_tulis, hackathon, bisnis, lainnya.
  final String? kind;
  final String? guidebookUrl;
  final String? theme;
  final List<ImportedStage> stages;
  final List<String> requirements;
  final List<String> deliverables;
  final List<CriteriaRow> criteria;
  final List<PrizeRow> prizes;
  final List<String> notes;

  bool get isEmpty =>
      (title ?? '').isEmpty &&
      stages.isEmpty &&
      requirements.isEmpty &&
      deliverables.isEmpty &&
      criteria.isEmpty &&
      prizes.isEmpty;
}

String _text(Object? v) => v == null ? '' : v.toString().trim();

double? _number(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.replaceAll('%', '').replaceAll(',', '.').trim());
  return null;
}

List<String> _strings(Object? v) =>
    v is List ? v.map(_text).where((s) => s.isNotEmpty).toList() : const <String>[];

String? normalizeKind(String? raw) {
  final k = (raw ?? '').toLowerCase();
  if (k.isEmpty) return null;
  if (k.contains('karya') || k.contains('tulis') || k.contains('paper') || k.contains('esai') || k.contains('essay')) {
    return 'karya_tulis';
  }
  if (k.contains('hack')) return 'hackathon';
  if (k.contains('bisnis') || k.contains('business')) return 'bisnis';
  return 'lainnya';
}

DateTime? parseImportDate(String? date, String? time) {
  final d = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})').firstMatch((date ?? '').trim());
  if (d == null) return null;
  var hour = 23;
  var minute = 59;
  final t = RegExp(r'^(\d{1,2})[:.](\d{2})').firstMatch((time ?? '').trim());
  if (t != null) {
    hour = int.parse(t.group(1)!).clamp(0, 23);
    minute = int.parse(t.group(2)!).clamp(0, 59);
  }
  return DateTime(int.parse(d.group(1)!), int.parse(d.group(2)!), int.parse(d.group(3)!), hour, minute);
}

/// Membaca jawaban AI. Boleh berisi teks lain atau pagar ```json; yang dipakai
/// adalah objek JSON pertama sampai kurung kurawal terakhir.
GuidebookImport parseGuidebookJson(String raw) {
  final start = raw.indexOf('{');
  final end = raw.lastIndexOf('}');
  if (start < 0 || end <= start) {
    throw const FormatException('Tidak ada JSON di teks itu. Tempel seluruh jawaban AI, termasuk tanda { dan }.');
  }
  final Object? decoded;
  try {
    decoded = jsonDecode(raw.substring(start, end + 1));
  } on FormatException {
    throw const FormatException('JSON-nya rusak atau terpotong. Minta AI mengulang jawabannya, lalu tempel lagi.');
  }
  if (decoded is! Map) throw const FormatException('Bentuk JSON tidak sesuai prompt.');
  final m = decoded;

  final stages = <ImportedStage>[];
  final rawStages = m['tahapan'] ?? m['stages'];
  if (rawStages is List) {
    for (final s in rawStages) {
      if (s is Map) {
        final name = _text(s['nama'] ?? s['name']);
        if (name.isEmpty) continue;
        stages.add(ImportedStage(name, parseImportDate(_text(s['deadline'] ?? s['tanggal']), _text(s['jam']))));
      } else if (s is String && s.trim().isNotEmpty) {
        stages.add(ImportedStage(s.trim(), null));
      }
    }
  }
  stages.sort((a, b) {
    if (a.due == null && b.due == null) return 0;
    if (a.due == null) return 1;
    if (b.due == null) return -1;
    return a.due!.compareTo(b.due!);
  });

  final rawCriteria = m['kriteria'] ?? m['criteria'];
  final rawPrizes = m['hadiah'] ?? m['prizes'];
  String? opt(Object? v) {
    final t = _text(v);
    return t.isEmpty ? null : t;
  }

  return GuidebookImport(
    title: opt(m['nama_lomba'] ?? m['nama']),
    organizer: opt(m['penyelenggara']),
    kind: normalizeKind(_text(m['jenis'])),
    guidebookUrl: opt(m['link_guidebook']),
    theme: opt(m['tema']),
    stages: stages,
    requirements: _strings(m['persyaratan']),
    deliverables: _strings(m['berkas_wajib']),
    criteria: rawCriteria is List ? rawCriteria.map(CriteriaRow.fromJson).whereType<CriteriaRow>().toList() : const [],
    prizes: rawPrizes is List ? rawPrizes.map(PrizeRow.fromJson).whereType<PrizeRow>().toList() : const [],
    notes: _strings(m['catatan_penting']),
  );
}

// ---------------------------------------------------------------------------
// Tabel objektif (disimpan sebagai JSON di kolom cards.criteria_table/prizes_table)
// ---------------------------------------------------------------------------

List<CriteriaRow> decodeCriteria(String? json) {
  if (json == null || json.isEmpty) return [];
  try {
    final v = jsonDecode(json);
    return v is List ? v.map(CriteriaRow.fromJson).whereType<CriteriaRow>().toList() : [];
  } catch (_) {
    return [];
  }
}

String? encodeCriteria(List<CriteriaRow> rows) => rows.isEmpty ? null : jsonEncode(rows.map((r) => r.toJson()).toList());

List<PrizeRow> decodePrizes(String? json) {
  if (json == null || json.isEmpty) return [];
  try {
    final v = jsonDecode(json);
    return v is List ? v.map(PrizeRow.fromJson).whereType<PrizeRow>().toList() : [];
  } catch (_) {
    return [];
  }
}

String? encodePrizes(List<PrizeRow> rows) => rows.isEmpty ? null : jsonEncode(rows.map((r) => r.toJson()).toList());

/// "30" atau "12,5" untuk bobot; kosong jika tidak ada.
String formatWeight(double? w) {
  if (w == null) return '';
  return w == w.roundToDouble() ? w.toInt().toString() : w.toStringAsFixed(1).replaceAll('.', ',');
}

// ---------------------------------------------------------------------------
// Sebutan @nama di catatan
// ---------------------------------------------------------------------------

/// Id orang yang namanya masih tertulis sebagai "@Nama" di [body].
List<String> mentionedIds(String body, Map<String, String> nameById) {
  final lower = body.toLowerCase();
  return [
    for (final e in nameById.entries)
      if (e.value.trim().isNotEmpty && lower.contains('@${e.value.trim().toLowerCase()}')) e.key,
  ];
}

List<String> decodeMentions(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    final v = jsonDecode(json);
    return v is List ? v.whereType<String>().toList() : const [];
  } catch (_) {
    return const [];
  }
}
````

### `lib/services/image_tools.dart`
```dart
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;

/// Foto dikecilkan sebelum diunggah supaya kuota Storage gratis (1 GB) awet:
/// sisi terpanjang [maxSide] px, JPEG kualitas [quality]. Hasilnya biasanya
/// 200–400 KB dari foto HP 3–6 MB. Gagal membaca (mis. HEIC di HP lama) = null.
Future<Uint8List?> compressPhoto(Uint8List bytes, {int maxSide = 1600, int quality = 80}) async {
  final raw = await _decode(bytes, maxSide);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  return Isolate.run(() {
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    return img.encodeJpg(image, quality: quality);
  });
}

/// Logo kecil (maks. 192 px) dalam base64, disimpan langsung di database supaya
/// tampil offline. Gambar transparan disimpan PNG, selain itu JPEG.
Future<String?> makeLogo(Uint8List bytes) async {
  final raw = await _decode(bytes, 192);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  final encoded = await Isolate.run(() {
    var transparent = false;
    for (var i = 3; i < rgba.length; i += 4) {
      if (rgba[i] < 250) {
        transparent = true;
        break;
      }
    }
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    return transparent ? img.encodePng(image, level: 6) : img.encodeJpg(image, quality: 85);
  });
  final text = base64Encode(encoded);
  return text.length > 110000 ? null : text;
}

Future<(Uint8List, int, int)?> _decode(Uint8List bytes, int maxSide) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(buffer, getTargetSize: (int w, int h) {
      final longest = math.max(w, h);
      if (longest <= maxSide) return ui.TargetImageSize(width: w, height: h);
      final scale = maxSide / longest;
      return ui.TargetImageSize(width: math.max(1, (w * scale).round()), height: math.max(1, (h * scale).round()));
    });
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final result = data == null ? null : (data.buffer.asUint8List(), image.width, image.height);
    image.dispose();
    codec.dispose();
    return result;
  } catch (_) {
    return null;
  }
}

/// Logo base64 menjadi bytes untuk Image.memory (null jika rusak).
Uint8List? logoBytes(String? base64) {
  if (base64 == null || base64.isEmpty) return null;
  try {
    return base64Decode(base64);
  } catch (_) {
    return null;
  }
}
```

### `lib/services/reminders.dart`
```dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import 'app_events.dart';
import 'widget_sync.dart';

/// Pengingat deadline lokal: dijadwalkan di HP, jadi tetap jalan tanpa sinyal
/// dan tanpa server. Memakai jadwal tidak tepat waktu (bisa mundur beberapa
/// menit) supaya tidak perlu izin alarm tepat waktu.
///
/// Pengaturan (di layar Akun): nyala/mati, jam pengingat, dan berapa hari
/// sebelum deadline. Setiap tugasku dan tahap lomba yang bertanggal dapat dua
/// pengingat: H-n dan hari-H, pada jam yang dipilih.

const settingReminders = 'pengingat';
const settingReminderHour = 'pengingat_jam';
const settingReminderDays = 'pengingat_hari';

const _maxScheduled = 60;

final _plugin = FlutterLocalNotificationsPlugin();
bool _ready = false;
StreamSubscription<Object?>? _watch;
Timer? _debounce;

const _deadlineChannel = AndroidNotificationDetails(
  'deadline',
  'Pengingat deadline',
  channelDescription: 'Tugas dan tahap lomba yang mendekati deadline',
  importance: Importance.high,
  priority: Priority.high,
);

const _activityChannel = AndroidNotificationDetails(
  'aktivitas',
  'Aktivitas tim',
  channelDescription: 'Ditugaskan, masukan pembimbing, dan permintaan review',
  importance: Importance.high,
  priority: Priority.high,
);

void _openPayload(String? payload) {
  if (payload != null && payload.isNotEmpty) pendingOpenCard.value = payload;
}

/// Dipanggil sekali saat app dibuka.
Future<void> initReminders() async {
  if (_ready) return;
  try {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher_monochrome'),
      ),
      onDidReceiveNotificationResponse: (response) => _openPayload(response.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _openPayload(launch?.notificationResponse?.payload);
    }
    _ready = true;
  } catch (e) {
    debugPrint('Pengingat tidak aktif: $e');
  }
}

AndroidFlutterLocalNotificationsPlugin? get _android =>
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

/// Apakah notifikasi diizinkan di setelan HP.
Future<bool> notificationsAllowed() async => (await _android?.areNotificationsEnabled()) ?? false;

/// Meminta izin notifikasi (Android 13+). Mengembalikan true jika diizinkan.
Future<bool> requestNotificationPermission() async =>
    (await _android?.requestNotificationsPermission()) ?? false;

Future<void> openNotificationSettings() async {
  try {
    await _plugin.openAppNotificationSettings();
  } catch (_) {
    // Tidak didukung di HP ini.
  }
}

/// Menampilkan notifikasi segera (mis. push yang masuk saat app terbuka).
Future<void> showActivityNotification({required String title, required String body, String? cardId}) async {
  if (!_ready) return;
  await _plugin.show(
    id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 30),
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(android: _activityChannel),
    payload: cardId,
  );
}

/// Mulai menyesuaikan jadwal pengingat setiap kali tugas, tahap, atau
/// pengaturannya berubah. Dipanggil setelah login.
void startReminderSync() {
  _watch?.cancel();
  _watch = db
      .watch('''
        SELECT (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM tasks) AS t,
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM card_stages) AS s,
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM cards) AS c,
               (SELECT group_concat(id || '=' || value) FROM app_settings) AS g
      ''')
      .listen((_) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => unawaited(rescheduleReminders()));
  });
}

/// Berhenti dan menghapus semua jadwal (saat logout).
Future<void> stopReminders() async {
  await _watch?.cancel();
  _watch = null;
  _debounce?.cancel();
  if (_ready) await _plugin.cancelAllPendingNotifications();
}

class _Item {
  const _Item(this.when, this.title, this.body, this.cardId);

  final DateTime when;
  final String title;
  final String body;
  final String cardId;
}

/// Menyusun ulang semua jadwal pengingat dari data di HP.
Future<void> rescheduleReminders() async {
  // Widget layar utama ikut diperbarui setiap data tugas berubah.
  unawaited(updateHomeWidget());
  if (!_ready || currentUserId == null) return;
  try {
    await _plugin.cancelAllPendingNotifications();
    final enabled = (await accountRepo.getSetting(settingReminders)) != 'mati';
    if (!enabled) return;
    final hour = int.tryParse(await accountRepo.getSetting(settingReminderHour) ?? '') ?? 7;
    final days = int.tryParse(await accountRepo.getSetting(settingReminderDays) ?? '') ?? 1;

    final tasks = await db.getAll('''
      SELECT t.title, t.due_at, t.card_id, c.title AS card_title
      FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL AND t.due_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ''', [currentUserId]);
    final stages = await db.getAll('''
      SELECT s.title, s.due_at, s.card_id, c.title AS card_title
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE s.outcome IS NULL AND s.due_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
    ''');

    final now = DateTime.now();
    final items = <_Item>[];
    void plan(String title, String lomba, Object? dueRaw, String cardId, String kind) {
      final due = parseTime(dueRaw);
      if (due == null || due.isBefore(now)) return;
      final day = DateTime(due.year, due.month, due.day, hour);
      final early = day.subtract(Duration(days: days));
      for (final when in {if (days > 0) early, day}) {
        if (when.isAfter(now.add(const Duration(minutes: 1))) && when.isBefore(due)) {
          // Teks dihitung dari saat notifikasi muncul, bukan saat dijadwalkan.
          final gap = DateTime(due.year, due.month, due.day).difference(DateTime(when.year, when.month, when.day)).inDays;
          final rel = switch (gap) { 0 => 'Hari ini', 1 => 'Besok', _ => '$gap hari lagi' };
          items.add(_Item(when, '$kind: $title', '$rel, ${formatDate(due, withTime: true)} · $lomba', cardId));
        }
      }
    }

    for (final t in tasks) {
      plan(t['title'] as String? ?? 'Tugas', t['card_title'] as String? ?? 'Lomba', t['due_at'], t['card_id'] as String,
          'Tugas');
    }
    for (final s in stages) {
      plan(s['title'] as String? ?? 'Tahap', s['card_title'] as String? ?? 'Lomba', s['due_at'], s['card_id'] as String,
          'Tahap');
    }
    items.sort((a, b) => a.when.compareTo(b.when));

    var id = 1;
    for (final item in items.take(_maxScheduled)) {
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(item.when.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(android: _deadlineChannel),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: item.title,
        body: item.body,
        payload: item.cardId,
      );
    }
  } catch (e) {
    debugPrint('Gagal menjadwalkan pengingat: $e');
  }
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
/// oleh tool/patch_android.py). App menulis tiga tugas terdekat ke
/// files/widget_tugas.json lalu meminta widget menggambar ulang lewat channel.
const _channel = MethodChannel('hihu/widget');
const _fileName = 'widget_tugas.json';

Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, _fileName));

Future<void> updateHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final userId = currentUserId;
    final List<Map<String, dynamic>> rows = userId == null
        ? const <Map<String, dynamic>>[]
        : await db.getAll('''
            SELECT t.title, t.due_at, c.title AS card_title
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
            ORDER BY t.due_at IS NULL, t.due_at, t.created_at
            LIMIT 3
          ''', [userId]);
    final total = userId == null
        ? 0
        : ((await db.get('''
            SELECT COUNT(*) AS n FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
          ''', [userId]))['n'] as num? ?? 0).toInt();
    final data = {
      'judul': total == 0 ? 'Tugasku' : 'Tugasku · $total',
      'kosong': userId == null ? 'Masuk ke Hihu Lomba dulu' : 'Tidak ada tugas. Santai dulu!',
      'tugas': [
        for (final r in rows)
          {
            'judul': r['title'] ?? '',
            'info': [
              if (parseTime(r['due_at']) != null) relativeDays(parseTime(r['due_at'])!),
              r['card_title'] ?? '',
            ].where((s) => s.toString().isNotEmpty).join(' · '),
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
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import '../update/update_check.dart';
import 'battery_guide.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'recap.dart';
import 'sync_sheet.dart';
import 'teams_screen.dart';
import 'theme.dart';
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

  Future<void> _report() async {
    final uri = Uri.parse('https://github.com/$githubRepo/issues/new').replace(queryParameters: {
      'title': 'Masalah: ',
      'body': 'Apa yang terjadi:\n\nLangkah sebelum masalah muncul:\n\n---\nBuild $appBuild',
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka GitHub');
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
            Text('Akun', style: context.tt.displayLarge),
            const SizedBox(height: 16),

            // Profil
            Live<String?>(
              stream: todayRepo.watchMyName,
              builder: (context, name) => FlatCard(
                color: hc.anchor,
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  Avatar(name ?? email, size: 64),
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
              ),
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
                        final rank = w['result_rank'] as String?;
                        return Stamp(
                          label: juara ? (rank == null || rank.isEmpty ? 'Juara' : rank) : 'Finalis',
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
            Text(
              pushAvailable
                  ? (pushActive
                      ? 'Notifikasi dari tim aktif: kamu diberi tahu saat ditugaskan, diminta review, atau dapat masukan.'
                      : 'Notifikasi dari tim belum tersambung. Izinkan notifikasi lalu buka ulang app saat online.')
                  : 'Notifikasi dari tim (saat ditugaskan atau dapat masukan) belum aktif di build ini.',
              style: context.tt.bodySmall?.copyWith(color: hc.ink3),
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
                if (githubRepo.isNotEmpty)
                  _Row(
                    icon: Icons.bug_report_rounded,
                    tone: Tone.coral,
                    title: 'Laporkan masalah',
                    subtitle: 'Buka formulir laporan di GitHub',
                    divider: true,
                    onTap: _report,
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
  });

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
        IconTile(icon, tone: tone, size: 40),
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

### `lib/ui/app.dart`
```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/google_auth.dart';
import '../data/backend.dart';
import '../data/repositories.dart';
import 'account_screen.dart';
import 'home_shell.dart';
import 'kit.dart';
import 'mascot.dart';
import 'onboarding.dart';
import 'theme.dart';
import 'widgets.dart';

class HihuApp extends StatelessWidget {
  const HihuApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Tema dari layar Akun (tersimpan di HP). Sebelum terbaca: ikut HP.
    return StreamBuilder<String?>(
      stream: accountRepo.watchSetting(settingTheme),
      builder: (context, snapshot) => MaterialApp(
        title: 'Hihu Lomba',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: themeModeOf(snapshot.data),
        home: const AuthGate(),
      ),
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

  /// null = belum dicek; perkenalan trio hanya sekali di HP ini.
  bool? _introSeen;

  @override
  void initState() {
    super.initState();
    introSeen().then((seen) {
      if (mounted) setState(() => _introSeen = seen);
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AuthState>(
      stream: _authChanges,
      builder: (context, _) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: supabase.auth.currentSession != null
              ? const HomeShell(key: ValueKey('home'))
              : _introSeen == false
                  ? IntroScreen(key: const ValueKey('intro'), onDone: () => setState(() => _introSeen = true))
                  : const LoginScreen(key: ValueKey('login')),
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
                          'Tujuan, tugas, timeline, dan keputusan tim ada di satu halaman lomba. '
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

### `lib/ui/battery_guide.dart`
```dart
import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Panduan supaya pengingat tidak telat di HP yang agresif menghemat baterai.
class BatteryGuideScreen extends StatelessWidget {
  const BatteryGuideScreen({super.key});

  static const _package = 'com.hihu.hihu_lomba';

  static const _brands = [
    (
      'Xiaomi / Redmi / POCO',
      [
        'Setelan > Aplikasi > Kelola aplikasi > Hihu Lomba.',
        'Penghemat baterai: pilih "Tidak ada batasan".',
        'Aktifkan "Mulai otomatis" (Autostart).',
        'Di layar aplikasi terbaru, tahan kartu Hihu Lomba lalu ketuk ikon gembok.',
      ]
    ),
    (
      'OPPO / realme',
      [
        'Setelan > Baterai > Lainnya > Optimalkan penggunaan baterai > Hihu Lomba: jangan optimalkan.',
        'Setelan > Aplikasi > Hihu Lomba > Penggunaan baterai: izinkan aktivitas latar belakang dan mulai otomatis.',
        'Kunci app di layar aplikasi terbaru.',
      ]
    ),
    (
      'vivo / iQOO',
      [
        'Setelan > Baterai > Konsumsi daya latar belakang tinggi: izinkan Hihu Lomba.',
        'i Manager > Manajer aplikasi > Mulai otomatis: aktifkan Hihu Lomba.',
      ]
    ),
    (
      'Samsung',
      [
        'Setelan > Baterai > Batas penggunaan latar belakang: pastikan Hihu Lomba tidak ada di "Aplikasi tidur".',
        'Setelan > Aplikasi > Hihu Lomba > Baterai: pilih "Tidak dibatasi".',
      ]
    ),
    (
      'HP lain (Android bawaan)',
      [
        'Setelan > Aplikasi > Hihu Lomba > Baterai: pilih "Tidak dibatasi" atau "Tanpa pengoptimalan".',
      ]
    ),
  ];

  Future<void> _open(BuildContext context, AndroidIntent intent) async {
    try {
      await intent.launch();
    } catch (_) {
      if (context.mounted) showMessage(context, 'Setelan ini tidak tersedia di HP ini. Ikuti langkah manual di bawah.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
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
              Expanded(child: Text('Pengingat telat?', style: context.tt.displayLarge)),
              const Mascot(Pose.tidur, who: Cast.heksa, size: 76),
            ]),
            const SizedBox(height: 6),
            Text(
              'Beberapa merek HP "menidurkan" app supaya baterai awet, sehingga pengingat datang terlambat. '
              'Izinkan Hihu Lomba berjalan di latar belakang.',
              style: context.tt.bodyLarge?.copyWith(color: hc.ink3),
            ),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              PillButton(
                label: 'Buka setelan app',
                icon: Icons.settings_rounded,
                kind: PillKind.accent,
                onPressed: () => _open(
                  context,
                  AndroidIntent(action: 'android.settings.APPLICATION_DETAILS_SETTINGS', data: 'package:$_package'),
                ),
              ),
              PillButton(
                label: 'Optimasi baterai',
                icon: Icons.battery_saver_rounded,
                kind: PillKind.soft,
                onPressed: () => _open(context, AndroidIntent(action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS')),
              ),
            ]),
            const SectionTitle('Langkah per merek'),
            for (final (brand, steps) in _brands)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FlatCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(brand, style: context.tt.titleSmall),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('${i + 1}. ${steps[i]}', style: context.tt.bodyMedium),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text('Nama menu bisa sedikit berbeda tergantung versi sistemnya.', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
          ],
        ),
      ),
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
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/progress.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import '../services/device_actions.dart';
import '../services/links.dart';
import 'flows.dart';
import 'import_ai.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'lomba_files.dart';
import 'manage.dart';
import 'mascot.dart';
import 'parts.dart';
import 'polls.dart';
import 'recap.dart';
import 'timeline_screen.dart';
import 'reminder_prompt.dart';
import 'sync_sheet.dart';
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
  const _CardView({required this.card, required this.role, this.waitingSync = false, this.isLeader = false});

  final Map<String, dynamic> card;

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
      options: [
        const SheetOption('summary', 'Bagikan ringkasan ke WA', Icons.send_rounded,
            subtitle: 'Tahap, progres, dan tugas yang belum beres', tone: Tone.lime),
        const SheetOption('timeline', 'Jadwal (Gantt dan kalender)', Icons.view_timeline_rounded, tone: Tone.blue),
        const SheetOption('recap', 'Putar recap', Icons.auto_awesome_rounded, subtitle: 'Animasi perjalanan lomba ini', tone: Tone.lavender),
        if (guidebook != null && guidebook.isNotEmpty)
          const SheetOption('guidebook', 'Buka guidebook', Icons.open_in_new_rounded, tone: Tone.blue),
        if (_canWrite)
          const SheetOption('import', 'Isi dari guidebook (AI)', Icons.auto_fix_high_rounded,
              subtitle: 'Tahapan, persyaratan, kriteria, hadiah', tone: Tone.lime),
        if (_isMember && !_archived) ...[
          const SheetOption('invite_pembimbing', 'Undang pembimbing', Icons.school_rounded,
              subtitle: 'Bisa membaca dan memberi masukan', tone: Tone.lavender),
          const SheetOption('invite_tamu', 'Undang tamu', Icons.person_add_alt_1_rounded,
              subtitle: 'Orang luar tim yang ikut lomba ini saja', tone: Tone.lavender),
        ],
        if (_canWrite)
          const SheetOption('rename', 'Ganti nama lomba', Icons.edit_rounded, tone: Tone.blue),
        if (_canWrite) const SheetOption('logo', 'Logo lomba', Icons.image_rounded),
        if (_isMember) const SheetOption('duplicate', 'Duplikat lomba', Icons.copy_all_rounded, subtitle: 'Untuk lomba yang diikuti lagi'),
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
            const SizedBox(height: 8),
            PillRow(children: [
              Tag(cardKindLabels[card['kind']] ?? 'Lomba', tone: kind.tone, icon: kind.icon),
              Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone, icon: statusVisual(status).icon),
              if (card['team_name'] != null) Tag(card['team_name'] as String, icon: Icons.groups_rounded),
            ]),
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
                _SummaryTab(
                  card: card,
                  readOnly: !_canWrite,
                  canManagePeople: _isMember && !_archived,
                  isMember: _isMember && !_archived,
                  isAdvisor: role == 'pembimbing' && !_archived,
                ),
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
                _ReviewSection(cardId: _cardId, teamId: card['team_id'] as String, isAdvisor: isAdvisor),
                FilesSection(cardId: _cardId, teamId: card['team_id'] as String, readOnly: readOnly),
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
      message: due == null ? 'Belum bertanggal' : '${formatDate(due)} · ${relativeDays(due)}',
      options: [
        SheetOption('date', due == null ? 'Atur deadline' : 'Ubah deadline', Icons.event_rounded, tone: Tone.blue),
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
        final picked = await pickDeadline(context, help: 'Deadline "$title"', initial: due);
        if (picked != null && context.mounted) {
          final ok = await runAction(context, () => taskRepo.setStageDue(id, picked));
          if (ok && context.mounted) await askReminderPermissionOnce(context);
        }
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
        if (t['review_requested_at'] != null) const Tag('Minta review', tone: Tone.lavender, icon: Icons.rate_review_rounded),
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
              return ListView(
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

### `lib/ui/decisions_screen.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Daftar keputusan dari semua lomba satu tim, dikelompokkan per lomba.
class TeamDecisionsScreen extends StatelessWidget {
  const TeamDecisionsScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => activityRepo.watchTeamDecisions(teamId),
          builder: (context, rows) {
            final groups = <String, List<Map<String, dynamic>>>{};
            for (final r in rows) {
              groups.putIfAbsent(r['card_id'] as String, () => []).add(r);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                ),
                const SizedBox(height: 14),
                Text('Keputusan tim', style: context.tt.displayLarge),
                const SizedBox(height: 6),
                Text('${rows.length} keputusan dari ${groups.length} lomba. Ketuk untuk membuka lombanya.',
                    style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
                const SizedBox(height: 10),
                if (rows.isEmpty)
                  const EmptyState(
                    pose: Pose.mikir,
                    who: Cast.heksa,
                    title: 'Belum ada keputusan',
                    message: 'Pilih jenis "Keputusan" saat menulis catatan di lomba supaya hasil rapat terkumpul di sini.',
                  ),
                for (final entry in groups.entries) ...[
                  SectionTitle(entry.value.first['card_title'] as String? ?? 'Lomba', count: entry.value.length),
                  for (final d in entry.value)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: FlatCard(
                        padding: const EdgeInsets.all(14),
                        onTap: () => openCard(context, d['card_id'] as String),
                        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          IconTile(d['pinned_at'] != null ? Icons.push_pin_rounded : Icons.gavel_rounded, tone: Tone.lavender, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(d['body'] as String? ?? '', style: context.tt.bodyLarge),
                              const SizedBox(height: 4),
                              Text(
                                '${d['author_name'] ?? 'Anggota'} · ${formatDate(parseTime(d['created_at']))}',
                                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                              ),
                            ]),
                          ),
                        ]),
                      ),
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
```

### `lib/ui/flows.dart`
```dart
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'steppers.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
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
      SheetOption('card', 'Lomba baru', Icons.emoji_events_rounded,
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

Future<void> createTeamFlow(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CreateTeamStepper()));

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
  await _join(context, input);
}

/// Link undangan yang membuka app: tampilkan kodenya dan minta konfirmasi
/// dulu, supaya pengguna tidak tergabung tanpa sengaja.
Future<void> joinFromLink(BuildContext context, String code) async {
  final ok = await confirmDialog(
    context,
    title: 'Gabung lewat undangan?',
    message: code.length <= 8
        ? 'Kamu diundang ke sebuah tim dengan kode ${code.toUpperCase()}.'
        : 'Kamu diundang ke sebuah lomba. Token undangan hanya berlaku untuk satu orang.',
    confirm: 'Gabung',
    danger: false,
    pose: Pose.halo,
    who: Cast.semi,
  );
  if (ok && context.mounted) await _join(context, code);
}

Future<void> _join(BuildContext context, String input) async {
  String? teamId;
  final ok = await runAction(context, () async => teamId = await teamRepo.joinWithCodeOrToken(input));
  if (!ok || !context.mounted) return;
  if (teamId != null) {
    await openTeam(context, teamId!);
  } else {
    showMessage(context, 'Undangan diterima. Lombanya muncul setelah sinkron.');
  }
}

/// Mulai lomba baru lewat stepper. Belum punya tim: ajak buat tim dulu.
Future<void> startNewCard(BuildContext context, {String? teamId}) async {
  final teams = await teamRepo.watchMyTeams().first;
  if (!context.mounted) return;
  if (teams.isEmpty) {
    final create = await confirmDialog(
      context,
      title: 'Buat tim dulu',
      message: 'Setiap lomba milik satu tim, supaya tugas dan catatannya bisa dibagi.',
      confirm: 'Buat tim',
      danger: false,
      pose: Pose.mikir,
      who: Cast.semi,
    );
    if (create && context.mounted) await createTeamFlow(context);
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => NewLombaStepper(teams: teams, teamId: teamId)),
  );
}

/// Sheet card baru: nama + jenis. Template mengisi sisanya (Tesler's Law), dan
/// isinya ditampilkan sebelum dibuat supaya tidak ada kejutan.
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

### `lib/ui/gallery.dart`
```dart
import 'dart:io';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Galeri foto dokumentasi: satu lomba ([cardId]) atau semua lomba satu tim.
class GalleryScreen extends StatelessWidget {
  const GalleryScreen({super.key, this.cardId, required this.teamId, this.canUpload = false, this.title});

  final String? cardId;
  final String teamId;
  final bool canUpload;
  final String? title;

  Future<void> _upload(BuildContext context) async {
    final id = cardId;
    if (id == null) return;
    final folderId = await folderRepo.ensureRoot(cardId: id, teamId: teamId, name: 'Dokumentasi');
    if (!context.mounted) return;
    await photoUploadFlow(context, cardId: id, teamId: teamId, folderId: folderId);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => folderRepo.watchPhotos(cardId: cardId, teamId: cardId == null ? teamId : null),
          builder: (context, photos) => CustomScrollView(slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
              sliver: SliverToBoxAdapter(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                    const Spacer(),
                    if (canUpload && cardId != null)
                      PillButton(
                        label: 'Unggah foto',
                        icon: Icons.add_photo_alternate_rounded,
                        kind: PillKind.accent,
                        onPressed: () => _upload(context),
                      ),
                  ]),
                  const SizedBox(height: 14),
                  Text(title ?? 'Galeri', style: context.tt.displayLarge),
                  const SizedBox(height: 4),
                  Text(
                    photos.isEmpty
                        ? 'Foto dokumentasi lomba tampil di sini.'
                        : '${photos.length} foto · dikecilkan otomatis saat diunggah',
                    style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
                  ),
                  const SizedBox(height: 16),
                  if (photos.isEmpty)
                    EmptyState(
                      pose: Pose.senang,
                      who: Cast.koko,
                      title: 'Belum ada foto',
                      message: canUpload && cardId != null
                          ? 'Unggah foto kegiatan, poster, atau momen pengumuman. Masuk ke folder Dokumentasi.'
                          : 'Foto dari setiap lomba tim akan dikumpulkan di sini.',
                    ),
                ]),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 40),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 6, crossAxisSpacing: 6),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => Pressable(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(builder: (_) => _PhotoViewer(photos: photos, initial: i)),
                    ),
                    semanticLabel: 'Foto ${photos[i]['title']}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: PhotoImage(photo: photos[i], thumbnail: true),
                    ),
                  ),
                  childCount: photos.length,
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Foto dari salinan offline, atau dari Storage lewat link sementara.
class PhotoImage extends StatefulWidget {
  const PhotoImage({super.key, required this.photo, this.thumbnail = false, this.fit = BoxFit.cover});

  final Map<String, dynamic> photo;
  final bool thumbnail;
  final BoxFit fit;

  @override
  State<PhotoImage> createState() => _PhotoImageState();
}

class _PhotoImageState extends State<PhotoImage> {
  // Link sementara berlaku 10 menit; disimpan 8 menit supaya tidak diminta ulang terus.
  static final _urls = <String, (String, DateTime)>{};
  Future<String>? _url;

  @override
  void initState() {
    super.initState();
    _resolve();
  }

  @override
  void didUpdateWidget(PhotoImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.photo['id'] != widget.photo['id']) _resolve();
  }

  void _resolve() {
    final path = widget.photo['storage_path'] as String?;
    if (widget.photo['local_path'] != null || path == null) {
      _url = null;
      return;
    }
    final cached = _urls[path];
    if (cached != null && DateTime.now().difference(cached.$2) < const Duration(minutes: 8)) {
      _url = Future.value(cached.$1);
      return;
    }
    _url = fileRepo.signedUrl(path).then((u) {
      _urls[path] = (u, DateTime.now());
      return u;
    });
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final cache = widget.thumbnail ? 360 : null;
    Widget broken() => Container(
          color: hc.muted,
          alignment: Alignment.center,
          child: Icon(Icons.image_not_supported_rounded, color: hc.ink3),
        );
    final local = widget.photo['local_path'] as String?;
    if (local != null) {
      return Image.file(File(local), fit: widget.fit, cacheWidth: cache, errorBuilder: (_, __, ___) => broken());
    }
    final future = _url;
    if (future == null) return broken();
    return FutureBuilder<String>(
      future: future,
      builder: (context, snap) {
        if (snap.hasError) return broken();
        if (!snap.hasData) return Container(color: hc.muted);
        return Image.network(
          snap.data!,
          fit: widget.fit,
          cacheWidth: cache,
          errorBuilder: (_, __, ___) => broken(),
          loadingBuilder: (context, child, progress) => progress == null ? child : Container(color: hc.muted),
        );
      },
    );
  }
}

class _PhotoViewer extends StatefulWidget {
  const _PhotoViewer({required this.photos, required this.initial});

  final Rows photos;
  final int initial;

  @override
  State<_PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<_PhotoViewer> {
  late final _controller = PageController(initialPage: widget.initial);
  late int _index = widget.initial;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final photo = widget.photos[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(children: [
        PageView.builder(
          controller: _controller,
          itemCount: widget.photos.length,
          onPageChanged: (i) => setState(() => _index = i),
          itemBuilder: (context, i) => InteractiveViewer(
            maxScale: 4,
            child: Center(child: PhotoImage(photo: widget.photos[i], fit: BoxFit.contain)),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
            child: Row(children: [
              CircleIconButton(
                icon: Icons.close_rounded,
                tooltip: 'Tutup',
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
                onPressed: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(photo['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: context.tt.titleSmall?.copyWith(color: Colors.white)),
                  Text(
                    [
                      if (photo['card_title'] != null) photo['card_title'] as String,
                      formatDate(parseTime(photo['created_at'])),
                    ].join(' · '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.tt.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ]),
              ),
              CircleIconButton(
                icon: Icons.download_for_offline_rounded,
                tooltip: 'Simpan offline',
                background: Colors.white.withValues(alpha: 0.14),
                foreground: Colors.white,
                onPressed: photo['local_path'] != null ? null : () => saveOffline(context, photo),
              ),
            ]),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 24,
          child: SafeArea(
            top: false,
            child: Text('${_index + 1} / ${widget.photos.length}',
                textAlign: TextAlign.center, style: context.tt.labelLarge?.copyWith(color: Colors.white70)),
          ),
        ),
      ]),
    );
  }
}
```

### `lib/ui/import_ai.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Bedah guidebook dengan AI pilihan pengguna (ChatGPT, Gemini, dll.):
/// salin prompt, tempel hasilnya, cek pratinjau, lalu terapkan.
///
/// Dengan [cardId]: hasilnya langsung diterapkan ke lomba itu.
/// Tanpa [cardId]: layar ditutup dengan [GuidebookImport] (dipakai stepper lomba baru).
class ImportGuidebookScreen extends StatefulWidget {
  const ImportGuidebookScreen({super.key, this.cardId, this.teamId});

  final String? cardId;
  final String? teamId;

  @override
  State<ImportGuidebookScreen> createState() => _ImportGuidebookScreenState();
}

class _ImportGuidebookScreenState extends State<ImportGuidebookScreen> {
  final _answer = TextEditingController();
  GuidebookImport? _result;
  String? _error;
  bool _replaceStages = true;
  bool _busy = false;

  @override
  void dispose() {
    _answer.dispose();
    super.dispose();
  }

  Future<void> _copyPrompt() async {
    await Clipboard.setData(const ClipboardData(text: guidebookPrompt));
    if (mounted) showMessage(context, 'Prompt disalin. Tempel di AI, lalu lampirkan guidebook-nya.');
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null || text.isEmpty) {
      if (mounted) showMessage(context, 'Clipboard kosong');
      return;
    }
    _answer.text = text;
    _read();
  }

  void _read() {
    setState(() {
      try {
        final result = parseGuidebookJson(_answer.text);
        if (result.isEmpty) {
          _error = 'Jawaban terbaca, tapi isinya kosong. Pastikan guidebook ikut dikirim ke AI.';
          _result = null;
        } else {
          _result = result;
          _error = null;
        }
      } on FormatException catch (e) {
        _result = null;
        _error = e.message;
      }
    });
  }

  Future<void> _apply() async {
    final result = _result;
    if (result == null) return;
    final cardId = widget.cardId;
    final teamId = widget.teamId;
    if (cardId == null || teamId == null) {
      Navigator.pop(context, result);
      return;
    }
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => lombaExtras.applyImport(cardId: cardId, teamId: teamId, data: result, replaceStages: _replaceStages),
      success: 'Isi guidebook diterapkan',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, result);
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka $url');
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final result = _result;
    Widget step(int n, String title, String body, List<Widget> actions) => FlatCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hc.ink, shape: BoxShape.circle),
                child: Text('$n', style: context.tt.labelLarge?.copyWith(color: hc.paper)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: context.tt.titleMedium)),
            ]),
            const SizedBox(height: 8),
            Text(body, style: context.tt.bodyMedium?.copyWith(color: hc.ink2)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ]),
        );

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
              Expanded(child: Text('Bedah guidebook', style: context.tt.displayLarge)),
              const Mascot(Pose.baca, who: Cast.heksa, size: 72),
            ]),
            const SizedBox(height: 6),
            Text(
              'AI membaca guidebook, app mengisi tahapan, tanggal, persyaratan, kriteria, dan hadiah. '
              'Gratis, pakai akun AI-mu sendiri.',
              style: context.tt.bodyLarge?.copyWith(color: hc.ink3),
            ),
            const SizedBox(height: 16),
            step(1, 'Salin prompt', 'Prompt ini meminta AI menjawab dalam format yang dibaca app.', [
              PillButton(label: 'Salin prompt', icon: Icons.content_copy_rounded, kind: PillKind.accent, onPressed: _copyPrompt),
            ]),
            const SizedBox(height: 10),
            step(2, 'Kirim ke AI bersama guidebook', 'Tempel prompt, lalu lampirkan PDF guidebook atau tempel isinya di bawah prompt.', [
              PillButton(label: 'ChatGPT', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://chatgpt.com')),
              PillButton(label: 'Gemini', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://gemini.google.com/app')),
              PillButton(label: 'Claude', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://claude.ai')),
            ]),
            const SizedBox(height: 10),
            step(3, 'Tempel jawaban AI', 'Salin seluruh jawabannya (termasuk tanda { dan }), lalu tempel di sini.', [
              PillButton(label: 'Tempel dari clipboard', icon: Icons.content_paste_rounded, kind: PillKind.accent, onPressed: _paste),
            ]),
            const SizedBox(height: 10),
            TextField(
              controller: _answer,
              minLines: 3,
              maxLines: 8,
              style: context.tt.bodySmall,
              decoration: fieldDecoration(context, hint: '{ "nama_lomba": ... }'),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),
            PillButton(label: 'Baca hasil', icon: Icons.auto_awesome_rounded, kind: PillKind.primary, expand: true, onPressed: _read),
            if (_error != null) ...[
              const SizedBox(height: 12),
              FlatCard(
                color: hc.tone(Tone.coral).soft,
                padding: const EdgeInsets.all(14),
                child: Text(_error!, style: context.tt.bodyMedium?.copyWith(color: hc.tone(Tone.coral).ink)),
              ),
            ],
            if (result != null) ...[
              const SectionTitle('Pratinjau'),
              _Preview(data: result),
              if (widget.cardId != null && result.stages.isNotEmpty) ...[
                const SizedBox(height: 12),
                FlatCard(
                  padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                  child: Row(children: [
                    Expanded(
                      child: Text('Ganti tahapan lomba dengan tahapan dari guidebook',
                          style: context.tt.bodyMedium),
                    ),
                    Switch(value: _replaceStages, onChanged: (v) => setState(() => _replaceStages = v)),
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              PillButton(
                label: widget.cardId == null ? 'Pakai hasil ini' : 'Terapkan ke lomba',
                icon: Icons.check_rounded,
                kind: PillKind.accent,
                large: true,
                expand: true,
                busy: _busy,
                onPressed: _apply,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.data});

  final GuidebookImport data;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    Widget group(String title, List<String> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
              const SizedBox(height: 4),
              for (final i in items) Text('• $i', style: context.tt.bodyMedium),
            ]),
          );
    return FlatCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (data.title != null) Text(data.title!, style: context.tt.titleLarge),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (data.kind != null) Tag(cardKindLabels[data.kind] ?? data.kind!, tone: Tone.blue),
          if (data.organizer != null) Tag(data.organizer!, icon: Icons.apartment_rounded),
        ]),
        if (data.theme != null) ...[
          const SizedBox(height: 8),
          Text('Tema: ${data.theme}', style: context.tt.bodyMedium),
        ],
        group('Tahapan', [
          for (final s in data.stages) '${s.title}${s.due == null ? '' : ' — ${formatDate(s.due, withTime: s.due!.hour != 23)}'}',
        ]),
        group('Persyaratan (jadi to-do yang selesai saat dilampiri)', data.requirements),
        group('Berkas wajib', data.deliverables),
        group('Kriteria penilaian', [
          for (final c in data.criteria) '${c.name}${c.weight == null ? '' : ' (${formatWeight(c.weight)}%)'}',
        ]),
        group('Hadiah', [for (final p in data.prizes) '${p.rank}: ${p.prize}']),
        group('Catatan penting (disimpan sebagai catatan)', data.notes),
      ]),
    );
  }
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

class ObjectiveTables extends StatelessWidget {
  const ObjectiveTables({super.key, required this.card, required this.canEdit});

  final Map<String, dynamic> card;
  final bool canEdit;

  String get _cardId => card['id'] as String;

  @override
  Widget build(BuildContext context) {
    final criteria = decodeCriteria(card['criteria_table'] as String?);
    final prizes = decodePrizes(card['prizes_table'] as String?);
    final total = criteria.fold<double>(0, (s, r) => s + (r.weight ?? 0));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(
        'Kriteria penilaian',
        count: criteria.isEmpty ? null : criteria.length,
        action: canEdit ? '+ Kriteria' : null,
        onAction: canEdit ? () => _editCriteria(context, criteria, null) : null,
      ),
      if (criteria.isEmpty)
        _EmptyLine(canEdit
            ? 'Salin kriteria dan bobot dari guidebook supaya tim tahu bagian mana yang paling dinilai.'
            : 'Belum ada kriteria.')
      else
        _Table(
          headers: const ['Kriteria', 'Bobot', 'Catatan'],
          flex: const [5, 2, 5],
          rows: [
            for (final r in criteria) [r.name, r.weight == null ? '–' : '${formatWeight(r.weight)}%', r.note],
          ],
          footer: total > 0 ? ['Total', '${formatWeight(total)}%', total == 100 ? '' : 'Belum 100%'] : null,
          onTapRow: canEdit ? (i) => _editCriteria(context, criteria, i) : null,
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

  Future<void> _editCriteria(BuildContext context, List<CriteriaRow> rows, int? index) async {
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
    if (context.mounted) await runAction(context, () => lombaExtras.setCriteria(_cardId, next));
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
      for (final t in teams) SheetOption(t['id'] as String, t['name'] as String? ?? 'Tim', Icons.groups_rounded, tone: toneFor(t['name'] as String?)),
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

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/text_clean.dart';
import '../services/image_tools.dart';
import 'gallery.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Berkas lomba dalam folder bertingkat (seperti Drive): unggahan (maks.
/// 20 MB, butuh internet), foto yang dikecilkan, atau link. Unggahan bisa
/// disimpan offline per berkas; salinannya dibersihkan saat lomba diarsipkan
/// atau dihapus.

/// Batas yang memicu peringatan berkas offline di HP.
const offlineWarnBytes = 500 * 1024 * 1024;

String formatBytes(num bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(0)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)} GB';
}

IconData _fileIcon(Map<String, dynamic> f) {
  if (f['kind'] == 'link') return Icons.link_rounded;
  final mime = f['mime_type'] as String? ?? '';
  if (mime.startsWith('image/')) return Icons.image_rounded;
  if (mime.contains('pdf')) return Icons.picture_as_pdf_rounded;
  if (mime.contains('sheet') || mime.contains('excel')) return Icons.table_chart_rounded;
  if (mime.contains('presentation') || mime.contains('powerpoint')) return Icons.slideshow_rounded;
  return Icons.description_rounded;
}

// ---------------------------------------------------------------------------
// Ringkasan: folder di akar + berkas lepas
// ---------------------------------------------------------------------------

/// Bagian "Berkas" di Ringkasan lomba.
class FilesSection extends StatelessWidget {
  const FilesSection({super.key, required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  void _open(BuildContext context, {String? folderId}) => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<int>(
      stream: () => folderRepo.watchFileCount(cardId),
      builder: (context, total) => Live<Rows>(
        stream: () => folderRepo.watchChildren(cardId, null),
        builder: (context, folders) => Live<Rows>(
          stream: () => folderRepo.watchFiles(cardId, null),
          builder: (context, loose) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SectionTitle(
              'Berkas',
              count: total == 0 ? null : total,
              action: 'Buka semua',
              onAction: () => _open(context),
            ),
            if (folders.isEmpty && loose.isEmpty)
              Text(
                readOnly
                    ? 'Belum ada berkas.'
                    : 'Buat folder, unggah file (maks. 20 MB), foto, atau tempel link Drive. Unggahan bisa disimpan offline.',
                style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
              ),
            if (folders.isNotEmpty)
              TwoColumnGrid(children: [
                for (final f in folders.take(6)) _FolderTile(folder: f, onTap: () => _open(context, folderId: f['id'] as String)),
              ]),
            if (folders.length > 6)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('+${folders.length - 6} folder lain', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ),
            if (loose.isNotEmpty) ...[
              const SizedBox(height: 10),
              FlatCard(
                padding: const EdgeInsets.all(6),
                child: Column(children: [
                  for (final f in loose.take(3)) FileRow(file: f, readOnly: readOnly),
                  if (loose.length > 3)
                    TextButton(onPressed: () => _open(context), child: Text('${loose.length - 3} berkas lain')),
                ]),
              ),
            ],
            if (!readOnly) ...[
              const SizedBox(height: 10),
              Wrap(spacing: 8, runSpacing: 8, children: [
                PillButton(
                  label: 'Tambah',
                  icon: Icons.add_rounded,
                  kind: PillKind.soft,
                  onPressed: () => addFileFlow(context, cardId: cardId, teamId: teamId, folderId: null),
                ),
                PillButton(
                  label: 'Galeri foto',
                  icon: Icons.photo_library_rounded,
                  kind: PillKind.soft,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(builder: (_) => GalleryScreen(cardId: cardId, teamId: teamId, canUpload: true)),
                  ),
                ),
              ]),
            ],
          ]),
        ),
      ),
    );
  }
}

class _FolderTile extends StatelessWidget {
  const _FolderTile({required this.folder, required this.onTap});

  final Map<String, dynamic> folder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final files = asInt(folder['file_count']);
    final sub = asInt(folder['folder_count']);
    return FlatCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      radius: 20,
      semanticLabel: 'Folder ${folder['name']}',
      child: Row(children: [
        IconTile(Icons.folder_rounded, tone: toneFor(folder['name'] as String?), size: 38),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(folder['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
            Text(
              [if (sub > 0) '$sub folder', '$files berkas'].join(' · '),
              style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Layar folder
// ---------------------------------------------------------------------------

class FolderScreen extends StatelessWidget {
  const FolderScreen({super.key, required this.cardId, required this.teamId, this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;

  /// null = akar lomba.
  final String? folderId;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => folderRepo.watchChildren(cardId, folderId),
          builder: (context, folders) => Live<Rows>(
            stream: () => folderRepo.watchFiles(cardId, folderId),
            builder: (context, files) => ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const Spacer(),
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
                ]),
                const SizedBox(height: 12),
                _Breadcrumb(cardId: cardId, teamId: teamId, folderId: folderId, readOnly: readOnly),
                const SizedBox(height: 14),
                if (folders.isEmpty && files.isEmpty)
                  EmptyState(
                    pose: Pose.baca,
                    who: Cast.koko,
                    compact: true,
                    title: 'Folder kosong',
                    message: readOnly ? 'Belum ada isi.' : 'Tekan + untuk membuat subfolder, mengunggah, atau menempel link.',
                  ),
                for (final f in folders)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: FlatCard(
                      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                      radius: 20,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => FolderScreen(cardId: cardId, teamId: teamId, folderId: f['id'] as String, readOnly: readOnly),
                        ),
                      ),
                      onLongPress: readOnly ? null : () => _folderOptions(context, f),
                      child: Row(children: [
                        IconTile(Icons.folder_rounded, tone: toneFor(f['name'] as String?), size: 40),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(f['name'] as String? ?? '', style: context.tt.titleSmall),
                            Text(
                              [
                                if (asInt(f['folder_count']) > 0) '${asInt(f['folder_count'])} folder',
                                '${asInt(f['file_count'])} berkas',
                              ].join(' · '),
                              style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                            ),
                          ]),
                        ),
                        if (!readOnly)
                          CircleIconButton(
                            icon: Icons.more_horiz_rounded,
                            tooltip: 'Pilihan folder',
                            size: 40,
                            onPressed: () => _folderOptions(context, f),
                          ),
                      ]),
                    ),
                  ),
                if (files.isNotEmpty) ...[
                  if (folders.isNotEmpty) const SizedBox(height: 6),
                  FlatCard(
                    padding: const EdgeInsets.all(6),
                    child: Column(children: [for (final f in files) FileRow(file: f, readOnly: readOnly)]),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _folderOptions(BuildContext context, Map<String, dynamic> folder) async {
    final id = folder['id'] as String;
    final name = folder['name'] as String? ?? 'Folder';
    final choice = await showOptionsSheet<String>(
      context,
      title: name,
      options: const [
        SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
        SheetOption('move', 'Pindahkan', Icons.drive_file_move_rounded),
        SheetOption('delete', 'Hapus folder', Icons.delete_outline_rounded,
            subtitle: 'Isinya pindah ke folder di atasnya', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'rename':
        final value = await askText(context, title: 'Ganti nama folder', initial: name, confirm: 'Simpan');
        if (value != null && value.trim().isNotEmpty && context.mounted) {
          await runAction(context, () => folderRepo.rename(id, value));
        }
      case 'move':
        final excluded = await folderRepo.descendants(id);
        if (!context.mounted) return;
        final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan "$name" ke', excluded: excluded);
        if (target != null && context.mounted) {
          await runAction(context, () => folderRepo.moveFolder(id, target.isEmpty ? null : target), success: 'Folder dipindahkan');
        }
      case 'delete':
        final ok = await confirmDialog(
          context,
          title: 'Hapus folder "$name"?',
          message: 'Folder dihapus. Subfolder dan berkas di dalamnya pindah ke folder di atasnya, tidak ikut terhapus.',
          confirm: 'Hapus folder',
        );
        if (ok && context.mounted) await runAction(context, () => folderRepo.delete(id), success: 'Folder dihapus');
    }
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

// ---------------------------------------------------------------------------
// Baris berkas
// ---------------------------------------------------------------------------

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.file, required this.readOnly});

  final Map<String, dynamic> file;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final offline = file['local_path'] != null;
    final size = file['size_bytes'];
    final meta = [
      if (file['kind'] == 'link') Uri.tryParse(file['url'] as String? ?? '')?.host ?? 'link',
      if (size is num) formatBytes(size),
      if (offline) 'tersimpan offline',
    ].join(' · ');
    return Pressable(
      onTap: () => openLombaFile(context, file),
      onLongPress: () => _fileOptions(context, file, readOnly),
      semanticLabel: 'Buka ${file['title']}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Row(children: [
          IconTile(_fileIcon(file), tone: offline ? Tone.lime : Tone.lavender, size: 40),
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

/// Membuka berkas: salinan offline jika ada, link sementara untuk unggahan,
/// atau link aslinya.
Future<void> openLombaFile(BuildContext context, Map<String, dynamic> file) async {
  final local = file['local_path'] as String?;
  try {
    if (local != null) {
      final result = await OpenFilex.open(local);
      if (result.type != ResultType.done && context.mounted) {
        showMessage(context, result.type == ResultType.noAppToOpen ? 'Tidak ada app untuk membuka berkas ini' : result.message);
      }
      return;
    }
    final String url;
    if (file['kind'] == 'link') {
      url = normalizeUrl(file['url'] as String? ?? '');
    } else {
      url = await fileRepo.signedUrl(file['storage_path'] as String);
    }
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) showMessage(context, 'Berkas tidak bisa dibuka');
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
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
      const SheetOption('open', 'Buka', Icons.open_in_new_rounded, tone: Tone.blue),
      if (upload && !offline)
        const SheetOption('offline', 'Simpan offline', Icons.download_for_offline_rounded,
            subtitle: 'Bisa dibuka tanpa sinyal di HP ini', tone: Tone.lime),
      if (offline) const SheetOption('unoffline', 'Hapus salinan offline', Icons.cloud_off_rounded),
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

// ---------------------------------------------------------------------------
// Menambah isi
// ---------------------------------------------------------------------------

/// Tombol +: subfolder, unggah file, foto, atau link.
Future<void> addFileFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) async {
  final how = await showOptionsSheet<String>(
    context,
    title: 'Tambah',
    options: const [
      SheetOption('folder', 'Folder baru', Icons.create_new_folder_rounded, tone: Tone.blue),
      SheetOption('photo', 'Foto', Icons.add_photo_alternate_rounded,
          subtitle: 'Dikecilkan otomatis supaya hemat kuota', tone: Tone.lime),
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB, butuh internet', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded,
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
    case 'photo':
      await photoUploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'upload':
      await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
    case 'link':
      await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId);
  }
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

/// Memilih lalu mengunggah satu file. Untuk persyaratan, [taskId] diisi dan
/// persyaratannya langsung selesai.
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
  showMessage(context, 'Mengunggah ${file.name}…');
  final bytes = await file.readAsBytes();
  if (!context.mounted) return;
  await runAction(
    context,
    () => fileRepo.upload(
      cardId: cardId,
      teamId: teamId,
      title: title ?? file.name,
      fileName: file.name,
      bytes: bytes,
      mimeType: file.mimeType,
      category: taskId == null ? 'lampiran' : 'administrasi',
      taskId: taskId,
      folderId: folderId,
    ),
    success: taskId == null ? 'Berkas terunggah' : 'Terunggah. Persyaratan ditandai selesai.',
  );
}

/// Memilih beberapa foto, mengecilkannya (sisi terpanjang 1600 px), lalu mengunggah.
Future<void> photoUploadFlow(BuildContext context, {required String cardId, required String teamId, String? folderId}) async {
  final List<fs.XFile> picked;
  try {
    picked = await fs.openFiles(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Foto', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'], mimeTypes: ['image/*']),
    ]);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (picked.isEmpty || !context.mounted) return;
  var done = 0;
  var failed = 0;
  for (final photo in picked) {
    if (!context.mounted) return;
    showMessage(context, 'Mengunggah foto ${done + failed + 1} dari ${picked.length}…');
    try {
      final original = await photo.readAsBytes();
      final small = await compressPhoto(original);
      final Uint8List bytes = small ?? original;
      if (bytes.length > maxUploadBytes) throw StateError('Foto ${photo.name} lebih dari 20 MB');
      final base = photo.name.contains('.') ? photo.name.substring(0, photo.name.lastIndexOf('.')) : photo.name;
      await fileRepo.upload(
        cardId: cardId,
        teamId: teamId,
        title: base,
        fileName: small == null ? photo.name : '$base.jpg',
        bytes: bytes,
        mimeType: small == null ? (photo.mimeType ?? 'image/jpeg') : 'image/jpeg',
        category: 'dokumentasi',
        folderId: folderId,
      );
      done++;
    } catch (e) {
      failed++;
      if (context.mounted) showMessage(context, errorMessage(e));
    }
  }
  if (context.mounted && done > 0) {
    showMessage(context, failed == 0 ? '$done foto terunggah' : '$done foto terunggah, $failed gagal');
  }
}

/// Melampirkan berkas ke persyaratan: unggah file atau tempel link. Berkasnya
/// masuk folder "Administrasi" jika ada.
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
      SheetOption('upload', 'Unggah file', Icons.upload_file_rounded, subtitle: 'Maks. 20 MB, butuh internet', tone: Tone.lime),
      SheetOption('link', 'Tempel link', Icons.link_rounded, subtitle: 'Google Drive atau link lain', tone: Tone.blue),
    ],
  );
  if (how == null || !context.mounted) return;
  final folderId = await folderRepo.findRoot(cardId, 'Administrasi');
  if (!context.mounted) return;
  if (how == 'upload') {
    await uploadFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  } else {
    await linkFlow(context, cardId: cardId, teamId: teamId, folderId: folderId, taskId: taskId, title: title);
  }
}
```

### `lib/ui/member_card.dart`
```dart
import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import 'kit.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Kartu profil anggota: foto, peran, beban kerja, dan prestasi bersama tim.
Future<void> showMemberCard(BuildContext context, {required String userId, String? teamId}) => showHihuSheet<void>(
      context,
      builder: (sheetContext) => Live<Map<String, dynamic>?>(
        stream: () => peopleRepo.watchMember(userId, teamId),
        builder: (context, m) {
          final hc = context.hc;
          if (m == null) return const SheetBody(title: 'Profil belum tersinkron');
          final name = m['display_name'] as String? ?? 'Anggota';
          final role = m['team_role'] as String?;
          final me = userId == currentUserId;
          Widget stat(String value, String label, Tone tone) => Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: hc.tone(tone).soft, borderRadius: BorderRadius.circular(20)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(value, style: context.tt.displaySmall?.copyWith(color: hc.tone(tone).ink)),
                    Text(label, style: context.tt.labelMedium?.copyWith(color: hc.tone(tone).ink)),
                  ]),
                ),
              );
          return SheetBody(
            leading: _Photo(url: m['avatar_url'] as String?, name: name),
            title: me ? '$name (kamu)' : name,
            message: role == null ? null : (role == 'ketua' ? 'Ketua tim' : 'Anggota tim'),
            children: [
              Row(children: [
                stat('${asInt(m['open_tasks'])}', 'tugas aktif', Tone.blue),
                const SizedBox(width: 8),
                stat('${asInt(m['done_tasks'])}', 'tugas selesai', Tone.lime),
                const SizedBox(width: 8),
                stat('${asInt(m['lomba_count'])}', 'lomba', Tone.lavender),
              ]),
              Live<Rows>(
                stream: () => peopleRepo.watchMemberWins(userId, teamId),
                builder: (context, wins) => wins.isEmpty
                    ? const SizedBox.shrink()
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        const SectionTitle('Prestasi bersama tim', top: 18),
                        SizedBox(
                          height: 150,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: wins.length,
                            separatorBuilder: (_, __) => const SizedBox(width: 8),
                            itemBuilder: (context, i) {
                              final w = wins[i];
                              final juara = w['result'] == 'juara';
                              return Stamp(
                                width: 110,
                                label: juara ? 'Juara${w['result_rank'] == null ? '' : ' ${w['result_rank']}'}' : 'Finalis',
                                caption: w['title'] as String? ?? '',
                                icon: juara ? Icons.emoji_events_rounded : Icons.military_tech_rounded,
                                tone: juara ? Tone.lime : Tone.lavender,
                              );
                            },
                          ),
                        ),
                      ]),
              ),
            ],
          );
        },
      ),
    );

class _Photo extends StatelessWidget {
  const _Photo({required this.url, required this.name});

  final String? url;
  final String name;

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty) return Avatar(name, size: 84);
    return ClipOval(
      child: Image.network(
        u,
        width: 84,
        height: 84,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Avatar(name, size: 84),
      ),
    );
  }
}
```

### `lib/ui/onboarding.dart`
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Perkenalan trio: tiga layar singkat sebelum masuk pertama kali. Disimpan
/// sebagai berkas kecil (bukan di database) supaya tidak muncul lagi setelah logout.
Future<File> _flag() async => File(p.join((await getApplicationSupportDirectory()).path, 'perkenalan_selesai'));

Future<bool> introSeen() async {
  try {
    return (await _flag()).existsSync();
  } catch (_) {
    return true;
  }
}

Future<void> markIntroSeen() async {
  try {
    await (await _flag()).writeAsString('1');
  } catch (_) {}
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _slides = [
    (
      Cast.heksa,
      Pose.halo,
      Tone.lime,
      'Halo, aku Heksa',
      'Aku menjaga halaman Hari ini: tugasmu, deadline terdekat, dan apa yang baru di tim.',
    ),
    (
      Cast.koko,
      Pose.senang,
      Tone.coral,
      'Aku Koko, si kartu lomba',
      'Setiap lomba punya halaman sendiri: tahapan, tugas, berkas, catatan, dan keputusan. Tidak tenggelam di grup chat.',
    ),
    (
      Cast.semi,
      Pose.juara,
      Tone.blue,
      'Dan aku Semi',
      'Aku urusan tim: ajak anggota lewat link, bagi tugas, lalu rayakan hasilnya lewat recap.',
    ),
  ];

  Future<void> _finish() async {
    await markIntroSeen();
    widget.onDone();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final last = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _finish, child: const Text('Lewati')),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final (who, pose, tone, title, body) = _slides[i];
                return AnimatedBuilder(
                  animation: _pages,
                  builder: (context, child) {
                    final offset = _pages.hasClients && _pages.position.haveDimensions ? (_pages.page ?? 0.0) - i : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Transform.translate(
                          offset: Offset(offset * -120, 0),
                          child: Container(
                            width: 250,
                            height: 250,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: hc.tone(tone).soft, shape: BoxShape.circle),
                            child: Mascot(pose, who: who, size: 190),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Opacity(
                          opacity: (1 - offset.abs()).clamp(0.0, 1.0),
                          child: Column(children: [
                            Text(title, textAlign: TextAlign.center, style: context.tt.displayMedium),
                            const SizedBox(height: 12),
                            Text(body, textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: hc.ink2)),
                          ]),
                        ),
                      ]),
                    );
                  },
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: i == _page ? 26 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: i == _page ? hc.ink : hc.line, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 20, hPage, 16),
            child: PillButton(
              label: last ? 'Mulai' : 'Lanjut',
              icon: Icons.arrow_forward_rounded,
              kind: PillKind.accent,
              large: true,
              expand: true,
              onPressed: last
                  ? _finish
                  : () => _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
            ),
          ),
        ]),
      ),
    );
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
import 'theme.dart';
import 'widgets.dart';

/// Recap bergaya motion graphic: slide penuh layar seperti story, setiap
/// slide punya koreografi sendiri (huruf berjatuhan, angka berputar, garis
/// tergambar, stempel dibanting, konfeti). Per lomba atau per tahun.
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
  late final AnimationController _ambient = AnimationController(vsync: this, duration: const Duration(seconds: 14));
  final _posterKey = GlobalKey();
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
      _ambient.stop();
      _slide.value = 1;
    } else {
      if (!_ambient.isAnimating) _ambient.repeat();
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
      _ambient.stop();
    } else {
      _slide.forward();
      _ambient.repeat();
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
    _ambient.dispose();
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
        body: Stack(children: [
          Positioned.fill(
            child: AnimatedContainer(duration: const Duration(milliseconds: 420), color: slide.background),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _ambient,
                builder: (context, _) => CustomPaint(painter: _Ambient(t: _ambient.value, base: slide.background, ink: slide.ink)),
              ),
            ),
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
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, _) {
                      final child = slide.build(context, _slide.value);
                      return slide.poster ? RepaintBoundary(key: _posterKey, child: child) : child;
                    },
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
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
          if (_paused)
            Center(child: Icon(Icons.pause_circle_filled_rounded, size: 72, color: slide.ink.withValues(alpha: 0.5))),
          if (last)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: SafeArea(
                top: false,
                child: Row(children: [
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
              ),
            ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bahan gerak
// ---------------------------------------------------------------------------

/// Kemajuan 0..1 dari bagian [a]..[b] di garis waktu slide.
double seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Gumpalan warna yang melayang pelan di latar.
class _Ambient extends CustomPainter {
  _Ambient({required this.t, required this.base, required this.ink});

  final double t;
  final Color base;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [Brand.lime, Brand.blue, const Color(0xFFFF7A59), Brand.lavender];
    for (var i = 0; i < 3; i++) {
      final a = t * math.pi * 2 + i * 2.1;
      final center = Offset(
        size.width * (0.5 + 0.38 * math.sin(a * (1 + i * 0.3))),
        size.height * (0.45 + 0.32 * math.cos(a * (0.8 + i * 0.2))),
      );
      final paint = Paint()
        ..color = colors[(i + base.hashCode) % colors.length].withValues(alpha: base.computeLuminance() > 0.5 ? 0.22 : 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
      canvas.drawCircle(center, size.width * (0.34 + 0.06 * i), paint);
    }
  }

  @override
  bool shouldRepaint(_Ambient old) => old.t != t || old.base != base;
}

/// Kata-kata muncul bergantian dari bawah.
class _Kinetic extends StatelessWidget {
  const _Kinetic(this.text, {required this.t, required this.start, this.step = 0.05, required this.style, this.align = WrapAlignment.start});

  final String text;
  final double t;
  final double start;
  final double step;
  final TextStyle? style;
  final WrapAlignment align;

  @override
  Widget build(BuildContext context) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return Wrap(alignment: align, children: [
      for (var i = 0; i < words.length; i++)
        Builder(builder: (context) {
          final p = seg(t, start + i * step, start + i * step + 0.18, Curves.easeOutBack);
          return Opacity(
            opacity: p.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - p) * 36),
              child: Text('${words[i]} ', style: style),
            ),
          );
        }),
    ]);
  }
}

/// Huruf besar yang jatuh satu per satu sambil berputar.
class _DropLetters extends StatelessWidget {
  const _DropLetters(this.text, {required this.t, required this.style, this.start = 0, this.step = 0.06});

  final String text;
  final double t;
  final TextStyle? style;
  final double start;
  final double step;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < text.length; i++)
        Builder(builder: (context) {
          final p = seg(t, start + i * step, start + i * step + 0.22, Curves.elasticOut);
          final fade = seg(t, start + i * step, start + i * step + 0.06);
          return Opacity(
            opacity: fade,
            child: Transform.translate(
              offset: Offset(0, (1 - p) * -120),
              child: Transform.rotate(angle: (1 - p) * (i.isEven ? -0.6 : 0.6), child: Text(text[i], style: style)),
            ),
          );
        }),
    ]);
  }
}

/// Angka yang berputar naik ke nilai akhirnya.
class _Counter extends StatelessWidget {
  const _Counter(this.value, {required this.t, required this.a, required this.b, required this.style, this.suffix = ''});

  final int value;
  final double t;
  final double a;
  final double b;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final p = seg(t, a, b, Curves.easeOutExpo);
    final pop = 1 + 0.12 * math.sin(seg(t, b - 0.05, b + 0.1) * math.pi);
    return Transform.scale(scale: pop, child: Text('${(value * p).round()}$suffix', style: style));
  }
}

/// Muncul dengan pegas dari kecil.
Widget _pop(double t, double a, double b, Widget child) {
  final p = seg(t, a, b, Curves.elasticOut);
  return Opacity(opacity: seg(t, a, a + 0.05), child: Transform.scale(scale: 0.2 + 0.8 * p, child: child));
}

/// Geser masuk dari samping.
Widget _slideIn(double t, double a, double b, Widget child, {double dx = 60, double dy = 0}) {
  final p = seg(t, a, b);
  return Opacity(opacity: p, child: Transform.translate(offset: Offset((1 - p) * dx, (1 - p) * dy), child: child));
}

class _Ring extends CustomPainter {
  _Ring({required this.progress, required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * 0.08;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress, false, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke);
  }

  @override
  bool shouldRepaint(_Ring old) => old.progress != progress;
}

class _Confetti extends CustomPainter {
  _Confetti({required this.p});

  final double p;
  static final _pieces = List.generate(90, (i) {
    final r = math.Random(i * 7919);
    return (
      r.nextDouble() * math.pi * 2,
      0.35 + r.nextDouble() * 0.65,
      [Brand.lime, Brand.blue, const Color(0xFFFF7A59), Brand.lavender, Colors.white][i % 5],
      4 + r.nextDouble() * 6,
      r.nextDouble() * 10 - 5,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    final origin = Offset(size.width / 2, size.height * 0.42);
    for (final (angle, speed, color, side, spin) in _pieces) {
      final x = origin.dx + math.cos(angle) * speed * p * size.width * 0.7;
      final y = origin.dy + math.sin(angle) * speed * p * size.height * 0.45 + p * p * size.height * 0.55;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin * p * 3);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side * 0.55),
          Paint()..color = color.withValues(alpha: (1 - p * 0.9).clamp(0.0, 1.0)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti old) => old.p != p;
}

TextStyle _display(BuildContext context, Color color, double size, {FontWeight weight = FontWeight.w800, double height = 1.0}) =>
    (context.tt.displayLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: height, letterSpacing: -1);

TextStyle _body(BuildContext context, Color color, {double size = 17, FontWeight weight = FontWeight.w600}) =>
    (context.tt.bodyLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: 1.3);

// ---------------------------------------------------------------------------
// Recap per lomba
// ---------------------------------------------------------------------------

String _resultLabel(Map<String, dynamic> d) => switch (d['result']) {
      'juara' => (d['result_rank'] is num) ? 'JUARA ${(d['result_rank'] as num).toInt()}' : 'JUARA',
      'finalis' => 'FINALIS',
      'tidak_lolos' => 'BELUM LOLOS',
      'batal' => 'BATAL',
      _ => 'MASIH BERJUANG',
    };

List<RecapSlide> _lombaSlides(Map<String, dynamic> d) {
  const coral = Color(0xFFFF7A59);
  final title = d['title'] as String? ?? 'Lomba';
  final created = parseTime(d['created_at']) ?? DateTime.now();
  final finished = d['status'] == 'selesai' ? (parseTime(d['updated_at']) ?? DateTime.now()) : DateTime.now();
  final days = math.max(1, finished.difference(created).inDays + 1);
  final stages = (d['stages'] as List).cast<Map<String, dynamic>>();
  final people = (d['people'] as List).cast<Map<String, dynamic>>();
  final done = asIntOf(d['task_done']);
  final total = asIntOf(d['task_total']);
  final win = d['result'] == 'juara' || d['result'] == 'finalis';
  final decision = d['decision'] as String?;
  final kind = cardKindLabels[d['kind']] ?? 'Lomba';

  return [
    // 1. Pembuka: huruf RECAP berjatuhan, judul lomba muncul per kata, trio melompat.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _slideIn(t, 0.0, 0.2, Text(kind.toUpperCase(), style: _body(context, Brand.lime, size: 14, weight: FontWeight.w800)), dx: -40),
        const SizedBox(height: 10),
        FittedBox(child: _DropLetters('RECAP', t: t, style: _display(context, Brand.lime, 96), start: 0.05)),
        const SizedBox(height: 16),
        _Kinetic(title, t: t, start: 0.35, style: _display(context, Colors.white, 34, height: 1.1)),
        const Spacer(),
        Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(0, (1 - seg(t, 0.55, 0.85, Curves.elasticOut)) * 220),
            child: const MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.halo), (Cast.koko, Pose.juara)], size: 190, onDark: true),
          ),
        ),
      ]),
    ),
    // 2. Durasi: cincin waktu tersapu, angka hari berputar.
    RecapSlide(
      background: Brand.blue,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Kinetic('Perjalanan tim ini', t: t, start: 0.0, style: _display(context, Colors.white, 32, height: 1.1)),
        const Spacer(),
        Center(
          child: SizedBox(
            width: 250,
            height: 250,
            child: CustomPaint(
              painter: _Ring(progress: seg(t, 0.12, 0.7, Curves.easeInOutCubic), color: Brand.lime, track: Colors.white24),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  _Counter(days, t: t, a: 0.12, b: 0.7, style: _display(context, Colors.white, 84)),
                  Text('hari', style: _body(context, Colors.white70, size: 20)),
                ]),
              ),
            ),
          ),
        ),
        const Spacer(),
        _slideIn(
          t,
          0.6,
          0.85,
          Text(
            '${formatDate(created)} → ${d['status'] == 'selesai' ? formatDate(finished) : 'hari ini'}',
            style: _body(context, Colors.white, size: 18),
          ),
        ),
      ]),
    ),
    // 3. Tahapan: garis tergambar ke bawah, simpul muncul bergiliran.
    RecapSlide(
      background: Brand.lavender,
      ink: Brand.ink,
      build: (context, t) {
        final shown = stages.take(6).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic(shown.isEmpty ? 'Belum ada tahapan tercatat' : 'Tahap demi tahap', t: t, start: 0, style: _display(context, Brand.ink, 34, height: 1.1)),
          const SizedBox(height: 28),
          Expanded(
            child: Stack(children: [
              Positioned(
                left: 15,
                top: 8,
                child: Container(
                  width: 4,
                  height: (shown.length * 76.0 - 40.0).clamp(0.0, 600.0) * seg(t, 0.12, 0.75, Curves.easeInOutCubic),
                  decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Column(children: [
                for (var i = 0; i < shown.length; i++)
                  SizedBox(
                    height: 76,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _pop(
                        t,
                        0.15 + i * 0.1,
                        0.35 + i * 0.1,
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: switch (shown[i]['outcome']) { 'lolos' => Brand.lime, 'gugur' => coral, _ => Colors.white },
                            shape: BoxShape.circle,
                            border: Border.all(color: Brand.ink, width: 3),
                          ),
                          child: Icon(
                            switch (shown[i]['outcome']) {
                              'lolos' => Icons.check_rounded,
                              'gugur' => Icons.close_rounded,
                              _ => Icons.more_horiz_rounded,
                            },
                            size: 18,
                            color: Brand.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _slideIn(
                          t,
                          0.2 + i * 0.1,
                          0.4 + i * 0.1,
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(shown[i]['title'] as String? ?? '', style: _body(context, Brand.ink, size: 18, weight: FontWeight.w800)),
                            Text(
                              switch (shown[i]['outcome']) {
                                'lolos' => 'Lolos',
                                'gugur' => 'Gugur',
                                _ => parseTime(shown[i]['due_at']) == null ? '—' : formatDate(parseTime(shown[i]['due_at'])),
                              },
                              style: _body(context, Brand.ink.withValues(alpha: 0.6), size: 14),
                            ),
                          ]),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ]),
          ),
        ]);
      },
    ),
    // 4. Tugas: angka besar, batang kontribusi tumbuh, mahkota bergoyang.
    RecapSlide(
      background: Brand.lime,
      ink: Brand.ink,
      build: (context, t) {
        final top = people.isEmpty ? 1 : asIntOf(people.first['n']);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _Counter(done, t: t, a: 0.0, b: 0.4, style: _display(context, Brand.ink, 96)),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _slideIn(t, 0.3, 0.5, Text('dari $total\ntugas selesai', style: _body(context, Brand.ink, size: 18, weight: FontWeight.w800))),
            ),
          ]),
          const SizedBox(height: 28),
          if (people.isEmpty)
            _Kinetic('Tandai tugas selesai supaya kontribusi tiap orang terlihat di recap.', t: t, start: 0.4, style: _body(context, Brand.ink))
          else
            for (var i = 0; i < people.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    if (i == 0)
                      Transform.rotate(
                        angle: math.sin(t * math.pi * 10) * 0.25 * seg(t, 0.6, 0.7),
                        child: _pop(t, 0.55, 0.75, const Icon(Icons.emoji_events_rounded, color: Brand.ink, size: 26)),
                      ),
                    if (i == 0) const SizedBox(width: 6),
                    Expanded(
                      child: Text(people[i]['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: _body(context, Brand.ink, weight: FontWeight.w800)),
                    ),
                    Text('${asIntOf(people[i]['n'])}', style: _body(context, Brand.ink, weight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, box) => Container(
                      height: 14,
                      width: box.maxWidth * (asIntOf(people[i]['n']) / top) * seg(t, 0.35 + i * 0.07, 0.75 + i * 0.07, Curves.easeOutCubic),
                      decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(7)),
                    ),
                  ),
                ]),
              ),
        ]);
      },
    ),
    // 5. Jejak: kartu angka berputar masuk, kutipan keputusan diketik.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      seconds: 6.5,
      build: (context, t) {
        final tiles = [
          ('Catatan', asIntOf(d['notes']), Brand.lime),
          ('Keputusan', asIntOf(d['decisions']), Brand.lavender),
          ('Berkas', asIntOf(d['files']), Brand.blue),
          ('Foto', asIntOf(d['photos']), coral),
        ];
        final quote = decision ?? '';
        final typed = quote.isEmpty ? '' : quote.substring(0, (quote.length * seg(t, 0.45, 0.9, Curves.linear)).round().clamp(0, quote.length));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic('Jejak yang ditinggalkan', t: t, start: 0, style: _display(context, Colors.white, 32, height: 1.1)),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              for (var i = 0; i < tiles.length; i++)
                Builder(builder: (context) {
                  final p = seg(t, 0.1 + i * 0.07, 0.35 + i * 0.07, Curves.easeOutBack);
                  return Opacity(
                    opacity: seg(t, 0.1 + i * 0.07, 0.2 + i * 0.07),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateX((1 - p) * math.pi / 2),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: tiles[i].$3, borderRadius: BorderRadius.circular(24)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(tiles[i].$1, style: _body(context, Brand.ink, size: 15, weight: FontWeight.w800)),
                          _Counter(tiles[i].$2, t: t, a: 0.15 + i * 0.07, b: 0.5 + i * 0.07, style: _display(context, Brand.ink, 40)),
                        ]),
                      ),
                    ),
                  );
                }),
            ],
          ),
          const Spacer(),
          if (quote.isNotEmpty)
            _slideIn(
              t,
              0.4,
              0.5,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('KEPUTUSAN', style: _body(context, Brand.lime, size: 12, weight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('“$typed${typed.length < quote.length ? '▍' : '”'}',
                      maxLines: 5, overflow: TextOverflow.ellipsis, style: _body(context, Colors.white, size: 18)),
                ]),
              ),
              dy: 40,
              dx: 0,
            ),
        ]);
      },
    ),
    // 6. Hasil: stempel dibanting, layar bergetar, konfeti meledak.
    RecapSlide(
      background: win ? Brand.lime : coral,
      ink: Brand.ink,
      build: (context, t) {
        final slam = seg(t, 0.18, 0.36, Curves.easeInCubic);
        final shake = t > 0.36 ? math.sin((t - 0.36) * 120) * 10 * (1 - seg(t, 0.36, 0.55)) : 0.0;
        return Stack(children: [
          if (win) Positioned.fill(child: CustomPaint(painter: _Confetti(p: seg(t, 0.36, 1.0, Curves.easeOutQuad)))),
          Transform.translate(
            offset: Offset(shake, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _Kinetic('Hasil akhir', t: t, start: 0, style: _display(context, Brand.ink, 32)),
              const Spacer(),
              Center(
                child: Opacity(
                  opacity: seg(t, 0.18, 0.22),
                  child: Transform.scale(
                    scale: 3.2 - 2.2 * slam,
                    child: Transform.rotate(
                      angle: -0.12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        decoration: BoxDecoration(border: Border.all(color: Brand.ink, width: 6), borderRadius: BorderRadius.circular(18)),
                        child: FittedBox(child: Text(_resultLabel(d), style: _display(context, Brand.ink, 58))),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: _pop(t, 0.5, 0.75, Mascot(win ? Pose.juara : Pose.senang, who: win ? Cast.koko : Cast.semi, size: 150)),
              ),
              const Spacer(),
              _Kinetic(
                win ? 'Kerja keras terbayar. Rayakan dulu!' : 'Setiap lomba menambah jam terbang. Lanjut ke berikutnya!',
                t: t,
                start: 0.6,
                style: _body(context, Brand.ink, size: 20, weight: FontWeight.w800),
              ),
            ]),
          ),
        ]);
      },
    ),
    // 7. Poster ringkasan untuk dibagikan.
    RecapSlide(
      background: const Color(0xFFF4F3F7),
      ink: Brand.ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _pop(
        t,
        0.0,
        0.5,
        _Poster(
          eyebrow: '${d['team_name'] ?? 'Tim'} · $kind',
          title: title,
          badge: _resultLabel(d),
          win: win,
          stats: [('$days', 'hari'), ('$done', 'tugas'), ('${asIntOf(d['decisions'])}', 'keputusan')],
        ),
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Recap per tahun
// ---------------------------------------------------------------------------

List<RecapSlide> _yearSlides(Map<String, dynamic> d) {
  const coral = Color(0xFFFF7A59);
  final year = d['year'] as int;
  final lomba = (d['lomba'] as List).cast<Map<String, dynamic>>();
  final perMonth = (d['per_month'] as List).cast<int>();
  final mates = (d['mates'] as List).cast<Map<String, dynamic>>();
  final name = (d['my_name'] as String? ?? '').split(' ').first;
  final tasks = perMonth.fold<int>(0, (a, b) => a + b);
  final wins = lomba.where((l) => l['result'] == 'juara').toList();
  final finalis = lomba.where((l) => l['result'] == 'finalis').length;
  final lost = lomba.where((l) => l['result'] == 'tidak_lolos' || l['result'] == 'batal').length;
  final running = lomba.where((l) => l['status'] != 'selesai').length;
  final bestMonth = tasks == 0 ? -1 : perMonth.indexOf(perMonth.reduce(math.max));
  final peak = perMonth.reduce(math.max);
  const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  const longMonths = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  final kinds = <String, int>{};
  for (final l in lomba) {
    kinds.update(l['kind'] as String? ?? 'lainnya', (v) => v + 1, ifAbsent: () => 1);
  }

  return [
    // 1. Tahun berputar seperti mesin slot.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Kinetic(name.isEmpty ? 'Recap tahunmu' : 'Halo, $name. Ini tahunmu', t: t, start: 0, style: _display(context, Colors.white, 30, height: 1.1)),
        const Spacer(),
        Center(child: _SlotNumber(year, t: t, style: _display(context, Brand.lime, 110))),
        const SizedBox(height: 12),
        Center(child: _slideIn(t, 0.55, 0.75, Text('di Hihu Lomba', style: _body(context, Colors.white70, size: 20)), dx: 0, dy: 30)),
        const Spacer(),
        Center(
          child: Transform.translate(
            offset: Offset(0, (1 - seg(t, 0.6, 0.9, Curves.elasticOut)) * 220),
            child: const MascotGroup([(Cast.semi, Pose.halo), (Cast.heksa, Pose.senang), (Cast.koko, Pose.senang)], size: 170, onDark: true),
          ),
        ),
      ]),
    ),
    // 2. Jumlah lomba dan jenisnya.
    RecapSlide(
      background: Brand.blue,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Counter(lomba.length, t: t, a: 0, b: 0.4, style: _display(context, Colors.white, 120)),
        _Kinetic('lomba kamu jalani bersama tim', t: t, start: 0.25, style: _display(context, Colors.white, 30, height: 1.1)),
        const SizedBox(height: 28),
        for (final (i, e) in kinds.entries.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _slideIn(
              t,
              0.4 + i * 0.08,
              0.6 + i * 0.08,
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${e.value}×', style: _body(context, Brand.lime, size: 20, weight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Text(cardKindLabels[e.key] ?? e.key, style: _body(context, Colors.white, size: 18)),
                ]),
              ),
              dx: -80,
            ),
          ),
      ]),
    ),
    // 3. Hasil: kolom tumbuh, daftar juara mengalir.
    RecapSlide(
      background: Brand.lime,
      ink: Brand.ink,
      seconds: 6,
      build: (context, t) {
        final bars = [('Juara', wins.length, Brand.ink), ('Finalis', finalis, Brand.blue), ('Belum lolos', lost, coral), ('Berjalan', running, Colors.white)];
        final maxBar = math.max(1, bars.map((b) => b.$2).reduce(math.max));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic('Hasil yang dipetik', t: t, start: 0, style: _display(context, Brand.ink, 34, height: 1.1)),
          const SizedBox(height: 24),
          SizedBox(
            height: 230,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var i = 0; i < bars.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      _Counter(bars[i].$2, t: t, a: 0.15 + i * 0.08, b: 0.5 + i * 0.08, style: _display(context, Brand.ink, 30)),
                      const SizedBox(height: 6),
                      Container(
                        height: 150 * (bars[i].$2 / maxBar) * seg(t, 0.15 + i * 0.08, 0.5 + i * 0.08, Curves.easeOutBack) + 6,
                        decoration: BoxDecoration(color: bars[i].$3, borderRadius: BorderRadius.circular(14)),
                      ),
                      const SizedBox(height: 8),
                      Text(bars[i].$1, textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 13, weight: FontWeight.w800)),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 22),
          for (final (i, w) in wins.take(4).indexed)
            _slideIn(
              t,
              0.55 + i * 0.07,
              0.75 + i * 0.07,
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '🏆 ${w['title']}${w['result_rank'] is num ? ' (Juara ${(w['result_rank'] as num).toInt()})' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _body(context, Brand.ink, weight: FontWeight.w800),
                ),
              ),
            ),
        ]);
      },
    ),
    // 4. Peta panas tugas per bulan.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      seconds: 6,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Counter(tasks, t: t, a: 0, b: 0.45, style: _display(context, Brand.lime, 104)),
        _Kinetic('tugas kamu selesaikan', t: t, start: 0.2, style: _display(context, Colors.white, 30, height: 1.1)),
        const SizedBox(height: 26),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var m = 0; m < 12; m++)
              Builder(builder: (context) {
                final p = seg(t, 0.25 + m * 0.035, 0.4 + m * 0.035, Curves.easeOutBack);
                final heat = peak == 0 ? 0.0 : perMonth[m] / peak;
                return Transform.scale(
                  scale: 0.4 + 0.6 * p,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color.lerp(Colors.white10, Brand.lime, heat * p),
                      borderRadius: BorderRadius.circular(14),
                      border: m == bestMonth ? Border.all(color: Colors.white, width: 2) : null,
                    ),
                    alignment: Alignment.center,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(monthNames[m], style: _body(context, heat > 0.5 ? Brand.ink : Colors.white, size: 12, weight: FontWeight.w800)),
                      Text('${perMonth[m]}', style: _body(context, heat > 0.5 ? Brand.ink : Colors.white70, size: 13)),
                    ]),
                  ),
                );
              }),
          ],
        ),
        const Spacer(),
        if (bestMonth >= 0)
          _Kinetic('Bulan paling produktif: ${longMonths[bestMonth]}.', t: t, start: 0.75, style: _body(context, Colors.white, size: 20, weight: FontWeight.w800)),
      ]),
    ),
    // 5. Rekan setim: podium naik.
    RecapSlide(
      background: Brand.lavender,
      ink: Brand.ink,
      build: (context, t) {
        final order = mates.length >= 3 ? [mates[1], mates[0], mates[2]] : mates;
        final heights = mates.length >= 3 ? [120.0, 170.0, 90.0] : [170.0, 120.0, 90.0];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Kinetic(mates.isEmpty ? 'Tahun depan, ajak tim lebih banyak!' : 'Rekan setim paling rajin', t: t, start: 0,
              style: _display(context, Brand.ink, 34, height: 1.1)),
          const Spacer(),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < order.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _pop(t, 0.45 + i * 0.1, 0.7 + i * 0.1, Avatar(order[i]['name'] as String?, size: 58)),
                    const SizedBox(height: 6),
                    _slideIn(
                      t,
                      0.5 + i * 0.1,
                      0.7 + i * 0.1,
                      Text(order[i]['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 14, weight: FontWeight.w800)),
                      dx: 0,
                      dy: 20,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: heights[i] * seg(t, 0.15 + i * 0.08, 0.5 + i * 0.08, Curves.easeOutBack),
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(color: Brand.ink, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
                      child: Text('${asIntOf(order[i]['n'])}', style: _body(context, Brand.lime, size: 22, weight: FontWeight.w800)),
                    ),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          if (mates.isNotEmpty)
            _slideIn(t, 0.75, 0.95, Text('tugas selesai tahun ini', textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 15)),
                dx: 0, dy: 20),
        ]);
      },
    ),
    // 6. Poster.
    RecapSlide(
      background: const Color(0xFFF4F3F7),
      ink: Brand.ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _pop(
        t,
        0.0,
        0.5,
        _Poster(
          eyebrow: name.isEmpty ? 'Recap Hihu Lomba' : 'Recap $name',
          title: 'Tahun $year',
          badge: wins.isNotEmpty ? '${wins.length}× JUARA' : (finalis > 0 ? '$finalis× FINALIS' : '${lomba.length} LOMBA'),
          win: wins.isNotEmpty || finalis > 0,
          stats: [('${lomba.length}', 'lomba'), ('$tasks', 'tugas'), ('${asIntOf(d['stages_passed'])}', 'tahap lolos')],
        ),
      ),
    ),
  ];
}

/// Angka tahun yang tiap digitnya berputar seperti mesin slot.
class _SlotNumber extends StatelessWidget {
  const _SlotNumber(this.value, {required this.t, required this.style});

  final int value;
  final double t;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final digits = '$value'.split('');
    final h = (style.fontSize ?? 100) * 1.05;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < digits.length; i++)
        Builder(builder: (context) {
          final target = int.parse(digits[i]);
          final spins = 2 + i;
          final p = seg(t, 0.05 + i * 0.07, 0.45 + i * 0.07, Curves.easeOutCubic);
          final position = (spins * 10 + target) * p;
          return SizedBox(
            height: h,
            child: ClipRect(
              child: Stack(children: [
                for (final offset in [0, 1])
                  Transform.translate(
                    offset: Offset(0, ((position.floor() + offset) - position) * h),
                    child: Text('${(position.floor() + offset) % 10}', style: style.copyWith(height: 1.05)),
                  ),
              ]),
            ),
          );
        }),
    ]);
  }
}

/// Kartu ringkasan yang dijadikan gambar saat dibagikan.
class _Poster extends StatelessWidget {
  const _Poster({required this.eyebrow, required this.title, required this.badge, required this.win, required this.stats});

  final String eyebrow;
  final String title;
  final String badge;
  final bool win;
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(32)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Brand.lime, borderRadius: BorderRadius.circular(99)),
                child: Text('hihu', style: _body(context, Brand.ink, size: 13, weight: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(eyebrow, maxLines: 1, overflow: TextOverflow.ellipsis, style: _body(context, Colors.white70, size: 13)),
              ),
            ]),
            const SizedBox(height: 14),
            Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: _display(context, Colors.white, 30, height: 1.1)),
            const SizedBox(height: 12),
            Transform.rotate(
              angle: -0.06,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(border: Border.all(color: win ? Brand.lime : Colors.white54, width: 3), borderRadius: BorderRadius.circular(12)),
                child: Text(badge, style: _display(context, win ? Brand.lime : Colors.white, 24)),
              ),
            ),
            const Spacer(),
            const Align(
              alignment: Alignment.center,
              child: MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)], size: 120, onDark: true, animate: false),
            ),
            const Spacer(),
            Row(children: [
              for (final (value, label) in stats)
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(value, style: _display(context, Brand.lime, 30)),
                    Text(label, style: _body(context, Colors.white70, size: 13)),
                  ]),
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}

int asIntOf(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);
```

### `lib/ui/search_screen.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Cari lomba, tugas, catatan, berkas, dan folder. Jalan offline (database HP).
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController();
  Timer? _debounce;
  Rows _results = const [];
  bool _searched = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () async {
      final rows = await searchRepo.search(text);
      if (mounted) {
        setState(() {
          _results = rows;
          _searched = text.trim().length >= 2;
        });
      }
    });
  }

  static const _types = {
    'lomba': ('Lomba', Icons.emoji_events_rounded, Tone.blue),
    'tugas': ('Tugas', Icons.task_alt_rounded, Tone.lime),
    'catatan': ('Catatan', Icons.sticky_note_2_rounded, Tone.lavender),
    'berkas': ('Berkas', Icons.description_rounded, Tone.lavender),
    'folder': ('Folder', Icons.folder_rounded, Tone.neutral),
  };

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 8),
            child: Row(children: [
              CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: _query,
                  autofocus: true,
                  textInputAction: TextInputAction.search,
                  style: context.tt.bodyLarge,
                  decoration: fieldDecoration(context, hint: 'Cari lomba, tugas, catatan, berkas…', prefixIcon: const Icon(Icons.search_rounded)),
                  onChanged: _changed,
                ),
              ),
            ]),
          ),
          Expanded(
            child: !_searched
                ? ListView(padding: const EdgeInsets.all(hPage), children: const [
                    EmptyState(
                      pose: Pose.mikir,
                      who: Cast.heksa,
                      compact: true,
                      title: 'Cari apa saja',
                      message: 'Ketik minimal 2 huruf. Pencarian jalan tanpa sinyal.',
                    ),
                  ])
                : _results.isEmpty
                    ? ListView(padding: const EdgeInsets.all(hPage), children: const [
                        EmptyState(pose: Pose.tidur, who: Cast.koko, compact: true, title: 'Tidak ketemu', message: 'Coba kata lain.'),
                      ])
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
                        itemCount: _results.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, i) {
                          final r = _results[i];
                          final type = _types[r['type']] ?? ('Hasil', Icons.search_rounded, Tone.neutral);
                          return FlatCard(
                            padding: const EdgeInsets.all(12),
                            radius: 20,
                            onTap: () => openCard(context, r['card_id'] as String),
                            child: Row(children: [
                              IconTile(type.$2, tone: type.$3, size: 40),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(r['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                                  Text(
                                    [type.$1, if ((r['detail'] as String? ?? '').isNotEmpty) r['detail'] as String].join(' · '),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                                  ),
                                ]),
                              ),
                            ]),
                          );
                        },
                      ),
          ),
        ]),
      ),
    );
  }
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
  const NewLombaStepper({super.key, required this.teams, this.teamId});

  /// Tim yang bisa dipilih (anggota aktif).
  final Rows teams;
  final String? teamId;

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
  List<(String, DateTime?)> _stages = templateFor('karya_tulis').stages.map((s) => (s, null as DateTime?)).toList();
  final Map<String, String> _assign = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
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
      if (_imported == null || _imported!.stages.isEmpty) {
        _stages = templateFor(kind).stages.map((s) => (s, null as DateTime?)).toList();
      }
    });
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
          ? result.stages.map((s) => (s.title, s.due)).toList()
          : templateFor(_kind).stages.map((s) => (s, null as DateTime?)).toList();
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
      final id = await cardRepo.createCard(teamId: teamId, title: _title.text.trim(), kind: _kind);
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
                icon: Icons.groups_rounded,
                selected: _teamId == t['id'],
                onTap: () => setState(() => _teamId = t['id'] as String),
              ),
          ]),
        ],
        const SizedBox(height: 20),
        Text('Jenis lomba', style: context.tt.titleSmall),
        const SizedBox(height: 8),
        for (final e in cardKindLabels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ChoiceCard(
              title: e.value,
              subtitle: templateFor(e.key).stages.join(' → '),
              visual: kindVisual(e.key),
              selected: _kind == e.key,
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _title,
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
      subtitle: 'Isi tanggal dari guidebook supaya pengingat dan timeline jalan. Yang belum tahu boleh dikosongkan.',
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
                    Text(_stages[i].$1, style: context.tt.titleSmall),
                    Text(
                      _stages[i].$2 == null ? 'Belum bertanggal' : formatDate(_stages[i].$2, withTime: _stages[i].$2!.hour != 23),
                      style: context.tt.bodySmall?.copyWith(color: _stages[i].$2 == null ? hc.ink3 : hc.tone(Tone.blue).ink),
                    ),
                  ]),
                ),
                CircleIconButton(
                  icon: Icons.event_rounded,
                  tooltip: 'Atur tanggal',
                  size: 40,
                  onPressed: () async {
                    final picked = await pickDeadline(context, help: _stages[i].$1, initial: _stages[i].$2);
                    if (picked != null && mounted) setState(() => _stages[i] = (_stages[i].$1, picked));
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
              if (name != null && name.trim().isNotEmpty && mounted) setState(() => _stages.add((name.trim(), null)));
            },
          ),
        ),
      ]),
    );
  }

  Widget _assignStep(BuildContext context) {
    final teamId = _teamId;
    final categories = [
      ...templateFor(_kind).categories,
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
    final template = templateFor(_kind);
    final team = widget.teams.where((t) => t['id'] == _teamId).toList();
    final dated = _stages.where((s) => s.$2 != null).length;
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
            if (team.isNotEmpty) Tag(team.first['name'] as String? ?? '', icon: Icons.groups_rounded),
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
import 'flows.dart';
import 'kit.dart';
import 'decisions_screen.dart';
import 'gallery.dart';
import 'lomba_extras.dart';
import 'manage.dart';
import 'member_card.dart';
import 'mascot.dart';
import 'parts.dart';
import 'sync_sheet.dart';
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
              if (team == null) return const _TeamWaiting();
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
                          label: 'Lomba baru',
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
                  Widget row(Map<String, dynamic> m) {
                    final me = m['user_id'] == currentUserId;
                    final canManage = myRole == 'ketua' && m['status'] == 'aktif' && !me;
                    return Pressable(
                      onTap: () => showMemberCard(context, userId: m['user_id'] as String, teamId: teamId),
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
                          if (canManage)
                            CircleIconButton(
                              icon: Icons.more_horiz_rounded,
                              tooltip: 'Kelola anggota',
                              size: 40,
                              onPressed: () => _memberActions(context, m),
                            ),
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

### `lib/ui/timeline_screen.dart`
```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Jadwal: Gantt (batang per hari, tahap = berlian) dan kalender bulan.
/// [cardId] null = gabungan semua lomba aktif (tahapnya) dan tugasku.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key, this.cardId, this.title});

  final String? cardId;
  final String? title;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  bool _calendar = false;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => timelineRepo.watch(cardId: widget.cardId),
          builder: (context, rows) {
            final items = rows.map(_Item.from).whereType<_Item>().toList();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
                child: Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _Segment(label: 'Gantt', icon: Icons.view_timeline_rounded, selected: !_calendar, onTap: () => setState(() => _calendar = false)),
                      _Segment(label: 'Kalender', icon: Icons.calendar_month_rounded, selected: _calendar, onTap: () => setState(() => _calendar = true)),
                    ]),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 4),
                child: Text(widget.title ?? 'Jadwal', style: context.tt.displayLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 12),
                child: Text(
                  widget.cardId == null
                      ? 'Tahap lomba yang berjalan dan tugasku. Ketuk untuk membuka lombanya.'
                      : 'Tahap (berlian) dan tugas bertanggal. Atur tanggal mulai tugas supaya batangnya akurat.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? ListView(padding: const EdgeInsets.symmetric(horizontal: hPage), children: const [
                        EmptyState(
                          pose: Pose.mikir,
                          who: Cast.heksa,
                          title: 'Belum ada tanggal',
                          message: 'Atur deadline tahap dan tenggat tugas, nanti semuanya tersusun di sini.',
                        ),
                      ])
                    : _calendar
                        ? _MonthCalendar(items: items, showLomba: widget.cardId == null)
                        : _Gantt(items: items, showLomba: widget.cardId == null),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: selected ? hc.ink : Colors.transparent, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: selected ? hc.paper : hc.ink2),
          const SizedBox(width: 6),
          Text(label, style: context.tt.labelLarge?.copyWith(color: selected ? hc.paper : hc.ink2)),
        ]),
      ),
    );
  }
}

class _Item {
  _Item({
    required this.id,
    required this.cardId,
    required this.cardTitle,
    required this.stage,
    required this.title,
    required this.start,
    required this.end,
    required this.done,
    required this.outcome,
    required this.assignee,
    required this.hasStart,
  });

  final String id;
  final String cardId;
  final String cardTitle;
  final bool stage;
  final String title;
  final DateTime start;
  final DateTime end;
  final bool done;
  final String? outcome;
  final String? assignee;
  final bool hasStart;

  bool get overdue => !done && outcome == null && end.isBefore(DateTime.now());

  static _Item? from(Map<String, dynamic> r) {
    final end = parseTime(r['due_at']);
    if (end == null) return null;
    final stage = r['type'] == 'tahap';
    final explicit = parseTime(r['starts_at']);
    var start = stage ? end : (explicit ?? parseTime(r['created_at']) ?? end);
    if (start.isAfter(end)) start = end;
    return _Item(
      id: r['id'] as String,
      cardId: r['card_id'] as String,
      cardTitle: r['card_title'] as String? ?? '',
      stage: stage,
      title: r['title'] as String? ?? '',
      start: start,
      end: end,
      done: r['done_at'] != null,
      outcome: r['outcome'] as String?,
      assignee: r['assignee_name'] as String?,
      hasStart: explicit != null,
    );
  }
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

Future<void> _itemActions(BuildContext context, _Item item, bool showLomba) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: item.title,
    message: [
      if (showLomba) item.cardTitle,
      item.stage
          ? 'Tahap · ${formatDate(item.end, withTime: item.end.hour != 23)}'
          : '${formatDate(item.start)} – ${formatDate(item.end, withTime: item.end.hour != 23)}',
      if (item.assignee != null) 'PJ: ${item.assignee}',
    ].join('\n'),
    options: [
      const SheetOption('open', 'Buka lomba', Icons.open_in_new_rounded, tone: Tone.blue),
      if (!item.stage) ...[
        SheetOption('start', item.hasStart ? 'Ubah tanggal mulai' : 'Atur tanggal mulai', Icons.play_arrow_rounded,
            subtitle: 'Menentukan awal batang Gantt', tone: Tone.lime),
        if (item.hasStart) const SheetOption('clear', 'Hapus tanggal mulai', Icons.backspace_rounded),
      ],
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'open':
      await openCard(context, item.cardId);
    case 'start':
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        helpText: 'Mulai "${item.title}"',
        initialDate: item.start.isAfter(item.end) ? item.end : item.start,
        firstDate: DateTime(now.year - 2),
        lastDate: item.end,
      );
      if (picked != null && context.mounted) await runAction(context, () => lombaExtras.setStart(item.id, picked));
    case 'clear':
      await runAction(context, () => lombaExtras.setStart(item.id, null));
  }
}

// ---------------------------------------------------------------------------
// Gantt
// ---------------------------------------------------------------------------

class _Gantt extends StatefulWidget {
  const _Gantt({required this.items, required this.showLomba});

  final List<_Item> items;
  final bool showLomba;

  @override
  State<_Gantt> createState() => _GanttState();
}

class _GanttState extends State<_Gantt> {
  static const _dayWidth = 38.0;
  static const _rowHeight = 44.0;
  static const _header = 50.0;
  static const _labelWidth = 132.0;
  ScrollController? _horizontal;

  late DateTime _from;
  late int _days;

  void _range() {
    final today = _day(DateTime.now());
    var from = widget.items.map((i) => _day(i.start)).reduce((a, b) => a.isBefore(b) ? a : b);
    var to = widget.items.map((i) => _day(i.end)).reduce((a, b) => a.isAfter(b) ? a : b);
    if (today.isBefore(from)) from = today;
    if (today.isAfter(to)) to = today;
    from = from.subtract(const Duration(days: 2));
    to = to.add(const Duration(days: 3));
    _from = from;
    _days = math.max(14, to.difference(from).inDays + 1);
  }

  @override
  void initState() {
    super.initState();
    _range();
    final todayOffset = _day(DateTime.now()).difference(_from).inDays;
    _horizontal = ScrollController(initialScrollOffset: math.max(0, (todayOffset - 2) * _dayWidth));
  }

  @override
  void didUpdateWidget(_Gantt oldWidget) {
    super.didUpdateWidget(oldWidget);
    _range();
  }

  @override
  void dispose() {
    _horizontal?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final items = widget.items;
    final height = _header + items.length * _rowHeight + 16;
    final width = _days * _dayWidth;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: SizedBox(
        height: height,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Kolom label tetap di kiri.
          SizedBox(
            width: _labelWidth,
            child: Column(children: [
              const SizedBox(height: _header),
              for (final item in items)
                SizedBox(
                  height: _rowHeight,
                  child: InkWell(
                    onTap: () => _itemActions(context, item, widget.showLomba),
                    child: Padding(
                      padding: const EdgeInsets.only(left: hPage, right: 8),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (item.stage ? context.tt.labelLarge : context.tt.bodySmall)?.copyWith(
                            color: item.done ? hc.ink3 : hc.ink,
                            fontWeight: item.stage ? FontWeight.w800 : null,
                            decoration: item.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (widget.showLomba || item.assignee != null)
                          Text(
                            widget.showLomba ? item.cardTitle : item.assignee!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.labelSmall?.copyWith(color: hc.ink3),
                          ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: hPage),
              child: GestureDetector(
                onTapUp: (d) {
                  final row = ((d.localPosition.dy - _header) / _rowHeight).floor();
                  if (row >= 0 && row < items.length) _itemActions(context, items[row], widget.showLomba);
                },
                child: CustomPaint(
                  size: Size(width, height),
                  painter: _GanttPainter(
                    items: items,
                    from: _from,
                    days: _days,
                    dayWidth: _dayWidth,
                    rowHeight: _rowHeight,
                    header: _header,
                    hc: hc,
                    labelStyle: context.tt.labelSmall ?? const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _GanttPainter extends CustomPainter {
  _GanttPainter({
    required this.items,
    required this.from,
    required this.days,
    required this.dayWidth,
    required this.rowHeight,
    required this.header,
    required this.hc,
    required this.labelStyle,
  });

  final List<_Item> items;
  final DateTime from;
  final int days;
  final double dayWidth;
  final double rowHeight;
  final double header;
  final Hc hc;
  final TextStyle labelStyle;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  double _x(DateTime t) {
    final day = _day(t);
    final dayIndex = day.difference(from).inDays;
    final fraction = (t.hour * 60 + t.minute) / (24 * 60);
    return (dayIndex + fraction) * dayWidth;
  }

  void _text(Canvas canvas, String text, Offset at, TextStyle style, {bool center = true}) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, center ? at - Offset(tp.width / 2, 0) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final today = _day(DateTime.now());
    final weekend = Paint()..color = hc.muted.withValues(alpha: hc.dark ? 0.55 : 0.8);
    final grid = Paint()
      ..color = hc.line
      ..strokeWidth = 1;

    // Kolom hari, akhir pekan diarsir, label tanggal dan bulan.
    for (var i = 0; i < days; i++) {
      final day = from.add(Duration(days: i));
      final x = i * dayWidth;
      if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
        canvas.drawRect(Rect.fromLTWH(x, header - 6, dayWidth, size.height - header + 6), weekend);
      }
      final isToday = _day(day) == today;
      _text(
        canvas,
        '${day.day}',
        Offset(x + dayWidth / 2, 22),
        labelStyle.copyWith(
          color: isToday ? hc.tone(Tone.blue).ink : hc.ink3,
          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
        ),
      );
      if (day.day == 1 || i == 0) {
        _text(canvas, '${_months[day.month - 1]} ${day.year}', Offset(x + 4, 2), labelStyle.copyWith(color: hc.ink2, fontWeight: FontWeight.w700),
            center: false);
      }
    }
    canvas.drawLine(Offset(0, header - 6), Offset(size.width, header - 6), grid);

    // Garis hari ini.
    final todayX = _x(DateTime.now());
    final todayPaint = Paint()
      ..color = hc.tone(Tone.blue).strong
      ..strokeWidth = 2;
    for (var y = header - 6; y < size.height; y += 8) {
      canvas.drawLine(Offset(todayX, y), Offset(todayX, math.min(y + 4, size.height)), todayPaint);
    }

    for (var r = 0; r < items.length; r++) {
      final item = items[r];
      final cy = header + r * rowHeight + rowHeight / 2;
      canvas.drawLine(Offset(0, header + (r + 1) * rowHeight), Offset(size.width, header + (r + 1) * rowHeight),
          grid..color = hc.line.withValues(alpha: 0.5));
      if (item.stage) {
        final x = _x(item.end);
        final color = switch (item.outcome) {
          'lolos' => hc.tone(Tone.lime).strong,
          'gugur' => hc.tone(Tone.coral).strong,
          _ => item.overdue ? hc.tone(Tone.coral).strong : hc.tone(Tone.blue).strong,
        };
        final path = Path()
          ..moveTo(x, cy - 10)
          ..lineTo(x + 10, cy)
          ..lineTo(x, cy + 10)
          ..lineTo(x - 10, cy)
          ..close();
        canvas.drawPath(path, Paint()..color = color);
        _text(canvas, formatShort(item.end), Offset(x + 14, cy - 8), labelStyle.copyWith(color: hc.ink2), center: false);
      } else {
        final left = _x(item.start);
        final right = math.max(left + dayWidth * 0.5, _x(item.end));
        final tone = item.done ? Tone.neutral : (item.overdue ? Tone.coral : Tone.lime);
        final rect = RRect.fromRectAndRadius(Rect.fromLTRB(left, cy - 9, right, cy + 9), const Radius.circular(9));
        canvas.drawRRect(rect, Paint()..color = item.done ? hc.muted : hc.tone(tone).soft);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = item.done ? hc.line : hc.tone(tone).strong
            ..style = PaintingStyle.stroke
            ..strokeWidth = item.hasStart ? 1.5 : 1,
        );
        _text(canvas, formatShort(item.end), Offset(right + 6, cy - 8), labelStyle.copyWith(color: hc.ink3), center: false);
      }
    }
  }

  static String formatShort(DateTime t) => '${t.day} ${_months[t.month - 1]}';

  @override
  bool shouldRepaint(_GanttPainter old) => old.items != items || old.from != from || old.days != days || old.hc != hc;
}

// ---------------------------------------------------------------------------
// Kalender bulan
// ---------------------------------------------------------------------------

class _MonthCalendar extends StatefulWidget {
  const _MonthCalendar({required this.items, required this.showLomba});

  final List<_Item> items;
  final bool showLomba;

  @override
  State<_MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<_MonthCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime _selected = _day(DateTime.now());

  static const _names = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

  List<_Item> _on(DateTime day) => widget.items.where((i) => _day(i.end) == day).toList();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final first = DateTime(_month.year, _month.month);
    final lead = (first.weekday + 6) % 7; // Senin = 0
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final cells = ((lead + daysInMonth) / 7).ceil() * 7;
    final today = _day(DateTime.now());
    final selectedItems = _on(_selected);
    return ListView(padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 40), children: [
      Row(children: [
        CircleIconButton(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Bulan sebelumnya',
          size: 40,
          onPressed: () => setState(() => _month = DateTime(_month.year, _month.month - 1)),
        ),
        Expanded(
          child: Text('${_names[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: context.tt.titleMedium),
        ),
        CircleIconButton(
          icon: Icons.chevron_right_rounded,
          tooltip: 'Bulan berikutnya',
          size: 40,
          onPressed: () => setState(() => _month = DateTime(_month.year, _month.month + 1)),
        ),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        for (final d in const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
          Expanded(child: Text(d, textAlign: TextAlign.center, style: context.tt.labelSmall?.copyWith(color: hc.ink3))),
      ]),
      const SizedBox(height: 6),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cells,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 0.82),
        itemBuilder: (context, i) {
          final dayNumber = i - lead + 1;
          if (dayNumber < 1 || dayNumber > daysInMonth) return const SizedBox.shrink();
          final day = DateTime(_month.year, _month.month, dayNumber);
          final items = _on(day);
          final selected = day == _selected;
          final isToday = day == today;
          return Pressable(
            onTap: () => setState(() => _selected = day),
            semanticLabel: '${formatDate(day)}, ${items.length} jadwal',
            child: Container(
              margin: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: selected ? hc.ink : (isToday ? hc.tone(Tone.blue).soft : null),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('$dayNumber',
                    style: context.tt.labelLarge?.copyWith(
                      color: selected ? hc.paper : (day.weekday >= 6 ? hc.ink3 : hc.ink),
                      fontWeight: isToday ? FontWeight.w800 : null,
                    )),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  for (final item in items.take(3))
                    Container(
                      width: 6,
                      height: 6,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: item.stage
                            ? hc.tone(Tone.blue).strong
                            : (item.overdue ? hc.tone(Tone.coral).strong : (item.done ? hc.ink3 : hc.tone(Tone.lime).strong)),
                        shape: item.stage ? BoxShape.rectangle : BoxShape.circle,
                      ),
                    ),
                ]),
              ]),
            ),
          );
        },
      ),
      const SizedBox(height: 14),
      Text(formatDate(_selected), style: context.tt.titleMedium),
      const SizedBox(height: 8),
      if (selectedItems.isEmpty)
        Text('Tidak ada jadwal.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3))
      else
        for (final item in selectedItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.all(12),
              radius: 20,
              onTap: () => _itemActions(context, item, widget.showLomba),
              child: Row(children: [
                IconTile(item.stage ? Icons.flag_rounded : Icons.task_alt_rounded,
                    tone: item.stage ? Tone.blue : (item.overdue ? Tone.coral : Tone.lime), size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.title, style: context.tt.titleSmall?.copyWith(decoration: item.done ? TextDecoration.lineThrough : null)),
                    Text(
                      [
                        if (widget.showLomba) item.cardTitle,
                        if (item.end.hour != 23) formatDate(item.end, withTime: true).split(', ').last,
                        if (item.assignee != null) item.assignee!,
                      ].join(' · '),
                      style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                    ),
                  ]),
                ),
              ]),
            ),
          ),
    ]);
  }
}

/// Membuka jadwal satu lomba.
Future<void> openTimeline(BuildContext context, {String? cardId, String? title}) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TimelineScreen(cardId: cardId, title: title)),
    );
```

### `lib/ui/today_screen.dart`
```dart
import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../update/update_check.dart';
import 'flows.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'parts.dart';
import 'search_screen.dart';
import 'timeline_screen.dart';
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
                    const _RunningLomba(),
                    const _Unassigned(),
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
    return TaskRow(
      title: t['title'] as String? ?? '',
      done: false,
      needsAttachment: needs,
      onToggle: (v) => _toggle(t, v, openCount),
      onAttach: () => attachFlow(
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
        CircleIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Cari',
          size: 44,
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
        ),
        const SizedBox(width: 6),
        CircleIconButton(
          icon: Icons.calendar_month_rounded,
          tooltip: 'Jadwal',
          size: 44,
          onPressed: () => openTimeline(context, title: 'Jadwalku'),
        ),
        const SizedBox(width: 8),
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
  const _Hero({required this.name, required this.tasks, required this.stages, required this.activeCount});

  final String? name;
  final Rows tasks;
  final Rows stages;

  /// Jumlah lomba yang masih berjalan.
  final int activeCount;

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
      if (activeCount == 0) {
        spans.addAll([plain('Belum ada '), hi('lomba yang berjalan', Brand.lime), plain('. Tambahkan lomba yang sedang diincar tim.')]);
      } else {
        spans.addAll([
          plain('Belum ada '),
          hi('tugas untukmu', Brand.lime),
          plain('. Bagi tugas di halaman lomba supaya muncul di sini.'),
        ]);
      }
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
class _RunningLomba extends StatelessWidget {
  const _RunningLomba();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: cardRepo.watchAllCards,
      builder: (context, cards) {
        final running = cards
            .where((c) => c['archived_at'] == null && c['status'] != 'selesai' && c['my_role'] == 'anggota')
            .take(6)
            .toList();
        if (running.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Lomba berjalan', count: running.length),
          SizedBox(
            height: 186,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: running.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) => SizedBox(
                width: 270,
                child: CompetitionCard(card: running[i], onTap: () => openCard(context, running[i]['id'] as String)),
              ),
            ),
          ),
        ]);
      },
    );
  }
}

/// Tugas yang belum punya penanggung jawab: ajakan membagi tugas.
class _Unassigned extends StatelessWidget {
  const _Unassigned();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: activityRepo.watchUnassigned,
      builder: (context, rows) {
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
              Icon(Icons.chevron_right_rounded, color: hc.tone(Tone.coral).ink),
            ]),
          ),
        );
      },
    );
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
          const SectionTitle('Aktivitas terbaru'),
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
                      Avatar(rows[i]['who'] as String?, size: 36),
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
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] != null) return details['error'].toString();
    return 'Server menolak permintaan (kode ${error.status}). Coba lagi saat online.';
  }
  if (error is StorageException) {
    final code = error.statusCode ?? '';
    if (code == '413' || error.message.toLowerCase().contains('size')) return 'Berkas terlalu besar (maksimal 20 MB).';
    if (code == '403' || code == '401') return 'Kamu tidak punya izin mengubah berkas di lomba ini.';
    if (code == '404') return 'Berkas tidak ditemukan di server. Mungkin sudah dihapus.';
    return 'Berkas gagal diproses: ${error.message}';
  }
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

### `powersync/sync-config.yaml`
```yaml
# Aturan sinkron PowerSync (Sync Streams, edition 3).
# Tempel isi file ini di dashboard PowerSync (bagian Sync Streams / sync config).
#
# PENTING: aturan ini harus sejalan dengan RLS di supabase/migrations.
# Keduanya memakai sumber izin yang sama:
#   - team_members (status 'aktif')  -> semua data tim
#   - card_access (pembimbing/tamu)  -> data satu card saja + daftar anggota tim
# Saat seseorang keluar tim atau aksesnya dicabut, barisnya berubah/hilang,
# sehingga data itu otomatis terhapus dari HP-nya pada sinkron berikutnya.
#
# Setiap perubahan di sini: jalankan bash supabase/tests/run_local.sh
# (membandingkan aturan ini dengan RLS untuk semua jenis pengguna), lalu
# validasi di dashboard PowerSync sebelum deploy.

config:
  edition: 3

with:
  my_teams: SELECT team_id FROM team_members WHERE user_id = auth.user_id() AND status = 'aktif'
  my_card_access: SELECT card_id FROM card_access WHERE user_id = auth.user_id()
  my_card_access_teams: SELECT team_id FROM card_access WHERE user_id = auth.user_id()

streams:
  # Data pribadi: profil sendiri, card yang di-pin, dan keanggotaan sendiri
  # (termasuk yang sudah "keluar", supaya app tahu statusnya).
  milik_saya:
    auto_subscribe: true
    queries:
      - SELECT * FROM profiles WHERE id = auth.user_id()
      - SELECT * FROM card_pins WHERE user_id = auth.user_id()
      - SELECT * FROM team_members WHERE user_id = auth.user_id()

  # Semua data tim tempat pengguna menjadi anggota aktif.
  data_tim:
    auto_subscribe: true
    queries:
      - SELECT * FROM teams WHERE id IN my_teams
      - SELECT * FROM team_members WHERE team_id IN my_teams
      - SELECT * FROM invites WHERE team_id IN my_teams
      - SELECT * FROM cards WHERE team_id IN my_teams
      - SELECT * FROM card_participants WHERE team_id IN my_teams
      - SELECT * FROM card_access WHERE team_id IN my_teams
      - SELECT * FROM card_stages WHERE team_id IN my_teams
      - SELECT * FROM task_categories WHERE team_id IN my_teams
      - SELECT * FROM tasks WHERE team_id IN my_teams
      - SELECT * FROM notes WHERE team_id IN my_teams
      - SELECT * FROM files WHERE team_id IN my_teams
      - SELECT * FROM file_folders WHERE team_id IN my_teams
      - SELECT * FROM meeting_polls WHERE team_id IN my_teams
      - SELECT * FROM meeting_poll_options WHERE team_id IN my_teams
      - SELECT * FROM meeting_poll_votes WHERE team_id IN my_teams

  # Nama dan foto rekan setim (termasuk mantan anggota) serta pembimbing/tamu tim.
  profil_rekan:
    auto_subscribe: true
    queries:
      - SELECT profiles.* FROM profiles INNER JOIN team_members ON team_members.user_id = profiles.id WHERE team_members.team_id IN my_teams
      - SELECT profiles.* FROM profiles INNER JOIN card_access ON card_access.user_id = profiles.id WHERE card_access.team_id IN my_teams

  # Pembimbing dan tamu: hanya card yang diberikan, plus nama tim dan daftar
  # anggotanya (untuk nama dan penugasan). Tanpa undangan dan ajakan ketemu tim.
  card_khusus:
    auto_subscribe: true
    queries:
      - SELECT * FROM teams WHERE id IN my_card_access_teams
      - SELECT * FROM team_members WHERE team_id IN my_card_access_teams
      - SELECT * FROM cards WHERE id IN my_card_access
      - SELECT * FROM card_participants WHERE card_id IN my_card_access
      - SELECT * FROM card_access WHERE card_id IN my_card_access
      - SELECT * FROM card_stages WHERE card_id IN my_card_access
      - SELECT * FROM task_categories WHERE card_id IN my_card_access
      - SELECT * FROM tasks WHERE card_id IN my_card_access
      - SELECT * FROM notes WHERE card_id IN my_card_access
      - SELECT * FROM files WHERE card_id IN my_card_access
      - SELECT * FROM file_folders WHERE card_id IN my_card_access
      - SELECT profiles.* FROM profiles INNER JOIN team_members ON team_members.user_id = profiles.id WHERE team_members.team_id IN my_card_access_teams
      - SELECT profiles.* FROM profiles INNER JOIN card_access ON card_access.user_id = profiles.id WHERE card_access.card_id IN my_card_access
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
  # Pengingat deadline lokal (tanpa izin alarm tepat waktu).
  flutter_local_notifications: ^23.0.0
  timezone: any
  # Memilih file untuk diunggah (paket resmi Flutter, tanpa izin penyimpanan).
  file_selector: ^1.0.0
  # Membuka file yang disimpan offline dengan app lain di HP.
  open_filex: ^4.6.0
  # Link undangan yang langsung membuka app (hihulomba://gabung?k=...).
  app_links: ^7.0.0
  # "Tambah ke kalender" dan "Pasang alarm" lewat app bawaan HP.
  android_intent_plus: ^6.0.0
  # Notifikasi push. Hanya aktif jika Variables FIREBASE_* diisi (lihat README).
  firebase_core: ^5.0.0
  firebase_messaging: ^17.0.0
  # Mengecilkan foto sebelum diunggah dan membuat logo kecil (Dart murni).
  image: ^4.5.0
  # Membagikan gambar recap ke WA, IG, dan app lain.
  share_plus: ^13.0.0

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

### `supabase/config.toml`
```toml
# Konfigurasi minimal untuk Supabase CLI (dipakai workflow Deploy Supabase).
# Pengaturan project sungguhan (Auth Google, Storage, dll.) diatur di dashboard.
project_id = "hihu-lomba"

# Login diperiksa di dalam function (auth.getUser), bukan oleh gateway,
# karena token login memakai kunci JWT asimetris (ES256).
[functions.kirim-notifikasi]
verify_jwt = false

[functions.hapus-akun]
verify_jwt = false

[functions.bersihkan-berkas]
verify_jwt = false
```

### `supabase/functions/bersihkan-berkas/index.ts`
```
// Edge Function "bersihkan-berkas": menghapus berkas Storage milik berkas lomba
// yang sudah dihapus (termasuk yang ikut terhapus bersama lombanya), dari
// antrean public.storage_cleanup. Dipanggil berkala oleh workflow GitHub
// "Jaga backend", yang sekaligus menjaga project Supabase gratis tetap aktif.
//
// Keamanan: hanya menerima header x-hihu-cron yang sama dengan secret
// CRON_SECRET (diisi di Supabase > Edge Functions > Secrets dan di GitHub).
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";
const CRON_SECRET = Deno.env.get("CRON_SECRET") ?? "";
const BUCKET = "card-files";

function namedKey(jsonVar: string, legacyVar: string): string {
  try {
    const parsed = JSON.parse(Deno.env.get(jsonVar) ?? "{}") as Record<string, string>;
    if (parsed["default"]) return parsed["default"];
  } catch {
    // Abaikan: pakai kunci lama.
  }
  return Deno.env.get(legacyVar) ?? "";
}

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { "Content-Type": "application/json" } });
}

Deno.serve(async (req) => {
  if (!CRON_SECRET) return json({ error: "CRON_SECRET belum diisi" }, 503);
  if (req.headers.get("x-hihu-cron") !== CRON_SECRET) return json({ error: "Tidak diizinkan" }, 401);

  const admin = createClient(SUPABASE_URL, namedKey("SUPABASE_SECRET_KEYS", "SUPABASE_SERVICE_ROLE_KEY"));
  const { data, error } = await admin.from("storage_cleanup").select("path").order("created_at").limit(500);
  if (error) return json({ error: error.message }, 500);

  const paths = (data ?? []).map((r) => r.path as string);
  let removed = 0;
  for (let i = 0; i < paths.length; i += 100) {
    const chunk = paths.slice(i, i + 100);
    const { error: removeError } = await admin.storage.from(BUCKET).remove(chunk);
    if (removeError) return json({ removed, error: removeError.message }, 500);
    await admin.from("storage_cleanup").delete().in("path", chunk);
    removed += chunk.length;
  }
  return json({ removed, waiting: Math.max(0, paths.length - removed) });
});
```

### `supabase/functions/hapus-akun/index.ts`
```
// Edge Function "hapus-akun": menghapus akun pengguna yang memanggilnya.
//
// 1. RPC delete_my_account (sebagai pengguna itu sendiri): keluar dari semua
//    tim, akses lomba dicabut, nama diganti "Pengguna terhapus". Data tim tetap.
// 2. Akun login dihapus lunak (soft delete) supaya catatan dan tugas lama tetap
//    tertaut ke profil yang sudah dianonimkan.
import { createClient } from "npm:@supabase/supabase-js@2";

const SUPABASE_URL = Deno.env.get("SUPABASE_URL") ?? "";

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

Deno.serve(async (req) => {
  if (req.method !== "POST") return json({ error: "Gunakan POST" }, 405);
  const authHeader = req.headers.get("Authorization") ?? "";
  const asUser = createClient(SUPABASE_URL, ANON_KEY, { global: { headers: { Authorization: authHeader } } });
  const admin = createClient(SUPABASE_URL, SERVICE_KEY);
  const { data: auth, error: authError } = await asUser.auth.getUser();
  const me = auth?.user;
  if (authError || !me) return json({ error: "Belum login" }, 401);

  const { error: rpcError } = await asUser.rpc("delete_my_account");
  if (rpcError) return json({ error: rpcError.message }, 400);

  const { error: deleteError } = await admin.auth.admin.deleteUser(me.id, true);
  if (deleteError) return json({ error: `Akun login gagal dihapus: ${deleteError.message}` }, 500);
  return json({ ok: true });
});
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
type Message = { users: string[]; title: string; body: string; cardId: string };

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
  for (const ev of events) {
    if ((ev.type === "ditugaskan" || ev.type === "review") && ev.task_id) {
      const { data: task } = await asUser
        .from("tasks")
        .select("id, title, card_id, assignee_id, updated_by, review_requested_by, cards(title)")
        .eq("id", ev.task_id)
        .maybeSingle();
      if (!task) continue;
      // deno-lint-ignore no-explicit-any
      const lomba = (task as any).cards?.title ?? "lomba";
      if (ev.type === "ditugaskan" && task.updated_by === me.id && task.assignee_id && task.assignee_id !== me.id) {
        messages.push({ users: [task.assignee_id], title: "Tugas baru untukmu", body: `${task.title} · ${lomba}`, cardId: task.card_id });
      }
      if (ev.type === "review" && task.review_requested_by === me.id) {
        const { data: advisors } = await admin
          .from("card_access")
          .select("user_id")
          .eq("card_id", task.card_id)
          .eq("role", "pembimbing");
        const ids = unique((advisors ?? []).map((a) => a.user_id as string), me.id);
        if (ids.length) {
          messages.push({ users: ids, title: "Permintaan review", body: `${task.title} · ${lomba}`, cardId: task.card_id });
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
        messages.push({ users: mentionIds, title: `Kamu disebut di ${lomba}`, body: short, cardId: note.card_id });
      }
      if (note.kind === "keputusan") {
        const rest = unique([...allowed].filter((id) => !mentionIds.includes(id)), me.id);
        if (rest.length) messages.push({ users: rest, title: `Keputusan baru · ${lomba}`, body: short, cardId: note.card_id });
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
      });
    }
  }
  if (!messages.length) return json({ sent: 0 });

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
            data: { card_id: m.cardId },
            android: { priority: "high", notification: { channel_id: "aktivitas" } },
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
  return json({ sent });
});
```

### `supabase/migrations/20261212000003_folder_tabel_logo_akun.sql`
```sql
-- =====================================================================
-- Gelombang 12 Des:
--   * folder berkas bertingkat (menggantikan kategori tetap)
--   * tabel objektif (kriteria + hadiah) dan logo lomba/tim, disimpan di baris
--   * tanggal mulai tugas (untuk Gantt)
--   * @mention di catatan
--   * antrean pembersihan berkas Storage
--   * hapus akun dari dalam app
-- =====================================================================

-- ---------------------------------------------------------------------
-- Folder berkas bertingkat
-- ---------------------------------------------------------------------
create table public.file_folders (
  id uuid primary key default gen_random_uuid(),
  card_id uuid not null references public.cards (id) on delete cascade,
  team_id uuid not null references public.teams (id) on delete cascade,
  parent_id uuid references public.file_folders (id) on delete cascade,
  name text not null check (char_length(name) between 1 and 80),
  position integer not null default 0,
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index file_folders_card on public.file_folders (card_id);
create index file_folders_parent on public.file_folders (parent_id);

-- Folder induk harus di lomba yang sama dan tidak boleh membentuk lingkaran.
create or replace function public.enforce_folder_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_cursor uuid := new.parent_id;
  v_depth integer := 0;
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  end if;
  if new.parent_id is not null and not exists (
    select 1 from public.file_folders p where p.id = new.parent_id and p.card_id = new.card_id
  ) then
    raise exception 'Folder induk bukan milik lomba ini' using errcode = '23514';
  end if;
  while v_cursor is not null loop
    if v_cursor = new.id then
      raise exception 'Folder tidak bisa dipindah ke dalam dirinya sendiri' using errcode = '23514';
    end if;
    v_depth := v_depth + 1;
    if v_depth > 12 then
      raise exception 'Folder terlalu dalam (maksimal 12 tingkat)' using errcode = '23514';
    end if;
    select parent_id into v_cursor from public.file_folders where id = v_cursor;
  end loop;
  return new;
end;
$$;

create trigger enforce_folder_rules before insert or update on public.file_folders
  for each row execute function public.enforce_folder_rules();
create trigger enforce_card_child before insert or update on public.file_folders
  for each row execute function public.enforce_card_child();
create trigger touch_updated_at before update on public.file_folders
  for each row execute function public.touch_updated_at();

alter table public.file_folders enable row level security;
create policy file_folders_select on public.file_folders for select to authenticated
  using (public.can_view_card(card_id, team_id));
create policy file_folders_write on public.file_folders for all to authenticated
  using (public.can_write_card(card_id, team_id)) with check (public.can_write_card(card_id, team_id));
revoke all on public.file_folders from anon;
grant select, insert, update, delete on public.file_folders to authenticated;
grant all on public.file_folders to service_role;

alter table public.files
  add column if not exists folder_id uuid references public.file_folders (id) on delete set null;
create index if not exists files_folder on public.files (folder_id);

-- Folder berkas harus di lomba yang sama dengan berkasnya.
create or replace function public.enforce_file_folder()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if new.folder_id is not null and not exists (
    select 1 from public.file_folders f where f.id = new.folder_id and f.card_id = new.card_id
  ) then
    raise exception 'Folder bukan milik lomba ini' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger enforce_file_folder before insert or update on public.files
  for each row execute function public.enforce_file_folder();

-- Berkas lama: kategori menjadi folder dengan nama yang sama.
with cats(category, name, position) as (
  values ('administrasi', 'Administrasi', 0), ('referensi', 'Referensi', 1),
         ('data_primer', 'Data primer', 2), ('data_sekunder', 'Data sekunder', 3),
         ('lampiran', 'Lampiran', 4), ('dokumentasi', 'Dokumentasi', 5)
), used as (
  select distinct f.card_id, f.team_id, f.category from public.files f where f.deleted_at is null
)
insert into public.file_folders (card_id, team_id, name, position)
select u.card_id, u.team_id, c.name, c.position
from used u join cats c on c.category = u.category;

update public.files f
   set folder_id = ff.id
  from public.file_folders ff,
       (values ('administrasi', 'Administrasi'), ('referensi', 'Referensi'),
               ('data_primer', 'Data primer'), ('data_sekunder', 'Data sekunder'),
               ('lampiran', 'Lampiran'), ('dokumentasi', 'Dokumentasi')) as c(category, name)
 where f.folder_id is null and f.deleted_at is null
   and c.category = f.category
   and ff.card_id = f.card_id and ff.parent_id is null and ff.name = c.name;

-- ---------------------------------------------------------------------
-- Tabel objektif, logo, tanggal mulai, mention
-- ---------------------------------------------------------------------
-- Tabel kriteria dan hadiah disimpan sebagai JSON di baris lomba: jarang
-- diubah bersamaan, dan ikut sinkron/offline tanpa tabel baru.
alter table public.cards
  add column if not exists criteria_table text check (criteria_table is null or char_length(criteria_table) <= 20000),
  add column if not exists prizes_table text check (prizes_table is null or char_length(prizes_table) <= 10000),
  add column if not exists logo_data text check (logo_data is null or char_length(logo_data) <= 120000);

-- Logo kecil (base64, maks. ±90 KB) disimpan di baris supaya tampil offline.
alter table public.teams
  add column if not exists logo_data text check (logo_data is null or char_length(logo_data) <= 120000);

alter table public.tasks
  add column if not exists starts_at timestamptz;

-- Daftar id pengguna yang disebut (@nama) di catatan, dalam JSON.
alter table public.notes
  add column if not exists mentions text check (mentions is null or char_length(mentions) <= 4000);

-- Catatan tetap tidak bisa diedit, termasuk daftar sebutannya.
create or replace function public.enforce_note_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.author_id := coalesce(auth.uid(), new.author_id);
    return new;
  end if;

  if new.body is distinct from old.body
     or new.kind is distinct from old.kind
     or new.author_id is distinct from old.author_id
     or new.task_id is distinct from old.task_id
     or new.mentions is distinct from old.mentions
     or new.created_at is distinct from old.created_at then
    raise exception 'Catatan tidak bisa diedit; tambahkan catatan baru' using errcode = '23514';
  end if;

  if new.pinned_at is distinct from old.pinned_at and not public.can_write_card(old.card_id, old.team_id) then
    raise exception 'Pembimbing tidak bisa menyematkan catatan' using errcode = '42501';
  end if;

  if new.deleted_at is distinct from old.deleted_at
     and old.author_id is distinct from auth.uid()
     and not public.is_team_leader(old.team_id) then
    raise exception 'Hanya penulis atau ketua yang bisa menghapus catatan' using errcode = '42501';
  end if;

  return new;
end;
$$;

-- ---------------------------------------------------------------------
-- Antrean pembersihan Storage. Berkas unggahan yang dihapus (termasuk ikut
-- terhapus bersama lombanya) dicatat di sini, lalu Edge Function
-- "bersihkan-berkas" menghapusnya lewat Storage API.
-- ---------------------------------------------------------------------
create table public.storage_cleanup (
  path text primary key,
  created_at timestamptz not null default now()
);
alter table public.storage_cleanup enable row level security;
revoke all on public.storage_cleanup from anon, authenticated;
grant all on public.storage_cleanup to service_role;

create or replace function public.queue_storage_cleanup()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'DELETE' then
    if old.kind = 'upload' and old.storage_path is not null then
      insert into public.storage_cleanup (path) values (old.storage_path) on conflict do nothing;
    end if;
    return old;
  end if;
  if new.kind = 'upload' and new.storage_path is not null
     and new.deleted_at is not null and old.deleted_at is null then
    insert into public.storage_cleanup (path) values (new.storage_path) on conflict do nothing;
  end if;
  return new;
end;
$$;

create trigger queue_storage_cleanup after delete or update of deleted_at on public.files
  for each row execute function public.queue_storage_cleanup();

-- ---------------------------------------------------------------------
-- Hapus akun. Data tim tetap ada atas nama "Pengguna terhapus"; akun login
-- dihapus (soft delete) oleh Edge Function "hapus-akun" setelah ini sukses.
-- ---------------------------------------------------------------------
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_user uuid := (select auth.uid());
  r record;
begin
  if v_user is null then
    raise exception 'Belum login' using errcode = '42501';
  end if;

  for r in
    select m.team_id, t.name
    from public.team_members m join public.teams t on t.id = m.team_id
    where m.user_id = v_user and m.status = 'aktif' and m.role = 'ketua'
  loop
    if public._active_leader_count(r.team_id) = 1
       and (select count(*) from public.team_members x where x.team_id = r.team_id and x.status = 'aktif') > 1 then
      raise exception 'Tunjuk ketua lain dulu di tim "%"', r.name using errcode = '23514';
    end if;
  end loop;

  for r in
    select team_id from public.team_members where user_id = v_user and status = 'aktif'
  loop
    update public.team_members set status = 'keluar', left_at = now()
     where team_id = r.team_id and user_id = v_user;
    perform public._release_member_tasks(r.team_id, v_user);
  end loop;

  delete from public.card_access where user_id = v_user;
  delete from public.card_pins where user_id = v_user;
  delete from public.device_tokens where user_id = v_user;
  update public.profiles set display_name = 'Pengguna terhapus', avatar_url = null where id = v_user;
end;
$$;

revoke execute on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;

-- ---------------------------------------------------------------------
-- Sinkron
-- ---------------------------------------------------------------------
alter publication powersync add table public.file_folders;
```

### `supabase/tests/01_rls_test.sql`
```sql
-- Tes izin akses (RLS, trigger, RPC) per peran.
-- Dijalankan oleh supabase/tests/run_local.sh di Postgres lokal.
-- Pengguna: A = ketua, B = anggota, C = pembimbing card K1,
--           D = orang luar, E = anggota yang nanti jadi ketua,
--           F = tamu (anggota khusus lomba K1, bukan anggota tim).

\set ON_ERROR_STOP 1
\set QUIET 1
\pset tuples_only on

\set userA '11111111-1111-4111-8111-111111111111'
\set userB '22222222-2222-4222-8222-222222222222'
\set userC '33333333-3333-4333-8333-333333333333'
\set userD '44444444-4444-4444-8444-444444444444'
\set userE '55555555-5555-4555-8555-555555555555'
\set userF '66666666-6666-4666-8666-666666666666'
\set card1 'c1000000-0000-4000-8000-000000000001'
\set card2 'c2000000-0000-4000-8000-000000000002'
\set cat1 'ca000000-0000-4000-8000-000000000001'
\set stage1 '5a000000-0000-4000-8000-000000000001'
\set task1 'aa000000-0000-4000-8000-000000000001'
\set task2 'aa000000-0000-4000-8000-000000000002'
\set req1 'aa000000-0000-4000-8000-000000000003'
\set note1 'ee000000-0000-4000-8000-000000000001'
\set note2 'ee000000-0000-4000-8000-000000000002'

-- ------------------------------------------------------------------
-- Alat bantu tes
-- ------------------------------------------------------------------
create schema tes;
grant usage on schema tes to authenticated, anon;

create function tes.expect_error(p_sql text, p_state text, p_label text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if p_state is not null and sqlstate <> p_state then
      raise exception 'GAGAL [%]: kode % (%), diharapkan %', p_label, sqlstate, sqlerrm, p_state;
    end if;
    raise notice 'OK   [%] ditolak (%): %', p_label, sqlstate, sqlerrm;
    return;
  end;
  raise exception 'GAGAL [%]: seharusnya ditolak tetapi berhasil', p_label;
end $$;

create function tes.check(p_ok boolean, p_label text)
returns void language plpgsql as $$
begin
  if p_ok is not true then
    raise exception 'GAGAL [%]', p_label;
  end if;
  raise notice 'OK   [%]', p_label;
end $$;

grant execute on function tes.expect_error(text, text, text), tes.check(boolean, text) to authenticated, anon;

-- Akun dibuat oleh "Supabase Auth" (trigger membuat profil).
insert into auth.users (id, email, raw_user_meta_data) values
  (:'userA', 'ana@contoh.id', '{"full_name": "Ana Ketua"}'),
  (:'userB', 'budi@contoh.id', '{"full_name": "Budi Anggota"}'),
  (:'userC', 'citra@contoh.id', '{"full_name": "Bu Citra"}'),
  (:'userD', 'dodi@contoh.id', '{}'),
  (:'userE', 'eka@contoh.id', '{"name": "Eka"}'),
  (:'userF', 'fajar@contoh.id', '{"full_name": "Fajar Tamu"}');

select tes.check((select count(*) from public.profiles) = 6, 'profil dibuat otomatis untuk akun baru');
select tes.check((select display_name from public.profiles where id = :'userD') = 'dodi', 'nama profil jatuh ke awal email');

-- ------------------------------------------------------------------
-- A membuat tim dan card
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

select public.create_team('Tim Hihu') as team \gset
select join_code from public.teams where id = :'team' \gset
select tes.check(length(:'join_code') = 6, 'kode tim 6 karakter');
select tes.check(public.is_team_leader(:'team'), 'pembuat tim menjadi ketua');

insert into public.cards (id, team_id, title, kind) values
  (:'card1', :'team', 'LKTI Nasional', 'karya_tulis'),
  (:'card2', :'team', 'Hackathon Kampus', 'hackathon');
select tes.check((select created_by from public.cards where id = :'card1') = :'userA', 'created_by diisi server');

insert into public.task_categories (id, card_id, team_id, name, position)
  values (:'cat1', :'card1', '00000000-0000-4000-8000-000000000000', 'Administrasi', 0);
select tes.check((select team_id from public.task_categories where id = :'cat1') = :'team',
  'team_id anak card ditimpa dari card (tidak bisa dipalsukan)');

insert into public.card_stages (id, card_id, team_id, title, due_at, position)
  values (:'stage1', :'card1', :'team', 'Pengumpulan abstrak', now() + interval '5 days', 0);

select tes.expect_error(format(
  'insert into public.tasks (id, card_id, team_id, title, assignee_id) values (%L, %L, %L, %L, %L)',
  :'task1', :'card1', :'team', 'Tulis bab 1', :'userB'), '23514', 'tidak bisa menugaskan orang yang bukan anggota');

select tes.expect_error(format(
  'update public.cards set status = %L where id = %L', 'selesai', :'card2'),
  '23514', 'card selesai wajib punya hasil');

-- ------------------------------------------------------------------
-- B masuk lewat kode tim
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;

select tes.expect_error(format('select public.join_team_by_code(%L)', 'XXXXXX'), 'P0002', 'kode tim salah ditolak');
select public.join_team_by_code(lower(:'join_code')) as _ \gset
select tes.check(public.is_team_member(:'team') and not public.is_team_leader(:'team'), 'B menjadi anggota biasa');
select tes.check((select count(*) from public.cards) = 2, 'anggota melihat semua card tim');

select tes.expect_error(format(
  'update public.team_members set role = %L where user_id = %L', 'ketua', :'userB'),
  '42501', 'anggota tidak bisa mengubah perannya sendiri');

-- ------------------------------------------------------------------
-- A membuat tugas untuk B, persyaratan, catatan, dan undangan pembimbing
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

insert into public.tasks (id, card_id, team_id, category_id, stage_id, title, assignee_id)
  values (:'task1', :'card1', :'team', :'cat1', :'stage1', 'Tulis bab 1', :'userB');
insert into public.tasks (id, card_id, team_id, title, assignee_id)
  values (:'task2', :'card1', :'team', 'Rapikan daftar pustaka', :'userB');
insert into public.tasks (id, card_id, team_id, category_id, title, requires_attachment)
  values (:'req1', :'card1', :'team', :'cat1', 'Scan KTM semua anggota', true);

select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, category_id, title) values (%L, %L, %L, %L)',
  :'card2', :'team', :'cat1', 'Salah kategori'), '23514', 'kategori dari card lain ditolak');

insert into public.notes (id, card_id, team_id, kind, body)
  values (:'note1', :'card1', :'team', 'keputusan', 'Judul final: Energi terbarukan desa');

insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'pembimbing')
  returning token as advisor_token \gset

-- ------------------------------------------------------------------
-- C (pembimbing) menerima undangan untuk K1 saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;

select public.accept_invite(:'advisor_token') as _ \gset
select tes.check(public.is_card_advisor(:'card1') and not public.is_team_member(:'team'), 'C menjadi pembimbing, bukan anggota');
select tes.check((select count(*) from public.cards) = 1, 'pembimbing hanya melihat card bimbingannya');
select tes.check((select count(*) from public.tasks) = 3, 'pembimbing melihat to-do card bimbingan');
select tes.check((select count(*) from public.notes) = 1, 'pembimbing melihat catatan card bimbingan');
select tes.check((select count(*) from public.team_members) = 2, 'pembimbing melihat daftar anggota tim (untuk nama)');
select tes.check((select count(*) from public.teams) = 1, 'pembimbing melihat nama tim');
select tes.check((select count(*) from public.profiles where id in (:'userA', :'userB')) = 2, 'pembimbing melihat nama anggota tim');

insert into public.notes (card_id, team_id, kind, body)
  values (:'card1', :'team', 'masukan', 'Perjelas metodologi di bab 3');
select tes.expect_error(format(
  'insert into public.notes (card_id, team_id, kind, body) values (%L, %L, %L, %L)',
  :'card1', :'team', 'keputusan', 'Ganti judul'), '42501', 'pembimbing tidak bisa menulis keputusan');
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)',
  :'card1', :'team', 'Tugas dari pembimbing'), '42501', 'pembimbing tidak bisa membuat to-do');
update public.tasks set title = 'Diubah pembimbing' where id = :'task1';
select tes.check((select title from public.tasks where id = :'task1') = 'Tulis bab 1', 'pembimbing tidak bisa mengubah to-do');
update public.notes set pinned_at = now() where id = :'note1';
select tes.check((select pinned_at is null from public.notes where id = :'note1'), 'pembimbing tidak bisa menyematkan catatan orang lain');
select tes.expect_error(format(
  'select public.accept_invite(%L)', 'token-palsu'), 'P0002', 'token undangan palsu ditolak');

-- ------------------------------------------------------------------
-- F (tamu): anggota khusus lomba K1, bisa menulis di K1 saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'tamu')
  returning token as guest_token \gset
select tes.expect_error(format(
  'insert into public.invites (team_id, kind, card_id) values (%L, %L, null)', :'team', 'tamu'),
  '23514', 'undangan tamu wajib terikat ke satu card');

reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.accept_invite(:'guest_token') as _ \gset
select tes.check(public.is_card_guest(:'card1') and not public.is_team_member(:'team'), 'F menjadi tamu K1, bukan anggota tim');
select tes.check((select count(*) from public.cards) = 1, 'tamu hanya melihat card lomba-nya');
select tes.check((select count(*) from public.team_members where status = 'aktif') = 2, 'tamu melihat daftar anggota tim');
insert into public.tasks (card_id, team_id, title, assignee_id)
  values (:'card1', :'team', 'Desain poster', :'userF') returning id as task_f \gset
insert into public.notes (card_id, team_id, kind, body)
  values (:'card1', :'team', 'keputusan', 'Poster pakai warna kampus');
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)', :'card2', :'team', 'Menyusup ke K2'),
  null, 'tamu tidak bisa menulis di card lain');
select tes.expect_error(format(
  'insert into public.invites (team_id, card_id, kind) values (%L, %L, %L)', :'team', :'card1', 'tamu'),
  '42501', 'tamu tidak bisa mengundang orang lain');
select tes.expect_error(format(
  'update public.notes set deleted_at = now() where id = %L', :'note1'),
  '42501', 'tamu tidak bisa menghapus catatan orang lain');
insert into storage.objects (bucket_id, name, owner)
  values ('card-files', :'team' || '/' || :'card1' || '/poster.png', :'userF');
select tes.check(true, 'tamu bisa mengunggah file ke card-nya');

-- ------------------------------------------------------------------
-- Hak bawaan Supabase sudah dicabut
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public._join_team(%L)', :'team'), '42501',
  'fungsi internal _join_team tidak bisa dipanggil klien');
select tes.expect_error(format('select public._release_member_tasks(%L, %L)', :'team', :'userB'), '42501',
  'fungsi internal _release_member_tasks tidak bisa dipanggil klien');
reset role;
set role anon;
select tes.expect_error('select count(*) from public.cards', '42501', 'anon tidak punya akses ke tabel');
select tes.expect_error('select public.create_team(''x'')', '42501', 'anon tidak bisa memanggil RPC');

-- ------------------------------------------------------------------
-- D (orang luar) tidak melihat apa-apa
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;

select tes.check((select count(*) from public.teams) = 0, 'orang luar tidak melihat tim');
select tes.check((select count(*) from public.cards) = 0, 'orang luar tidak melihat card');
select tes.check((select count(*) from public.tasks) = 0, 'orang luar tidak melihat to-do');
select tes.check((select count(*) from public.profiles) = 1, 'orang luar hanya melihat profilnya sendiri');
select tes.expect_error(format(
  'insert into public.cards (team_id, title) values (%L, %L)', :'team', 'Card penyusup'),
  '42501', 'orang luar tidak bisa membuat card di tim lain');
select tes.expect_error(format(
  'insert into public.invites (team_id, kind) values (%L, %L)', :'team', 'anggota'),
  '42501', 'orang luar tidak bisa membuat undangan');

-- ------------------------------------------------------------------
-- B: catatan bersifat selalu-menambah, persyaratan selesai saat file dilampirkan
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;

update public.notes set pinned_at = now() where id = :'note1';
select tes.check((select pinned_at is not null from public.notes where id = :'note1'), 'anggota bisa menyematkan keputusan');
select tes.expect_error(format(
  'update public.notes set body = %L where id = %L', 'Judul diganti diam-diam', :'note1'),
  '23514', 'isi catatan tidak bisa diedit');
select tes.expect_error(format(
  'update public.notes set deleted_at = now() where id = %L', :'note1'),
  '42501', 'anggota tidak bisa menghapus catatan orang lain');

insert into public.notes (id, card_id, team_id, body) values (:'note2', :'card1', :'team', 'Rapat Kamis jam 19.00');
update public.notes set deleted_at = now() where id = :'note2';
select tes.check((select deleted_at is not null from public.notes where id = :'note2'), 'penulis bisa menghapus catatannya sendiri');

insert into public.files (card_id, team_id, task_id, category, title, kind, url)
  values (:'card1', :'team', :'req1', 'administrasi', 'KTM tim', 'link', 'https://drive.google.com/contoh');
select tes.check((select done_at is not null and done_by = :'userB' from public.tasks where id = :'req1'),
  'persyaratan otomatis selesai saat lampiran ditambahkan');

update public.tasks set done_at = now() where id = :'task2';
select tes.check((select done_by = :'userB' from public.tasks where id = :'task2'), 'done_by diisi server');

-- Undangan anggota buatan B: hanya bisa dicabut, tidak bisa diperpanjang.
insert into public.invites (team_id, kind) values (:'team', 'anggota') returning id as member_invite \gset
select tes.expect_error(format(
  'update public.invites set expires_at = now() + interval %L where id = %L', '1 year', :'member_invite'),
  '42501', 'masa berlaku undangan tidak bisa diubah');
update public.invites set revoked_at = now() where id = :'member_invite';

-- Hapus card: hanya ketua.
select tes.expect_error(format(
  'update public.cards set deleted_at = now() where id = %L', :'card2'),
  '42501', 'anggota tidak bisa membuang card ke tempat sampah');

-- Pin bersifat pribadi.
insert into public.card_pins (user_id, card_id, team_id) values (:'userB', :'card1', :'team');

-- Konektor PowerSync mengirim perubahan sebagai upsert (INSERT ... ON CONFLICT DO UPDATE).
insert into public.tasks (id, card_id, team_id, title, assignee_id)
  values (:'task2', :'card1', :'team', 'Rapikan daftar pustaka (APA 7)', :'userB')
  on conflict (id) do update set title = excluded.title, assignee_id = excluded.assignee_id;
select tes.check((select title from public.tasks where id = :'task2') = 'Rapikan daftar pustaka (APA 7)',
  'upsert ala PowerSync berhasil untuk anggota');
insert into public.notes (id, card_id, team_id, kind, body)
  select id, card_id, team_id, kind, body from public.notes where id = :'note2'
  on conflict (id) do update set body = excluded.body, kind = excluded.kind;
select tes.check(true, 'upsert ulang catatan yang sama tidak ditolak');
insert into public.card_pins (user_id, card_id, team_id) values (:'userB', :'card1', :'team')
  on conflict (user_id, card_id) do update set team_id = excluded.team_id;
select tes.check(true, 'upsert ulang pin tidak ditolak');

-- ------------------------------------------------------------------
-- Penyimpanan file
-- ------------------------------------------------------------------
insert into storage.objects (bucket_id, name, owner)
  values ('card-files', :'team' || '/' || :'card1' || '/ktm.pdf', :'userB');
select tes.expect_error(format(
  'insert into storage.objects (bucket_id, name) values (%L, %L)', 'card-files', 'bukan-uuid/x/y.pdf'),
  '42501', 'jalur storage yang tidak valid ditolak');

reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from storage.objects) = 2, 'pembimbing bisa membaca file card bimbingan');
select tes.expect_error(format(
  'insert into storage.objects (bucket_id, name) values (%L, %L)', 'card-files', :'team' || '/' || :'card1' || '/c.pdf'),
  '42501', 'pembimbing tidak bisa mengunggah file');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from storage.objects) = 0, 'orang luar tidak bisa membaca file');
select tes.check((select count(*) from public.card_pins) = 0, 'pin orang lain tidak terlihat');

-- ------------------------------------------------------------------
-- A: arsip card membuat isinya baca-saja
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;

select tes.check((select count(*) from public.invites where revoked_at is not null) = 1, 'ketua melihat undangan yang dicabut');
update public.cards set archived_at = now() where id = :'card1';
select tes.expect_error(format(
  'insert into public.tasks (card_id, team_id, title) values (%L, %L, %L)', :'card1', :'team', 'Tugas baru'),
  '23514', 'card arsip menolak to-do baru');
select tes.expect_error(format(
  'update public.cards set title = %L where id = %L', 'Ganti judul', :'card1'),
  '23514', 'card arsip tidak bisa diedit');
update public.cards set archived_at = null where id = :'card1';
select tes.check((select archived_at is null from public.cards where id = :'card1'), 'card bisa dipulihkan dari arsip');

select tes.check((select assignee_id = :'userF' from public.tasks where id = :'task_f'), 'tugas bisa diberikan ke tamu');
delete from public.card_access where card_id = :'card1' and user_id = :'userF';
select tes.check((select assignee_id is null from public.tasks where id = :'task_f'),
  'tugas tamu yang dicabut aksesnya menjadi belum ditugaskan');

update public.cards set deleted_at = now() where id = :'card2';
delete from public.cards where id = :'card2';
select tes.check((select count(*) from public.cards where id = :'card2') = 0, 'ketua bisa menghapus permanen card di tempat sampah');

-- ------------------------------------------------------------------
-- Keluar tim dan aturan ketua
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select public.join_team_by_code(:'join_code') as _ \gset

-- Card arsip berisi tugas B, supaya keluar tim tetap berhasil walau card itu baca-saja.
reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
insert into public.cards (id, team_id, title) values ('c3000000-0000-4000-8000-000000000003', :'team', 'Lomba lama');
insert into public.tasks (card_id, team_id, title, assignee_id)
  values ('c3000000-0000-4000-8000-000000000003', :'team', 'Tugas lama', :'userB');
update public.cards set archived_at = now() where id = 'c3000000-0000-4000-8000-000000000003';

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.expect_error(format(
  'select public.remove_member(%L, %L)', :'team', :'userE'), '42501', 'anggota tidak bisa mengeluarkan anggota lain');
select public.leave_team(:'team') as _ \gset
select tes.check(not public.is_team_member(:'team'), 'B sudah keluar');
select tes.check((select count(*) from public.cards) = 0, 'mantan anggota tidak melihat card lagi');
select tes.check((select count(*) from public.team_members where status = 'keluar') = 1, 'mantan anggota tetap melihat status keluarnya');

reset role; select set_config('request.jwt.claim.sub', :'userA', false) as _ \gset
set role authenticated;
select tes.check((select assignee_id is null from public.tasks where id = :'task1'),
  'to-do mantan anggota yang belum selesai menjadi belum ditugaskan');
select tes.check((select assignee_id = :'userB' from public.tasks where id = :'task2'),
  'to-do yang sudah selesai tetap tercatat atas nama mantan anggota');
select tes.check((select assignee_id = :'userB' from public.tasks where card_id = 'c3000000-0000-4000-8000-000000000003'),
  'penugasan di card arsip disimpan sebagai riwayat');
select tes.check((select display_name from public.profiles where id = :'userB') = 'Budi Anggota',
  'nama mantan anggota tetap terlihat di catatan lama');

select tes.expect_error(format('select public.leave_team(%L)', :'team'), '23514', 'ketua terakhir tidak bisa keluar selama ada anggota');
select tes.expect_error(format('select public.set_member_role(%L, %L, %L)', :'team', :'userA', 'anggota'),
  '23514', 'ketua terakhir tidak bisa turun jadi anggota');
select public.set_member_role(:'team', :'userE', 'ketua') as _ \gset
select public.leave_team(:'team') as _ \gset
select tes.check(not public.is_team_member(:'team'), 'A bisa keluar setelah ada ketua lain');

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select public.join_team_by_code(:'join_code') as _ \gset
select tes.check(public.is_team_member(:'team') and not public.is_team_leader(:'team'), 'B bisa bergabung lagi sebagai anggota');

-- ------------------------------------------------------------------
-- Undangan tamu sekali pakai; E (ketua baru) mengundang F lagi
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.cards) = 0, 'tamu yang dicabut tidak melihat card lagi');
select tes.expect_error(format('select public.accept_invite(%L)', :'guest_token'), 'P0002',
  'token tamu lama tidak bisa dipakai lagi');

reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
insert into public.invites (team_id, card_id, kind) values (:'team', :'card1', 'tamu')
  returning token as guest_token2 \gset

reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.accept_invite(:'guest_token2') as _ \gset
select tes.check(public.is_card_guest(:'card1'), 'F kembali menjadi tamu lewat undangan baru');

-- ------------------------------------------------------------------
-- Ajakan ketemu
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.meeting_polls (team_id, title) values (:'team', 'Rapat revisi') returning id as poll \gset
insert into public.meeting_poll_options (poll_id, team_id, starts_at) values (:'poll', :'team', now() + interval '1 day')
  returning id as opt \gset
insert into public.meeting_poll_votes (poll_id, option_id, team_id, user_id) values (:'poll', :'opt', :'team', :'userB');
select tes.expect_error(format(
  'insert into public.meeting_poll_votes (poll_id, option_id, team_id, user_id) values (%L, %L, %L, %L)',
  :'poll', :'opt', :'team', :'userB'), '23505', 'satu orang satu suara per pilihan');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.meeting_polls) = 0, 'orang luar tidak melihat ajakan ketemu');

-- ------------------------------------------------------------------
-- Minta review pembimbing, token push, pembersihan tempat sampah
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
update public.tasks set review_requested_at = now(), review_requested_by = :'userE' where id = :'task2';
select tes.check((select review_requested_by = :'userB' from public.tasks where id = :'task2'),
  'peminta review dicatat dari sesi login, bukan dari isian app');
update public.tasks set review_requested_by = :'userE' where id = :'task2';
select tes.check((select review_requested_by = :'userB' from public.tasks where id = :'task2'),
  'peminta review tidak bisa ditimpa tanpa permintaan baru');
update public.tasks set review_requested_at = null where id = :'task2';
select tes.check((select review_requested_by is null from public.tasks where id = :'task2'),
  'membatalkan review mengosongkan peminta');

select public.register_device_token('tokenperangkat-0123456789-abcdef') as _ \gset
select tes.check((select count(*) from public.device_tokens) = 1, 'token push tersimpan untuk akun yang login');
select tes.expect_error('select public.register_device_token(''pendek'')', '22023', 'token push tidak valid ditolak');

reset role; select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select public.register_device_token('tokenperangkat-0123456789-abcdef') as _ \gset
select tes.check((select count(*) from public.device_tokens where user_id = :'userE') = 1,
  'HP yang sama dipakai akun lain: token pindah ke akun itu');

reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.device_tokens) = 0, 'token push milik akun lain tidak terlihat');
select tes.expect_error('select public.purge_deleted_cards()', '42501',
  'pembersihan tempat sampah tidak bisa dipanggil dari app');

-- ------------------------------------------------------------------
-- Folder berkas, mention, hapus akun
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.file_folders (card_id, team_id, name) values (:'card1', :'team', 'Deliverable') returning id as folder1 \gset
insert into public.file_folders (card_id, team_id, parent_id, name) values (:'card1', :'team', :'folder1', 'Draf') returning id as folder2 \gset
select tes.expect_error(format('update public.file_folders set parent_id = %L where id = %L', :'folder2', :'folder1'),
  '23514', 'folder tidak bisa dipindah ke dalam subfoldernya sendiri');
insert into public.files (card_id, team_id, folder_id, title, kind, url) values (:'card1', :'team', :'folder2', 'Draf bab 1', 'link', 'https://contoh.id/draf');
select tes.check((select count(*) from public.files where folder_id = :'folder2') = 1, 'berkas bisa masuk subfolder');
insert into public.notes (card_id, team_id, kind, body, mentions) values (:'card1', :'team', 'catatan', 'Tolong cek @Eka', format('["%s"]', :'userE'))
  returning id as note_mention \gset
select tes.expect_error(format('update public.notes set mentions = null where id = %L', :'note_mention'), '23514',
  'daftar sebutan catatan tidak bisa diedit');

reset role; select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.file_folders where card_id = :'card1') >= 2, 'pembimbing melihat folder lomba bimbingannya');
select tes.expect_error(format('insert into public.file_folders (card_id, team_id, name) values (%L, %L, %L)', :'card1', :'team', 'X'),
  '42501', 'pembimbing tidak bisa membuat folder');

reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.file_folders) = 0, 'orang luar tidak melihat folder');
select tes.expect_error('select count(*) from public.storage_cleanup', '42501', 'antrean pembersihan tidak terbuka untuk app');

reset role;
delete from public.files where title = 'Draf bab 1';
insert into public.files (card_id, team_id, title, kind, storage_path) values (:'card1', :'team', 'Foto', 'upload', 'x/y/foto.jpg');
delete from public.files where storage_path = 'x/y/foto.jpg';
select tes.check((select count(*) from public.storage_cleanup where path = 'x/y/foto.jpg') = 1, 'berkas unggahan yang terhapus masuk antrean pembersihan');

-- F (tamu) menghapus akunnya: keluar dari semua akses, nama dianonimkan.
reset role; select set_config('request.jwt.claim.sub', :'userF', false) as _ \gset
set role authenticated;
select public.delete_my_account() as _ \gset
reset role;
select tes.check((select display_name from public.profiles where id = :'userF') = 'Pengguna terhapus', 'hapus akun menganonimkan nama');
select tes.check((select count(*) from public.card_access where user_id = :'userF') = 0, 'hapus akun mencabut akses lomba');

-- E (ketua satu-satunya, tim masih punya anggota) tidak bisa langsung menghapus akun.
select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
select tes.expect_error('select public.delete_my_account()', '23514', 'ketua terakhir harus menunjuk ketua lain dulu');

reset role;
\echo 'SEMUA TES LULUS'
```

### `test/guidebook_import_test.dart`
````dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/guidebook_import.dart';

void main() {
  test('membaca jawaban AI yang dibungkus teks dan pagar kode', () {
    const answer = '''Berikut hasilnya:
```json
{
  "nama_lomba": "LKTI Nasional 2026",
  "penyelenggara": "Universitas Contoh",
  "jenis": "Karya Tulis Ilmiah",
  "tahapan": [
    {"nama": "Final", "deadline": "2027-01-20", "jam": "08:00"},
    {"nama": "Abstrak", "deadline": "2026-12-20"}
  ],
  "persyaratan": ["KTM", ""],
  "kriteria": [{"nama": "Orisinalitas", "bobot": "30%"}, {"nama": ""}],
  "hadiah": [{"peringkat": "Juara 1", "hadiah": "Rp5.000.000"}]
}
```
Semoga membantu.''';
    final r = parseGuidebookJson(answer);
    expect(r.title, 'LKTI Nasional 2026');
    expect(r.kind, 'karya_tulis');
    expect(r.stages.first.title, 'Abstrak');
    expect(r.stages.first.due, DateTime(2026, 12, 20, 23, 59));
    expect(r.stages.last.due, DateTime(2027, 1, 20, 8, 0));
    expect(r.requirements, ['KTM']);
    expect(r.criteria.single.weight, 30);
    expect(r.prizes.single.prize, 'Rp5.000.000');
  });

  test('teks tanpa JSON ditolak dengan pesan jelas', () {
    expect(() => parseGuidebookJson('tidak ada apa-apa'), throwsFormatException);
  });

  test('tabel objektif bolak-balik lewat JSON', () {
    final rows = [CriteriaRow(name: 'Dampak', weight: 12.5, note: 'skala nasional')];
    final back = decodeCriteria(encodeCriteria(rows));
    expect(back.single.name, 'Dampak');
    expect(formatWeight(back.single.weight), '12,5');
    expect(decodePrizes(null), isEmpty);
  });

  test('sebutan @nama dikenali tanpa peduli huruf besar', () {
    final ids = mentionedIds('Tolong cek @budi santoso ya', {'u1': 'Budi Santoso', 'u2': 'Ana'});
    expect(ids, ['u1']);
  });
}
````

### `tool/android/kotlin/MainActivity.kt`
```
package com.hihu.hihu_lomba

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "hihu/widget").setMethodCallHandler { call, result ->
            if (call.method == "refresh") {
                TugasWidget.refreshAll(applicationContext)
                result.success(null)
            } else {
                result.notImplemented()
            }
        }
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
```

### `tool/android/res/drawable/hihu_widget_bg.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#17161B" />
    <corners android:radius="24dp" />
</shape>
```

### `tool/android/res/drawable/hihu_widget_pill.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <solid android:color="#D2FC59" />
    <corners android:radius="99dp" />
</shape>
```

### `tool/android/res/layout/hihu_widget.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<LinearLayout xmlns:android="http://schemas.android.com/apk/res/android"
    android:id="@+id/hihu_widget_root"
    android:layout_width="match_parent"
    android:layout_height="match_parent"
    android:background="@drawable/hihu_widget_bg"
    android:orientation="vertical"
    android:padding="14dp">

    <TextView
        android:id="@+id/hihu_widget_title"
        android:layout_width="wrap_content"
        android:layout_height="wrap_content"
        android:background="@drawable/hihu_widget_pill"
        android:paddingStart="10dp"
        android:paddingTop="3dp"
        android:paddingEnd="10dp"
        android:paddingBottom="3dp"
        android:text="Tugasku"
        android:textColor="#17161B"
        android:textSize="12sp"
        android:textStyle="bold" />

    <TextView
        android:id="@+id/hihu_widget_empty"
        android:layout_width="match_parent"
        android:layout_height="wrap_content"
        android:layout_marginTop="10dp"
        android:text="Buka Hihu Lomba untuk memuat tugas"
        android:textColor="#B8B7C2"
        android:textSize="13sp" />

    <TextView android:id="@+id/hihu_task1_title" style="@style/HihuWidgetTitle" />
    <TextView android:id="@+id/hihu_task1_info" style="@style/HihuWidgetInfo" />
    <TextView android:id="@+id/hihu_task2_title" style="@style/HihuWidgetTitle" />
    <TextView android:id="@+id/hihu_task2_info" style="@style/HihuWidgetInfo" />
    <TextView android:id="@+id/hihu_task3_title" style="@style/HihuWidgetTitle" />
    <TextView android:id="@+id/hihu_task3_info" style="@style/HihuWidgetInfo" />
</LinearLayout>
```

### `tool/android/res/values/hihu_widget_styles.xml`
```xml
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="HihuWidgetTitle">
        <item name="android:layout_width">match_parent</item>
        <item name="android:layout_height">wrap_content</item>
        <item name="android:layout_marginTop">8dp</item>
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
    android:minWidth="180dp"
    android:minHeight="110dp"
    android:targetCellWidth="3"
    android:targetCellHeight="2"
    android:resizeMode="horizontal|vertical"
    android:updatePeriodMillis="1800000"
    android:widgetCategory="home_screen" />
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

    if ".TugasWidget" not in text:
        close = text.index("</application>")
        line_start = text.rfind("\n", 0, close) + 1
        end = line_start if text[line_start:close].strip() == "" else close
        text = text[:end] + WIDGET_RECEIVER + text[end:]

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
```

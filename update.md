# Perbaikan analisis + fitur: geser tugas, cek kesiapan, beban kerja, template tim, PDF, kalender HP

Dibuat dari commit b5d2f17 sampai b3523d0. Upload file ini ke akar repo; workflow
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
| `tool/android/` | Kode Kotlin (MainActivity, widget "Tugasku") dan resource widget, dipasang oleh `patch_android.py` |
| `tool/patch_android.py` | Menyesuaikan `android/` hasil `flutter create` (izin, terima share dari WA, link undangan, pengingat, nama app, minSdk) |
| `docs/gabung/` | Halaman link undangan (GitHub Pages) yang membuka app |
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
- **Ekspor PDF**: laporan LPJ/SKPI dan proposal permohonan bantuan dana (dengan RAB), dibuat di HP
- **Tambah ke kalender HP**: pilih tahap/tugas atau semuanya sekaligus (izin kalender diminta saat dipakai)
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
          INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, created_at, updated_at)
          VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?)
        ''', [cardId, teamId, s.title.trim(), s.start?.toUtc().toIso8601String(), s.due?.toUtc().toIso8601String(), i, now, now]);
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
          final start = s.start?.toUtc().toIso8601String();
          final match = existing.where((e) => (e['title'] as String? ?? '').toLowerCase() == s.title.toLowerCase());
          if (match.isNotEmpty) {
            if (due != null) {
              await tx.execute('UPDATE card_stages SET starts_at = ?, due_at = ?, updated_at = ? WHERE id = ?',
                  [start, due, now, match.first['id']]);
            }
          } else {
            await tx.execute('''
              INSERT INTO card_stages (id, card_id, team_id, title, starts_at, due_at, position, created_at, updated_at)
              VALUES (uuid(), ?, ?, ?, ?, ?, ?, ?, ?)
            ''', [cardId, teamId, s.title, start, due, position++, now, now]);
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
  Future<Map<String, dynamic>> gather(String cardId) async {
    Rows all(Iterable<Map<String, dynamic>> r) => r.map((x) => Map<String, dynamic>.of(x)).toList();
    final card = Map<String, dynamic>.of(await db.get('''
      SELECT c.*, t.name AS team_name, t.logo_data AS team_logo
      FROM cards c LEFT JOIN teams t ON t.id = c.team_id WHERE c.id = ?
    ''', [cardId]));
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
          'SELECT title, starts_at, due_at, outcome FROM card_stages WHERE card_id = ? ORDER BY position, due_at', [cardId])),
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
    SELECT t.id, t.name, t.join_code, m.role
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
    SELECT c.*, t.name AS team_name,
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
    SELECT t.*, p.display_name AS assignee_name
    FROM tasks t
    LEFT JOIN profiles p ON p.id = t.assignee_id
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
    Column.text('avatar_data'),
    Column.text('avatar_preset'),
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
    Column.text('budget_table'),
    Column.text('report_meta'),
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
    Column.text('starts_at'),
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
  Table('team_templates', [
    Column.text('team_id'),
    Column.text('name'),
    Column.text('kind'),
    Column.text('data'),
    Column.text('created_by'),
    Column.text('created_at'),
    Column.text('updated_at'),
  ], indexes: [
    Index.ascending('team_templates_team', ['team_id']),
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

### `lib/domain/report.dart`
```dart
/// Data untuk ekspor PDF: rencana anggaran (RAB), isian laporan, dan teks
/// baku proposal. Tanpa Flutter supaya mudah dites.
library;

import 'dart:convert';

/// Satu baris RAB.
class BudgetRow {
  const BudgetRow({required this.item, this.qty = 1, this.unit = '', this.price = 0});

  final String item;
  final int qty;

  /// "orang", "tiket", "malam", ...
  final String unit;

  /// Harga satuan dalam rupiah.
  final int price;

  int get subtotal => qty * price;

  Map<String, Object?> toJson() => {'item': item, 'jumlah': qty, if (unit.isNotEmpty) 'satuan': unit, 'harga': price};
}

int _int(Object? v) => v is int ? v : (v is num ? v.round() : int.tryParse('$v'.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0);

List<BudgetRow> decodeBudget(String? json) {
  if (json == null || json.isEmpty) return const [];
  try {
    final list = jsonDecode(json);
    if (list is! List) return const [];
    return [
      for (final r in list)
        if (r is Map && r['item'] is String && (r['item'] as String).trim().isNotEmpty)
          BudgetRow(
            item: (r['item'] as String).trim(),
            qty: _int(r['jumlah']).clamp(0, 100000),
            unit: r['satuan'] is String ? (r['satuan'] as String).trim() : '',
            price: _int(r['harga']).clamp(0, 1000000000000),
          ),
    ];
  } catch (_) {
    return const [];
  }
}

String? encodeBudget(List<BudgetRow> rows) => rows.isEmpty ? null : jsonEncode([for (final r in rows) r.toJson()]);

int budgetTotal(List<BudgetRow> rows) => rows.fold(0, (sum, r) => sum + r.subtotal);

/// "Rp1.250.000"
String formatRupiah(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write('.');
    out.write(digits[i]);
  }
  return '${value < 0 ? '-' : ''}Rp$out';
}

const tingkatLabels = <String, String>{
  'kampus': 'Kampus',
  'regional': 'Regional',
  'nasional': 'Nasional',
  'internasional': 'Internasional',
};

/// Isian laporan yang tidak ada di data lomba (disimpan per lomba).
class ReportMeta {
  const ReportMeta({
    this.tingkat,
    this.kampus = '',
    this.kota = '',
    this.kepada = '',
    this.lokasi = '',
    this.nim = const {},
  });

  /// Kunci [tingkatLabels].
  final String? tingkat;

  /// Nama institusi pengirim, mis. "Universitas Negeri Surabaya".
  final String kampus;

  /// Kota untuk tanggal pengesahan.
  final String kota;

  /// Tujuan proposal, mis. "Wakil Rektor III Bidang Kemahasiswaan".
  final String kepada;

  /// Tempat pelaksanaan lomba (final), mis. "Daring" atau "Universitas X, Malang".
  final String lokasi;

  /// NIM per id pengguna.
  final Map<String, String> nim;

  ReportMeta copyWith({String? tingkat, String? kampus, String? kota, String? kepada, String? lokasi, Map<String, String>? nim}) =>
      ReportMeta(
        tingkat: tingkat ?? this.tingkat,
        kampus: kampus ?? this.kampus,
        kota: kota ?? this.kota,
        kepada: kepada ?? this.kepada,
        lokasi: lokasi ?? this.lokasi,
        nim: nim ?? this.nim,
      );

  String? encode() {
    final map = <String, Object?>{
      if (tingkat != null) 'tingkat': tingkat,
      if (kampus.trim().isNotEmpty) 'kampus': kampus.trim(),
      if (kota.trim().isNotEmpty) 'kota': kota.trim(),
      if (kepada.trim().isNotEmpty) 'kepada': kepada.trim(),
      if (lokasi.trim().isNotEmpty) 'lokasi': lokasi.trim(),
      if (nim.values.any((v) => v.trim().isNotEmpty))
        'nim': {for (final e in nim.entries) if (e.value.trim().isNotEmpty) e.key: e.value.trim()},
    };
    return map.isEmpty ? null : jsonEncode(map);
  }

  static ReportMeta decode(String? json) {
    if (json == null || json.isEmpty) return const ReportMeta();
    try {
      final m = jsonDecode(json);
      if (m is! Map) return const ReportMeta();
      String text(String key) => m[key] is String ? (m[key] as String) : '';
      final rawNim = m['nim'];
      return ReportMeta(
        tingkat: tingkatLabels.containsKey(m['tingkat']) ? m['tingkat'] as String : null,
        kampus: text('kampus'),
        kota: text('kota'),
        kepada: text('kepada'),
        lokasi: text('lokasi'),
        nim: {
          if (rawNim is Map)
            for (final e in rawNim.entries)
              if (e.key is String && e.value is String) e.key as String: e.value as String,
        },
      );
    } catch (_) {
      return const ReportMeta();
    }
  }
}

/// Paragraf latar belakang proposal; pengguna bisa mengubahnya di PDF editor
/// lain bila perlu, tapi isinya sudah layak kirim.
String proposalBackground({
  required String lomba,
  required String jenis,
  String? penyelenggara,
  String? tingkat,
  required String tim,
  String? kampus,
  String? ide,
}) {
  final level = tingkat == null ? '' : ' tingkat ${tingkat.toLowerCase()}';
  final org = (penyelenggara ?? '').trim().isEmpty ? '' : ' yang diselenggarakan oleh ${penyelenggara!.trim()}';
  final from = (kampus ?? '').trim().isEmpty ? '' : ' dari ${kampus!.trim()}';
  final idea = (ide ?? '').trim().isEmpty ? '' : ' Tim membawa gagasan "${ide!.trim()}".';
  return '$lomba merupakan kompetisi ${jenis.toLowerCase()}$level$org. '
      'Kompetisi ini menjadi wadah bagi mahasiswa untuk mengembangkan kemampuan berpikir kritis, kreativitas, '
      'dan kerja sama tim, sekaligus membawa nama baik institusi.\n\n'
      'Tim $tim$from berencana mengikuti kompetisi ini.$idea '
      'Untuk mendukung keikutsertaan tersebut, tim membutuhkan bantuan dana untuk biaya pendaftaran, '
      'pengerjaan karya, dan keberangkatan apabila lolos ke babak final.';
}

List<String> proposalGoals({required String lomba, String? target}) => [
      if ((target ?? '').trim().isNotEmpty) 'Mencapai target tim: ${target!.trim()}.',
      'Mengikuti seluruh tahapan $lomba dengan persiapan yang matang.',
      'Mengembangkan kompetensi akademik dan nonakademik anggota tim.',
      'Mengharumkan nama institusi di tingkat yang lebih luas.',
    ];

String proposalClosing({required String tim}) =>
    'Demikian proposal ini kami susun sebagai bahan pertimbangan. Besar harapan kami agar Bapak/Ibu berkenan '
    'memberikan dukungan dana untuk keikutsertaan Tim $tim. Atas perhatian dan bantuannya, kami ucapkan terima kasih.';
```

### `lib/domain/schedule.dart`
```dart
/// Aturan tanggal kecil yang dipakai beberapa layar (tanpa Flutter, mudah dites).
library;

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// "Tunda" tugas lewat geser kiri: tenggat yang sudah lewat, hari ini, atau
/// kosong pindah ke besok (jam lama dipertahankan, kosong = 23:59); tenggat
/// di masa depan mundur satu hari.
DateTime postponeDue(DateTime? due, {DateTime? now}) {
  final today = _dayOf(now ?? DateTime.now());
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  if (due == null) return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 23, 59);
  if (!_dayOf(due).isAfter(today)) {
    return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, due.hour, due.minute);
  }
  return DateTime(due.year, due.month, due.day + 1, due.hour, due.minute);
}

/// Label geser kiri: "Besok" atau "+1 hari".
String postponeLabel(DateTime? due, {DateTime? now}) {
  final today = _dayOf(now ?? DateTime.now());
  return due == null || !_dayOf(due).isAfter(today) ? 'Besok' : '+1 hari';
}

/// Deadline efektif persyaratan: tenggat tugasnya, deadline tahapnya, atau
/// tahap terdekat lomba yang belum lewat.
DateTime? effectiveDeadline({DateTime? taskDue, DateTime? stageDue, Iterable<DateTime> cardStageDues = const [], DateTime? now}) {
  if (taskDue != null) return taskDue;
  if (stageDue != null) return stageDue;
  final from = now ?? DateTime.now();
  DateTime? best;
  for (final d in cardStageDues) {
    if (d.isBefore(from)) continue;
    if (best == null || d.isBefore(best)) best = d;
  }
  return best;
}

/// Sisa hari kalender dari [now] ke [t] (negatif = lewat).
int daysUntil(DateTime t, {DateTime? now}) => _dayOf(t).difference(_dayOf(now ?? DateTime.now())).inDays;
```

### `lib/domain/templates.dart`
```dart
/// Template card lomba per jenis. Dibuat di HP (bukan di server) supaya card
/// baru tetap bisa dibuat saat offline.
///
/// Isinya disusun dari pola guidebook lomba mahasiswa 2026 (LKTI/scientific
/// paper, hackathon/IT competition, business plan): bukti mahasiswa aktif,
/// surat orisinalitas bermaterai, surat delegasi/rekomendasi, formulir, dan
/// berkas tiap tahap (abstrak, full paper, proposal ide, video demo, pitch deck,
/// BMC). Semuanya bisa dihapus atau ditambah per card.
library;

class TemplateTask {
  const TemplateTask(this.title, this.category, {this.attachment = false});

  final String title;
  final String category;

  /// Selesai otomatis saat lampiran (link/file) ditambahkan.
  final bool attachment;
}

class CardTemplate {
  const CardTemplate({required this.categories, required this.stages, required this.tasks, this.folders = const []});

  final List<String> categories;

  /// Tahapan tanpa tanggal; tanggal diisi dari guidebook lomba yang diikuti.
  final List<String> stages;
  final List<TemplateTask> tasks;

  /// Folder berkas sebagai jalur ("Data primer/Kuesioner"). Kosong = folder awal bawaan.
  final List<String> folders;
}

/// Template milik tim: struktur lomba yang disimpan dari lomba yang sudah
/// pernah dibuat, tanpa tanggal, orang, catatan, dan berkas.
class TeamTemplateData {
  const TeamTemplateData({required this.kind, required this.structure, this.fields = const {}});

  final String kind;
  final CardTemplate structure;

  /// Isian lomba yang ikut disalin: penyelenggara, link guidebook, tabel kriteria/hadiah.
  final Map<String, String> fields;

  static const copiedFields = ['organizer', 'guidebook_url', 'criteria', 'criteria_table', 'prizes_table'];

  Map<String, Object?> toJson() => {
        'versi': 1,
        'jenis': kind,
        'kategori': structure.categories,
        'tahapan': structure.stages,
        'tugas': [
          for (final t in structure.tasks) {'judul': t.title, 'kategori': t.category, if (t.attachment) 'lampiran': true},
        ],
        'folder': structure.folders,
        'isian': fields,
      };

  /// Null jika [json] rusak.
  static TeamTemplateData? fromJson(Object? json) {
    if (json is! Map) return null;
    List<String> strings(Object? v) => v is List ? v.whereType<String>().where((s) => s.trim().isNotEmpty).toList() : const [];
    final tasks = <TemplateTask>[];
    final rawTasks = json['tugas'];
    if (rawTasks is List) {
      for (final t in rawTasks) {
        if (t is! Map || t['judul'] is! String) continue;
        tasks.add(TemplateTask(t['judul'] as String, t['kategori'] is String ? t['kategori'] as String : adminCategory,
            attachment: t['lampiran'] == true));
      }
    }
    final rawFields = json['isian'];
    return TeamTemplateData(
      kind: cardKindLabels.containsKey(json['jenis']) ? json['jenis'] as String : 'lainnya',
      structure: CardTemplate(
        categories: strings(json['kategori']),
        stages: strings(json['tahapan']),
        tasks: tasks,
        folders: strings(json['folder']),
      ),
      fields: {
        if (rawFields is Map)
          for (final e in rawFields.entries)
            if (e.key is String && e.value is String && copiedFields.contains(e.key)) e.key as String: e.value as String,
      },
    );
  }
}

const cardKindLabels = <String, String>{
  'karya_tulis': 'Karya tulis',
  'hackathon': 'Hackathon',
  'bisnis': 'Business plan',
  'lainnya': 'Lainnya',
};

/// Kategori yang menampung persyaratan administrasi berlampiran.
const adminCategory = 'Administrasi';

const _studentProof = TemplateTask(
  'KTM atau surat keterangan mahasiswa aktif (semua anggota)',
  adminCategory,
  attachment: true,
);
const _form = TemplateTask('Formulir pendaftaran', adminCategory, attachment: true);
const _payment = TemplateTask('Bukti pembayaran pendaftaran (jika ada)', adminCategory, attachment: true);
const _originality = TemplateTask(
  'Surat pernyataan orisinalitas karya (bermaterai)',
  adminCategory,
  attachment: true,
);

const cardTemplates = <String, CardTemplate>{
  'karya_tulis': CardTemplate(
    categories: [adminCategory, 'Riset & data', 'Penulisan', 'Presentasi'],
    stages: ['Pendaftaran & abstrak', 'Pengumpulan full paper', 'Pengumuman finalis', 'Presentasi final'],
    tasks: [
      _studentProof,
      _originality,
      TemplateTask('Surat delegasi/rekomendasi kampus atau dosen pembimbing', adminCategory, attachment: true),
      _form,
      _payment,
      TemplateTask('Kumpulkan referensi dan data pendukung', 'Riset & data'),
      TemplateTask('Abstrak', 'Penulisan', attachment: true),
      TemplateTask('Full paper sesuai format guidebook', 'Penulisan', attachment: true),
      TemplateTask('Cek plagiarisme mandiri', 'Penulisan'),
      TemplateTask('Slide presentasi final', 'Presentasi', attachment: true),
    ],
  ),
  'hackathon': CardTemplate(
    categories: [adminCategory, 'Produk & dev', 'Desain', 'Pitching'],
    stages: ['Pendaftaran & proposal ide', 'Penyisihan: prototype & video demo', 'Pengumuman finalis', 'Final: demo & pitching'],
    tasks: [
      _studentProof,
      _form,
      _payment,
      TemplateTask('Proposal / usulan ide', 'Pitching', attachment: true),
      TemplateTask('Link repository kode', 'Produk & dev', attachment: true),
      TemplateTask('Link prototype / demo', 'Produk & dev', attachment: true),
      TemplateTask('Desain UI (mis. link Figma)', 'Desain', attachment: true),
      TemplateTask('Video demo', 'Pitching', attachment: true),
      TemplateTask('Pitch deck', 'Pitching', attachment: true),
    ],
  ),
  'bisnis': CardTemplate(
    categories: [adminCategory, 'Riset pasar', 'Model bisnis', 'Pitching'],
    stages: ['Pendaftaran', 'Pengumpulan proposal business plan', 'Pengumuman finalis', 'Pitching final'],
    tasks: [
      _studentProof,
      _originality,
      _form,
      _payment,
      TemplateTask('Riset pasar dan analisis kompetitor', 'Riset pasar'),
      TemplateTask('Business Model Canvas', 'Model bisnis', attachment: true),
      TemplateTask('Proyeksi keuangan', 'Model bisnis'),
      TemplateTask('Proposal business plan', 'Model bisnis', attachment: true),
      TemplateTask('Pitch deck', 'Pitching', attachment: true),
      TemplateTask('Video presentasi / pitching', 'Pitching', attachment: true),
    ],
  ),
  'lainnya': CardTemplate(
    categories: [adminCategory, 'Persiapan', 'Pelaksanaan'],
    stages: ['Pendaftaran', 'Pengumpulan karya', 'Final'],
    tasks: [_studentProof, _form],
  ),
};

CardTemplate templateFor(String kind) => cardTemplates[kind] ?? cardTemplates['lainnya']!;

List<String> categoriesFor(String kind) => templateFor(kind).categories;
```

### `lib/services/pdf_export.dart`
```dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/report.dart';
import '../domain/templates.dart';

/// PDF dari data lomba: laporan keikutsertaan (LPJ/SKPI) atau proposal
/// permohonan bantuan dana. Dibuat di HP, jalan offline.

enum PdfKind { laporan, proposal }

const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _longDate(DateTime t) => '${t.day} ${_months[t.month - 1]} ${t.year}';

String _period(DateTime? start, DateTime? due) {
  if (due == null) return start == null ? '-' : _longDate(start);
  if (start == null || (start.year == due.year && start.month == due.month && start.day == due.day)) return _longDate(due);
  return '${_longDate(start)} – ${_longDate(due)}';
}

String _outcome(Object? v) => switch (v) { 'lolos' => 'Lolos', 'gugur' => 'Tidak lolos', _ => '-' };

String _resultText(Map<String, dynamic> card) {
  final result = card['result'] as String?;
  if (result == null) return card['status'] == 'selesai' ? 'Selesai' : 'Sedang berlangsung';
  if (result == 'juara') return card['result_rank'] == null ? 'Juara' : 'Juara ${card['result_rank']}';
  return cardResultLabels[result] ?? result;
}

Uint8List? _logo(Map<String, dynamic> card) {
  for (final key in const ['logo_data', 'team_logo']) {
    final data = card[key] as String?;
    if (data == null || data.isEmpty) continue;
    try {
      return base64Decode(data);
    } catch (_) {}
  }
  return null;
}

/// Membuat PDF dan menyimpannya di folder dokumen app. Mengembalikan file-nya.
Future<File> buildLombaPdf({
  required Map<String, dynamic> data,
  required PdfKind kind,
  required ReportMeta meta,
  required List<BudgetRow> budget,
}) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  final theme = pw.ThemeData.withFont(base: regular, bold: bold);
  final b = _Builder(data: data, meta: meta, budget: budget);
  final doc = pw.Document(
    title: kind == PdfKind.laporan ? 'Laporan ${b.lomba}' : 'Proposal bantuan dana ${b.lomba}',
    author: 'Tim ${b.tim}',
    creator: 'Hihu Lomba',
  );
  const format = PdfPageFormat.a4;
  final margin = const pw.EdgeInsets.fromLTRB(3 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm);

  if (kind == PdfKind.proposal) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.cover()));
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: true)));
  }
  doc.addPage(pw.MultiPage(
    pageFormat: format,
    margin: margin,
    theme: theme,
    maxPages: 60,
    footer: (context) => pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 12),
      child: pw.Text(
        '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal'} ${b.lomba} · ${context.pageNumber}/${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
    ),
    build: (_) => kind == PdfKind.laporan ? b.report() : b.proposal(),
  ));
  if (kind == PdfKind.laporan) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: false)));
  }

  final bytes = await doc.save();
  final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/ekspor');
  await dir.create(recursive: true);
  final safe = b.lomba.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '').trim().replaceAll(RegExp(r'\s+'), ' ');
  final name = '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal dana'} ${safe.isEmpty ? 'lomba' : safe}.pdf';
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

class _Builder {
  _Builder({required this.data, required this.meta, required this.budget});

  final Map<String, dynamic> data;
  final ReportMeta meta;
  final List<BudgetRow> budget;

  Map<String, dynamic> get card => data['card'] as Map<String, dynamic>;
  List<Map<String, dynamic>> _list(String key) => (data[key] as List).cast<Map<String, dynamic>>();
  List<Map<String, dynamic>> get team => _list('team');
  List<Map<String, dynamic>> get advisors => _list('advisors');
  List<Map<String, dynamic>> get stages => _list('stages');

  String get lomba => (card['title'] as String? ?? 'Lomba').trim();
  String get tim => (card['team_name'] as String? ?? 'Tim').trim();
  String get jenis => cardKindLabels[card['kind']] ?? 'Lomba';
  String? get tingkat => tingkatLabels[meta.tingkat];
  String? get penyelenggara => (card['organizer'] as String?)?.trim();
  String _nim(Map<String, dynamic> person) => meta.nim[person['id']]?.trim() ?? '';
  String _name(Map<String, dynamic> person) => person['display_name'] as String? ?? 'Anggota';

  Map<String, dynamic>? get leader {
    for (final p in team) {
      if (p['peran'] == 'Ketua tim') return p;
    }
    return team.isEmpty ? null : team.first;
  }

  (DateTime?, DateTime?) get span {
    DateTime? first;
    DateTime? last;
    for (final s in stages) {
      for (final t in [parseTime(s['starts_at']), parseTime(s['due_at'])]) {
        if (t == null) continue;
        if (first == null || t.isBefore(first)) first = t;
        if (last == null || t.isAfter(last)) last = t;
      }
    }
    return (first, last);
  }

  // -- Gaya ------------------------------------------------------------------

  static const _ink = PdfColor.fromInt(0xFF17161B);
  static const _muted = PdfColor.fromInt(0xFF5E5D66);
  static const _accent = PdfColor.fromInt(0xFF3760F9);
  static const _soft = PdfColor.fromInt(0xFFEEF1FE);

  pw.Widget _title(String text, {double size = 15}) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
        child: pw.Text(text, style: pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: _ink)),
      );

  pw.Widget _p(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(text, textAlign: pw.TextAlign.justify, style: const pw.TextStyle(fontSize: 11, lineSpacing: 2)),
      );

  pw.Widget _bullet(String text) => pw.Bullet(text: text, style: const pw.TextStyle(fontSize: 11));

  pw.Widget _kv(List<(String, String)> rows) => pw.Table(
        columnWidths: const {0: pw.FixedColumnWidth(140), 1: pw.FixedColumnWidth(10), 2: pw.FlexColumnWidth()},
        children: [
          for (final (k, v) in rows)
            pw.TableRow(children: [
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(k, style: const pw.TextStyle(fontSize: 11))),
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(':', style: const pw.TextStyle(fontSize: 11))),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(v.isEmpty ? '-' : v, style: const pw.TextStyle(fontSize: 11)),
              ),
            ]),
        ],
      );

  pw.Widget _table(List<String> headers, List<List<String>> rows, {Map<int, pw.TableColumnWidth>? widths, Set<int> right = const {}}) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        columnWidths: widths,
        headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink),
        headerDecoration: const pw.BoxDecoration(color: _soft),
        cellStyle: const pw.TextStyle(fontSize: 10),
        cellAlignments: {for (final i in right) i: pw.Alignment.centerRight},
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      );

  pw.Widget _empty(String text) => pw.Text(text, style: const pw.TextStyle(fontSize: 10, color: _muted));

  // -- Bagian ----------------------------------------------------------------

  pw.Widget _teamTable() => team.isEmpty
      ? _empty('Belum ada data anggota.')
      : _table(
          ['No', 'Nama', 'NIM', 'Peran'],
          [
            for (var i = 0; i < team.length; i++) ['${i + 1}', _name(team[i]), _nim(team[i]), team[i]['peran'] as String? ?? ''],
            for (final a in advisors) ['', _name(a), _nim(a), 'Dosen pembimbing'],
          ],
          widths: const {0: pw.FixedColumnWidth(26), 2: pw.FixedColumnWidth(90), 3: pw.FixedColumnWidth(110)},
        );

  pw.Widget _stageTable({bool outcome = true}) => stages.isEmpty
      ? _empty('Belum ada tahapan.')
      : _table(
          ['No', 'Tahap', 'Waktu', if (outcome) 'Hasil'],
          [
            for (var i = 0; i < stages.length; i++)
              [
                '${i + 1}',
                stages[i]['title'] as String? ?? '',
                _period(parseTime(stages[i]['starts_at']), parseTime(stages[i]['due_at'])),
                if (outcome) _outcome(stages[i]['outcome']),
              ],
          ],
          widths: {0: const pw.FixedColumnWidth(26), 2: const pw.FixedColumnWidth(150), if (outcome) 3: const pw.FixedColumnWidth(70)},
        );

  pw.Widget _budgetTable() {
    if (budget.isEmpty) return _empty('Rincian anggaran belum diisi.');
    return _table(
      ['No', 'Uraian', 'Jumlah', 'Harga satuan', 'Subtotal'],
      [
        for (var i = 0; i < budget.length; i++)
          [
            '${i + 1}',
            budget[i].item,
            '${budget[i].qty}${budget[i].unit.isEmpty ? '' : ' ${budget[i].unit}'}',
            formatRupiah(budget[i].price),
            formatRupiah(budget[i].subtotal),
          ],
        ['', 'Total', '', '', formatRupiah(budgetTotal(budget))],
      ],
      widths: const {0: pw.FixedColumnWidth(26), 2: pw.FixedColumnWidth(70), 3: pw.FixedColumnWidth(85), 4: pw.FixedColumnWidth(85)},
      right: const {3, 4},
    );
  }

  List<pw.Widget> _criteria() {
    final rows = decodeCriteria(card['criteria_table'] as String?);
    if (rows.isEmpty) return const [];
    return [
      pw.SizedBox(height: 6),
      pw.Text('Kriteria penilaian', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _table(['Kriteria', 'Bobot', 'Catatan'], [for (final r in rows) [r.name, formatWeight(r.weight), r.note]],
          widths: const {1: pw.FixedColumnWidth(50)}),
    ];
  }

  List<pw.Widget> _prizes() {
    final rows = decodePrizes(card['prizes_table'] as String?);
    if (rows.isEmpty) return const [];
    return [
      pw.SizedBox(height: 6),
      pw.Text('Hadiah', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _table(['Peringkat', 'Hadiah'], [for (final r in rows) [r.rank, r.prize]], widths: const {0: pw.FixedColumnWidth(110)}),
    ];
  }

  pw.Widget _signature(String role, String name, {String? id}) => pw.Column(children: [
        pw.Text(role, style: const pw.TextStyle(fontSize: 11)),
        pw.SizedBox(height: 56),
        pw.Text(name, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
        pw.Text(id == null || id.isEmpty ? 'NIM/NIP. ....................' : 'NIM/NIP. $id', style: const pw.TextStyle(fontSize: 10)),
      ]);

  String get _placeDate => '${meta.kota.trim().isEmpty ? '....................' : meta.kota.trim()}, ${_longDate(DateTime.now())}';

  // -- Dokumen ---------------------------------------------------------------

  pw.Widget cover() {
    final logo = _logo(card);
    final (first, last) = span;
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
      pw.SizedBox(height: 40),
      pw.Text('PROPOSAL', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.Text('PERMOHONAN BANTUAN DANA', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.SizedBox(height: 14),
      pw.Text('Keikutsertaan dalam', style: const pw.TextStyle(fontSize: 12, color: _muted)),
      pw.Text(lomba, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _accent)),
      if ((penyelenggara ?? '').isNotEmpty)
        pw.Text('Diselenggarakan oleh $penyelenggara', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 12)),
      if (last != null) pw.Text(_period(first, last), style: const pw.TextStyle(fontSize: 11, color: _muted)),
      pw.Spacer(),
      if (logo != null) pw.Image(pw.MemoryImage(logo), width: 120, height: 120, fit: pw.BoxFit.contain),
      pw.Spacer(),
      pw.Text('Disusun oleh', style: const pw.TextStyle(fontSize: 11, color: _muted)),
      pw.Text('Tim $tim', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      for (final p in team) pw.Text('${_name(p)}${_nim(p).isEmpty ? '' : ' (${_nim(p)})'}', style: const pw.TextStyle(fontSize: 11)),
      pw.SizedBox(height: 30),
      if (meta.kampus.trim().isNotEmpty)
        pw.Text(meta.kampus.trim().toUpperCase(), textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.Text('${DateTime.now().year}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    ]);
  }

  pw.Widget approval({required bool proposal}) {
    final head = leader;
    final advisor = advisors.isEmpty ? null : advisors.first;
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      pw.Center(child: pw.Text('LEMBAR PENGESAHAN', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold))),
      pw.SizedBox(height: 18),
      _kv([
        ('Nama kegiatan', proposal ? 'Keikutsertaan dalam $lomba' : 'Laporan keikutsertaan dalam $lomba'),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Nama tim', tim),
        ('Ketua tim', head == null ? '' : '${_name(head)}${_nim(head).isEmpty ? '' : ' (${_nim(head)})'}'),
        ('Jumlah anggota', '${team.length} orang'),
        ('Dosen pembimbing', advisor == null ? '' : _name(advisor)),
        if (!proposal) ('Hasil', _resultText(card)),
        if (budget.isNotEmpty) (proposal ? 'Dana yang diajukan' : 'Total dana', formatRupiah(budgetTotal(budget))),
      ]),
      pw.SizedBox(height: 30),
      pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(_placeDate, style: const pw.TextStyle(fontSize: 11))),
      pw.SizedBox(height: 8),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround, children: [
        _signature('Ketua Tim', head == null ? '....................' : _name(head), id: head == null ? null : _nim(head)),
        _signature('Dosen Pembimbing', advisor == null ? '....................' : _name(advisor), id: advisor == null ? null : _nim(advisor)),
      ]),
      pw.SizedBox(height: 26),
      pw.Center(child: pw.Text('Mengetahui,', style: const pw.TextStyle(fontSize: 11))),
      pw.Center(
        child: _signature(meta.kepada.trim().isEmpty ? 'Pimpinan bidang kemahasiswaan' : meta.kepada.trim(), '....................'),
      ),
    ]);
  }

  List<pw.Widget> proposal() {
    final (first, last) = span;
    final requirements = _list('requirements');
    return [
      _title('BAB I PENDAHULUAN'),
      _title('A. Latar belakang', size: 12),
      for (final para in proposalBackground(
        lomba: lomba,
        jenis: jenis,
        penyelenggara: penyelenggara,
        tingkat: tingkat,
        tim: tim,
        kampus: meta.kampus,
        ide: card['main_idea'] as String?,
      ).split('\n\n'))
        _p(para),
      _title('B. Tujuan', size: 12),
      for (final g in proposalGoals(lomba: lomba, target: card['target'] as String?)) _bullet(g),
      _title('BAB II DESKRIPSI KEGIATAN'),
      _kv([
        ('Nama kegiatan', lomba),
        ('Jenis', jenis),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Waktu', _period(first, last)),
        ('Tempat', meta.lokasi),
        ('Tema/ide', card['main_idea'] as String? ?? ''),
        ('Guidebook', card['guidebook_url'] as String? ?? ''),
      ]),
      pw.SizedBox(height: 8),
      pw.Text('Tahapan kegiatan', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _stageTable(outcome: false),
      if (requirements.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Text('Persyaratan peserta', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        for (final r in requirements) _bullet(r['title'] as String? ?? ''),
      ],
      ..._criteria(),
      ..._prizes(),
      _title('BAB III SUSUNAN TIM'),
      _teamTable(),
      _title('BAB IV RENCANA ANGGARAN BIAYA'),
      _budgetTable(),
      if (budget.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6),
          child: pw.Text('Dana yang diajukan: ${formatRupiah(budgetTotal(budget))}',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
      _title('BAB V PENUTUP'),
      _p(proposalClosing(tim: tim)),
    ];
  }

  List<pw.Widget> report() {
    final logo = _logo(card);
    final (first, last) = span;
    final categories = _list('categories');
    final decisions = _list('decisions');
    final files = _list('files');
    final totalTasks = categories.fold<int>(0, (sum, c) => sum + _asInt(c['total']));
    final doneTasks = categories.fold<int>(0, (sum, c) => sum + _asInt(c['done']));
    final links = files.where((f) => (f['url'] as String? ?? '').isNotEmpty).toList();
    final photos = files.where((f) => (f['mime_type'] as String? ?? '').startsWith('image/')).length;
    return [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        if (logo != null) ...[
          pw.Image(pw.MemoryImage(logo), width: 48, height: 48, fit: pw.BoxFit.contain),
          pw.SizedBox(width: 12),
        ],
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('LAPORAN KEIKUTSERTAAN LOMBA', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.Text(lomba, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _accent)),
            pw.Text('Tim $tim${meta.kampus.trim().isEmpty ? '' : ' · ${meta.kampus.trim()}'}',
                style: const pw.TextStyle(fontSize: 10, color: _muted)),
          ]),
        ),
      ]),
      pw.Divider(color: PdfColors.grey400),
      _title('1. Identitas kegiatan', size: 12),
      _kv([
        ('Nama kegiatan', lomba),
        ('Jenis', jenis),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Waktu pelaksanaan', _period(first, last)),
        ('Tempat', meta.lokasi),
        ('Tema/ide', card['main_idea'] as String? ?? ''),
        ('Capaian', _resultText(card)),
      ]),
      _title('2. Susunan tim', size: 12),
      _teamTable(),
      _title('3. Kronologi tahapan', size: 12),
      _stageTable(),
      _title('4. Ringkasan pengerjaan', size: 12),
      _p('Tim menyelesaikan $doneTasks dari $totalTasks tugas, mencatat ${decisions.length} keputusan, '
          'dan mengumpulkan ${files.length} berkas${photos > 0 ? ' (termasuk $photos foto dokumentasi)' : ''}.'),
      if (categories.isNotEmpty)
        _table(['Bagian pekerjaan', 'Selesai'], [for (final c in categories) [c['name'] as String? ?? '', '${_asInt(c['done'])}/${_asInt(c['total'])}']],
            widths: const {1: pw.FixedColumnWidth(70)}, right: const {1}),
      if (decisions.isNotEmpty) ...[
        _title('5. Keputusan penting', size: 12),
        for (final d in decisions)
          _bullet('${formatDate(parseTime(d['created_at']))}: ${(d['body'] as String? ?? '').replaceAll('\n', ' ')}'),
      ],
      if (budget.isNotEmpty) ...[
        _title('${decisions.isEmpty ? 5 : 6}. Rincian dana', size: 12),
        _budgetTable(),
      ],
      if (links.isNotEmpty) ...[
        _title('Lampiran: berkas dan dokumentasi', size: 12),
        for (final f in links.take(40)) _bullet('${f['title'] ?? 'Berkas'}: ${f['url']}'),
      ],
      pw.SizedBox(height: 12),
      pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(color: _soft, borderRadius: pw.BorderRadius.circular(6)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Ringkasan untuk SKPI', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          _kv([
            ('Nama kegiatan', lomba),
            ('Penyelenggara', penyelenggara ?? ''),
            ('Tingkat', tingkat ?? ''),
            ('Capaian', _resultText(card)),
            ('Tanggal', last == null ? '' : _longDate(last)),
          ]),
        ]),
      ),
    ];
  }

  static int _asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);
}
```

### `lib/services/phone_calendar.dart`
```dart
import 'dart:io';

import 'package:flutter/services.dart';

/// Menulis tahap dan tugas langsung ke kalender HP (Android, butuh izin
/// kalender yang diminta saat dipakai). Acara yang sama diperbarui, tidak dobel.

const _channel = MethodChannel('hihu/kalender');

bool get canUsePhoneCalendar => Platform.isAndroid;

class PhoneCalendar {
  const PhoneCalendar({required this.id, required this.name, this.account, required this.color, required this.primary});

  final int id;
  final String name;
  final String? account;
  final int color;
  final bool primary;
}

class CalendarEvent {
  const CalendarEvent({
    required this.key,
    required this.title,
    required this.start,
    required this.end,
    this.description = '',
    this.allDay = false,
    this.reminderMinutes,
  });

  /// Kunci tetap per item (mis. "tahap:<id>") supaya menambah ulang memperbarui acara.
  final String key;
  final String title;
  final String description;
  final DateTime start;

  /// Untuk acara seharian: hari terakhir (inklusif).
  final DateTime end;
  final bool allDay;
  final int? reminderMinutes;

  Map<String, Object?> toMap() {
    final int startMs;
    final int endMs;
    if (allDay) {
      // Acara seharian: tengah malam UTC, akhir = hari sesudahnya.
      startMs = DateTime.utc(start.year, start.month, start.day).millisecondsSinceEpoch;
      endMs = DateTime.utc(end.year, end.month, end.day + 1).millisecondsSinceEpoch;
    } else {
      startMs = start.millisecondsSinceEpoch;
      endMs = (end.isAfter(start) ? end : start.add(const Duration(minutes: 30))).millisecondsSinceEpoch;
    }
    return {
      'kunci': key,
      'judul': title,
      'deskripsi': description,
      'mulai': startMs,
      'selesai': endMs,
      'seharian': allDay,
      'pengingat': reminderMinutes,
    };
  }
}

/// Acara untuk satu tahap/tugas: periode → seharian dari mulai sampai deadline;
/// deadline 23:59 → seharian di hari itu; deadline berjam → 30 menit sebelum jamnya.
CalendarEvent calendarEventFor({
  required String key,
  required String title,
  required String lomba,
  required DateTime due,
  DateTime? start,
  int? reminderMinutes,
}) {
  final multiDay = start != null &&
      DateTime(start.year, start.month, start.day).isBefore(DateTime(due.year, due.month, due.day));
  final description = '$lomba · dari Hihu Lomba';
  if (multiDay) {
    return CalendarEvent(key: key, title: title, description: description, start: start, end: due, allDay: true,
        reminderMinutes: reminderMinutes);
  }
  if (due.hour == 23 && due.minute == 59) {
    return CalendarEvent(key: key, title: title, description: description, start: due, end: due, allDay: true,
        reminderMinutes: reminderMinutes);
  }
  return CalendarEvent(
    key: key,
    title: title,
    description: description,
    start: due.subtract(const Duration(minutes: 30)),
    end: due,
    reminderMinutes: reminderMinutes,
  );
}

/// Meminta izin kalender jika belum ada. False = ditolak.
Future<bool> requestCalendarPermission() async => await _channel.invokeMethod<bool>('izin') ?? false;

Future<List<PhoneCalendar>> phoneCalendars() async {
  final list = await _channel.invokeListMethod<Map<Object?, Object?>>('daftar') ?? const [];
  return [
    for (final m in list)
      PhoneCalendar(
        id: (m['id'] as num).toInt(),
        name: m['nama'] as String? ?? 'Kalender',
        account: m['akun'] as String?,
        color: (m['warna'] as num?)?.toInt() ?? 0xFF3760F9,
        primary: m['utama'] == true,
      ),
  ];
}

/// Mengembalikan (ditambah, diperbarui).
Future<(int, int)> addToPhoneCalendar(int calendarId, List<CalendarEvent> events) async {
  final result = await _channel.invokeMapMethod<String, Object?>('tambah', {
    'kalender': calendarId,
    'acara': [for (final e in events) e.toMap()],
  });
  return (((result?['ditambah'] as num?) ?? 0).toInt(), ((result?['diperbarui'] as num?) ?? 0).toInt());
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
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM files) AS f,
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

    // Awal periode tahap: "Pendaftaran dibuka hari ini".
    final starts = await db.getAll('''
      SELECT s.title, s.starts_at, s.card_id, c.title AS card_title
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE s.outcome IS NULL AND s.starts_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
    ''');
    for (final s in starts) {
      final start = parseTime(s['starts_at']);
      if (start == null) continue;
      final when = DateTime(start.year, start.month, start.day, hour);
      if (when.isAfter(now.add(const Duration(minutes: 1)))) {
        items.add(_Item(when, 'Mulai hari ini: ${s['title'] ?? 'Tahap'}', s['card_title'] as String? ?? 'Lomba',
            s['card_id'] as String));
      }
    }

    // Cek kesiapan H-3: persyaratan yang belum ada berkasnya, ke PJ-nya
    // (yang belum ada PJ ke ketua tim).
    for (final r in await readinessRepo.mine()) {
      final deadline = r.deadline;
      if (deadline == null || deadline.isBefore(now)) continue;
      final h3 = DateTime(deadline.year, deadline.month, deadline.day - 3, hour);
      final when = h3.isAfter(now.add(const Duration(minutes: 1))) ? h3 : null;
      if (when == null) continue;
      final who = r.assigneeId == null ? ' (belum ada PJ)' : '';
      items.add(_Item(when, 'Cek kesiapan: ${r.title}$who',
          'Belum ada berkasnya, deadline 3 hari lagi · ${r.cardTitle}', r.cardId));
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

### `lib/ui/bulk_actions.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../services/links.dart';
import 'flows.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'mascot.dart';
import 'selection.dart';
import 'theme.dart';
import 'widgets.dart';

/// Aksi mode pilih (tahan lama) untuk lomba, tim, dan anggota.

typedef Rec = Map<String, dynamic>;

bool _truthy(Object? v) => v == true || v == 1;

/// Menjalankan [action] untuk tiap item; berhenti di error pertama.
Future<bool> _each(BuildContext context, List<Rec> items, Future<void> Function(Rec item) action, {String? success}) =>
    runAction(context, () async {
      for (final item in items) {
        await action(item);
      }
    }, success: success);

String _count(List<Rec> items, String noun) => items.length == 1 ? '"${items.first['title'] ?? items.first['name']}"' : '${items.length} $noun';

// ---------------------------------------------------------------------------
// Lomba
// ---------------------------------------------------------------------------

List<BulkAction<Rec>> lombaActions() {
  bool writable(List<Rec> items) => items.every((c) => c['my_role'] != 'pembimbing');
  bool allArchived(List<Rec> items) => items.every((c) => c['archived_at'] != null);
  bool allPinned(List<Rec> items) => items.every((c) => _truthy(c['pinned']));

  return [
    BulkAction(
      label: 'Sematkan di Hari ini',
      icon: Icons.push_pin_rounded,
      tone: Tone.lime,
      when: (items) => !allPinned(items),
      run: (context, items) => _each(context, items, (c) => cardRepo.setPinned(c['id'] as String, c['team_id'] as String, true),
          success: 'Disematkan di Hari ini'),
    ),
    BulkAction(
      label: 'Lepas sematan',
      icon: Icons.push_pin_outlined,
      when: allPinned,
      run: (context, items) => _each(context, items, (c) => cardRepo.setPinned(c['id'] as String, c['team_id'] as String, false)),
    ),
    BulkAction(
      label: 'Arsipkan',
      icon: Icons.archive_rounded,
      when: (items) => writable(items) && items.every((c) => c['archived_at'] == null),
      run: (context, items) async {
        final ok = await _each(context, items, (c) => cardRepo.setArchived(c['id'] as String, true));
        if (ok && context.mounted) {
          showMessage(context, '${_count(items, 'lomba')} diarsipkan', actionLabel: 'Batal', onAction: () async {
            for (final c in items) {
              await cardRepo.setArchived(c['id'] as String, false);
            }
          });
        }
        return ok;
      },
    ),
    BulkAction(
      label: 'Keluarkan dari arsip',
      icon: Icons.unarchive_rounded,
      when: (items) => writable(items) && allArchived(items),
      run: (context, items) =>
          _each(context, items, (c) => cardRepo.setArchived(c['id'] as String, false), success: 'Kembali ke daftar aktif'),
    ),
    BulkAction(
      label: 'Pindahkan ke sampah',
      icon: Icons.delete_outline_rounded,
      danger: true,
      when: (items) => items.every((c) => _truthy(c['i_lead'])),
      run: (context, items) async {
        final ok = await confirmDialog(
          context,
          title: 'Pindahkan ${_count(items, 'lomba')} ke sampah?',
          message: 'Bisa dipulihkan dari Tempat sampah di halaman tim selama 30 hari.',
          confirm: 'Pindahkan',
          pose: Pose.panik,
          who: Cast.koko,
        );
        if (!ok || !context.mounted) return false;
        final done = await _each(context, items, (c) => cardRepo.moveToTrash(c['id'] as String));
        if (done && context.mounted) {
          showMessage(context, '${_count(items, 'lomba')} di tempat sampah', actionLabel: 'Batal', onAction: () async {
            for (final c in items) {
              await cardRepo.restoreFromTrash(c['id'] as String);
            }
          });
        }
        return done;
      },
    ),
    BulkAction(
      label: 'Ubah status',
      icon: Icons.flag_rounded,
      tone: Tone.blue,
      when: (items) => writable(items) && items.every((c) => c['archived_at'] == null),
      run: (context, items) async {
        final status = await showOptionsSheet<String>(
          context,
          title: 'Status ${_count(items, 'lomba')}',
          message: 'Untuk menandai selesai beserta hasilnya, buka lombanya.',
          options: const [
            SheetOption('diincar', 'Diincar', Icons.visibility_rounded, tone: Tone.lavender),
            SheetOption('persiapan', 'Persiapan', Icons.construction_rounded, tone: Tone.blue),
            SheetOption('berjalan', 'Berjalan', Icons.directions_run_rounded, tone: Tone.lime),
          ],
        );
        if (status == null || !context.mounted) return false;
        return _each(context, items, (c) => cardRepo.setStatus(c['id'] as String, status),
            success: 'Status diubah ke ${cardStatusLabels[status] ?? status}');
      },
    ),
    BulkAction(
      label: 'Buka',
      icon: Icons.open_in_new_rounded,
      single: true,
      run: (context, items) async {
        await openCard(context, items.first['id'] as String);
        return true;
      },
    ),
    BulkAction(
      label: 'Bagikan ringkasan ke WA',
      icon: Icons.send_rounded,
      single: true,
      run: (context, items) async {
        await shareLombaSummary(context, items.first['id'] as String);
        return true;
      },
    ),
    BulkAction(
      label: 'Duplikat untuk tahun depan',
      icon: Icons.copy_all_rounded,
      single: true,
      when: (items) => items.first['my_role'] == 'anggota',
      run: (context, items) async {
        final id = await duplicateLombaFlow(context, cardId: items.first['id'] as String, title: items.first['title'] as String? ?? 'Lomba');
        if (id != null && context.mounted) await openCard(context, id);
        return true;
      },
    ),
  ];
}

// ---------------------------------------------------------------------------
// Tim
// ---------------------------------------------------------------------------

List<BulkAction<Rec>> teamActions() {
  bool leader(List<Rec> items) => items.every((t) => t['role'] == 'ketua');
  return [
    BulkAction(
      label: 'Ganti nama tim',
      icon: Icons.edit_rounded,
      single: true,
      when: leader,
      run: (context, items) async {
        final t = items.first;
        final name = await askText(context, title: 'Ganti nama tim', initial: t['name'] as String?, confirm: 'Simpan');
        if (name == null || !context.mounted) return false;
        return runAction(context, () => teamRepo.rename(t['id'] as String, name), success: 'Nama tim diganti');
      },
    ),
    BulkAction(
      label: 'Ganti logo',
      icon: Icons.image_rounded,
      single: true,
      when: leader,
      run: (context, items) async {
        final t = items.first;
        await logoFlow(context, hasLogo: t['logo_data'] != null, save: (data) => lombaExtras.setTeamLogo(t['id'] as String, data));
        return true;
      },
    ),
    BulkAction(
      label: 'Bubarkan tim',
      icon: Icons.delete_forever_rounded,
      danger: true,
      single: true,
      when: leader,
      run: (context, items) async {
        await disbandTeamFlow(context, teamId: items.first['id'] as String, name: items.first['name'] as String? ?? '');
        return true;
      },
    ),
    BulkAction(
      label: 'Kirim undangan lewat WA',
      icon: Icons.send_rounded,
      single: true,
      run: (context, items) async {
        final t = items.first;
        final ok = await shareToWhatsApp(inviteMessage(what: 'tim ${t['name']}', codeOrToken: t['join_code'] as String? ?? ''));
        if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
        return true;
      },
    ),
    BulkAction(
      label: 'Salin kode tim',
      icon: Icons.content_copy_rounded,
      single: true,
      run: (context, items) async {
        await Clipboard.setData(ClipboardData(text: items.first['join_code'] as String? ?? ''));
        if (context.mounted) showMessage(context, 'Kode tim disalin');
        return true;
      },
    ),
    BulkAction(
      label: 'Keluar dari tim',
      icon: Icons.logout_rounded,
      danger: true,
      run: (context, items) async {
        final ok = await confirmDialog(
          context,
          title: 'Keluar dari ${_count(items, 'tim')}?',
          message: 'Kamu tidak bisa melihat lomba tim itu lagi sampai bergabung kembali.',
          confirm: 'Keluar',
          pose: Pose.panik,
          who: Cast.semi,
        );
        if (!ok || !context.mounted) return false;
        return _each(context, items, (t) => teamRepo.leaveTeam(t['id'] as String), success: 'Kamu sudah keluar');
      },
    ),
  ];
}

/// Membubarkan tim: dua lapis konfirmasi, yang kedua mengetik nama tim.
/// Mengembalikan true jika tim benar-benar dibubarkan.
Future<bool> disbandTeamFlow(BuildContext context, {required String teamId, required String name}) async {
  final sure = await confirmDialog(
    context,
    title: 'Bubarkan tim "$name"?',
    message: 'Semua lomba, tugas, catatan, polling, folder, dan berkas tim ini terhapus permanen untuk semua anggota. '
        'Tidak bisa dibatalkan. Kalau hanya ingin berhenti, pilih "Keluar dari tim".',
    confirm: 'Lanjut',
    pose: Pose.panik,
    who: Cast.semi,
  );
  if (!sure || !context.mounted) return false;
  final typed = await askText(
    context,
    title: 'Ketik nama tim',
    message: 'Ketik "$name" untuk membubarkan tim. Butuh internet.',
    hint: name,
    confirm: 'Bubarkan permanen',
    capitalization: TextCapitalization.none,
  );
  if (typed == null || !context.mounted) return false;
  if (typed.trim().toLowerCase() != name.trim().toLowerCase()) {
    showMessage(context, 'Nama tim tidak cocok. Tim tidak dibubarkan.');
    return false;
  }
  final ok = await runAction(context, () => teamRepo.disband(teamId, typed));
  if (ok && context.mounted) {
    HapticFeedback.heavyImpact();
    showMessage(context, 'Tim "$name" dibubarkan');
  }
  return ok;
}

// ---------------------------------------------------------------------------
// Anggota tim (untuk ketua)
// ---------------------------------------------------------------------------

List<BulkAction<Rec>> memberActions(String teamId) => [
      BulkAction(
        label: 'Jadikan ketua',
        icon: Icons.star_rounded,
        tone: Tone.lime,
        single: true,
        when: (items) => items.first['role'] != 'ketua',
        run: (context, items) => runAction(
          context,
          () => teamRepo.setMemberRole(teamId, items.first['user_id'] as String, 'ketua'),
          success: '${items.first['display_name'] ?? 'Anggota'} sekarang ketua',
        ),
      ),
      BulkAction(
        label: 'Jadikan anggota biasa',
        icon: Icons.star_border_rounded,
        single: true,
        when: (items) => items.first['role'] == 'ketua',
        run: (context, items) => runAction(context, () => teamRepo.setMemberRole(teamId, items.first['user_id'] as String, 'anggota')),
      ),
      BulkAction(
        label: 'Keluarkan dari tim',
        icon: Icons.person_remove_rounded,
        danger: true,
        run: (context, items) async {
          final who = items.length == 1 ? (items.first['display_name'] as String? ?? 'anggota') : '${items.length} anggota';
          final ok = await confirmDialog(
            context,
            title: 'Keluarkan $who?',
            message: 'Tugasnya yang belum selesai menjadi belum ditugaskan. Catatannya tetap tersimpan.',
            confirm: 'Keluarkan',
          );
          if (!ok || !context.mounted) return false;
          return _each(context, items, (m) => teamRepo.removeMember(teamId, m['user_id'] as String));
        },
      ),
    ];
```

### `lib/ui/calendar_picker.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../services/phone_calendar.dart';
import 'kit.dart';
import 'theme.dart';

/// Tambah tahap dan tugas ke kalender HP: pilih beberapa atau semua sekaligus.
/// [cardId] null = semua lomba aktif (tahap) ditambah tugasku.
Future<void> addToPhoneCalendarFlow(BuildContext context, {String? cardId}) async {
  if (!canUsePhoneCalendar) {
    showMessage(context, 'Tambah ke kalender HP hanya tersedia di Android.');
    return;
  }
  final rows = await timelineRepo.watch(cardId: cardId).first;
  if (!context.mounted) return;
  final from = DateTime.now().subtract(const Duration(days: 1));
  final items = rows.where((r) {
    final due = parseTime(r['due_at']);
    return due != null && due.isAfter(from) && r['done_at'] == null && r['outcome'] == null;
  }).toList();
  if (items.isEmpty) {
    showMessage(context, 'Belum ada jadwal bertanggal yang akan datang.');
    return;
  }
  await showHihuSheet<void>(context, builder: (_) => _CalendarSheet(items: items, showLomba: cardId == null));
}

const _settingCalendar = 'kalender_hp';

class _CalendarSheet extends StatefulWidget {
  const _CalendarSheet({required this.items, required this.showLomba});

  final List<Map<String, dynamic>> items;
  final bool showLomba;

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  // Bawaan: semua tahap dan tugasku.
  late final Set<String> _picked = {
    for (final r in widget.items)
      if (r['type'] == 'tahap' || r['assignee_id'] == currentUserId) _key(r),
  };
  int? _reminder = 24 * 60;
  bool _busy = false;

  String _key(Map<String, dynamic> r) => '${r['type']}:${r['id']}';

  Future<PhoneCalendar?> _pickCalendar() async {
    final calendars = await phoneCalendars();
    if (!mounted) return null;
    if (calendars.isEmpty) {
      showMessage(context, 'Tidak ada kalender yang bisa diisi. Tambahkan akun Google di Pengaturan HP.');
      return null;
    }
    final saved = int.tryParse(await accountRepo.getSetting(_settingCalendar) ?? '');
    final known = calendars.where((c) => c.id == saved).firstOrNull;
    if (known != null) return known;
    if (calendars.length == 1) return calendars.first;
    calendars.sort((a, b) => (b.primary ? 1 : 0) - (a.primary ? 1 : 0));
    if (!mounted) return null;
    final id = await showOptionsSheet<int>(
      context,
      title: 'Simpan ke kalender mana?',
      options: [
        for (final c in calendars)
          SheetOption(c.id, c.name, Icons.event_rounded, subtitle: c.account, tone: c.primary ? Tone.blue : Tone.neutral),
      ],
    );
    if (id == null) return null;
    await accountRepo.setSetting(_settingCalendar, '$id');
    return calendars.firstWhere((c) => c.id == id);
  }

  Future<void> _add() async {
    final chosen = widget.items.where((r) => _picked.contains(_key(r))).toList();
    if (chosen.isEmpty) return;
    setState(() => _busy = true);
    try {
      final allowed = await requestCalendarPermission();
      if (!mounted) return;
      if (!allowed) {
        showMessage(context, 'Izin kalender ditolak. Bisa diizinkan lagi di Pengaturan HP > Aplikasi > Hihu Lomba.');
        return;
      }
      final calendar = await _pickCalendar();
      if (calendar == null || !mounted) return;
      final events = [
        for (final r in chosen)
          calendarEventFor(
            key: _key(r),
            title: r['type'] == 'tahap' ? '${r['title']} · ${r['card_title']}' : 'Tugas: ${r['title']}',
            lomba: r['card_title'] as String? ?? 'Lomba',
            start: parseTime(r['starts_at']),
            due: parseTime(r['due_at'])!,
            reminderMinutes: _reminder,
          ),
      ];
      final (added, updated) = await addToPhoneCalendar(calendar.id, events);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.pop(context);
      final parts = [if (added > 0) '$added ditambahkan', if (updated > 0) '$updated diperbarui'];
      showMessage(context, 'Kalender ${calendar.name}: ${parts.isEmpty ? 'tidak ada yang berubah' : parts.join(', ')}');
    } on PlatformException catch (e) {
      if (mounted) showMessage(context, e.message ?? 'Gagal menulis ke kalender');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final all = _picked.length == widget.items.length;
    return SheetBody(
      title: 'Tambah ke kalender HP',
      message: 'Pilih jadwalnya. Menambah ulang hanya memperbarui acara yang sama, tidak dobel.',
      children: [
        Row(children: [
          Expanded(child: Text('${_picked.length} dari ${widget.items.length} dipilih', style: context.tt.labelLarge)),
          TextButton(
            onPressed: () => setState(() {
              if (all) {
                _picked.clear();
              } else {
                _picked.addAll(widget.items.map(_key));
              }
            }),
            child: Text(all ? 'Kosongkan' : 'Pilih semua'),
          ),
        ]),
        for (final r in widget.items)
          Builder(builder: (context) {
            final key = _key(r);
            final stage = r['type'] == 'tahap';
            final due = parseTime(r['due_at'])!;
            final start = parseTime(r['starts_at']);
            return Pressable(
              onTap: () => setState(() {
                if (!_picked.remove(key)) _picked.add(key);
              }),
              semanticLabel: r['title'] as String?,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(
                    _picked.contains(key) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                    color: _picked.contains(key) ? hc.tone(Tone.blue).strong : hc.ink3,
                  ),
                  const SizedBox(width: 10),
                  IconTile(stage ? Icons.flag_rounded : Icons.task_alt_rounded, tone: stage ? Tone.blue : Tone.lime, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                      Text(
                        [
                          if (widget.showLomba || !stage) r['card_title'] as String? ?? '',
                          stage && start != null ? formatPeriod(start, due) : formatDate(due, withTime: due.hour != 23),
                          if (!stage && r['assignee_name'] != null)
                            r['assignee_id'] == currentUserId ? 'kamu' : r['assignee_name'] as String,
                        ].where((x) => x.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                      ),
                    ]),
                  ),
                ]),
              ),
            );
          }),
        const SizedBox(height: 12),
        Text('Pengingat di kalender', style: context.tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (label, minutes) in const [('Tanpa', null), ('1 jam sebelum', 60), ('1 hari sebelum', 1440)])
            ChoicePill(label: label, selected: _reminder == minutes, onTap: () => setState(() => _reminder = minutes)),
        ]),
        const SizedBox(height: 16),
        PillButton(
          label: _picked.isEmpty ? 'Pilih jadwal dulu' : 'Tambah ${_picked.length} ke kalender',
          icon: Icons.event_available_rounded,
          kind: PillKind.primary,
          expand: true,
          busy: _busy,
          onPressed: _busy || _picked.isEmpty ? null : _add,
        ),
      ],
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
import '../domain/schedule.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import '../services/device_actions.dart';
import '../services/links.dart';
import 'calendar_picker.dart';
import 'export_pdf.dart';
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
        const SheetOption('calendar', 'Tambah ke kalender HP', Icons.event_available_rounded,
            subtitle: 'Pilih tahap dan tugas, atau semuanya', tone: Tone.blue),
        if (role != null)
          const SheetOption('pdf', 'Ekspor PDF', Icons.picture_as_pdf_rounded,
              subtitle: 'Laporan LPJ/SKPI atau proposal bantuan dana', tone: Tone.coral),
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
            final progress = computeProgress(stages: stages, tasks: tasks);
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 40),
              children: [
                Appear(
                  index: 0,
                  child: _ProgressHero(card: card, progress: progress, tasks: tasks, readOnly: readOnly),
                ),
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
                    Tag('${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}',
                        tone: outcome == null ? dueTone(due) : Tone.neutral)
                  else if (!readOnly)
                    const Tag('Atur tanggal', tone: Tone.blue, icon: Icons.event_rounded)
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
  const _TasksTab({required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  _TaskFilter _filter = _TaskFilter.semua;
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
                SheetOption(m['user_id'] as String, _personLabel(m), Icons.person_rounded,
                    subtitle: _loadLabel(m), tone: toneFor(m['display_name'] as String?)),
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
                subtitle: _loadLabel(m),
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
              _tasks = tasks;
              _selection.sync({for (final t in tasks) t['id'] as String: t});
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
      onLeft: widget.readOnly || done ? null : () => _postpone(t),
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

  /// Geser kiri: tunda ke besok (atau +1 hari), bisa dibatalkan.
  Future<void> _postpone(Map<String, dynamic> t) async {
    final id = t['id'] as String;
    final old = parseTime(t['due_at']);
    final next = postponeDue(old);
    final ok = await runAction(context, () => taskRepo.setDue(id, next));
    if (ok && mounted) {
      showMessage(context, 'Ditunda ke ${formatDate(next, withTime: next.hour != 23)}',
          actionLabel: 'Batal', onAction: () => taskRepo.setDue(id, old));
    }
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
              count: asInt(m['open_tasks']),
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

/// Beban kerja untuk pemilih penanggung jawab: "3 tugas aktif".
String _loadLabel(Map<String, dynamic> person) {
  final n = asInt(person['open_tasks']);
  return n == 0 ? 'Belum pegang tugas aktif' : '$n tugas aktif';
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

### `lib/ui/export_pdf.dart`
```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/report.dart';
import '../services/pdf_export.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Ekspor PDF lomba: laporan keikutsertaan (LPJ/SKPI) atau proposal
/// permohonan bantuan dana. Isian tambahan (tingkat, kampus, NIM, RAB)
/// disimpan di lomba supaya tidak perlu diketik ulang.
Future<void> openExportPdf(BuildContext context, {required String cardId, required bool canSave}) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ExportPdfScreen(cardId: cardId, canSave: canSave)));

class ExportPdfScreen extends StatefulWidget {
  const ExportPdfScreen({super.key, required this.cardId, required this.canSave});

  final String cardId;

  /// Isian disimpan ke lomba (anggota/tamu, lomba belum diarsipkan).
  final bool canSave;

  @override
  State<ExportPdfScreen> createState() => _ExportPdfScreenState();
}

class _ExportPdfScreenState extends State<ExportPdfScreen> {
  Map<String, dynamic>? _data;
  PdfKind _kind = PdfKind.laporan;
  ReportMeta _meta = const ReportMeta();
  List<BudgetRow> _budget = [];
  bool _busy = false;
  final _kampus = TextEditingController();
  final _kota = TextEditingController();
  final _kepada = TextEditingController();
  final _lokasi = TextEditingController();
  final Map<String, TextEditingController> _nim = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_kampus, _kota, _kepada, _lokasi, ..._nim.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final data = await reportRepo.gather(widget.cardId);
    if (!mounted) return;
    final card = data['card'] as Map<String, dynamic>;
    final meta = ReportMeta.decode(card['report_meta'] as String?);
    final people = [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    setState(() {
      _data = data;
      _meta = meta;
      _budget = decodeBudget(card['budget_table'] as String?);
      if (card['status'] == 'diincar' || card['status'] == 'persiapan') _kind = PdfKind.proposal;
      _kampus.text = meta.kampus;
      _kota.text = meta.kota;
      _kepada.text = meta.kepada;
      _lokasi.text = meta.lokasi;
      for (final p in people) {
        final id = p['id'] as String?;
        if (id != null) _nim[id] = TextEditingController(text: meta.nim[id] ?? '');
      }
    });
  }

  ReportMeta get _currentMeta => _meta.copyWith(
        kampus: _kampus.text,
        kota: _kota.text,
        kepada: _kepada.text,
        lokasi: _lokasi.text,
        nim: {for (final e in _nim.entries) e.key: e.value.text},
      );

  Future<void> _generate() async {
    final data = _data;
    if (data == null) return;
    setState(() => _busy = true);
    final meta = _currentMeta;
    File? file;
    final ok = await runAction(context, () async {
      if (widget.canSave) {
        await cardRepo.updateFields(widget.cardId, {'report_meta': meta.encode(), 'budget_table': encodeBudget(_budget)});
      }
      file = await buildLombaPdf(data: data, kind: _kind, meta: meta, budget: _budget);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final result = file;
    if (!ok || result == null) return;
    HapticFeedback.mediumImpact();
    await showHihuSheet<void>(
      context,
      builder: (sheetContext) => SheetBody(
        leading: const Mascot(Pose.juara, who: Cast.heksa, size: 84),
        title: 'PDF siap',
        message: '${result.uri.pathSegments.last}\nPeriksa lagi isinya sebelum dikirim.',
        children: [
          PillButton(
            label: 'Buka',
            icon: Icons.picture_as_pdf_rounded,
            kind: PillKind.primary,
            expand: true,
            onPressed: () async {
              final r = await OpenFilex.open(result.path, type: 'application/pdf');
              if (r.type != ResultType.done && sheetContext.mounted) {
                showMessage(sheetContext, r.type == ResultType.noAppToOpen ? 'Tidak ada app pembuka PDF' : r.message);
              }
            },
          ),
          const SizedBox(height: 10),
          PillButton(
            label: 'Bagikan (WA, email, Drive)',
            icon: Icons.ios_share_rounded,
            kind: PillKind.soft,
            expand: true,
            onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(result.path, mimeType: 'application/pdf')])),
          ),
        ],
      ),
    );
  }

  Future<void> _editBudget([int? index]) async {
    final initial = index == null ? null : _budget[index];
    final result = await showHihuSheet<Object>(context, builder: (_) => _BudgetSheet(initial: initial));
    if (!mounted || result == null) return;
    setState(() {
      if (result == 'hapus' && index != null) {
        _budget.removeAt(index);
      } else if (result is BudgetRow) {
        if (index == null) {
          _budget.add(result);
        } else {
          _budget[index] = result;
        }
      }
    });
  }

  Widget _field(TextEditingController c, String label, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, label: label, hint: hint),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final data = _data;
    final people = data == null
        ? const <Map<String, dynamic>>[]
        : [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    return Scaffold(
      body: SafeArea(
        child: data == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40), children: [
                Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Ekspor PDF', style: context.tt.headlineMedium)),
                ]),
                const SizedBox(height: 14),
                for (final (kind, title, subtitle, icon, tone) in const [
                  (PdfKind.laporan, 'Laporan lomba (LPJ/SKPI)', 'Identitas, tim, kronologi, capaian, ringkasan SKPI, pengesahan',
                      Icons.description_rounded, Tone.blue),
                  (PdfKind.proposal, 'Proposal bantuan dana', 'Sampul, pengesahan, latar belakang, deskripsi, tim, RAB, penutup',
                      Icons.request_quote_rounded, Tone.lime),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pressable(
                      onTap: () => setState(() => _kind = kind),
                      semanticLabel: title,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _kind == kind ? hc.tone(tone).soft : hc.card,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: _kind == kind ? hc.ink : hc.line, width: _kind == kind ? 2 : 1),
                        ),
                        child: Row(children: [
                          IconTile(icon, tone: tone, size: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Text(title, style: context.tt.titleSmall),
                              Text(subtitle, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
                            ]),
                          ),
                          if (_kind == kind) Icon(Icons.check_circle_rounded, color: hc.ink),
                        ]),
                      ),
                    ),
                  ),
                const SectionTitle('Isian dokumen'),
                Text('Tingkat lomba', style: context.tt.labelLarge),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final e in tingkatLabels.entries)
                    ChoicePill(
                      label: e.value,
                      selected: _meta.tingkat == e.key,
                      onTap: () => setState(() => _meta = ReportMeta(
                            tingkat: _meta.tingkat == e.key ? null : e.key,
                            kampus: _meta.kampus,
                            kota: _meta.kota,
                            kepada: _meta.kepada,
                            lokasi: _meta.lokasi,
                            nim: _meta.nim,
                          )),
                    ),
                ]),
                const SizedBox(height: 14),
                _field(_kampus, 'Kampus atau institusi', 'Mis. Universitas Negeri Surabaya'),
                _field(_kota, 'Kota (untuk tanggal pengesahan)', 'Mis. Surabaya'),
                _field(_lokasi, 'Tempat lomba', 'Mis. Daring, atau Universitas X, Malang'),
                if (_kind == PdfKind.proposal) _field(_kepada, 'Ditujukan kepada', 'Mis. Wakil Rektor III Bidang Kemahasiswaan'),
                if (people.isNotEmpty) ...[
                  const SectionTitle('NIM/NIP'),
                  for (final p in people)
                    if (_nim[p['id']] != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextField(
                          controller: _nim[p['id']],
                          keyboardType: TextInputType.number,
                          decoration: fieldDecoration(context, label: '${p['display_name'] ?? 'Anggota'} · ${p['peran'] ?? 'Dosen pembimbing'}'),
                        ),
                      ),
                ],
                SectionTitle(_kind == PdfKind.proposal ? 'Rencana anggaran (RAB)' : 'Rincian dana (opsional)',
                    action: '+ Biaya', onAction: () => _editBudget()),
                if (_budget.isEmpty)
                  Text('Belum ada. Tambahkan biaya pendaftaran, transportasi, akomodasi, cetak, dan lainnya.',
                      style: context.tt.bodySmall?.copyWith(color: hc.ink3))
                else
                  FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(children: [
                      for (var i = 0; i < _budget.length; i++)
                        Pressable(
                          onTap: () => _editBudget(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(_budget[i].item, style: context.tt.titleSmall),
                                  Text(
                                    '${_budget[i].qty}${_budget[i].unit.isEmpty ? '' : ' ${_budget[i].unit}'} × ${formatRupiah(_budget[i].price)}',
                                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                                  ),
                                ]),
                              ),
                              Text(formatRupiah(_budget[i].subtotal), style: context.tt.labelLarge),
                            ]),
                          ),
                        ),
                      Divider(color: hc.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          Expanded(child: Text('Total', style: context.tt.titleSmall)),
                          Text(formatRupiah(budgetTotal(_budget)), style: context.tt.titleMedium),
                        ]),
                      ),
                    ]),
                  ),
                const SizedBox(height: 20),
                if (!widget.canSave)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text('Isian ini tidak disimpan ke lomba (lomba diarsipkan atau kamu pembimbing).',
                        style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
                  ),
                PillButton(
                  label: 'Buat PDF',
                  icon: Icons.picture_as_pdf_rounded,
                  kind: PillKind.accent,
                  large: true,
                  expand: true,
                  busy: _busy,
                  onPressed: _busy ? null : _generate,
                ),
                const SizedBox(height: 8),
                Text('Data diambil dari lomba ini: tahapan, tim, pembimbing, keputusan, berkas, kriteria, dan hadiah.',
                    textAlign: TextAlign.center, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
      ),
    );
  }
}

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({this.initial});

  final BudgetRow? initial;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _item = TextEditingController(text: widget.initial?.item ?? '');
  late final _qty = TextEditingController(text: '${widget.initial?.qty ?? 1}');
  late final _unit = TextEditingController(text: widget.initial?.unit ?? '');
  late final _price = TextEditingController(text: widget.initial == null ? '' : '${widget.initial!.price}');

  @override
  void dispose() {
    for (final c in [_item, _qty, _unit, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  int _num(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _save() {
    if (_item.text.trim().isEmpty) {
      showMessage(context, 'Uraian wajib diisi');
      return;
    }
    Navigator.pop(
      context,
      BudgetRow(item: _item.text.trim(), qty: _num(_qty).clamp(1, 100000), unit: _unit.text.trim(), price: _num(_price)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: widget.initial == null ? 'Tambah biaya' : 'Ubah biaya',
      children: [
        TextField(
          controller: _item,
          autofocus: widget.initial == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration(context, label: 'Uraian', hint: 'Mis. Tiket kereta Surabaya–Malang PP'),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: fieldDecoration(context, label: 'Jumlah'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(controller: _unit, decoration: fieldDecoration(context, label: 'Satuan', hint: 'orang')),
          ),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: _price,
          keyboardType: TextInputType.number,
          decoration: fieldDecoration(context, label: 'Harga satuan (Rp)', hint: '150000'),
        ),
        const SizedBox(height: 16),
        PillButton(label: 'Simpan', icon: Icons.check_rounded, kind: PillKind.primary, expand: true, onPressed: _save),
        if (widget.initial != null) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context, 'hapus'), child: const Text('Hapus baris ini')),
        ],
      ],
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
          child: Mascot(Pose.normal, who: cast, size: mascot, animate: false, props: false, onDark: t.strong.computeLuminance() < 0.4),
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
import 'selection.dart';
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

class FolderScreen extends StatefulWidget {
  const FolderScreen({super.key, required this.cardId, required this.teamId, this.folderId, required this.readOnly});

  final String cardId;
  final String teamId;

  /// null = akar lomba.
  final String? folderId;
  final bool readOnly;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  String get cardId => widget.cardId;
  String get teamId => widget.teamId;
  String? get folderId => widget.folderId;
  bool get readOnly => widget.readOnly;

  final _selection = SelectionController<Map<String, dynamic>>();
  late final _actions = _fileActions();
  Rows _files = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  List<BulkAction<Map<String, dynamic>>> _fileActions() {
    String what(List<Map<String, dynamic>> items) => items.length == 1 ? '"${items.first['title']}"' : '${items.length} berkas';
    return [
      if (!readOnly)
        BulkAction(
          label: 'Pindahkan ke folder',
          icon: Icons.drive_file_move_rounded,
          tone: Tone.blue,
          run: (context, items) async {
            final target = await pickFolder(context, cardId: cardId, title: 'Pindahkan ${what(items)} ke');
            if (target == null || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                await folderRepo.moveFile(f['id'] as String, target.isEmpty ? null : target);
              }
            }, success: '${what(items)} dipindahkan');
          },
        ),
      BulkAction(
        label: 'Simpan offline',
        icon: Icons.download_for_offline_rounded,
        tone: Tone.lime,
        when: (items) => items.any((f) => f['kind'] == 'upload' && f['local_path'] == null),
        run: (context, items) async {
          for (final f in items.where((f) => f['kind'] == 'upload' && f['local_path'] == null)) {
            if (!context.mounted) break;
            await saveOffline(context, f);
          }
          return true;
        },
      ),
      if (!readOnly)
        BulkAction(
          label: 'Hapus',
          icon: Icons.delete_outline_rounded,
          danger: true,
          run: (context, items) async {
            final ok = await confirmDialog(
              context,
              title: 'Hapus ${what(items)}?',
              message: 'Berkas unggahan dihapus untuk semua anggota tim; link dihapus dari lomba.',
              confirm: 'Hapus',
            );
            if (!ok || !context.mounted) return false;
            return runAction(context, () async {
              for (final f in items) {
                await fileRepo.delete(f);
              }
            }, success: '${what(items)} dihapus');
          },
        ),
      BulkAction(
        label: 'Hapus salinan offline',
        icon: Icons.cloud_off_rounded,
        when: (items) => items.every((f) => f['local_path'] != null),
        run: (context, items) => runAction(context, () async {
          for (final f in items) {
            await offlineFiles.remove(f['id'] as String);
          }
        }, success: 'Salinan offline dihapus'),
      ),
      BulkAction(
        label: 'Buka',
        icon: Icons.open_in_new_rounded,
        single: true,
        run: (context, items) async {
          await openLombaFile(context, items.first);
          return true;
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SelectionScope<Map<String, dynamic>>(
        controller: _selection,
        actions: _actions,
        noun: 'berkas',
        all: () => {for (final f in _files) f['id'] as String: f},
        child: SafeArea(
        child: Live<Rows>(
          stream: () => folderRepo.watchChildren(cardId, folderId),
          builder: (context, folders) => Live<Rows>(
            stream: () => folderRepo.watchFiles(cardId, folderId),
            builder: (context, files) {
              _files = files;
              _selection.sync({for (final f in files) f['id'] as String: f});
              return ListView(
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
                    child: Column(children: [
                      for (final f in files)
                        BulkItem<Map<String, dynamic>>(
                          controller: _selection,
                          id: f['id'] as String,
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
  const FileRow({super.key, required this.file, required this.readOnly, this.selectable = false});

  final Map<String, dynamic> file;
  final bool readOnly;

  /// Tahan lama dipakai untuk memilih (mode pilih), bukan membuka pilihan.
  final bool selectable;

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
      onLongPress: selectable ? null : () => _fileOptions(context, file, readOnly),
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

### `lib/ui/parts.dart`
```dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:powersync/powersync.dart' hide Column;

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'sync_sheet.dart';
import 'theme.dart';
import 'visuals.dart';

/// Bagian layar yang dipakai di beberapa tempat.

int asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

// ---------------------------------------------------------------------------
// Status sinkron
// ---------------------------------------------------------------------------

/// Pil kecil status sinkron. Data selalu tersimpan di HP dulu, jadi pengguna
/// tidak pernah menunggu server (Doherty Threshold). "Gagal sinkron" dibedakan
/// dari "Offline"; ketuk untuk alasan dan detailnya.
class SyncChip extends StatelessWidget {
  const SyncChip({super.key});

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return StreamBuilder<SyncStatus>(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final state = syncStateOf(snapshot.data);
        final dot = switch (state) {
          SyncState.tersinkron => hc.dark ? Brand.lime : const Color(0xFF7DB500),
          SyncState.menyinkron || SyncState.menyambung => Brand.blue,
          SyncState.offline => hc.ink3,
          SyncState.gagal => hc.tone(Tone.coral).strong,
        };
        final label = syncLabel(state);
        return Pressable(
          onTap: () => showSyncSheet(context),
          semanticLabel: 'Status sinkron: $label. Ketuk untuk detail.',
          child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: state == SyncState.gagal ? hc.tone(Tone.coral).soft : hc.card,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Dot(dot),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.tt.labelMedium?.copyWith(
                  color: state == SyncState.gagal ? hc.tone(Tone.coral).ink : hc.ink2,
                ),
              ),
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
const settingSwipeTip = 'tip_geser';

/// Tip sekali: cara geser tugas. Hilang setelah ditutup atau setelah
/// pertama kali menggeser.
class SwipeTip extends StatefulWidget {
  const SwipeTip({super.key});

  @override
  State<SwipeTip> createState() => _SwipeTipState();
}

class _SwipeTipState extends State<SwipeTip> {
  late final Stream<String?> _seen = accountRepo.watchSetting(settingSwipeTip);

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return StreamBuilder<String?>(
      stream: _seen,
      builder: (context, snap) {
        // Tampil hanya setelah dipastikan belum pernah ditutup.
        if (snap.connectionState != ConnectionState.active || snap.data != null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            decoration: BoxDecoration(color: hc.tone(Tone.lavender).soft, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Icon(Icons.swipe_rounded, color: hc.tone(Tone.lavender).ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Geser tugas ke kanan untuk selesai, ke kiri untuk tunda ke besok.',
                    style: context.tt.bodySmall?.copyWith(color: hc.tone(Tone.lavender).ink)),
              ),
              IconButton(
                tooltip: 'Tutup tip',
                onPressed: () => accountRepo.setSetting(settingSwipeTip, 'selesai'),
                icon: Icon(Icons.close_rounded, size: 18, color: hc.tone(Tone.lavender).ink),
              ),
            ]),
          ),
        );
      },
    );
  }
}

/// Geser tugas: ke kanan = selesai (atau lampirkan berkas), ke kiri = tunda.
/// Baris kembali ke tempatnya; perubahan terlihat dari datanya.
class SwipeTask extends StatelessWidget {
  const SwipeTask({
    super.key,
    required this.id,
    required this.child,
    this.onRight,
    this.onLeft,
    this.rightLabel = 'Selesai',
    this.rightIcon = Icons.check_rounded,
    this.leftLabel = 'Besok',
  });

  final String id;
  final Widget child;
  final Future<void> Function()? onRight;
  final Future<void> Function()? onLeft;
  final String rightLabel;
  final IconData rightIcon;
  final String leftLabel;

  Widget _bg(BuildContext context, {required bool start}) {
    final hc = context.hc;
    final tone = hc.tone(start ? Tone.lime : Tone.lavender);
    final content = [
      Icon(start ? rightIcon : Icons.schedule_rounded, color: tone.ink, size: 22),
      const SizedBox(width: 8),
      Text(start ? rightLabel : leftLabel, style: context.tt.labelLarge?.copyWith(color: tone.ink)),
    ];
    return Container(
      decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: start ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(mainAxisSize: MainAxisSize.min, children: start ? content : content.reversed.toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final right = onRight;
    final left = onLeft;
    if (right == null && left == null) return child;
    final DismissDirection direction;
    if (right != null && left != null) {
      direction = DismissDirection.horizontal;
    } else if (right != null) {
      direction = DismissDirection.startToEnd;
    } else {
      direction = DismissDirection.endToStart;
    }
    return Dismissible(
      key: ValueKey('geser-$id'),
      direction: direction,
      dismissThresholds: const {DismissDirection.startToEnd: 0.3, DismissDirection.endToStart: 0.3},
      background: _bg(context, start: right != null),
      secondaryBackground: right != null && left != null ? _bg(context, start: false) : null,
      confirmDismiss: (dir) async {
        HapticFeedback.mediumImpact();
        unawaited(accountRepo.setSetting(settingSwipeTip, 'selesai'));
        if (dir == DismissDirection.startToEnd && right != null) {
          await right();
        } else if (dir == DismissDirection.endToStart && left != null) {
          await left();
        }
        return false;
      },
      child: child,
    );
  }
}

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

### `lib/ui/selection.dart`
```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';
import 'theme.dart';

/// Mode pilih: tahan lama satu item untuk mulai memilih, ketuk item lain untuk
/// menambah atau melepas, lalu jalankan satu aksi untuk semuanya. Tombol
/// kembali atau X membatalkan pilihan.
class SelectionController<T> extends ChangeNotifier {
  final Map<String, T> _items = {};

  bool get active => _items.isNotEmpty;
  int get count => _items.length;
  List<T> get items => List.unmodifiable(_items.values);
  bool contains(String id) => _items.containsKey(id);

  void toggle(String id, T item) {
    if (_items.remove(id) == null) _items[id] = item;
    HapticFeedback.selectionClick();
    notifyListeners();
  }

  void start(String id, T item) {
    _items[id] = item;
    HapticFeedback.mediumImpact();
    notifyListeners();
  }

  void selectAll(Map<String, T> all) {
    _items
      ..clear()
      ..addAll(all);
    notifyListeners();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    notifyListeners();
  }

  /// Membuang pilihan yang sudah tidak ada di daftar (mis. terhapus dari HP
  /// lain) dan memperbarui datanya. Dipanggil dari build, jadi diundur.
  void sync(Map<String, T> current) {
    if (_items.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      var changed = false;
      for (final id in _items.keys.toList()) {
        final fresh = current[id];
        if (fresh == null) {
          _items.remove(id);
          changed = true;
        } else {
          _items[id] = fresh;
        }
      }
      if (changed) notifyListeners();
    });
  }
}

/// Satu aksi untuk item terpilih.
class BulkAction<T> {
  const BulkAction({
    required this.label,
    required this.icon,
    required this.run,
    this.tone = Tone.neutral,
    this.danger = false,
    this.single = false,
    this.when,
  });

  final String label;
  final IconData icon;
  final Tone tone;
  final bool danger;

  /// Hanya muncul kalau tepat satu item dipilih (mis. Ganti nama).
  final bool single;

  /// Syarat tambahan, mis. hanya ketua.
  final bool Function(List<T> items)? when;

  /// Konfirmasi (jika perlu) dilakukan di dalam [run]. Kembalikan false
  /// supaya pilihan tidak dibatalkan setelahnya.
  final Future<bool> Function(BuildContext context, List<T> items) run;

  bool available(List<T> items) => (!single || items.length == 1) && (when?.call(items) ?? true);
}

/// Membungkus layar: bar aksi melayang muncul di atas saat ada pilihan.
class SelectionScope<T> extends StatelessWidget {
  const SelectionScope({
    super.key,
    required this.controller,
    required this.actions,
    required this.child,
    required this.noun,
    this.all,
  });

  final SelectionController<T> controller;
  final List<BulkAction<T>> actions;
  final Widget child;

  /// "lomba", "tugas", "berkas", ...
  final String noun;

  /// Semua item yang bisa dipilih di layar ini (untuk "Pilih semua").
  final Map<String, T> Function()? all;

  @override
  Widget build(BuildContext context) {
    // Tab yang sedang tidak tampil (IndexedStack) melepas pilihannya, supaya
    // tombol kembali di tab lain tidak tertahan.
    final shown = TickerMode.valuesOf(context).enabled;
    if (!shown && controller.active) WidgetsBinding.instance.addPostFrameCallback((_) => controller.clear());
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) => PopScope(
        canPop: !shown || !controller.active,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) controller.clear();
        },
        child: Stack(fit: StackFit.passthrough, children: [
          child,
          Positioned(
            left: 10,
            right: 10,
            top: 0,
            child: SafeArea(
              bottom: false,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                switchInCurve: Curves.easeOutBack,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween(begin: const Offset(0, -0.6), end: Offset.zero).animate(anim),
                    child: child,
                  ),
                ),
                child: controller.active
                    ? _SelectionBar<T>(
                        key: const ValueKey('bar'),
                        controller: controller,
                        actions: actions,
                        noun: noun,
                        all: all,
                      )
                    : const SizedBox.shrink(key: ValueKey('none')),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _SelectionBar<T> extends StatelessWidget {
  const _SelectionBar({super.key, required this.controller, required this.actions, required this.noun, this.all});

  final SelectionController<T> controller;
  final List<BulkAction<T>> actions;
  final String noun;
  final Map<String, T> Function()? all;

  Future<void> _run(BuildContext context, BulkAction<T> action) async {
    final items = controller.items;
    final clear = await action.run(context, items);
    if (clear) controller.clear();
  }

  Future<void> _more(BuildContext context, List<BulkAction<T>> available) async {
    final everything = all?.call();
    final choice = await showOptionsSheet<int>(
      context,
      title: '${controller.count} $noun dipilih',
      options: [
        if (everything != null && everything.length > controller.count)
          SheetOption(-1, 'Pilih semua (${everything.length})', Icons.select_all_rounded),
        for (var i = 0; i < available.length; i++)
          SheetOption(i, available[i].label, available[i].icon, tone: available[i].tone, danger: available[i].danger),
      ],
    );
    if (choice == null || !context.mounted) return;
    if (choice == -1) {
      controller.selectAll(everything!);
    } else {
      await _run(context, available[choice]);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final items = controller.items;
    final available = actions.where((a) => a.available(items)).toList();
    // Tiga aksi pertama tampil sebagai tombol; semuanya (berlabel) ada di "Lainnya".
    final quick = available.take(3).toList();
    return Material(
      color: Colors.transparent,
      child: Container(
        margin: const EdgeInsets.only(top: 6),
        padding: const EdgeInsets.fromLTRB(4, 4, 6, 4),
        decoration: BoxDecoration(
          color: hc.anchor,
          borderRadius: BorderRadius.circular(99),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.22), blurRadius: 24, offset: const Offset(0, 10))],
        ),
        child: Row(children: [
          IconButton(
            tooltip: 'Batal memilih',
            onPressed: controller.clear,
            icon: Icon(Icons.close_rounded, color: hc.onAnchor),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              transitionBuilder: (child, anim) => ScaleTransition(scale: anim, child: child),
              child: Text(
                '${controller.count} $noun',
                key: ValueKey(controller.count),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.titleSmall?.copyWith(color: hc.onAnchor),
              ),
            ),
          ),
          for (final a in quick)
            IconButton(
              tooltip: a.label,
              onPressed: () => _run(context, a),
              icon: Icon(a.icon, color: a.danger ? hc.tone(Tone.coral).strong : (a.tone == Tone.neutral ? hc.onAnchor : Brand.lime)),
            ),
          const SizedBox(width: 2),
          Pressable(
            onTap: () => _more(context, available),
            semanticLabel: 'Semua aksi',
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: Brand.lime, borderRadius: BorderRadius.circular(99)),
              child: Text('Aksi', style: context.tt.labelLarge?.copyWith(color: Brand.ink)),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Item yang bisa dipilih: tahan lama untuk mulai, ketuk untuk menambah atau
/// melepas selama mode pilih aktif. Di luar mode pilih, ketukan diteruskan ke
/// [child] seperti biasa.
class BulkItem<T> extends StatelessWidget {
  const BulkItem({
    super.key,
    required this.controller,
    required this.id,
    required this.item,
    required this.child,
    this.radius = 24,
    this.enabled = true,
    this.row = false,
  });

  final SelectionController<T> controller;
  final String id;
  final T item;
  final Widget child;
  final double radius;
  final bool enabled;

  /// Baris dalam daftar: latar diberi warna dan tanda centang di kanan;
  /// selain itu (kartu): bingkai dan centang di pojok kanan atas.
  final bool row;

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final hc = context.hc;
        final active = controller.active;
        final selected = controller.contains(id);
        final badge = AnimatedScale(
          scale: selected ? 1 : (active ? 0.85 : 0),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutBack,
          child: Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: selected ? hc.tone(Tone.blue).strong : hc.card,
              shape: BoxShape.circle,
              border: Border.all(color: selected ? hc.card : hc.ink3, width: 2),
            ),
            child: selected ? const Icon(Icons.check_rounded, size: 16, color: Colors.white) : null,
          ),
        );
        return Semantics(
          selected: selected,
          onLongPressHint: active ? null : 'pilih',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onLongPress: () {
              if (active) {
                controller.toggle(id, item);
              } else {
                controller.start(id, item);
              }
            },
            onTap: active ? () => controller.toggle(id, item) : null,
            child: Stack(children: [
              AbsorbPointer(
                absorbing: active,
                child: AnimatedScale(
                  scale: selected && !row ? 0.96 : 1,
                  duration: const Duration(milliseconds: 160),
                  child: child,
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    decoration: BoxDecoration(
                      color: selected && row ? hc.tone(Tone.blue).soft.withValues(alpha: 0.55) : Colors.transparent,
                      borderRadius: BorderRadius.circular(radius),
                      border: selected && !row ? Border.all(color: hc.tone(Tone.blue).strong, width: 3) : null,
                    ),
                  ),
                ),
              ),
              if (row)
                Positioned(top: 0, bottom: 0, right: 4, child: IgnorePointer(child: Center(child: badge)))
              else
                Positioned(top: 10, right: 10, child: IgnorePointer(child: badge)),
            ]),
          ),
        );
      },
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
                icon: Icons.groups_rounded,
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
              Text('Tahan lama untuk ganti nama atau hapus.', style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
              const SizedBox(height: 8),
              for (final t in templates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: GestureDetector(
                    onLongPress: () => _templateOptions(t),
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
                      setState(() => _stages[i] = ImportedStage(s.title, picked.$2, start: picked.$1));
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

### `lib/ui/timeline_screen.dart`
```dart
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'calendar_picker.dart';
import 'card_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Jadwal: Gantt (batang per hari; tahap = berlian, atau batang jika punya
/// periode) dan kalender bulan dengan batang lintas tanggal.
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
                  CircleIconButton(
                    icon: Icons.event_available_rounded,
                    tooltip: 'Tambah ke kalender HP',
                    onPressed: () => addToPhoneCalendarFlow(context, cardId: widget.cardId),
                  ),
                  const SizedBox(width: 8),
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
                      : 'Tahap dan tugas bertanggal. Tahap berperiode tampil sebagai batang; ketuk untuk mengatur tanggal.',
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

  /// Berlangsung lebih dari satu hari (digambar sebagai batang).
  bool get spans => _day(start) != _day(end);

  /// Aktif pada [day] (antara hari mulai dan hari deadline).
  bool covers(DateTime day) => !day.isBefore(_day(start)) && !day.isAfter(_day(end));

  static _Item? from(Map<String, dynamic> r) {
    final end = parseTime(r['due_at']);
    if (end == null) return null;
    final stage = r['type'] == 'tahap';
    final explicit = parseTime(r['starts_at']);
    // Tahap tanpa tanggal mulai = satu titik di deadline; tugas tanpa tanggal
    // mulai dianggap mulai saat dibuat.
    var start = stage ? (explicit ?? end) : (explicit ?? parseTime(r['created_at']) ?? end);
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
          ? 'Tahap · ${item.spans ? formatPeriod(item.start, item.end) : formatDate(item.end, withTime: item.end.hour != 23)}'
          : 'Tugas · ${formatPeriod(item.start, item.end)}',
      if (item.assignee != null) 'PJ: ${item.assignee}',
    ].join('\n'),
    options: [
      const SheetOption('open', 'Buka lomba', Icons.open_in_new_rounded, tone: Tone.blue),
      if (item.stage)
        const SheetOption('period', 'Atur tanggal atau periode', Icons.date_range_rounded,
            subtitle: 'Mis. pendaftaran 7–14 Sep', tone: Tone.lime),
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
    case 'period':
      final picked = await pickStageSchedule(context, title: item.title, start: item.hasStart ? item.start : null, due: item.end);
      if (picked != null && context.mounted) {
        await runAction(context, () => taskRepo.setStageSchedule(item.id, picked.$1, picked.$2));
      }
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
        if (item.spans) {
          // Periode tahap: batang penuh dari hari mulai sampai akhir hari deadline.
          final left = _day(item.start).difference(from).inDays * dayWidth + 3;
          final right = (_day(item.end).difference(from).inDays + 1) * dayWidth - 3;
          final bar = RRect.fromRectAndRadius(Rect.fromLTRB(left, cy - 11, right, cy + 11), const Radius.circular(11));
          canvas.drawRRect(bar, Paint()..color = color);
          final title = TextPainter(
            text: TextSpan(text: item.title, style: labelStyle.copyWith(color: onColor(color), fontWeight: FontWeight.w800)),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: math.max(0.0, right - left - 16));
          if (right - left > 40) title.paint(canvas, Offset(left + 8, cy - title.height / 2));
          _text(canvas, '${formatShort(item.start)} – ${formatShort(item.end)}', Offset(right + 6, cy - 8),
              labelStyle.copyWith(color: hc.ink2), center: false);
          continue;
        }
        final path = Path()
          ..moveTo(x, cy - 10)
          ..lineTo(x + 10, cy)
          ..lineTo(x, cy + 10)
          ..lineTo(x - 10, cy)
          ..close();
        canvas.drawPath(path, Paint()..color = color);
        _text(canvas, formatShort(item.end), Offset(x + 14, cy - 8), labelStyle.copyWith(color: hc.ink2), center: false);
      } else {
        final left = _day(item.start).difference(from).inDays * dayWidth + 3;
        final right = (_day(item.end).difference(from).inDays + 1) * dayWidth - 3;
        final tone = item.done ? Tone.neutral : (item.overdue ? Tone.coral : Tone.lime);
        final rect = RRect.fromRectAndRadius(Rect.fromLTRB(left, cy - 10, right, cy + 10), const Radius.circular(10));
        canvas.drawRRect(rect, Paint()..color = item.done ? hc.muted : hc.tone(tone).soft);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = item.done ? hc.line : hc.tone(tone).strong
            ..style = PaintingStyle.stroke
            ..strokeWidth = item.hasStart ? 1.5 : 1,
        );
        if (right - left > 60) {
          final title = TextPainter(
            text: TextSpan(
              text: item.title,
              style: labelStyle.copyWith(color: item.done ? hc.ink3 : hc.tone(tone).ink, fontWeight: FontWeight.w700),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: right - left - 16);
          title.paint(canvas, Offset(left + 8, cy - title.height / 2));
        }
        _text(canvas, item.spans ? '${formatShort(item.start)} – ${formatShort(item.end)}' : formatShort(item.end),
            Offset(right + 6, cy - 8), labelStyle.copyWith(color: hc.ink3), center: false);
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

  void _shift(int months) => setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final first = DateTime(_month.year, _month.month);
    final lead = (first.weekday + 6) % 7; // Senin = 0
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final weeks = ((lead + daysInMonth) / 7).ceil();
    final gridStart = first.subtract(Duration(days: lead));
    final selectedItems = widget.items.where((i) => i.covers(_selected)).toList()
      ..sort((a, b) => a.end.compareTo(b.end));
    return ListView(padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 40), children: [
      Row(children: [
        CircleIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Bulan sebelumnya', size: 40, onPressed: () => _shift(-1)),
        Expanded(
          child: Text('${_names[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: context.tt.titleMedium),
        ),
        CircleIconButton(icon: Icons.chevron_right_rounded, tooltip: 'Bulan berikutnya', size: 40, onPressed: () => _shift(1)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        for (final d in const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
          Expanded(child: Text(d, textAlign: TextAlign.center, style: context.tt.labelSmall?.copyWith(color: hc.ink3))),
      ]),
      const SizedBox(height: 6),
      // Geser kiri/kanan untuk ganti bulan.
      GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 250) _shift(v < 0 ? 1 : -1);
        },
        child: Container(
          decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(22)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var w = 0; w < weeks; w++)
              _WeekRow(
                start: gridStart.add(Duration(days: w * 7)),
                month: _month.month,
                items: widget.items,
                selected: _selected,
                last: w == weeks - 1,
                onSelect: (day) => setState(() {
                  _selected = day;
                  if (day.month != _month.month) _month = DateTime(day.year, day.month);
                }),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        _Legend(color: hc.tone(Tone.blue).strong, label: 'Tahap lomba'),
        _Legend(color: hc.tone(Tone.lime).strong, label: 'Tugas'),
        _Legend(color: hc.tone(Tone.coral).strong, label: 'Lewat deadline'),
      ]),
      const SizedBox(height: 18),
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
                        item.spans
                            ? formatPeriod(item.start, item.end)
                            : (item.end.hour != 23 ? 'pukul ${formatDate(item.end, withTime: true).split(', ').last}' : 'deadline hari ini'),
                        if (item.spans && _day(item.end) == _selected) 'hari terakhir',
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

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 18, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 6),
      Text(label, style: context.tt.labelSmall?.copyWith(color: context.hc.ink3)),
    ]);
  }
}

/// Satu minggu di kalender: angka tanggal, lalu batang jadwal yang membentang
/// lintas hari (seperti kalender Google). Paling banyak tiga lajur; sisanya
/// ditulis "+n" di hari itu.
class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.start,
    required this.month,
    required this.items,
    required this.selected,
    required this.last,
    required this.onSelect,
  });

  final DateTime start;
  final int month;
  final List<_Item> items;
  final DateTime selected;
  final bool last;
  final ValueChanged<DateTime> onSelect;

  static const _lanes = 3;
  static const _dayHeight = 30.0;
  static const _laneHeight = 21.0;
  static const _moreHeight = 15.0;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final today = _day(DateTime.now());
    final end = start.add(const Duration(days: 6));
    final days = [for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i)];

    // Potongan batang di minggu ini, ditata ke lajur (yang mulai duluan dan
    // lebih panjang di atas; tahap sebelum tugas).
    final segments = <_Segment7>[];
    final visible = items.where((i) => !_day(i.end).isBefore(start) && !_day(i.start).isAfter(end)).toList()
      ..sort((a, b) {
        final s = _day(a.start).compareTo(_day(b.start));
        if (s != 0) return s;
        final len = _day(b.end).difference(_day(b.start)).compareTo(_day(a.end).difference(_day(a.start)));
        if (len != 0) return len;
        return (a.stage ? 0 : 1).compareTo(b.stage ? 0 : 1);
      });
    final laneEnd = List<int>.filled(_lanes, -1);
    final hidden = List<int>.filled(7, 0);
    for (final item in visible) {
      final s = _day(item.start).isBefore(start) ? start : _day(item.start);
      final e = _day(item.end).isAfter(end) ? end : _day(item.end);
      final c0 = s.difference(start).inDays;
      final c1 = e.difference(start).inDays;
      var lane = -1;
      for (var l = 0; l < _lanes; l++) {
        if (laneEnd[l] < c0) {
          lane = l;
          break;
        }
      }
      if (lane < 0) {
        for (var c = c0; c <= c1; c++) {
          hidden[c]++;
        }
        continue;
      }
      laneEnd[lane] = c1;
      segments.add(_Segment7(
        item: item,
        lane: lane,
        c0: c0,
        c1: c1,
        cutLeft: _day(item.start).isBefore(start),
        cutRight: _day(item.end).isAfter(end),
      ));
    }
    final usedLanes = segments.isEmpty ? 0 : segments.map((s) => s.lane).reduce(math.max) + 1;
    final anyHidden = hidden.any((n) => n > 0);
    final height = _dayHeight + math.max(1, usedLanes) * _laneHeight + (anyHidden ? _moreHeight : 0) + 6;

    return Container(
      height: height,
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: hc.line.withValues(alpha: 0.6)))),
      child: LayoutBuilder(builder: (context, box) {
        final cell = box.maxWidth / 7;
        return Stack(children: [
          // Sel hari: ketuk untuk melihat agendanya.
          Row(children: [
            for (final day in days)
              Expanded(
                child: Semantics(
                  button: true,
                  label: '${formatDate(day)}, ${items.where((i) => i.covers(day)).length} jadwal',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      color: day == selected ? hc.tone(Tone.blue).soft.withValues(alpha: 0.55) : Colors.transparent,
                    ),
                  ),
                ),
              ),
          ]),
          // Angka tanggal.
          for (var i = 0; i < 7; i++)
            Positioned(
              left: i * cell,
              width: cell,
              top: 4,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: days[i] == selected ? hc.ink : (days[i] == today ? hc.tone(Tone.blue).strong : null),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${days[i].day}',
                      style: context.tt.labelMedium?.copyWith(
                        color: days[i] == selected
                            ? hc.paper
                            : days[i] == today
                                ? onColor(hc.tone(Tone.blue).strong)
                                : (days[i].month != month ? hc.ink3.withValues(alpha: 0.5) : (i >= 5 ? hc.ink3 : hc.ink)),
                        fontWeight: days[i] == today || days[i] == selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Batang jadwal.
          for (final seg in segments)
            Positioned(
              left: seg.c0 * cell + (seg.cutLeft ? 0 : 2),
              width: (seg.c1 - seg.c0 + 1) * cell - (seg.cutLeft ? 0 : 2) - (seg.cutRight ? 0 : 2),
              top: _dayHeight + seg.lane * _laneHeight + 2,
              height: _laneHeight - 4,
              child: IgnorePointer(child: _Bar(segment: seg)),
            ),
          // Jadwal yang tidak muat.
          if (anyHidden)
            for (var i = 0; i < 7; i++)
              if (hidden[i] > 0)
                Positioned(
                  left: i * cell,
                  width: cell,
                  top: _dayHeight + math.max(1, usedLanes) * _laneHeight + 1,
                  child: IgnorePointer(
                    child: Text('+${hidden[i]}',
                        textAlign: TextAlign.center, style: context.tt.labelSmall?.copyWith(color: hc.ink2, fontWeight: FontWeight.w800)),
                  ),
                ),
        ]);
      }),
    );
  }
}

class _Segment7 {
  const _Segment7({required this.item, required this.lane, required this.c0, required this.c1, required this.cutLeft, required this.cutRight});

  final _Item item;
  final int lane;
  final int c0;
  final int c1;

  /// Batang berlanjut dari minggu sebelumnya / ke minggu berikutnya.
  final bool cutLeft;
  final bool cutRight;
}

class _Bar extends StatelessWidget {
  const _Bar({required this.segment});

  final _Segment7 segment;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final item = segment.item;
    final Color bg;
    final Color fg;
    if (item.stage) {
      final tone = switch (item.outcome) { 'lolos' => Tone.lime, 'gugur' => Tone.coral, _ => item.overdue ? Tone.coral : Tone.blue };
      bg = hc.tone(tone).strong;
      fg = onColor(bg);
    } else if (item.done) {
      bg = hc.muted;
      fg = hc.ink3;
    } else {
      final tone = item.overdue ? Tone.coral : Tone.lime;
      bg = hc.tone(tone).soft;
      fg = hc.tone(tone).ink;
    }
    const r = Radius.circular(7);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.horizontal(
          left: segment.cutLeft ? Radius.zero : r,
          right: segment.cutRight ? Radius.zero : r,
        ),
      ),
      child: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
        style: context.tt.labelSmall?.copyWith(
          color: fg,
          fontSize: 10.5,
          height: 1.1,
          fontWeight: FontWeight.w700,
          decoration: item.done ? TextDecoration.lineThrough : null,
        ),
      ),
    );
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
import '../domain/schedule.dart';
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

  /// Geser kiri: tunda ke besok (atau +1 hari), bisa dibatalkan.
  Future<void> _postpone(Map<String, dynamic> t) async {
    final id = t['id'] as String;
    final old = parseTime(t['due_at']);
    final next = postponeDue(old);
    final ok = await runAction(context, () => taskRepo.setDue(id, next));
    if (ok && mounted) {
      showMessage(context, 'Ditunda ke ${formatDate(next, withTime: next.hour != 23)}',
          actionLabel: 'Batal', onAction: () => taskRepo.setDue(id, old));
    }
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
      onLeft: () => _postpone(t),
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
            child: Avatar(name, userId: currentUserId, size: 48),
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
      - SELECT * FROM team_templates WHERE team_id IN my_teams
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
  # Ekspor PDF (laporan LPJ/SKPI, proposal bantuan dana), Dart murni.
  pdf: ^3.11.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
  # Pratinjau ikon app pilihan (dibuat tool/mascot.py).
  assets:
    - assets/ikon/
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

### `supabase/migrations/20261212000007_template_rab_kalender.sql`
```sql
-- =====================================================================
-- Gelombang 12 Des (pagi)
--   * template lomba milik tim (disimpan dari lomba yang sudah ada)
--   * rencana anggaran (RAB) dan data laporan per lomba untuk ekspor PDF
--     (LPJ/SKPI dan proposal permohonan bantuan dana)
-- =====================================================================

-- ---------------------------------------------------------------------
-- Template tim
-- ---------------------------------------------------------------------
-- data: JSON struktur lomba (kategori, tahapan, tugas, persyaratan, tabel
-- objektif) tanpa tanggal, orang, catatan, atau berkas.
create table public.team_templates (
  id uuid primary key default gen_random_uuid(),
  team_id uuid not null references public.teams (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  kind text not null default 'lainnya' check (char_length(kind) <= 40),
  data text not null check (char_length(data) <= 60000),
  created_by uuid references public.profiles (id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index team_templates_team on public.team_templates (team_id);

create or replace function public.enforce_template_rules()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  if tg_op = 'INSERT' then
    new.created_by := coalesce(auth.uid(), new.created_by);
  elsif new.team_id is distinct from old.team_id then
    raise exception 'Template tidak bisa dipindah ke tim lain' using errcode = '23514';
  end if;
  return new;
end;
$$;

create trigger enforce_template_rules before insert or update on public.team_templates
  for each row execute function public.enforce_template_rules();
create trigger touch_updated_at before update on public.team_templates
  for each row execute function public.touch_updated_at();

alter table public.team_templates enable row level security;
create policy team_templates_select on public.team_templates for select to authenticated
  using (public.is_team_member(team_id));
create policy team_templates_insert on public.team_templates for insert to authenticated
  with check (public.is_team_member(team_id));
create policy team_templates_update on public.team_templates for update to authenticated
  using (public.is_team_member(team_id)) with check (public.is_team_member(team_id));
-- Hapus: pembuatnya atau ketua.
create policy team_templates_delete on public.team_templates for delete to authenticated
  using (public.is_team_member(team_id)
         and (created_by = (select auth.uid()) or public.is_team_leader(team_id)));
revoke all on public.team_templates from anon;
grant select, insert, update, delete on public.team_templates to authenticated;
grant all on public.team_templates to service_role;

alter publication powersync add table public.team_templates;

-- ---------------------------------------------------------------------
-- RAB dan data laporan
-- ---------------------------------------------------------------------
-- budget_table: JSON [{"item","jumlah","satuan","harga"}]
-- report_meta : JSON {"tingkat","kampus","kepada","lokasi","nim":{user_id: nim}}
alter table public.cards
  add column budget_table text check (budget_table is null or char_length(budget_table) <= 12000),
  add column report_meta text check (report_meta is null or char_length(report_meta) <= 6000);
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
-- Template tim dan data laporan
-- ------------------------------------------------------------------
select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
insert into public.team_templates (id, team_id, name, kind, data) values
  ('7e000000-0000-4000-8000-000000000001', :'team', 'LKTI tahunan', 'karya_tulis', '{"tahapan":[]}');
select tes.check((select created_by = :'userB' from public.team_templates where id = '7e000000-0000-4000-8000-000000000001'),
  'pembuat template tercatat otomatis');
update public.cards set budget_table = '[{"item":"Tiket","jumlah":3,"harga":150000}]', report_meta = '{"tingkat":"nasional"}'
  where id = :'card1';
select tes.check((select budget_table is not null from public.cards where id = :'card1'), 'anggota bisa mengisi RAB lomba');
reset role;

select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.check((select count(*) from public.team_templates where team_id = :'team') = 0, 'orang luar tim tidak melihat template tim');
select tes.expect_error(format('insert into public.team_templates (team_id, name, data) values (%L, %L, %L)', :'team', 'Curang', '{}'),
  '42501', 'orang luar tidak bisa membuat template tim');
reset role;

select set_config('request.jwt.claim.sub', :'userC', false) as _ \gset
set role authenticated;
delete from public.team_templates where id = '7e000000-0000-4000-8000-000000000001';
reset role;
select tes.check((select count(*) from public.team_templates where id = '7e000000-0000-4000-8000-000000000001') = 1,
  'pembimbing tidak bisa menghapus template tim');

select set_config('request.jwt.claim.sub', :'userE', false) as _ \gset
set role authenticated;
delete from public.team_templates where id = '7e000000-0000-4000-8000-000000000001';
reset role;
select tes.check((select count(*) from public.team_templates where id = '7e000000-0000-4000-8000-000000000001') = 0,
  'ketua bisa menghapus template');

-- ------------------------------------------------------------------
-- Periode tahap, foto profil, bubarkan tim
-- ------------------------------------------------------------------
reset role; select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
update public.card_stages set starts_at = now() - interval '3 days' where id = :'stage1';
select tes.check((select starts_at is not null from public.card_stages where id = :'stage1'), 'anggota bisa mengatur tanggal mulai tahap');

update public.profiles set avatar_preset = 'semi:lime' where id = :'userB';
select tes.check((select avatar_preset = 'semi:lime' from public.profiles where id = :'userB'), 'foto profil karakter tersimpan');
select tes.expect_error(format('update public.profiles set avatar_preset = %L where id = %L', 'bukan format', :'userB'), '23514',
  'kode karakter foto profil yang aneh ditolak');
select tes.expect_error(format('update public.profiles set avatar_data = repeat(%L, 90001) where id = %L', 'a', :'userB'), '23514',
  'foto profil terlalu besar ditolak');
update public.profiles set avatar_preset = 'koko:blue' where id = :'userA';
reset role;
select tes.check((select avatar_preset is null from public.profiles where id = :'userA'), 'foto profil orang lain tidak bisa diubah');

select set_config('request.jwt.claim.sub', :'userB', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public.disband_team(%L, %L)', :'team', 'Tim Hihu'), '42501',
  'anggota biasa tidak bisa membubarkan tim');

-- D membuat tim sendiri lalu membubarkannya.
reset role; select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select public.create_team('Tim Sementara') as team_tmp \gset
reset role;
insert into public.cards (id, team_id, title) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Lomba sementara');
insert into public.card_stages (card_id, team_id, title, due_at) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Pendaftaran', now() + interval '3 days');
insert into public.tasks (card_id, team_id, title, created_by) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Isi formulir', :'userD');
insert into public.files (card_id, team_id, title, kind, storage_path) values
  ('c9000000-0000-4000-8000-000000000009', :'team_tmp', 'Poster', 'upload', 'tmp/poster.png');
select set_config('request.jwt.claim.sub', :'userD', false) as _ \gset
set role authenticated;
select tes.expect_error(format('select public.disband_team(%L, %L)', :'team_tmp', 'Tim Lain'), '22023',
  'membubarkan tim butuh nama tim yang benar');
select public.disband_team(:'team_tmp', 'tim sementara') as _ \gset
reset role;
select tes.check((select count(*) from public.teams where id = :'team_tmp') = 0, 'ketua bisa membubarkan tim');
select tes.check((select count(*) from public.cards where team_id = :'team_tmp') = 0, 'lomba tim yang dibubarkan ikut terhapus');
select tes.check((select count(*) from public.tasks where team_id = :'team_tmp') = 0, 'tugas tim yang dibubarkan ikut terhapus');
select tes.check((select count(*) from public.storage_cleanup where path = 'tmp/poster.png') = 1,
  'berkas tim yang dibubarkan masuk antrean pembersihan');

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

### `test/phone_calendar_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/services/phone_calendar.dart';

void main() {
  test('periode jadi acara seharian lintas hari', () {
    final e = calendarEventFor(key: 'a', title: 'Pendaftaran', lomba: 'LKTI', start: DateTime(2026, 9, 7), due: DateTime(2026, 9, 14, 23, 59));
    expect(e.allDay, isTrue);
    final m = e.toMap();
    expect(m['mulai'], DateTime.utc(2026, 9, 7).millisecondsSinceEpoch);
    expect(m['selesai'], DateTime.utc(2026, 9, 15).millisecondsSinceEpoch);
  });

  test('deadline berjam jadi acara 30 menit', () {
    final due = DateTime(2026, 9, 14, 17);
    final e = calendarEventFor(key: 'b', title: 'Kumpul abstrak', lomba: 'LKTI', due: due, reminderMinutes: 60);
    expect(e.allDay, isFalse);
    expect(e.toMap()['mulai'], due.subtract(const Duration(minutes: 30)).millisecondsSinceEpoch);
    expect(e.toMap()['pengingat'], 60);
  });

  test('deadline 23:59 jadi acara seharian', () {
    expect(calendarEventFor(key: 'c', title: 'X', lomba: 'Y', due: DateTime(2026, 9, 14, 23, 59)).allDay, isTrue);
  });
}
```

### `test/report_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/report.dart';

void main() {
  test('RAB disimpan dan dihitung', () {
    final rows = [
      const BudgetRow(item: 'Biaya pendaftaran', qty: 1, unit: 'tim', price: 150000),
      const BudgetRow(item: 'Tiket kereta', qty: 3, unit: 'orang', price: 275000),
    ];
    final back = decodeBudget(encodeBudget(rows));
    expect(back.length, 2);
    expect(back[1].subtotal, 825000);
    expect(budgetTotal(back), 975000);
    expect(decodeBudget('rusak'), isEmpty);
    expect(decodeBudget('[{"item":"Cetak","jumlah":"2","harga":"Rp15.000"}]').first.price, 15000);
    expect(encodeBudget(const []), isNull);
  });

  test('format rupiah', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(950), 'Rp950');
    expect(formatRupiah(1250000), 'Rp1.250.000');
    expect(formatRupiah(-5000), '-Rp5.000');
  });

  test('isian laporan', () {
    const meta = ReportMeta(tingkat: 'nasional', kampus: 'Universitas X', nim: {'u1': '2210001', 'u2': ' '});
    final back = ReportMeta.decode(meta.encode());
    expect(back.tingkat, 'nasional');
    expect(back.kampus, 'Universitas X');
    expect(back.nim, {'u1': '2210001'});
    expect(ReportMeta.decode('{"tingkat":"galaksi"}').tingkat, isNull);
    expect(const ReportMeta().encode(), isNull);
  });

  test('teks proposal', () {
    final text = proposalBackground(lomba: 'LKTI X', jenis: 'Karya tulis', penyelenggara: 'BEM Y', tingkat: 'Nasional', tim: 'Hihu');
    expect(text, contains('LKTI X merupakan kompetisi karya tulis tingkat nasional yang diselenggarakan oleh BEM Y.'));
    expect(proposalGoals(lomba: 'LKTI X', target: 'Juara 1').first, 'Mencapai target tim: Juara 1.');
  });
}
```

### `test/schedule_test.dart`
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/schedule.dart';

void main() {
  final now = DateTime(2026, 12, 12, 9);

  test('tunda tugas', () {
    expect(postponeDue(null, now: now), DateTime(2026, 12, 13, 23, 59));
    expect(postponeDue(DateTime(2026, 12, 10, 17), now: now), DateTime(2026, 12, 13, 17));
    expect(postponeDue(DateTime(2026, 12, 12, 23, 59), now: now), DateTime(2026, 12, 13, 23, 59));
    expect(postponeDue(DateTime(2026, 12, 20, 8), now: now), DateTime(2026, 12, 21, 8));
    expect(postponeDue(DateTime(2026, 12, 31, 8), now: now), DateTime(2027, 1, 1, 8));
    expect(postponeLabel(null, now: now), 'Besok');
    expect(postponeLabel(DateTime(2026, 12, 20), now: now), '+1 hari');
  });

  test('deadline persyaratan', () {
    final a = DateTime(2026, 12, 14);
    final b = DateTime(2026, 12, 20);
    expect(effectiveDeadline(taskDue: a, stageDue: b, now: now), a);
    expect(effectiveDeadline(stageDue: b, now: now), b);
    expect(effectiveDeadline(cardStageDues: [DateTime(2026, 12, 1), b, a], now: now), a);
    expect(effectiveDeadline(now: now), isNull);
    expect(daysUntil(DateTime(2026, 12, 15, 1), now: now), 3);
  });
}
```

### `tool/android/kotlin/KalenderHp.kt`
```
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
```

### `tool/android/kotlin/MainActivity.kt`
```
package com.hihu.hihu_lomba

import android.content.pm.PackageManager
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Dipasang oleh tool/patch_android.py (menggantikan MainActivity bawaan Flutter).
// Channel "hihu/widget" dipakai app untuk meminta widget "Tugasku" menggambar ulang.
// Channel "hihu/icon" membaca dan mengganti ikon app (AppIcon.kt).
// Channel "hihu/kalender" menulis jadwal ke kalender HP (KalenderHp.kt).
class MainActivity : FlutterActivity() {
    private var pendingCalendarPermission: MethodChannel.Result? = null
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

    // Akses kalender di luar UI thread; hasilnya dikirim balik di UI thread.
    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        Thread {
            try {
                val value = work()
                main.post { result.success(value) }
            } catch (e: SecurityException) {
                main.post { result.error("izin", "Izin kalender belum diberikan", null) }
            } catch (e: Exception) {
                main.post { result.error("kalender", e.message, null) }
            }
        }.start()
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
    }
}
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

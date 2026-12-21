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

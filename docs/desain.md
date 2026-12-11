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

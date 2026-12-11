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
  const CardTemplate({required this.categories, required this.stages, required this.tasks});

  final List<String> categories;

  /// Tahapan tanpa tanggal; tanggal diisi dari guidebook lomba yang diikuti.
  final List<String> stages;
  final List<TemplateTask> tasks;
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

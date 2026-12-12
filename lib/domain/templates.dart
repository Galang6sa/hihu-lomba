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

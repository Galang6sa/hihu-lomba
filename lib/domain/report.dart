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

/// Layout PDF: Formal kampus (huruf serif, judul di tengah, margin 4-4-3-3),
/// Modern (gaya app), atau Ringkas (1-2 halaman tanpa sampul terpisah).
enum PdfLayout { formal, modern, ringkas }

const pdfLayoutLabels = {
  PdfLayout.formal: 'Formal kampus',
  PdfLayout.modern: 'Modern',
  PdfLayout.ringkas: 'Ringkas',
};

const pdfLayoutHints = {
  PdfLayout.formal: 'Huruf serif mirip Times, judul di tengah, margin 4-4-3-3 cm',
  PdfLayout.modern: 'Rapi berwarna, cocok untuk dibagikan digital',
  PdfLayout.ringkas: '1-2 halaman, tanpa sampul terpisah',
};

/// Kelompok tanda tangan di lembar pengesahan.
const signerGroups = <String, String>{
  'pengusul': 'Pengusul',
  'mengetahui': 'Mengetahui',
  'menyetujui': 'Menyetujui',
};

/// Satu kolom tanda tangan. Nama kosong untuk "Ketua Tim" dan "Pembimbing"
/// diisi otomatis dari data lomba saat PDF dibuat.
class Signer {
  const Signer({required this.jabatan, this.nama = '', this.nomor = '', this.kelompok = 'pengusul'});

  final String jabatan;
  final String nama;
  final String nomor;
  final String kelompok;

  Map<String, String> toJson() => {'jabatan': jabatan, 'nama': nama, 'nomor': nomor, 'kelompok': kelompok};

  static Signer? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final jabatan = raw['jabatan'] is String ? (raw['jabatan'] as String).trim() : '';
    if (jabatan.isEmpty) return null;
    String text(String key) => raw[key] is String ? (raw[key] as String).trim() : '';
    final group = text('kelompok');
    return Signer(
      jabatan: jabatan,
      nama: text('nama'),
      nomor: text('nomor'),
      kelompok: signerGroups.containsKey(group) ? group : 'pengusul',
    );
  }
}

List<Signer> decodeSigners(Object? raw) {
  Object? value = raw;
  if (raw is String) {
    if (raw.isEmpty) return const [];
    try {
      value = jsonDecode(raw);
    } catch (_) {
      return const [];
    }
  }
  return value is List ? value.map(Signer.fromJson).whereType<Signer>().toList() : const [];
}

String? encodeSigners(List<Signer> signers) =>
    signers.isEmpty ? null : jsonEncode([for (final s in signers) s.toJson()]);

/// Susunan awal yang umum dipakai. Jabatan tiap kampus atau sekolah berbeda,
/// jadi ini hanya titik awal yang bisa diubah.
const signerPresets = <String, List<Signer>>{
  'kampus': [
    Signer(jabatan: 'Ketua Tim'),
    Signer(jabatan: 'Dosen Pembimbing'),
    Signer(jabatan: 'Ketua BEM/Himpunan', kelompok: 'mengetahui'),
    Signer(jabatan: 'Wakil Dekan Bidang Kemahasiswaan', kelompok: 'mengetahui'),
    Signer(jabatan: 'Wakil Rektor Bidang Kemahasiswaan', kelompok: 'menyetujui'),
  ],
  'sekolah': [
    Signer(jabatan: 'Ketua Tim'),
    Signer(jabatan: 'Guru Pembimbing'),
    Signer(jabatan: 'Pembina OSIS', kelompok: 'mengetahui'),
    Signer(jabatan: 'Wakil Kepala Sekolah Bidang Kesiswaan', kelompok: 'mengetahui'),
    Signer(jabatan: 'Kepala Sekolah', kelompok: 'menyetujui'),
  ],
};

/// Penanda tangan yang dipakai: milik lomba, lalu bawaan tim, lalu susunan
/// sederhana (ketua, pembimbing, satu pihak yang mengetahui).
List<Signer> resolveSigners({
  required List<Signer> own,
  required List<Signer> teamDefault,
  required String kepada,
}) {
  if (own.isNotEmpty) return own;
  if (teamDefault.isNotEmpty) return teamDefault;
  return [
    const Signer(jabatan: 'Ketua Tim'),
    const Signer(jabatan: 'Dosen Pembimbing'),
    Signer(jabatan: kepada.trim().isEmpty ? 'Pimpinan Bidang Kemahasiswaan' : kepada.trim(), kelompok: 'mengetahui'),
  ];
}

/// Isian laporan yang tidak ada di data lomba (disimpan per lomba).
class ReportMeta {
  const ReportMeta({
    this.tingkat,
    this.kampus = '',
    this.kota = '',
    this.kepada = '',
    this.lokasi = '',
    this.nim = const {},
    this.layout = PdfLayout.modern,
    this.signers = const [],
  });

  /// Layout PDF yang terakhir dipakai.
  final PdfLayout layout;

  /// Penanda tangan khusus lomba ini. Kosong = pakai bawaan tim.
  final List<Signer> signers;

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

  ReportMeta copyWith({
    String? tingkat,
    String? kampus,
    String? kota,
    String? kepada,
    String? lokasi,
    Map<String, String>? nim,
    PdfLayout? layout,
    List<Signer>? signers,
    bool clearTingkat = false,
  }) =>
      ReportMeta(
        tingkat: clearTingkat ? null : (tingkat ?? this.tingkat),
        kampus: kampus ?? this.kampus,
        kota: kota ?? this.kota,
        kepada: kepada ?? this.kepada,
        lokasi: lokasi ?? this.lokasi,
        nim: nim ?? this.nim,
        layout: layout ?? this.layout,
        signers: signers ?? this.signers,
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
      if (layout != PdfLayout.modern) 'layout': layout.name,
      if (signers.isNotEmpty) 'ttd': [for (final x in signers) x.toJson()],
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
        layout: PdfLayout.values.where((l) => l.name == m['layout']).firstOrNull ?? PdfLayout.modern,
        signers: decodeSigners(m['ttd']),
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

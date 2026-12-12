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
    {"nama": "Pendaftaran & pengumpulan abstrak", "mulai": "2026-12-07", "deadline": "2026-12-20", "jam": "23:59",
     "berkas": ["Abstrak"],
     "kriteria": [{"nama": "Kesesuaian tema", "bobot": 40, "catatan": ""}]}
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
- "mulai" diisi jika tahap punya periode (mis. pendaftaran 7-20 Desember); kosongkan jika hanya ada satu tanggal.
- Jangan mengarang. Jika informasi tidak ada di guidebook, kosongkan teksnya atau gunakan [].
- "bobot" berupa angka persen tanpa tanda %. Kosongkan (null) jika guidebook tidak menyebut bobot.
- Urutkan tahapan dari yang paling awal.
- "persyaratan" berisi dokumen administrasi peserta; "berkas_wajib" berisi karya yang dikumpulkan.
- Jika tiap tahap dinilai dengan kriteria berbeda (mis. penyisihan menilai abstrak, final menilai presentasi),
  isi "kriteria" di dalam tahap itu. "kriteria" di luar tahapan hanya untuk kriteria yang berlaku umum.
- "berkas" di dalam tahap berisi karya yang dikumpulkan pada tahap itu.

Guidebook:
''';

class ImportedStage {
  const ImportedStage(this.title, this.due, {this.start, this.criteria = const [], this.deliverables = const []});

  final String title;

  /// Awal periode tahap (awal hari, waktu lokal). Null = hanya deadline.
  final DateTime? start;

  /// Waktu lokal. Jam 23.59 berarti hanya tanggal (deadline akhir hari).
  final DateTime? due;

  /// Kriteria penilaian khusus tahap ini (kalau berbeda antar tahap).
  final List<CriteriaRow> criteria;

  /// Berkas yang dikumpulkan di tahap ini.
  final List<String> deliverables;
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

/// JSON dari AI sering sedikit menyimpang: tanda kutip miring, koma di akhir
/// daftar, atau komentar //. Coba baca apa adanya dulu, lalu versi yang
/// dirapikan. Null jika tetap tidak terbaca.
Object? lenientJsonDecode(String text) {
  try {
    return jsonDecode(text);
  } on FormatException {
    // lanjut ke versi yang dirapikan
  }
  var t = text
      .replaceAll(RegExp(r'[\u201C\u201D\u201E\u201F\u2033]'), '"')
      .replaceAll(RegExp(r'[\u2018\u2019]'), "'")
      .replaceAll('\u00A0', ' ');
  // Komentar // sampai akhir baris (di luar string, cukup untuk jawaban AI).
  t = t.split('\n').map((line) {
    final i = line.indexOf(RegExp(r'(^|[\s,\[{])//'));
    return i < 0 ? line : line.substring(0, line.indexOf('//', i));
  }).join('\n');
  // Koma sebelum ] atau }.
  t = t.replaceAllMapped(RegExp(r',(\s*[\]}])'), (m) => m.group(1)!);
  try {
    return jsonDecode(t);
  } on FormatException {
    return null;
  }
}

/// Membaca jawaban AI. Boleh berisi teks lain atau pagar ```json; yang dipakai
/// adalah objek JSON pertama sampai kurung kurawal terakhir.
GuidebookImport parseGuidebookJson(String raw) {
  final start = raw.indexOf('{');
  final end = raw.lastIndexOf('}');
  if (start < 0 || end <= start) {
    throw const FormatException('Tidak ada JSON di teks itu. Tempel seluruh jawaban AI, termasuk tanda { dan }.');
  }
  final Object? decoded = lenientJsonDecode(raw.substring(start, end + 1));
  if (decoded == null) {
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
        final due = parseImportDate(_text(s['deadline'] ?? s['tanggal']), _text(s['jam']));
        final rawStart = parseImportDate(_text(s['mulai'] ?? s['start']), '00:00');
        final start = rawStart != null && due != null && rawStart.isBefore(due) ? rawStart : null;
        final rawStageCriteria = s['kriteria'] ?? s['criteria'];
        stages.add(ImportedStage(
          name,
          due,
          start: start,
          criteria: rawStageCriteria is List
              ? rawStageCriteria.map(CriteriaRow.fromJson).whereType<CriteriaRow>().toList()
              : const [],
          deliverables: _strings(s['berkas'] ?? s['berkas_wajib']),
        ));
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

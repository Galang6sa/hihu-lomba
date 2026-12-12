/// Susun to-do dengan AI pilihan pengguna, tanpa API key di app: app
/// menyiapkan prompt berisi data lomba, pengguna menempel jawabannya, lalu
/// memilih tugas mana yang ditambahkan.
library;

import 'guidebook_import.dart';
import 'labels.dart';

/// Fokus prompt.
enum TodoFocus { tahap, berkas, presentasi, bebas }

const todoFocusLabels = {
  TodoFocus.tahap: 'Strategi tahap aktif',
  TodoFocus.berkas: 'Persiapan berkas',
  TodoFocus.presentasi: 'Latihan final/presentasi',
  TodoFocus.bebas: 'Bebas',
};

const _focusText = {
  TodoFocus.tahap:
      'Susun rencana kerja tim untuk TAHAP AKTIF sampai deadline-nya: riset, penulisan/pembuatan, review, dan pengumpulan. '
          'Selaraskan dengan kriteria penilaian tahap itu supaya bagian yang bobotnya besar dikerjakan lebih awal.',
  TodoFocus.berkas:
      'Fokus pada persiapan berkas: dokumen administrasi, karya yang dikumpulkan, format, tanda tangan, dan pengecekan akhir. '
          'Sisakan waktu cadangan sebelum deadline.',
  TodoFocus.presentasi:
      'Fokus pada persiapan final/presentasi: slide, naskah, pembagian peran bicara, latihan dengan timer, simulasi tanya jawab, '
          'dan gladi.',
  TodoFocus.bebas: 'Susun to-do yang paling membantu tim menang, sesuai data di bawah.',
};

class AiTask {
  AiTask({required this.title, this.stage, this.category, this.assignee, this.start, this.due, this.note = ''});

  final String title;
  final String? stage;
  final String? category;
  final String? assignee;
  final DateTime? start;
  final DateTime? due;
  final String note;
}

String buildTodoPrompt({
  required TodoFocus focus,
  required Map<String, dynamic> card,
  required List<Map<String, dynamic>> stages,
  required String? activeStageId,
  required List<String> categories,
  required List<String> members,
  required List<String> existingTasks,
  String extra = '',
  DateTime? now,
}) {
  final today = now ?? DateTime.now();
  String date(DateTime? d) => d == null
      ? '-'
      : '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  final b = StringBuffer()
    ..writeln('Kamu membantu tim mahasiswa menyusun to-do lomba untuk aplikasi Hihu Lomba.')
    ..writeln(_focusText[focus])
    ..writeln()
    ..writeln('Jawab HANYA dengan satu blok JSON (tanpa penjelasan lain) dengan bentuk persis seperti ini:')
    ..writeln('```json')
    ..writeln('{')
    ..writeln('  "tugas": [')
    ..writeln('    {"judul": "Kata kerja + hasil yang jelas, maks. 80 huruf", "tahap": "Nama tahap persis seperti di data",')
    ..writeln('     "kategori": "Salah satu kategori di data atau kosong", "pj": "Nama anggota persis seperti di data atau kosong",')
    ..writeln('     "mulai": "YYYY-MM-DD", "tenggat": "YYYY-MM-DD", "catatan": "Satu kalimat cara mengerjakan"}')
    ..writeln('  ]')
    ..writeln('}')
    ..writeln('```')
    ..writeln('Aturan:')
    ..writeln('- 6 sampai 15 tugas, urut dari yang dikerjakan paling awal.')
    ..writeln('- Tenggat tidak boleh melewati deadline tahapnya. Sisakan 1-2 hari cadangan sebelum deadline.')
    ..writeln('- Bagi beban rata antar anggota. Jangan mengulang tugas yang sudah ada.')
    ..writeln('- Hari ini ${date(today)}. Jangan memberi tenggat sebelum hari ini.')
    ..writeln()
    ..writeln('DATA LOMBA')
    ..writeln('Nama: ${card['title'] ?? '-'}')
    ..writeln('Jenis: ${card['kind'] ?? '-'}');
  void line(String label, Object? value) {
    final v = '${value ?? ''}'.trim();
    if (v.isNotEmpty) b.writeln('$label: $v');
  }

  line('Penyelenggara', card['organizer']);
  line('Ide/judul utama', card['main_idea']);
  line('Target tim', card['target']);
  line('Catatan kriteria', card['criteria']);
  final general = decodeCriteria(card['criteria_table'] as String?);
  if (general.isNotEmpty) {
    b.writeln('Kriteria umum: ${general.map((c) => '${c.name}${c.weight == null ? '' : ' ${formatWeight(c.weight)}%'}').join('; ')}');
  }
  b
    ..writeln()
    ..writeln('TAHAPAN');
  for (final s in stages) {
    final active = s['id'] == activeStageId;
    final start = parseTime(s['starts_at']);
    final due = parseTime(s['due_at']);
    b.writeln('- ${s['title']}${active ? ' (TAHAP AKTIF)' : ''}: '
        '${start == null ? '' : 'mulai ${date(start)}, '}deadline ${date(due)}'
        '${s['outcome'] == null ? '' : ', hasil: ${s['outcome']}'}');
    final goal = '${s['goal'] ?? ''}'.trim();
    if (goal.isNotEmpty) b.writeln('  Goal tim: $goal');
    final criteria = decodeCriteria(s['criteria_table'] as String?);
    if (criteria.isNotEmpty) {
      b.writeln('  Kriteria tahap: ${criteria.map((c) => '${c.name}${c.weight == null ? '' : ' ${formatWeight(c.weight)}%'}').join('; ')}');
    }
  }
  b
    ..writeln()
    ..writeln('Kategori: ${categories.isEmpty ? '-' : categories.join(', ')}')
    ..writeln('Anggota: ${members.isEmpty ? '-' : members.join(', ')}')
    ..writeln('Tugas yang sudah ada: ${existingTasks.isEmpty ? '-' : existingTasks.take(60).join('; ')}');
  if (extra.trim().isNotEmpty) {
    b
      ..writeln()
      ..writeln('Konteks tambahan dari tim: ${extra.trim()}');
  }
  return b.toString();
}

/// Membaca jawaban AI (boleh ada teks lain atau pagar ```json).
List<AiTask> parseTodoJson(String raw) {
  final start = raw.indexOf('{');
  final end = raw.lastIndexOf('}');
  if (start < 0 || end <= start) {
    throw const FormatException('Tidak ada JSON di teks itu. Tempel seluruh jawaban AI, termasuk tanda { dan }.');
  }
  final decoded = lenientJsonDecode(raw.substring(start, end + 1));
  if (decoded is! Map) {
    throw const FormatException('JSON-nya rusak atau terpotong. Minta AI mengulang jawabannya, lalu tempel lagi.');
  }
  final list = decoded['tugas'] ?? decoded['tasks'];
  if (list is! List) throw const FormatException('Tidak ada daftar "tugas" di jawaban AI.');
  String? opt(Object? v) {
    final t = v == null ? '' : '$v'.trim();
    return t.isEmpty ? null : t;
  }

  final tasks = <AiTask>[];
  for (final item in list) {
    if (item is! Map) continue;
    final title = opt(item['judul'] ?? item['title']);
    if (title == null) continue;
    final due = parseImportDate(opt(item['tenggat'] ?? item['deadline']), null);
    final start = parseImportDate(opt(item['mulai'] ?? item['start']), '00:00');
    tasks.add(AiTask(
      title: title.length > 200 ? title.substring(0, 200) : title,
      stage: opt(item['tahap'] ?? item['stage']),
      category: opt(item['kategori'] ?? item['category']),
      assignee: opt(item['pj'] ?? item['assignee']),
      start: start != null && due != null && start.isAfter(due) ? null : start,
      due: due,
      note: opt(item['catatan'] ?? item['note']) ?? '',
    ));
  }
  if (tasks.isEmpty) throw const FormatException('Jawaban terbaca, tapi tidak ada tugas di dalamnya.');
  return tasks;
}

/// Pencocokan nama longgar (huruf kecil, tanpa spasi berlebih).
String? matchName(String? wanted, Map<String, String> byName) {
  if (wanted == null) return null;
  final key = wanted.trim().toLowerCase();
  if (byName.containsKey(key)) return byName[key];
  for (final e in byName.entries) {
    if (e.key.startsWith(key) || key.startsWith(e.key)) return e.value;
  }
  return null;
}

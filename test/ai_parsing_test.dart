import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/guidebook_import.dart';
import 'package:hihu_lomba/domain/todo_ai.dart';

void main() {
  test('JSON longgar: kutip miring, komentar, koma di akhir', () {
    const raw = '{\n  “nama”: “Final”, // tahap terakhir\n  "url": "https://contoh.id/a",\n  "angka": [1, 2,],\n}';
    final value = lenientJsonDecode(raw) as Map;
    expect(value['nama'], 'Final');
    expect(value['url'], 'https://contoh.id/a');
    expect(value['angka'], [1, 2]);
    expect(lenientJsonDecode('{"rusak": '), isNull);
  });

  test('kriteria dan berkas dibaca per tahap', () {
    final r = parseGuidebookJson('''{"nama_lomba": "Lomba X", "tahapan": [
      {"nama": "Penyisihan", "deadline": "2026-12-20",
       "kriteria": [{"nama": "Orisinalitas", "bobot": "40%"}], "berkas": ["Abstrak", ""]},
      {"nama": "Final", "deadline": "2027-01-10", "kriteria": [{"nama": "Presentasi", "bobot": 60}]}
    ]}''');
    expect(r.stages.first.title, 'Penyisihan');
    expect(r.stages.first.criteria.single.name, 'Orisinalitas');
    expect(r.stages.first.criteria.single.weight, 40);
    expect(r.stages.first.deliverables, ['Abstrak']);
    expect(r.stages.last.criteria.single.name, 'Presentasi');
    expect(r.stages.last.deliverables, isEmpty);
  });

  test('to-do dari AI: tanggal, tahap, dan PJ', () {
    final tasks = parseTodoJson('''Ini daftarnya:
```json
{"tugas": [
  {"judul": "Riset juara tahun lalu", "tahap": "Penyisihan", "pj": "Ayu", "mulai": "2026-12-01", "tenggat": "2026-12-05"},
  {"judul": "Desain poster", "tenggat": "2026-12-03", "mulai": "2026-12-09"},
  {"judul": ""},
]}
```''');
    expect(tasks.length, 2);
    expect(tasks.first.title, 'Riset juara tahun lalu');
    expect(tasks.first.stage, 'Penyisihan');
    expect(tasks.first.assignee, 'Ayu');
    expect(tasks.first.start, DateTime(2026, 12, 1));
    expect(tasks.first.due, DateTime(2026, 12, 5, 23, 59));
    // Mulai setelah tenggat diabaikan.
    expect(tasks.last.start, isNull);
    expect(() => parseTodoJson('tidak ada json'), throwsFormatException);
    expect(() => parseTodoJson('{"tugas": []}'), throwsFormatException);
  });

  test('nama dicocokkan longgar', () {
    const names = {'ayu lestari': 'u1', 'budi': 'u2'};
    expect(matchName('Ayu', names), 'u1');
    expect(matchName(' BUDI ', names), 'u2');
    expect(matchName('Citra', names), isNull);
    expect(matchName(null, names), isNull);
  });
}

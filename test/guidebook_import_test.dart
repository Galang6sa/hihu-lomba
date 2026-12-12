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
    {"nama": "Abstrak", "mulai": "2026-12-07", "deadline": "2026-12-20"}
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
    expect(r.stages.first.start, DateTime(2026, 12, 7));
    expect(r.stages.last.due, DateTime(2027, 1, 20, 8, 0));
    expect(r.stages.last.start, isNull);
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

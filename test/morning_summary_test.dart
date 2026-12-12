import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/morning_summary.dart';

void main() {
  final day = DateTime(2026, 12, 14);

  test('hari tanpa tenggat tidak dikirim', () {
    expect(
      morningSummary(day: day, tasks: [('Video', DateTime(2026, 12, 20))], stages: [('Final', DateTime(2027, 1, 5))]),
      isNull,
    );
  });

  test('tenggat hari ini, tugas lewat, dan tahap dekat', () {
    final r = morningSummary(
      day: day,
      tasks: [
        ('Desain poster', DateTime(2026, 12, 14, 20)),
        ('Naskah', DateTime(2026, 12, 14, 23, 59)),
        ('Revisi abstrak', DateTime(2026, 12, 12)),
        ('Tanpa tanggal', null),
      ],
      stages: [('Penyisihan', DateTime(2026, 12, 16, 23, 59)), ('Final', DateTime(2027, 1, 5))],
    )!;
    expect(r.$1, '2 tugas bertenggat hari ini');
    expect(r.$2, 'Desain poster, Naskah. 1 lewat tenggat. Tahap: Penyisihan 2 hari lagi.');
  });

  test('hanya tugas lewat', () {
    final r = morningSummary(day: day, tasks: [('Revisi', DateTime(2026, 12, 1))], stages: const [])!;
    expect(r.$1, '1 tugas lewat tenggat');
  });
}

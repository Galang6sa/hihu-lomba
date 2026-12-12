import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/schedule.dart';

void main() {
  final now = DateTime(2026, 12, 12, 9);

  test('tunda tugas', () {
    expect(postponeDue(null, now: now), DateTime(2026, 12, 13, 23, 59));
    expect(postponeDue(DateTime(2026, 12, 10, 17), now: now), DateTime(2026, 12, 13, 17));
    expect(postponeDue(DateTime(2026, 12, 12, 23, 59), now: now), DateTime(2026, 12, 13, 23, 59));
    expect(postponeDue(DateTime(2026, 12, 20, 8), now: now), DateTime(2026, 12, 21, 8));
    expect(postponeDue(DateTime(2026, 12, 31, 8), now: now), DateTime(2027, 1, 1, 8));
    expect(postponeLabel(null, now: now), 'Besok');
    expect(postponeLabel(DateTime(2026, 12, 20), now: now), '+1 hari');
  });

  test('deadline persyaratan', () {
    final a = DateTime(2026, 12, 14);
    final b = DateTime(2026, 12, 20);
    expect(effectiveDeadline(taskDue: a, stageDue: b, now: now), a);
    expect(effectiveDeadline(stageDue: b, now: now), b);
    expect(effectiveDeadline(cardStageDues: [DateTime(2026, 12, 1), b, a], now: now), a);
    expect(effectiveDeadline(now: now), isNull);
    expect(daysUntil(DateTime(2026, 12, 15, 1), now: now), 3);
  });
}

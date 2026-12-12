import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/labels.dart';

void main() {
  test('periode tahap ditulis ringkas', () {
    expect(formatPeriod(DateTime(2026, 9, 7), DateTime(2026, 9, 14, 23, 59)), '7–14 Sep 2026');
    expect(formatPeriod(DateTime(2026, 9, 28), DateTime(2026, 10, 3)), '28 Sep – 3 Okt 2026');
    expect(formatPeriod(DateTime(2026, 12, 28), DateTime(2027, 1, 4)), '28 Des 2026 – 4 Jan 2027');
    expect(formatPeriod(null, DateTime(2026, 9, 14)), '14 Sep 2026');
    expect(formatPeriod(DateTime(2026, 9, 14, 8), DateTime(2026, 9, 14, 23, 59)), '14 Sep 2026');
  });
}

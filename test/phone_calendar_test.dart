import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/services/phone_calendar.dart';

void main() {
  test('periode jadi acara seharian lintas hari', () {
    final e = calendarEventFor(key: 'a', title: 'Pendaftaran', lomba: 'LKTI', start: DateTime(2026, 9, 7), due: DateTime(2026, 9, 14, 23, 59));
    expect(e.allDay, isTrue);
    final m = e.toMap();
    expect(m['mulai'], DateTime.utc(2026, 9, 7).millisecondsSinceEpoch);
    expect(m['selesai'], DateTime.utc(2026, 9, 15).millisecondsSinceEpoch);
  });

  test('deadline berjam jadi acara 30 menit', () {
    final due = DateTime(2026, 9, 14, 17);
    final e = calendarEventFor(key: 'b', title: 'Kumpul abstrak', lomba: 'LKTI', due: due, reminderMinutes: 60);
    expect(e.allDay, isFalse);
    expect(e.toMap()['mulai'], due.subtract(const Duration(minutes: 30)).millisecondsSinceEpoch);
    expect(e.toMap()['pengingat'], 60);
  });

  test('deadline 23:59 jadi acara seharian', () {
    expect(calendarEventFor(key: 'c', title: 'X', lomba: 'Y', due: DateTime(2026, 9, 14, 23, 59)).allDay, isTrue);
  });
}

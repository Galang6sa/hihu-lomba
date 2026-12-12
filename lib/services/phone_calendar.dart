import 'dart:io';

import 'package:flutter/services.dart';

/// Menulis tahap dan tugas langsung ke kalender HP (Android, butuh izin
/// kalender yang diminta saat dipakai). Acara yang sama diperbarui, tidak dobel.

const _channel = MethodChannel('hihu/kalender');

bool get canUsePhoneCalendar => Platform.isAndroid;

class PhoneCalendar {
  const PhoneCalendar({required this.id, required this.name, this.account, required this.color, required this.primary});

  final int id;
  final String name;
  final String? account;
  final int color;
  final bool primary;
}

class CalendarEvent {
  const CalendarEvent({
    required this.key,
    required this.title,
    required this.start,
    required this.end,
    this.description = '',
    this.allDay = false,
    this.reminderMinutes,
  });

  /// Kunci tetap per item (mis. "tahap:<id>") supaya menambah ulang memperbarui acara.
  final String key;
  final String title;
  final String description;
  final DateTime start;

  /// Untuk acara seharian: hari terakhir (inklusif).
  final DateTime end;
  final bool allDay;
  final int? reminderMinutes;

  Map<String, Object?> toMap() {
    final int startMs;
    final int endMs;
    if (allDay) {
      // Acara seharian: tengah malam UTC, akhir = hari sesudahnya.
      startMs = DateTime.utc(start.year, start.month, start.day).millisecondsSinceEpoch;
      endMs = DateTime.utc(end.year, end.month, end.day + 1).millisecondsSinceEpoch;
    } else {
      startMs = start.millisecondsSinceEpoch;
      endMs = (end.isAfter(start) ? end : start.add(const Duration(minutes: 30))).millisecondsSinceEpoch;
    }
    return {
      'kunci': key,
      'judul': title,
      'deskripsi': description,
      'mulai': startMs,
      'selesai': endMs,
      'seharian': allDay,
      'pengingat': reminderMinutes,
    };
  }
}

/// Acara untuk satu tahap/tugas: periode → seharian dari mulai sampai deadline;
/// deadline 23:59 → seharian di hari itu; deadline berjam → 30 menit sebelum jamnya.
CalendarEvent calendarEventFor({
  required String key,
  required String title,
  required String lomba,
  required DateTime due,
  DateTime? start,
  int? reminderMinutes,
}) {
  final multiDay = start != null &&
      DateTime(start.year, start.month, start.day).isBefore(DateTime(due.year, due.month, due.day));
  final description = '$lomba · dari Hihu Lomba';
  if (multiDay) {
    return CalendarEvent(key: key, title: title, description: description, start: start, end: due, allDay: true,
        reminderMinutes: reminderMinutes);
  }
  if (due.hour == 23 && due.minute == 59) {
    return CalendarEvent(key: key, title: title, description: description, start: due, end: due, allDay: true,
        reminderMinutes: reminderMinutes);
  }
  return CalendarEvent(
    key: key,
    title: title,
    description: description,
    start: due.subtract(const Duration(minutes: 30)),
    end: due,
    reminderMinutes: reminderMinutes,
  );
}

/// Meminta izin kalender jika belum ada. False = ditolak.
Future<bool> requestCalendarPermission() async => await _channel.invokeMethod<bool>('izin') ?? false;

Future<List<PhoneCalendar>> phoneCalendars() async {
  final list = await _channel.invokeListMethod<Map<Object?, Object?>>('daftar') ?? const [];
  return [
    for (final m in list)
      PhoneCalendar(
        id: (m['id'] as num).toInt(),
        name: m['nama'] as String? ?? 'Kalender',
        account: m['akun'] as String?,
        color: (m['warna'] as num?)?.toInt() ?? 0xFF3760F9,
        primary: m['utama'] == true,
      ),
  ];
}

/// Mengembalikan (ditambah, diperbarui).
Future<(int, int)> addToPhoneCalendar(int calendarId, List<CalendarEvent> events) async {
  final result = await _channel.invokeMapMethod<String, Object?>('tambah', {
    'kalender': calendarId,
    'acara': [for (final e in events) e.toMap()],
  });
  return (((result?['ditambah'] as num?) ?? 0).toInt(), ((result?['diperbarui'] as num?) ?? 0).toInt());
}

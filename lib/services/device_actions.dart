import 'package:android_intent_plus/android_intent.dart';
import 'package:url_launcher/url_launcher.dart';

/// "Tambah ke kalender" dan "Pasang alarm" diserahkan ke app bawaan HP,
/// jadi app ini tidak perlu izin kalender atau alarm tepat waktu.

/// Membuka app kalender dengan acara yang sudah terisi. Jika HP tidak punya
/// app kalender yang menerima intent ini, dibuka lewat Google Calendar web.
///
/// Deadline yang hanya bertanggal (jam 23.59) dijadikan acara sehari penuh.
Future<void> addToCalendar({
  required String title,
  required DateTime start,
  Duration length = const Duration(hours: 1),
  String? details,
}) async {
  final local = start.toLocal();
  final allDay = local.hour == 23 && local.minute == 59;
  final begin = allDay ? DateTime.utc(local.year, local.month, local.day) : local;
  final end = allDay ? begin.add(const Duration(days: 1)) : local.add(length);
  try {
    await AndroidIntent(
      action: 'android.intent.action.INSERT',
      data: 'content://com.android.calendar/events',
      arguments: <String, dynamic>{
        'title': title,
        'beginTime': begin.millisecondsSinceEpoch,
        'endTime': end.millisecondsSinceEpoch,
        'allDay': allDay,
        if (details != null) 'description': details,
      },
    ).launch();
  } catch (_) {
    String stamp(DateTime t) =>
        t.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'), '').replaceAll(RegExp(r'\.\d+'), '');
    String day(DateTime t) => '${t.year}${t.month.toString().padLeft(2, '0')}${t.day.toString().padLeft(2, '0')}';
    final uri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': title,
      'dates': allDay ? '${day(begin)}/${day(end)}' : '${stamp(begin)}/${stamp(end)}',
      if (details != null) 'details': details,
    });
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw StateError('Tidak ada app kalender yang bisa dibuka.');
  }
}

/// Alarm hanya masuk akal untuk deadline dalam 24 jam ke depan, karena app jam
/// hanya menyimpan jam dan menit (alarm berbunyi di hari terdekat).
bool canSetAlarmFor(DateTime due) {
  final diff = due.difference(DateTime.now());
  return diff > const Duration(minutes: 70) && diff <= const Duration(hours: 24);
}

/// Membuka app jam dengan alarm satu jam sebelum deadline.
Future<void> setAlarmBefore(DateTime due, String message) async {
  final at = due.toLocal().subtract(const Duration(hours: 1));
  try {
    await AndroidIntent(
      action: 'android.intent.action.SET_ALARM',
      arguments: <String, dynamic>{
        'android.intent.extra.alarm.HOUR': at.hour,
        'android.intent.extra.alarm.MINUTES': at.minute,
        'android.intent.extra.alarm.MESSAGE': message,
        'android.intent.extra.alarm.SKIP_UI': false,
      },
    ).launch();
  } catch (_) {
    throw StateError('App jam di HP ini tidak bisa dibuka.');
  }
}

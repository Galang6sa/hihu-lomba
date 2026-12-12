import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/morning_summary.dart';
import '../domain/schedule.dart';
import 'app_events.dart';
import 'widget_sync.dart';

/// Pengingat deadline lokal: dijadwalkan di HP, jadi tetap jalan tanpa sinyal
/// dan tanpa server. Memakai jadwal tidak tepat waktu (bisa mundur beberapa
/// menit) supaya tidak perlu izin alarm tepat waktu.
///
/// Pengaturan (di layar Akun): nyala/mati, jam pengingat, dan berapa hari
/// sebelum deadline. Setiap tugasku dan tahap lomba yang bertanggal dapat dua
/// pengingat: H-n dan hari-H, pada jam yang dipilih.

const settingReminders = 'pengingat';
const settingReminderHour = 'pengingat_jam';
const settingReminderDays = 'pengingat_hari';

/// Jam ringkasan pagi ('5'..'9'), atau 'mati'. Bawaan: jam 6.
const settingMorningSummary = 'ringkasan_pagi';


const _maxScheduled = 60;

final _plugin = FlutterLocalNotificationsPlugin();
bool _ready = false;
StreamSubscription<Object?>? _watch;
Timer? _debounce;

/// Kanal notifikasi per jenis: tiap jenis bisa dimatikan sendiri di
/// pengaturan notifikasi HP. Push dari server memakai id kanal yang sama.
const _channels = <String, (String, String, String)>{
  'tugas': ('tugas', 'Tugas untukmu', 'Tugas baru yang ditugaskan kepadamu'),
  'review': ('review', 'Review dan masukan', 'Permintaan review dan masukan pembimbing'),
  'sebutan': ('sebutan', 'Sebutan di catatan', 'Saat namamu disebut di catatan tim'),
  'deadline': ('deadline', 'Pengingat deadline', 'Tugas dan tahap lomba yang mendekati deadline'),
  'kesiapan': ('kesiapan', 'Cek kesiapan', 'Persyaratan yang belum ada berkasnya, H-3'),
  'ringkasan': ('ringkasan', 'Ringkasan pagi', 'Satu ringkasan tugas setiap pagi'),
};

AndroidNotificationDetails _details(String kind, {String? group, bool taskActions = false}) {
  final c = _channels[kind] ?? _channels['tugas']!;
  final quiet = kind == 'ringkasan';
  return AndroidNotificationDetails(
    c.$1,
    c.$2,
    channelDescription: c.$3,
    importance: quiet ? Importance.defaultImportance : Importance.high,
    priority: quiet ? Priority.defaultPriority : Priority.high,
    // Dikelompokkan per lomba supaya tidak membanjiri layar.
    groupKey: group == null ? null : 'hihu.lomba.$group',
    actions: taskActions
        ? const [
            AndroidNotificationAction('selesai', 'Selesai', showsUserInterface: true),
            AndroidNotificationAction('tunda', 'Tunda besok', showsUserInterface: true),
          ]
        : null,
  );
}

/// Diisi HomeShell: pesan setelah tombol di notifikasi ditekan.
void Function(String message)? onReminderAction;

Future<void> _runAction(String action, String taskId) async {
  try {
    if (action == 'selesai') {
      await taskRepo.setDone(taskId, true);
      onReminderAction?.call('Tugas ditandai selesai');
    } else {
      final row = await db.getOptional('SELECT due_at FROM tasks WHERE id = ?', [taskId]);
      final next = postponeDue(parseTime(row?['due_at']));
      await taskRepo.setDue(taskId, next);
      onReminderAction?.call('Tugas ditunda ke ${formatDate(next, withTime: next.hour != 23)}');
    }
  } catch (e) {
    onReminderAction?.call('Aksi dari notifikasi gagal. Buka tugasnya di app.');
  }
}

void _onResponse(NotificationResponse response) {
  final target = OpenTarget.decode(response.payload);
  final action = response.actionId;
  if ((action == 'selesai' || action == 'tunda') && target?.taskId != null) {
    unawaited(_runAction(action!, target!.taskId!));
    return;
  }
  _openPayload(response.payload);
}

void _openPayload(String? payload) {
  if (payload != null && payload.isNotEmpty) pendingOpenCard.value = payload;
}

/// Dipanggil sekali saat app dibuka.
Future<void> initReminders() async {
  if (_ready) return;
  try {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher_monochrome'),
      ),
      onDidReceiveNotificationResponse: _onResponse,
    );
    // Kanal dibuat di awal supaya push dari server langsung masuk kanal yang benar.
    for (final c in _channels.values) {
      await _android?.createNotificationChannel(AndroidNotificationChannel(
        c.$1,
        c.$2,
        description: c.$3,
        importance: c.$1 == 'ringkasan' ? Importance.defaultImportance : Importance.high,
      ));
    }
    await _android?.deleteNotificationChannel(channelId: 'aktivitas');
    final launch = await _plugin.getNotificationAppLaunchDetails();
    final response = launch?.notificationResponse;
    if ((launch?.didNotificationLaunchApp ?? false) && response != null) _onResponse(response);
    _ready = true;
  } catch (e) {
    debugPrint('Pengingat tidak aktif: $e');
  }
}

AndroidFlutterLocalNotificationsPlugin? get _android =>
    _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

/// Apakah notifikasi diizinkan di setelan HP.
Future<bool> notificationsAllowed() async => (await _android?.areNotificationsEnabled()) ?? false;

/// Meminta izin notifikasi (Android 13+). Mengembalikan true jika diizinkan.
Future<bool> requestNotificationPermission() async =>
    (await _android?.requestNotificationsPermission()) ?? false;

Future<void> openNotificationSettings() async {
  try {
    await _plugin.openAppNotificationSettings();
  } catch (_) {
    // Tidak didukung di HP ini.
  }
}

/// Menampilkan notifikasi segera (mis. push yang masuk saat app terbuka).
Future<void> showActivityNotification({required String title, required String body, OpenTarget? target, String? kind}) async {
  if (!_ready) return;
  await _plugin.show(
    id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 30),
    title: title,
    body: body,
    notificationDetails: NotificationDetails(android: _details(kind ?? 'tugas', group: target?.cardId)),
    payload: target?.encode(),
  );
}

/// Mulai menyesuaikan jadwal pengingat setiap kali tugas, tahap, atau
/// pengaturannya berubah. Dipanggil setelah login.
void startReminderSync() {
  _watch?.cancel();
  _watch = db
      .watch('''
        SELECT (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM tasks) AS t,
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM card_stages) AS s,
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM cards) AS c,
               (SELECT COUNT(*) || ':' || COALESCE(MAX(updated_at), '') FROM files) AS f,
               (SELECT group_concat(id || '=' || value) FROM app_settings) AS g
      ''')
      .listen((_) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(seconds: 3), () => unawaited(rescheduleReminders()));
  });
}

/// Berhenti dan menghapus semua jadwal (saat logout).
Future<void> stopReminders() async {
  await _watch?.cancel();
  _watch = null;
  _debounce?.cancel();
  if (_ready) await _plugin.cancelAllPendingNotifications();
}

class _Item {
  const _Item(this.when, this.title, this.body, this.cardId, {this.taskId, this.kind = 'deadline', this.taskActions = false});

  final DateTime when;
  final String title;
  final String body;

  /// null untuk ringkasan pagi (ketukan membuka layar Hari ini).
  final String? cardId;
  final String? taskId;

  /// Kanal notifikasi: deadline, kesiapan, atau ringkasan.
  final String kind;

  /// Tombol "Selesai" dan "Tunda besok" (tugas tanpa wajib lampiran).
  final bool taskActions;
}

/// Menyusun ulang semua jadwal pengingat dari data di HP.
Future<void> rescheduleReminders() async {
  // Widget layar utama ikut diperbarui setiap data tugas berubah.
  unawaited(updateHomeWidget());
  if (!_ready || currentUserId == null) return;
  try {
    await _plugin.cancelAllPendingNotifications();
    final enabled = (await accountRepo.getSetting(settingReminders)) != 'mati';
    if (!enabled) return;
    final hour = int.tryParse(await accountRepo.getSetting(settingReminderHour) ?? '') ?? 7;
    final days = int.tryParse(await accountRepo.getSetting(settingReminderDays) ?? '') ?? 1;

    final tasks = await db.getAll('''
      SELECT t.id, t.title, t.due_at, t.card_id, t.requires_attachment, c.title AS card_title
      FROM tasks t JOIN cards c ON c.id = t.card_id
      WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL AND t.due_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL
    ''', [currentUserId]);
    final stages = await db.getAll('''
      SELECT s.title, s.due_at, s.card_id, c.title AS card_title
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE s.outcome IS NULL AND s.due_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
    ''');

    final now = DateTime.now();
    final items = <_Item>[];
    void plan(String title, String lomba, Object? dueRaw, String cardId, String kind, {String? taskId, bool actions = false}) {
      final due = parseTime(dueRaw);
      if (due == null || due.isBefore(now)) return;
      final day = DateTime(due.year, due.month, due.day, hour);
      final early = day.subtract(Duration(days: days));
      for (final when in {if (days > 0) early, day}) {
        if (when.isAfter(now.add(const Duration(minutes: 1))) && when.isBefore(due)) {
          // Teks dihitung dari saat notifikasi muncul, bukan saat dijadwalkan.
          final gap = DateTime(due.year, due.month, due.day).difference(DateTime(when.year, when.month, when.day)).inDays;
          final rel = switch (gap) { 0 => 'Hari ini', 1 => 'Besok', _ => '$gap hari lagi' };
          items.add(_Item(when, '$kind: $title', '$rel, ${formatDate(due, withTime: true)} · $lomba', cardId,
              taskId: taskId, taskActions: actions));
        }
      }
    }

    for (final t in tasks) {
      plan(t['title'] as String? ?? 'Tugas', t['card_title'] as String? ?? 'Lomba', t['due_at'], t['card_id'] as String,
          'Tugas', taskId: t['id'] as String?, actions: (t['requires_attachment'] as int? ?? 0) == 0);
    }
    for (final s in stages) {
      plan(s['title'] as String? ?? 'Tahap', s['card_title'] as String? ?? 'Lomba', s['due_at'], s['card_id'] as String,
          'Tahap');
    }

    // Awal periode tahap: "Pendaftaran dibuka hari ini".
    final starts = await db.getAll('''
      SELECT s.title, s.starts_at, s.card_id, c.title AS card_title
      FROM card_stages s JOIN cards c ON c.id = s.card_id
      WHERE s.outcome IS NULL AND s.starts_at IS NOT NULL
        AND c.archived_at IS NULL AND c.deleted_at IS NULL AND c.status != 'selesai'
    ''');
    for (final s in starts) {
      final start = parseTime(s['starts_at']);
      if (start == null) continue;
      final when = DateTime(start.year, start.month, start.day, hour);
      if (when.isAfter(now.add(const Duration(minutes: 1)))) {
        items.add(_Item(when, 'Mulai hari ini: ${s['title'] ?? 'Tahap'}', s['card_title'] as String? ?? 'Lomba',
            s['card_id'] as String));
      }
    }

    // Cek kesiapan H-3: persyaratan yang belum ada berkasnya, ke PJ-nya
    // (yang belum ada PJ ke ketua tim).
    for (final r in await readinessRepo.mine()) {
      final deadline = r.deadline;
      if (deadline == null || deadline.isBefore(now)) continue;
      final h3 = DateTime(deadline.year, deadline.month, deadline.day - 3, hour);
      final when = h3.isAfter(now.add(const Duration(minutes: 1))) ? h3 : null;
      if (when == null) continue;
      final who = r.assigneeId == null ? ' (belum ada PJ)' : '';
      items.add(_Item(when, 'Cek kesiapan: ${r.title}$who',
          'Belum ada berkasnya, deadline 3 hari lagi · ${r.cardTitle}', r.cardId, taskId: r.taskId, kind: 'kesiapan'));
    }
    // Ringkasan pagi: satu notifikasi tenang per hari yang ada isinya, untuk
    // 7 hari ke depan. Isinya dihitung ulang setiap data berubah.
    final summary = await accountRepo.getSetting(settingMorningSummary);
    final summaryHour = summary == 'mati' ? null : (int.tryParse(summary ?? '') ?? 6);
    final morning = <_Item>[];
    if (summaryHour != null) {
      for (var i = 0; i < 7; i++) {
        final day = DateTime(now.year, now.month, now.day + i);
        final when = DateTime(day.year, day.month, day.day, summaryHour);
        if (!when.isAfter(now.add(const Duration(minutes: 1)))) continue;
        final text = morningSummary(
          day: day,
          tasks: [for (final t in tasks) (t['title'] as String? ?? 'Tugas', parseTime(t['due_at']))],
          stages: [for (final s in stages) (s['title'] as String? ?? 'Tahap', parseTime(s['due_at']))],
        );
        if (text != null) morning.add(_Item(when, text.$1, text.$2, null, kind: 'ringkasan'));
      }
    }
    items.sort((a, b) => a.when.compareTo(b.when));

    var id = 1;
    for (final item in items.take(_maxScheduled)) {
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(item.when.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(
          android: _details(item.kind, group: item.cardId, taskActions: item.taskActions),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: item.title,
        body: item.body,
        payload: item.cardId == null ? null : OpenTarget(item.cardId!, taskId: item.taskId).encode(),
      );
    }
    for (final item in morning) {
      await _plugin.zonedSchedule(
        id: 900 + item.when.difference(DateTime(now.year, now.month, now.day)).inDays,
        scheduledDate: tz.TZDateTime.from(item.when.toUtc(), tz.UTC),
        notificationDetails: NotificationDetails(android: _details('ringkasan')),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: item.title,
        body: item.body,
      );
    }
  } catch (e) {
    debugPrint('Gagal menjadwalkan pengingat: $e');
  }
}

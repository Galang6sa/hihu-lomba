import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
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

const _maxScheduled = 60;

final _plugin = FlutterLocalNotificationsPlugin();
bool _ready = false;
StreamSubscription<Object?>? _watch;
Timer? _debounce;

const _deadlineChannel = AndroidNotificationDetails(
  'deadline',
  'Pengingat deadline',
  channelDescription: 'Tugas dan tahap lomba yang mendekati deadline',
  importance: Importance.high,
  priority: Priority.high,
);

const _activityChannel = AndroidNotificationDetails(
  'aktivitas',
  'Aktivitas tim',
  channelDescription: 'Ditugaskan, masukan pembimbing, dan permintaan review',
  importance: Importance.high,
  priority: Priority.high,
);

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
      onDidReceiveNotificationResponse: (response) => _openPayload(response.payload),
    );
    final launch = await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _openPayload(launch?.notificationResponse?.payload);
    }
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
Future<void> showActivityNotification({required String title, required String body, String? cardId}) async {
  if (!_ready) return;
  await _plugin.show(
    id: DateTime.now().millisecondsSinceEpoch.remainder(1 << 30),
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(android: _activityChannel),
    payload: cardId,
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
  const _Item(this.when, this.title, this.body, this.cardId);

  final DateTime when;
  final String title;
  final String body;
  final String cardId;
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
      SELECT t.title, t.due_at, t.card_id, c.title AS card_title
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
    void plan(String title, String lomba, Object? dueRaw, String cardId, String kind) {
      final due = parseTime(dueRaw);
      if (due == null || due.isBefore(now)) return;
      final day = DateTime(due.year, due.month, due.day, hour);
      final early = day.subtract(Duration(days: days));
      for (final when in {if (days > 0) early, day}) {
        if (when.isAfter(now.add(const Duration(minutes: 1))) && when.isBefore(due)) {
          // Teks dihitung dari saat notifikasi muncul, bukan saat dijadwalkan.
          final gap = DateTime(due.year, due.month, due.day).difference(DateTime(when.year, when.month, when.day)).inDays;
          final rel = switch (gap) { 0 => 'Hari ini', 1 => 'Besok', _ => '$gap hari lagi' };
          items.add(_Item(when, '$kind: $title', '$rel, ${formatDate(due, withTime: true)} · $lomba', cardId));
        }
      }
    }

    for (final t in tasks) {
      plan(t['title'] as String? ?? 'Tugas', t['card_title'] as String? ?? 'Lomba', t['due_at'], t['card_id'] as String,
          'Tugas');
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
          'Belum ada berkasnya, deadline 3 hari lagi · ${r.cardTitle}', r.cardId));
    }
    items.sort((a, b) => a.when.compareTo(b.when));

    var id = 1;
    for (final item in items.take(_maxScheduled)) {
      await _plugin.zonedSchedule(
        id: id++,
        scheduledDate: tz.TZDateTime.from(item.when.toUtc(), tz.UTC),
        notificationDetails: const NotificationDetails(android: _deadlineChannel),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: item.title,
        body: item.body,
        payload: item.cardId,
      );
    }
  } catch (e) {
    debugPrint('Gagal menjadwalkan pengingat: $e');
  }
}

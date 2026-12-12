import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../app_config.dart';
import '../data/backend.dart';
import 'app_events.dart';
import 'reminders.dart';

/// Notifikasi push lewat Firebase Cloud Messaging.
///
/// Aktif hanya jika Variables FIREBASE_* diisi saat build (lihat README).
/// Tanpa itu, fungsi di sini diam-diam tidak melakukan apa-apa.
///
/// Alur: token perangkat disimpan di tabel device_tokens. Setelah perubahan
/// terkirim ke server (lihat SupabaseConnector), app memanggil Edge Function
/// "kirim-notifikasi" untuk kejadian: ditugaskan, masukan pada tugas, dan
/// permintaan review. Function itu yang mengirim push ke HP penerima.

bool _started = false;
StreamSubscription<String>? _tokenSub;
String? _token;

bool get pushAvailable => AppConfig.pushConfigured;

/// Push sudah tersambung di HP ini (izin diberikan dan token tersimpan).
bool get pushActive => _started;

Future<void> startPush() async {
  if (!pushAvailable || _started) return;
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: AppConfig.firebaseApiKey,
          appId: AppConfig.firebaseAppId,
          messagingSenderId: AppConfig.firebaseSenderId,
          projectId: AppConfig.firebaseProjectId,
        ),
      );
    }
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission();
    _started = true;

    final token = await messaging.getToken();
    if (token != null) await _saveToken(token);
    _tokenSub = messaging.onTokenRefresh.listen(_saveToken);

    // Saat app terbuka, push tidak tampil otomatis; tampilkan sebagai notifikasi lokal.
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      if (n == null) return;
      unawaited(showActivityNotification(
        title: n.title ?? 'Hihu Lomba',
        body: n.body ?? '',
        target: _target(message),
        kind: message.data['jenis'] as String?,
      ));
    });
    FirebaseMessaging.onMessageOpenedApp.listen(_open);
    final initial = await messaging.getInitialMessage();
    if (initial != null) _open(initial);
  } catch (e) {
    debugPrint('Push tidak aktif: $e');
  }
}

/// Push membawa card_id, dan task_id/note_id kalau ada, supaya notifikasi
/// membuka tugas atau catatan yang dimaksud, bukan hanya lombanya.
OpenTarget? _target(RemoteMessage message) {
  final cardId = message.data['card_id'] as String?;
  if (cardId == null || cardId.isEmpty) return null;
  final task = message.data['task_id'] as String?;
  final note = message.data['note_id'] as String?;
  return OpenTarget(cardId, taskId: task == null || task.isEmpty ? null : task, noteId: note == null || note.isEmpty ? null : note);
}

void _open(RemoteMessage message) {
  final target = _target(message);
  if (target != null) pendingOpenCard.value = target.encode();
}

Future<void> _saveToken(String token) async {
  _token = token;
  final userId = currentUserId;
  if (userId == null) return;
  try {
    await supabase.rpc('register_device_token', params: {'p_token': token, 'p_platform': 'android'});
  } catch (e) {
    debugPrint('Token push belum tersimpan (dicoba lagi saat app dibuka): $e');
  }
}

/// Saat logout: HP ini tidak lagi menerima push untuk akun itu.
Future<void> stopPush() async {
  if (!_started) return;
  final token = _token;
  try {
    if (token != null) await supabase.from('device_tokens').delete().eq('token', token);
    await FirebaseMessaging.instance.deleteToken();
  } catch (e) {
    debugPrint('Gagal melepas token push: $e');
  }
  await _tokenSub?.cancel();
  _tokenSub = null;
  _token = null;
  _started = false;
}

/// Meminta server mengirim push untuk kejadian yang baru terkirim.
/// Tidak pernah menggagalkan sinkron: error hanya dicatat.
void notifyEvents(List<Map<String, String>> events) {
  if (!pushAvailable || events.isEmpty) return;
  unawaited(() async {
    try {
      await supabase.functions.invoke('kirim-notifikasi', body: {'events': events});
    } catch (e) {
      debugPrint('Push tidak terkirim: $e');
    }
  }());
}

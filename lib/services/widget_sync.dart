import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backend.dart';
import '../domain/labels.dart';

/// Widget layar utama "Tugasku" (kode Android-nya di tool/android, dipasang
/// oleh tool/patch_android.py). App menulis data ke files/widget_tugas.json
/// lalu meminta widget menggambar ulang lewat channel. Label hari ("Besok",
/// "Lewat 2 hari") dihitung widget sendiri dari waktu tenggat, jadi tetap
/// benar setelah tengah malam walau app belum dibuka.
const _channel = MethodChannel('hihu/widget');
const _fileName = 'widget_tugas.json';

Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, _fileName));

int? _ms(Object? iso) => parseTime(iso)?.millisecondsSinceEpoch;

Future<void> updateHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final userId = currentUserId;
    final now = DateTime.now();
    // Awal hari ini menurut jam HP (bukan UTC), untuk "lewat tenggat".
    final todayStart = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final List<Map<String, dynamic>> rows = userId == null
        ? const <Map<String, dynamic>>[]
        : await db.getAll('''
            SELECT t.id, t.title, t.due_at, t.card_id, c.title AS card_title
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
            ORDER BY t.due_at IS NULL, julianday(t.due_at), t.created_at
            LIMIT 3
          ''', [userId]);
    final counts = userId == null
        ? const <String, dynamic>{}
        : await db.get('''
            SELECT COUNT(*) AS n,
                   SUM(CASE WHEN t.due_at IS NOT NULL AND julianday(t.due_at) < julianday(?) THEN 1 ELSE 0 END) AS late
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
          ''', [todayStart, userId]);
    // Tahap terdekat yang belum lewat, dari lomba berjalan di tim-timku.
    final stage = userId == null
        ? null
        : (await db.getAll('''
            SELECT s.title, s.due_at, s.card_id, c.title AS card_title
            FROM card_stages s
            JOIN cards c ON c.id = s.card_id
            JOIN team_members m ON m.team_id = c.team_id AND m.user_id = ? AND m.status = 'aktif'
            WHERE s.due_at IS NOT NULL AND julianday(s.due_at) >= julianday(?)
              AND s.outcome IS NULL AND c.deleted_at IS NULL AND c.archived_at IS NULL AND c.status != 'selesai'
            ORDER BY julianday(s.due_at)
            LIMIT 1
          ''', [userId, todayStart]))
            .firstOrNull;
    final total = ((counts['n'] as num?) ?? 0).toInt();
    final late = ((counts['late'] as num?) ?? 0).toInt();
    final data = {
      'judul': total == 0 ? 'Tugasku' : 'Tugasku · $total',
      'terlambat': late,
      'kosong': userId == null ? 'Masuk ke Hihu Lomba dulu' : 'Tidak ada tugas untukmu.',
      if (stage != null)
        'tahap': {
          'judul': stage['title'] ?? '',
          'lomba': stage['card_title'] ?? '',
          'tenggat': _ms(stage['due_at']),
          'lombaId': stage['card_id'],
        },
      'tugas': [
        for (final r in rows)
          {
            'judul': r['title'] ?? '',
            'lomba': r['card_title'] ?? '',
            'tenggat': _ms(r['due_at']),
            'lombaId': r['card_id'],
            'id': r['id'],
          },
      ],
    };
    await (await _file()).writeAsString(jsonEncode(data), flush: true);
    await _channel.invokeMethod<void>('refresh');
  } on MissingPluginException {
    // Build tanpa kode widget (mis. dijalankan di luar CI).
  } catch (e) {
    debugPrint('Widget tidak diperbarui: $e');
  }
}

/// Saat logout: widget tidak lagi menampilkan tugas akun sebelumnya.
Future<void> clearHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final f = await _file();
    if (f.existsSync()) await f.delete();
    await _channel.invokeMethod<void>('refresh');
  } catch (_) {}
}

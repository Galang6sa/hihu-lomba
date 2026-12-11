import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/backend.dart';
import '../domain/labels.dart';

/// Widget layar utama "Tugasku" (kode Android-nya di tool/android, dipasang
/// oleh tool/patch_android.py). App menulis tiga tugas terdekat ke
/// files/widget_tugas.json lalu meminta widget menggambar ulang lewat channel.
const _channel = MethodChannel('hihu/widget');
const _fileName = 'widget_tugas.json';

Future<File> _file() async => File(p.join((await getApplicationSupportDirectory()).path, _fileName));

Future<void> updateHomeWidget() async {
  if (!Platform.isAndroid) return;
  try {
    final userId = currentUserId;
    final List<Map<String, dynamic>> rows = userId == null
        ? const <Map<String, dynamic>>[]
        : await db.getAll('''
            SELECT t.title, t.due_at, c.title AS card_title
            FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
            ORDER BY t.due_at IS NULL, t.due_at, t.created_at
            LIMIT 3
          ''', [userId]);
    final total = userId == null
        ? 0
        : ((await db.get('''
            SELECT COUNT(*) AS n FROM tasks t JOIN cards c ON c.id = t.card_id
            WHERE t.assignee_id = ? AND t.done_at IS NULL AND t.deleted_at IS NULL
              AND c.deleted_at IS NULL AND c.archived_at IS NULL
          ''', [userId]))['n'] as num? ?? 0).toInt();
    final data = {
      'judul': total == 0 ? 'Tugasku' : 'Tugasku · $total',
      'kosong': userId == null ? 'Masuk ke Hihu Lomba dulu' : 'Tidak ada tugas. Santai dulu!',
      'tugas': [
        for (final r in rows)
          {
            'judul': r['title'] ?? '',
            'info': [
              if (parseTime(r['due_at']) != null) relativeDays(parseTime(r['due_at'])!),
              r['card_title'] ?? '',
            ].where((s) => s.toString().isNotEmpty).join(' · '),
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

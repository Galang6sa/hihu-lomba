import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_config.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import '../services/upload_queue.dart';
import '../services/widget_sync.dart';
import 'schema.dart';

/// Database lokal (satu instance untuk seluruh app).
late final PowerSyncDatabase db;

SupabaseClient get supabase => Supabase.instance.client;

/// Id pengguna yang sedang login. Tetap tersedia saat offline karena sesi
/// Supabase disimpan di HP.
String? get currentUserId => supabase.auth.currentUser?.id;

String nowIso() => DateTime.now().toUtc().toIso8601String();

Future<void> initBackend() async {
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    publishableKey: AppConfig.supabaseKey,
  );

  final dir = await getApplicationSupportDirectory();
  db = PowerSyncDatabase(schema: schema, path: join(dir.path, 'hihu_lomba.db'));
  await db.initialize();

  if (supabase.auth.currentSession != null) {
    unawaited(db.connect(connector: SupabaseConnector()));
  }

  supabase.auth.onAuthStateChange.listen(
    (state) async {
      if (state.event == AuthChangeEvent.signedIn) {
        await db.connect(connector: SupabaseConnector());
      } else if (state.event == AuthChangeEvent.signedOut) {
        await db.disconnectAndClear();
      }
    },
    onError: (Object error) => debugPrint('Auth error: $error'),
  );
}

/// Memutus lalu menyambung ulang sinkron (tombol "Sambung ulang" di lembar status).
Future<void> reconnectSync() async {
  await db.disconnect();
  if (supabase.auth.currentSession != null) {
    await db.connect(connector: SupabaseConnector());
  }
}

/// Error tampilan terakhir (layar yang gagal digambar), untuk info diagnosa.
String? lastUiError;

/// Jumlah perubahan lokal yang belum terkirim ke server.
Future<int> pendingUploadCount() async => (await db.getUploadQueueStats()).count;

/// Logout menghapus semua data lokal (termasuk antrian yang belum terkirim).
/// UI wajib memperingatkan pengguna dulu jika pendingUploadCount() > 0.
Future<void> signOut() async {
  // Lepas token push selagi sesi masih ada, lalu hapus jadwal pengingat.
  await stopPush();
  await stopReminders();
  await uploadQueue.stop();
  await clearHomeWidget();
  try {
    await GoogleSignIn.instance.signOut();
  } catch (e) {
    debugPrint('Google signOut gagal (diabaikan): $e');
  }
  try {
    await supabase.auth.signOut();
  } catch (e) {
    // Saat offline panggilan ke server bisa gagal; data lokal tetap dibersihkan.
    debugPrint('Supabase signOut gagal (diabaikan): $e');
  }
  await db.disconnectAndClear();
}

/// Kode error Postgres yang tidak akan berhasil walau dicoba ulang:
/// data tidak valid (22xxx), melanggar aturan (23xxx), ditolak izin (42501),
/// atau struktur tabel tidak cocok (42703, PGRST204).
/// Perubahan seperti ini dibuang dari antrian dan dicatat di rejected_changes.
final List<RegExp> _fatalCodes = [
  RegExp(r'^22...$'),
  RegExp(r'^23...$'),
  RegExp(r'^42501$'),
  RegExp(r'^42703$'),
  RegExp(r'^PGRST204$'),
];

/// Kejadian yang layak dikirimi push: tugas diberikan ke orang lain, masukan
/// atau komentar pada tugas, dan permintaan review pembimbing.
void _collectPushEvent(CrudEntry op, List<Map<String, String>> events) {
  final data = op.opData;
  if (data == null || op.op == UpdateType.delete) return;
  if (op.table == 'tasks') {
    final assignee = data['assignee_id'];
    if (assignee is String && assignee != currentUserId) {
      events.add({'type': 'ditugaskan', 'task_id': op.id});
    }
    if (data['review_requested_at'] is String) {
      events.add({'type': 'review', 'task_id': op.id});
    }
  } else if (op.table == 'notes' && op.op == UpdateType.put) {
    final kind = data['kind'];
    final mentions = data['mentions'];
    if (data['task_id'] is String && (kind == 'masukan' || kind == 'komentar')) {
      events.add({'type': 'masukan', 'note_id': op.id});
    } else if (kind == 'keputusan' || (mentions is String && mentions.length > 2)) {
      // Keputusan baru, atau catatan yang menyebut @nama.
      events.add({'type': 'catatan', 'note_id': op.id});
    }
  }
}

class SupabaseConnector extends PowerSyncBackendConnector {
  @override
  Future<PowerSyncCredentials?> fetchCredentials() async {
    var session = supabase.auth.currentSession;
    if (session == null) return null;
    if (session.isExpired) {
      try {
        session = (await supabase.auth.refreshSession()).session ?? session;
      } catch (e) {
        // Offline: PowerSync akan mencoba lagi nanti.
        debugPrint('Gagal memperbarui sesi: $e');
        return null;
      }
    }
    return PowerSyncCredentials(
      endpoint: AppConfig.powersyncUrl,
      token: session.accessToken,
    );
  }

  @override
  Future<void> uploadData(PowerSyncDatabase database) async {
    final transaction = await database.getNextCrudTransaction();
    if (transaction == null) return;

    final rest = supabase.rest;
    CrudEntry? lastOp;
    final events = <Map<String, String>>[];
    try {
      for (final op in transaction.crud) {
        _collectPushEvent(op, events);
        lastOp = op;
        final table = rest.from(op.table);
        switch (op.op) {
          case UpdateType.put:
            final data = Map<String, dynamic>.of(op.opData ?? const {});
            data['id'] = op.id;
            await table.upsert(data);
          case UpdateType.patch:
            await table.update(op.opData ?? const {}).eq('id', op.id);
          case UpdateType.delete:
            await table.delete().eq('id', op.id);
        }
      }
      await transaction.complete();
      notifyEvents(events);
    } on PostgrestException catch (e) {
      final code = e.code;
      if (code != null && _fatalCodes.any((re) => re.hasMatch(code))) {
        debugPrint('Perubahan ditolak server ($code): ${e.message} — $lastOp');
        await database.execute(
          'INSERT INTO rejected_changes (id, table_name, row_id, operation, message, created_at) '
          'VALUES (uuid(), ?, ?, ?, ?, ?)',
          [lastOp?.table, lastOp?.id, lastOp?.op.name, e.message, nowIso()],
        );
        await transaction.complete();
      } else {
        // Error sementara (jaringan, token kedaluwarsa): biarkan PowerSync mencoba lagi.
        rethrow;
      }
    }
  }
}

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:powersync/powersync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../app_config.dart';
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
    try {
      for (final op in transaction.crud) {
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

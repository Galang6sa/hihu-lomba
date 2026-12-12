import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:powersync/powersync.dart' hide Column;

import '../app_config.dart';
import '../data/backend.dart';
import '../domain/labels.dart';
import '../update/update_check.dart';
import 'kit.dart';
import 'theme.dart';
import 'widgets.dart';

/// Keadaan sinkron yang ditampilkan ke pengguna. "Gagal" dibedakan dari
/// "Offline" supaya salah setup tidak tersamar sebagai tidak ada sinyal.
enum SyncState { tersinkron, menyinkron, menyambung, offline, gagal }

bool _isNetworkError(Object error) {
  final text = error.toString();
  return const [
    'SocketException',
    'Failed host lookup',
    'ClientException',
    'Connection closed',
    'Connection refused',
    'Connection reset',
    'Network is unreachable',
    'HandshakeException',
    'TimeoutException',
  ].any(text.contains);
}

SyncState syncStateOf(SyncStatus? status) {
  final error = status?.anyError;
  if (error != null && !_isNetworkError(error)) return SyncState.gagal;
  if (status == null || !status.connected) {
    return status?.connecting == true ? SyncState.menyambung : SyncState.offline;
  }
  if (status.uploading || status.downloading) return SyncState.menyinkron;
  return SyncState.tersinkron;
}

String syncLabel(SyncState state) => switch (state) {
      SyncState.tersinkron => 'Tersinkron',
      SyncState.menyinkron => 'Menyinkron',
      SyncState.menyambung => 'Menyambung',
      SyncState.offline => 'Offline',
      SyncState.gagal => 'Gagal sinkron',
    };

String _syncMessage(SyncState state) => switch (state) {
      SyncState.tersinkron => 'Semua perubahan sudah sampai ke tim.',
      SyncState.menyinkron => 'Sedang bertukar data dengan tim.',
      SyncState.menyambung => 'Sedang menghubungi server sinkron.',
      SyncState.offline => 'Tidak tersambung ke server sinkron. Perubahan tetap disimpan di HP dan dikirim saat tersambung.',
      SyncState.gagal => 'Perubahanmu aman di HP ini, tapi belum bisa dikirim ke tim. Coba sambung ulang. '
          'Kalau tetap gagal, kirim info diagnosa ke ketua tim atau pengembang.',
    };

/// Petunjuk singkat untuk error yang sering muncul saat setup.
String? _syncHint(Object error) {
  final text = error.toString();
  final jwks = '${AppConfig.supabaseUrl}/auth/v1/.well-known/jwks.json';
  // Paling sering: audience "authenticated" belum diterima instance PowerSync
  // (deteksi otomatis Supabase tidak jalan, mis. karena koneksi lewat pooler).
  if (text.contains('"aud"') || text.contains("'aud'") || text.contains('audience')) {
    return 'PowerSync belum menerima token dari Supabase. Di dashboard PowerSync > Client Auth: '
        'centang "Use Supabase Auth", isi JWKS URI $jwks, lalu tambahkan "authenticated" di JWT Audience. '
        'Klik Save and Deploy, tunggu selesai, lalu tekan Sambung ulang.';
  }
  if (text.contains('PSYNC_S21') || text.contains('401') || text.contains('Unauthorized') ||
      text.toLowerCase().contains('jwt') || text.contains('kid')) {
    return 'PowerSync menolak token login. Di dashboard PowerSync > Client Auth, pastikan "Use Supabase Auth" aktif '
        'lalu deploy ulang instance. Kalau masih ditolak, tambahkan JWKS URI berikut: $jwks';
  }
  if (text.contains('404')) {
    return 'Alamat PowerSync tidak ditemukan. Variable POWERSYNC_URL harus URL instance '
        '(…powersync.journeyapps.com), bukan URL dashboard.';
  }
  if (text.contains('PSYNC_S1') || text.toLowerCase().contains('sync rules') || text.toLowerCase().contains('sync config')) {
    return 'Ada masalah di sync config PowerSync. Validasi ulang isi powersync/sync-config.yaml lalu deploy.';
  }
  if (_isNetworkError(error)) {
    return 'Tidak ada internet, atau alamat PowerSync di variable POWERSYNC_URL salah.';
  }
  return null;
}

Map<String, dynamic>? _jwtPart(String? token, int index) {
  if (token == null) return null;
  try {
    final parts = token.split('.');
    if (parts.length != 3) return null;
    final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[index])));
    return jsonDecode(json) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

String _host(String url) => Uri.tryParse(url)?.host ?? url;

/// Ringkasan token login tanpa isi rahasianya: algoritma, kunci, audiens, kedaluwarsa.
String _tokenInfo() {
  final token = supabase.auth.currentSession?.accessToken;
  if (token == null) return 'Belum login';
  final header = _jwtPart(token, 0) ?? const <String, dynamic>{};
  final payload = _jwtPart(token, 1) ?? const <String, dynamic>{};
  final kid = header['kid'] as String?;
  final exp = payload['exp'];
  final expires = exp is int ? DateTime.fromMillisecondsSinceEpoch(exp * 1000) : null;
  return [
    'alg ${header['alg'] ?? '?'}',
    if (kid != null) 'kid ${kid.length > 8 ? '${kid.substring(0, 8)}…' : kid}',
    'aud ${payload['aud'] ?? '?'}',
    if (expires != null) 'berlaku s.d. ${formatDate(expires, withTime: true)}',
  ].join(', ');
}

String _diagnosis(SyncStatus? status, int pending) {
  final state = syncStateOf(status);
  final last = status?.lastSyncedAt;
  return [
    'Hihu Lomba build $appBuild',
    'Status: ${syncLabel(state)}${status?.connecting == true ? ' (menyambung)' : ''}',
    'Error sinkron: ${status?.anyError ?? '-'}',
    'Terakhir sinkron: ${last == null ? 'belum pernah' : formatDate(last, withTime: true)}',
    'Menunggu dikirim: $pending perubahan',
    'PowerSync: ${_host(AppConfig.powersyncUrl)}',
    'Supabase: ${_host(AppConfig.supabaseUrl)}',
    'Token: ${_tokenInfo()}',
    'Error tampilan terakhir: ${lastUiError ?? '-'}',
  ].join('\n');
}

/// Lembar "Status sinkron": alasan gagal, detail teknis, sambung ulang, dan
/// salin info untuk dilaporkan.
Future<void> showSyncSheet(BuildContext context) async {
  final pending = await pendingUploadCount();
  if (!context.mounted) return;
  await showHihuSheet<void>(
    context,
    builder: (sheetContext) => StreamBuilder<SyncStatus>(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data;
        final state = syncStateOf(status);
        final error = status?.anyError;
        final hint = error == null ? null : _syncHint(error);
        final hc = context.hc;
        final last = status?.lastSyncedAt;
        Widget row(String label, String value) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 120, child: Text(label, style: context.tt.bodyMedium?.copyWith(color: hc.ink3))),
                Expanded(child: SelectableText(value, style: context.tt.bodyMedium)),
              ]),
            );
        return SheetBody(
          title: syncLabel(state),
          message: _syncMessage(state),
          children: [
            FlatCard(
              radius: 20,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
              child: Column(children: [
                row('Terakhir sinkron', last == null ? 'Belum pernah' : formatDate(last, withTime: true)),
                row('Menunggu dikirim', pending == 0 ? 'Tidak ada' : '$pending perubahan, aman di HP ini'),
              ]),
            ),
            // Detail teknis hanya berguna untuk ketua atau pengembang yang
            // mengurus server, jadi disembunyikan dari tampilan utama.
            if (error != null || state == SyncState.gagal) ...[
              const SizedBox(height: 10),
              Theme(
                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: Text('Detail untuk admin', style: context.tt.titleSmall),
                  subtitle: Text('Untuk yang mengurus server tim', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
                  children: [
                    FlatCard(
                      color: hc.tone(Tone.neutral).soft,
                      radius: 20,
                      padding: const EdgeInsets.all(14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        if (hint != null) ...[
                          Text(hint, style: context.tt.bodyMedium),
                          const SizedBox(height: 8),
                        ],
                        if (error != null) SelectableText('$error', style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
                        const SizedBox(height: 8),
                        row('Server sinkron', _host(AppConfig.powersyncUrl)),
                        row('Token login', _tokenInfo()),
                        row('Versi app', 'build $appBuild'),
                      ]),
                    ),
                  ],
                ),
              ),
            ],
          ],
          actions: [
            PillButton(
              label: 'Sambung ulang',
              icon: Icons.refresh_rounded,
              kind: PillKind.accent,
              large: true,
              expand: true,
              onPressed: () => runAction(context, reconnectSync, success: 'Menyambung ulang…'),
            ),
            PillButton(
              label: 'Salin info diagnosa',
              icon: Icons.content_copy_rounded,
              kind: PillKind.soft,
              expand: true,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: _diagnosis(status, pending)));
                if (context.mounted) showMessage(context, 'Info disalin. Tempel di chat untuk dicek.');
              },
            ),
          ],
        );
      },
    ),
  );
}

/// Pengganti kotak abu-abu bawaan saat sebagian layar gagal digambar.
/// Sengaja tidak bergantung pada tema, karena bisa muncul di luar MaterialApp.
class ReadableError extends StatelessWidget {
  const ReadableError(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: GestureDetector(
        onTap: () => Clipboard.setData(ClipboardData(text: message)),
        child: Container(
          color: const Color(0xFFFFE3DE),
          padding: const EdgeInsets.all(12),
          child: Text(
            'Bagian ini gagal ditampilkan. Ketuk untuk menyalin pesannya, lalu kirim ke chat.\n\n$message',
            maxLines: 12,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF7A1F12), fontSize: 13, height: 1.35),
          ),
        ),
      ),
    );
  }
}

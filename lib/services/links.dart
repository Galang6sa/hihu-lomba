import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../update/update_check.dart';
import 'app_events.dart';

/// Link undangan.
///
/// Link yang dibagikan berbentuk halaman GitHub Pages
///   https://<pemilik>.github.io/<repo>/gabung/?k=<kode atau token>
/// (dari docs/gabung/index.html). Halaman itu membuka app lewat
///   hihulomba://gabung?k=<kode>
/// dan tetap menampilkan kodenya untuk diketik manual. GitHub Pages perlu
/// dinyalakan sekali (lihat README); tanpanya, kode tetap bisa diketik.

/// Alamat halaman undangan, atau null jika repo tidak diketahui saat build.
String? inviteLink(String codeOrToken) {
  final parts = githubRepo.split('/');
  if (parts.length != 2 || parts.any((s) => s.isEmpty)) return null;
  return Uri.https('${parts[0].toLowerCase()}.github.io', '/${parts[1]}/gabung/', {'k': codeOrToken}).toString();
}

/// Halaman kebijakan privasi di GitHub Pages (docs/privasi/index.html).
String? privacyLink() {
  final parts = githubRepo.split('/');
  if (parts.length != 2 || parts.any((s) => s.isEmpty)) return null;
  return Uri.https('${parts[0].toLowerCase()}.github.io', '/${parts[1]}/privasi/').toString();
}

/// Teks siap kirim ke grup WA: link (jika ada) + kode untuk diketik manual.
String inviteMessage({required String what, required String codeOrToken}) {
  final link = inviteLink(codeOrToken);
  return [
    'Gabung $what di Hihu Lomba.',
    if (link != null) 'Buka: $link',
    'Atau di app: tombol + > Gabung, lalu masukkan $codeOrToken',
  ].join('\n');
}

/// Membuka WhatsApp (atau pilihan app) dengan teks undangan.
Future<bool> shareToWhatsApp(String text) =>
    launchUrl(Uri.https('wa.me', '/', {'text': text}), mode: LaunchMode.externalApplication);

StreamSubscription<Uri>? _links;

/// Mendengarkan link `hihulomba://gabung?k=...` (termasuk link yang membuka
/// app). Kodenya diteruskan ke [pendingJoinCode] untuk dikonfirmasi pengguna.
/// Link `hihulomba://lomba?id=...` dari widget membuka lomba itu.
void startLinkListener() {
  if (_links != null) return;
  try {
    _links = AppLinks().uriLinkStream.listen(
      (uri) {
        final code = uri.queryParameters['k'];
        if (uri.scheme == 'hihulomba' && uri.host == 'gabung' && code != null && code.trim().isNotEmpty) {
          pendingJoinCode.value = code.trim();
        }
        // Dari widget layar utama: hihulomba://lomba?id=CARD&tugas=TASK (hanya dari app sendiri).
        final cardId = uri.queryParameters['id'];
        if (uri.scheme == 'hihulomba' && uri.host == 'lomba' && cardId != null && cardId.isNotEmpty) {
          final task = uri.queryParameters['tugas'];
          pendingOpenCard.value = OpenTarget(cardId, taskId: task == null || task.isEmpty ? null : task).encode();
        }
      },
      onError: (Object e) => debugPrint('Link undangan gagal dibaca: $e'),
    );
  } catch (e) {
    debugPrint('Link undangan tidak aktif: $e');
  }
}

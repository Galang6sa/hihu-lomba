import 'dart:convert';
import 'dart:io';

/// Nomor build dan repo diisi oleh GitHub Actions saat build:
///   --dart-define=APP_BUILD=`<nomor run>`  --dart-define=GITHUB_REPO=`<pemilik/repo>`
/// Build lokal tidak mengisinya, jadi pengecekan update dilewati.
const appBuild = int.fromEnvironment('APP_BUILD');
const githubRepo = String.fromEnvironment('GITHUB_REPO');

class AvailableUpdate {
  const AvailableUpdate({required this.tag, required this.build, required this.url});

  final String tag;
  final int build;

  /// Link unduhan APK (atau halaman rilis jika APK tidak ditemukan).
  final String url;
}

/// Mengecek rilis terbaru di GitHub Releases. Rilis dibuat oleh workflow
/// dengan tag `v<versi>-b<nomor build>`. Hanya bekerja untuk repo publik;
/// repo privat menjawab 404 dan pengecekan diam-diam dilewati.
Future<AvailableUpdate?> checkForUpdate() async {
  if (githubRepo.isEmpty || appBuild == 0) return null;
  final client = HttpClient()..connectionTimeout = const Duration(seconds: 8);
  try {
    final request = await client.getUrl(Uri.parse('https://api.github.com/repos/$githubRepo/releases/latest'));
    request.headers.set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
    request.headers.set(HttpHeaders.userAgentHeader, 'hihu-lomba-app');
    final response = await request.close();
    if (response.statusCode != 200) return null;
    final body = jsonDecode(await response.transform(utf8.decoder).join()) as Map<String, dynamic>;

    final tag = body['tag_name'] as String? ?? '';
    final match = RegExp(r'-b(\d+)$').firstMatch(tag);
    if (match == null) return null;
    final build = int.parse(match.group(1)!);
    if (build <= appBuild) return null;

    String? apkUrl;
    for (final asset in (body['assets'] as List<dynamic>? ?? const [])) {
      final map = asset as Map<String, dynamic>;
      if ((map['name'] as String? ?? '').endsWith('.apk')) {
        apkUrl = map['browser_download_url'] as String?;
        break;
      }
    }
    return AvailableUpdate(tag: tag, build: build, url: apkUrl ?? body['html_url'] as String);
  } catch (_) {
    // Offline atau GitHub tidak bisa dihubungi: coba lagi saat app dibuka berikutnya.
    return null;
  } finally {
    client.close();
  }
}

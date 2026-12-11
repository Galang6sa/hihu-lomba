/// Merapikan teks yang disalin atau dibagikan dari WhatsApp (Postel's Law:
/// terima format apa pun, simpan versi yang bersih).
///
/// Contoh awalan yang dibuang, nama pengirim tetap disimpan:
///   [11/12/26 19.02] Raka: ...        (salin beberapa pesan)
///   [11/12/2026, 7:02 PM] Raka: ...
///   11/12/26 19.02 - Raka: ...         (ekspor chat)
final RegExp _waStamp = RegExp(
  r'^\[?\d{1,2}[/.-]\d{1,2}[/.-]\d{2,4},?\s+\d{1,2}[.:]\d{2}(?:[.:]\d{2})?(?:\s?[APap]\.?[Mm]\.?)?\]?\s*(?:-\s+)?',
  multiLine: true,
);

bool hasWhatsAppStamps(String text) => _waStamp.hasMatch(text);

String cleanWhatsApp(String text) => text
    .replaceAll(_waStamp, '')
    .replaceAll('\u200e', '') // tanda arah teks tak terlihat dari WA
    .replaceAll(RegExp(r'\n{3,}'), '\n\n')
    .trim();

/// Postel's Law: terima isian yang longgar, kirim yang rapi.
/// Kode tim: huruf kecil, spasi, dan tanda hubung diterima ("abc-123" -> "ABC123").
String normalizeJoinCode(String raw) => raw.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

/// Token undangan: buang spasi/baris baru yang ikut tersalin dari WA.
String normalizeToken(String raw) => raw.replaceAll(RegExp(r'\s+'), '');

/// Link: tambahkan https:// jika lupa ditulis.
String normalizeUrl(String raw) {
  final url = raw.trim();
  if (url.isEmpty) return url;
  return RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(url) ? url : 'https://$url';
}

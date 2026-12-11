import 'package:flutter/material.dart';

/// Warna brand Hihu Lomba (palet referensi): biru, tinta, lime, lavender.
abstract final class Brand {
  static const blue = Color(0xFF3760F9);
  static const ink = Color(0xFF17161B);
  static const lime = Color(0xFFD2FC59);
  static const lavender = Color(0xFFDAD9FB);
  static const white = Color(0xFFFFFFFF);
}

/// Nada warna dengan arti yang sama di seluruh app (Law of Similarity):
///  * lime     = selesai, berhasil, aksi utama
///  * blue     = sedang berjalan, aktif
///  * lavender = info, pembimbing, sekunder
///  * coral    = mendesak, lewat tenggat, bahaya
///  * neutral  = biasa
enum Tone { lime, blue, lavender, coral, neutral }

@immutable
class ToneColors {
  const ToneColors({required this.strong, required this.soft, required this.ink, required this.onStrong});

  /// Blok berwarna penuh.
  final Color strong;

  /// Latar lembut (tile ikon, tag).
  final Color soft;

  /// Teks/ikon di atas [soft].
  final Color ink;

  /// Teks/ikon di atas [strong].
  final Color onStrong;
}

/// Token warna app. Dibaca lewat `context.hc`.
/// Desain datar: tanpa bayangan, permukaan dibedakan lewat warna.
@immutable
class Hc extends ThemeExtension<Hc> {
  const Hc({
    required this.dark,
    required this.paper,
    required this.card,
    required this.muted,
    required this.line,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.anchor,
    required this.onAnchor,
    required this.onAnchorMuted,
    required this.tones,
  });

  final bool dark;

  /// Latar halaman.
  final Color paper;

  /// Kartu standar.
  final Color card;

  /// Chip, kolom isian, track progres.
  final Color muted;
  final Color line;
  final Color ink;
  final Color ink2;
  final Color ink3;

  /// Kartu "jangkar" gelap: ringkasan utama, nav, kode tim.
  final Color anchor;
  final Color onAnchor;
  final Color onAnchorMuted;
  final Map<Tone, ToneColors> tones;

  ToneColors tone(Tone t) => tones[t]!;

  static const light = Hc(
    dark: false,
    paper: Color(0xFFF3F3F7),
    card: Color(0xFFFFFFFF),
    muted: Color(0xFFE8E8EF),
    line: Color(0xFFDEDEE7),
    ink: Brand.ink,
    ink2: Color(0xFF4A4954),
    ink3: Color(0xFF6E6D78),
    anchor: Brand.ink,
    onAnchor: Color(0xFFFFFFFF),
    onAnchorMuted: Color(0xFFA09FAA),
    tones: {
      Tone.lime: ToneColors(strong: Brand.lime, soft: Color(0xFFEFFBC9), ink: Color(0xFF4A5E00), onStrong: Brand.ink),
      Tone.blue: ToneColors(strong: Brand.blue, soft: Color(0xFFE3E9FF), ink: Color(0xFF2342C9), onStrong: Brand.white),
      Tone.lavender: ToneColors(strong: Brand.lavender, soft: Color(0xFFEDECFD), ink: Color(0xFF4D49AE), onStrong: Brand.ink),
      Tone.coral: ToneColors(strong: Color(0xFFFF7B67), soft: Color(0xFFFFE6E1), ink: Color(0xFFB3321F), onStrong: Brand.ink),
      Tone.neutral: ToneColors(strong: Color(0xFFDCDCE5), soft: Color(0xFFE8E8EF), ink: Color(0xFF4A4954), onStrong: Brand.ink),
    },
  );

  static const darkTheme = Hc(
    dark: true,
    paper: Color(0xFF0F0F12),
    card: Color(0xFF1B1A20),
    muted: Color(0xFF26252C),
    line: Color(0xFF2E2D35),
    ink: Color(0xFFF4F3F8),
    ink2: Color(0xFFC6C5CF),
    ink3: Color(0xFF8E8D98),
    anchor: Color(0xFF2A2932),
    onAnchor: Color(0xFFF4F3F8),
    onAnchorMuted: Color(0xFFA09FAA),
    tones: {
      Tone.lime: ToneColors(strong: Brand.lime, soft: Color(0xFF262E10), ink: Brand.lime, onStrong: Brand.ink),
      Tone.blue: ToneColors(strong: Brand.blue, soft: Color(0xFF1D2547), ink: Color(0xFFA9BAFF), onStrong: Brand.white),
      Tone.lavender: ToneColors(strong: Color(0xFFB9B7F7), soft: Color(0xFF25243F), ink: Color(0xFFCFCDFC), onStrong: Brand.ink),
      Tone.coral: ToneColors(strong: Color(0xFFFF8A78), soft: Color(0xFF3A1E1A), ink: Color(0xFFFFB2A6), onStrong: Brand.ink),
      Tone.neutral: ToneColors(strong: Color(0xFF3A3942), soft: Color(0xFF26252C), ink: Color(0xFFC6C5CF), onStrong: Color(0xFFF4F3F8)),
    },
  );

  @override
  Hc copyWith() => this;

  @override
  Hc lerp(ThemeExtension<Hc>? other, double t) => (other is Hc && t >= 0.5) ? other : this;
}

extension HcContext on BuildContext {
  Hc get hc => Theme.of(this).extension<Hc>() ?? Hc.light;
  TextTheme get tt => Theme.of(this).textTheme;
}

/// Teks yang terbaca di atas warna [bg] (gelap -> terang, terang -> tinta).
Color onColor(Color bg) => bg.computeLuminance() < 0.4 ? const Color(0xFFF7F7FA) : Brand.ink;

const _font = 'PlusJakartaSans';

TextStyle _style(double size, double height, FontWeight weight, [double track = 0]) => TextStyle(
      fontFamily: _font,
      fontSize: size,
      height: height / size,
      fontWeight: weight,
      letterSpacing: track,
    );

/// Skala huruf: judul besar rapat (ala referensi), isi lega.
TextTheme _textTheme(Hc c) => TextTheme(
      displayLarge: _style(40, 44, FontWeight.w800, -1.4),
      displayMedium: _style(32, 36, FontWeight.w800, -1.0),
      displaySmall: _style(26, 30, FontWeight.w800, -0.6),
      headlineSmall: _style(22, 30, FontWeight.w700, -0.3),
      titleLarge: _style(20, 26, FontWeight.w800, -0.4),
      titleMedium: _style(16, 22, FontWeight.w700, -0.1),
      titleSmall: _style(14, 20, FontWeight.w700),
      bodyLarge: _style(16, 24, FontWeight.w400),
      bodyMedium: _style(14, 20, FontWeight.w400),
      bodySmall: _style(12, 16, FontWeight.w500),
      labelLarge: _style(14, 18, FontWeight.w700),
      labelMedium: _style(12, 16, FontWeight.w600),
      labelSmall: _style(11, 14, FontWeight.w600, 0.2),
    ).apply(bodyColor: c.ink, displayColor: c.ink);

ThemeData buildTheme(Brightness brightness) {
  final c = brightness == Brightness.dark ? Hc.darkTheme : Hc.light;
  final scheme = ColorScheme.fromSeed(seedColor: Brand.blue, brightness: brightness).copyWith(
    primary: c.ink,
    onPrimary: c.paper,
    secondary: Brand.blue,
    onSecondary: Brand.white,
    tertiary: Brand.lime,
    onTertiary: Brand.ink,
    error: c.tone(Tone.coral).ink,
    surface: c.paper,
    onSurface: c.ink,
    onSurfaceVariant: c.ink2,
    surfaceContainerLowest: c.card,
    surfaceContainerLow: c.card,
    surfaceContainer: c.card,
    surfaceContainerHigh: c.card,
    surfaceContainerHighest: c.muted,
    outline: c.line,
    outlineVariant: c.line,
    surfaceTint: Colors.transparent,
  );
  final text = _textTheme(c);
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: c.paper,
    canvasColor: c.paper,
    fontFamily: _font,
    textTheme: text,
    extensions: [c],
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: c.dark ? c.muted : Brand.ink,
      contentTextStyle: text.bodyMedium?.copyWith(color: Brand.white),
      actionTextColor: Brand.lime,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: c.paper,
      modalBackgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      modalElevation: 0,
      showDragHandle: true,
      dragHandleColor: c.line,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(32))),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: c.paper,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    ),
    textSelectionTheme: TextSelectionThemeData(
      cursorColor: Brand.blue,
      selectionColor: Brand.blue.withValues(alpha: 0.25),
      selectionHandleColor: Brand.blue,
    ),
  );
}

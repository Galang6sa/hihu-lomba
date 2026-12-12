import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as pth;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'mascot.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Recap bergaya paspor dan scrapbook. Setiap lomba jadi satu paspor:
/// sampul, halaman data, satu cap bertanggal per tahap, halaman tempel
/// (foto dokumentasi, keputusan yang disematkan, hari tersibuk), turus
/// kontribusi, halaman pengesahan dengan cap hasil, lalu poster untuk
/// dibagikan (story 9:16 atau kotak 1:1). Recap tahunan memakai buku yang
/// sama: satu cap per lomba.
///
/// Semua kalimat dibangun dari data lomba, bukan kalimat penyemangat umum.
/// Jika "Hapus animasi" aktif di HP, halaman tampil diam dan maju dengan ketukan.

// ---------------------------------------------------------------------------
// Pintu masuk
// ---------------------------------------------------------------------------

Future<void> openLombaRecap(BuildContext context, String cardId) async {
  final Map<String, dynamic> data;
  try {
    data = await recapRepo.lomba(cardId);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return;
  }
  if (!context.mounted) return;
  await _push(context, _lombaPages(data, cardId), 'paspor-lomba');
}

Future<void> openYearRecap(BuildContext context) async {
  final years = await recapRepo.years();
  if (!context.mounted) return;
  if (years.isEmpty) {
    showMessage(context, 'Belum ada lomba di timmu untuk dibuat recap.');
    return;
  }
  final year = years.length == 1
      ? years.first
      : await showOptionsSheet<int>(
          context,
          title: 'Paspor tahun berapa?',
          options: [for (final y in years) SheetOption(y, 'Paspor $y', Icons.menu_book_rounded, tone: Tone.lime)],
        );
  if (year == null || !context.mounted) return;
  final data = await recapRepo.year(year);
  if (!context.mounted) return;
  await _push(context, _yearPages(data), 'paspor-$year');
}

Future<void> _push(BuildContext context, List<_Page> pages, String shareName) => Navigator.push(
      context,
      PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 380),
        pageBuilder: (_, __, ___) => _RecapScreen(pages: pages, shareName: shareName),
        transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
      ),
    );

// ---------------------------------------------------------------------------
// Warna dan huruf
// ---------------------------------------------------------------------------

const _desk = Color(0xFF26232B);
const _paper = Color(0xFFF3EBDC);
const _cover = Color(0xFF1B1A21);
const _pencil = Color(0xFF3A3530);
const _inkBlue = Color(0xFF2C4BC7);
const _inkRed = Color(0xFFC8402A);
const _inkGreen = Color(0xFF2F7D4F);
const _inkViolet = Color(0xFF6A3D9A);
const _inkGray = Color(0xFF6B655E);
const _sticky = Color(0xFFFFE58A);
const _tapes = [Color(0xAAD2FC59), Color(0xAADAD9FB), Color(0xAAFFB4A2), Color(0x993760F9)];

/// Ukuran kanvas satu halaman paspor (diskalakan sesuai layar).
const _pageW = 340.0;
const _pageH = 580.0;

const _family = 'PlusJakartaSans';

TextStyle _disp(Color c, double size, {double height = 1.05, double spacing = -0.5}) => TextStyle(
    fontFamily: _family, fontWeight: FontWeight.w800, fontSize: size, height: height, letterSpacing: spacing, color: c);

TextStyle _text(Color c, double size, {FontWeight weight = FontWeight.w600, double height = 1.3, bool italic = false}) => TextStyle(
    fontFamily: _family,
    fontWeight: weight,
    fontSize: size,
    height: height,
    color: c,
    fontStyle: italic ? FontStyle.italic : FontStyle.normal);

TextStyle _label(Color c, {double size = 8.5}) =>
    TextStyle(fontFamily: _family, fontWeight: FontWeight.w800, fontSize: size, letterSpacing: 1.4, color: c);

/// Huruf mesin ketik bawaan HP, untuk tanggal cap dan baris paspor.
TextStyle _mono(Color c, double size, {FontWeight weight = FontWeight.w600, double spacing = 1}) =>
    TextStyle(fontFamily: 'monospace', fontWeight: weight, fontSize: size, letterSpacing: spacing, color: c, height: 1.25);

TextStyle _signature(Color c, double size) => TextStyle(
    fontFamily: _family, fontStyle: FontStyle.italic, fontWeight: FontWeight.w500, fontSize: size, letterSpacing: -0.6, color: c);

// ---------------------------------------------------------------------------
// Bantuan data
// ---------------------------------------------------------------------------

int asIntOf(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

int _seed(String s) => s.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);

/// Kemajuan 0..1 dari bagian [a]..[b] di garis waktu halaman.
double seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

const _monthsLong = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
const _monthsShort = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
const _weekdays = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];

String _stampDate(DateTime? t) => t == null ? 'TANPA TANGGAL' : formatDate(t).toUpperCase();

String _firstName(String? name) => (name ?? '').trim().split(RegExp(r'\s+')).first;

String _mrz(String s) => s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]+'), '<');

String _yymmdd(DateTime? t) => t == null
    ? '000000'
    : '${(t.year % 100).toString().padLeft(2, '0')}${t.month.toString().padLeft(2, '0')}${t.day.toString().padLeft(2, '0')}';

String _mrzLine(String s) => (s.length >= 36 ? s.substring(0, 36) : s.padRight(36, '<'));

enum _Shape { circle, rect, octagon, oval }

class _StampData {
  const _StampData({
    required this.top,
    required this.word,
    required this.date,
    required this.color,
    required this.shape,
    required this.seed,
    this.ghost = false,
  });

  final String top;
  final String word;
  final String date;
  final Color color;
  final _Shape shape;
  final int seed;

  /// Tahap yang belum tiba: cap tipis seperti belum dicap.
  final bool ghost;
}

/// Cap untuk satu tahap lomba, dari hasil dan tanggalnya.
_StampData _stageStamp(Map<String, dynamic> s, int index) {
  final seed = _seed('${s['id'] ?? index}${s['title']}');
  final due = parseTime(s['due_at']);
  final start = parseTime(s['starts_at']);
  final now = DateTime.now();
  final future = (start ?? due)?.isAfter(now) ?? false;
  final (word, color) = switch (s['outcome']) {
    'lolos' => ('LOLOS', _inkGreen),
    'gugur' => ('GUGUR', _inkRed),
    _ when future => ('MENANTI', _inkViolet),
    _ when due != null && due.isBefore(now) => ('DIIKUTI', _inkBlue),
    _ => ('BERJALAN', _inkBlue),
  };
  return _StampData(
    top: (s['title'] as String? ?? 'Tahap ${index + 1}').trim(),
    word: word,
    date: _stampDate(due ?? start),
    color: color,
    shape: _Shape.values[(seed + index) % _Shape.values.length],
    seed: seed,
    ghost: future && s['outcome'] == null,
  );
}

/// Kata dan warna cap hasil akhir.
(String, Color, _Shape) _resultStamp(Object? result, Object? rank) => switch (result) {
      'juara' => (rank is num ? 'JUARA ${rank.toInt()}' : 'JUARA', _inkRed, _Shape.circle),
      'finalis' => ('FINALIS', _inkViolet, _Shape.octagon),
      'tidak_lolos' => ('BELUM LOLOS', _inkGray, _Shape.rect),
      'batal' => ('BATAL', _inkGray, _Shape.rect),
      _ => ('BERJALAN', _inkBlue, _Shape.oval),
    };

// ---------------------------------------------------------------------------
// Pemutar
// ---------------------------------------------------------------------------

class _Page {
  const _Page({this.seconds = 5.5, this.hits = const [], this.poster, required this.build});

  final double seconds;

  /// Titik waktu (0..1) cap mendarat; HP bergetar halus di titik ini.
  final List<double> hits;

  /// Halaman terakhir: poster yang bisa dibagikan.
  final _PosterData? poster;
  final Widget Function(BuildContext context, double t) build;
}

class _RecapScreen extends StatefulWidget {
  const _RecapScreen({super.key, required this.pages, required this.shareName});

  final List<_Page> pages;
  final String shareName;

  @override
  State<_RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<_RecapScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(vsync: this);

  /// Bingkai poster yang sedang tampil (tiap halaman poster punya kunci sendiri,
  /// supaya poster yang sedang dibalik keluar tidak bentrok dengan yang baru).
  GlobalKey? _posterKey;
  int _index = 0;
  double _lastT = 0;
  bool _paused = false;
  bool _still = false;
  bool _sharing = false;
  bool _square = false;

  @override
  void initState() {
    super.initState();
    _slide.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_still && _index < widget.pages.length - 1) _go(_index + 1);
    });
    _slide.addListener(() {
      final t = _slide.value;
      for (final hit in widget.pages[_index].hits) {
        if (_lastT < hit && t >= hit) HapticFeedback.lightImpact();
      }
      _lastT = t;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final still = MediaQuery.of(context).disableAnimations;
    if (still != _still || !_slide.isAnimating && _slide.value == 0) {
      _still = still;
      _start();
    }
  }

  void _start() {
    final page = widget.pages[_index];
    _slide.duration = Duration(milliseconds: (page.seconds * 1000).round());
    _lastT = 0;
    if (_still) {
      _slide.value = 1;
    } else {
      _slide.forward(from: 0);
    }
    HapticFeedback.selectionClick();
  }

  void _go(int index) {
    if (index < 0 || index >= widget.pages.length) return;
    setState(() {
      _index = index;
      _paused = false;
    });
    _start();
  }

  void _pause(bool paused) {
    if (_still) return;
    setState(() => _paused = paused);
    paused ? _slide.stop() : _slide.forward();
  }

  /// Halaman yang sedang tampil bergerak; halaman yang sedang dibalik
  /// (keluar) dibekukan di keadaan akhirnya.
  double _progressOf(int index) => index == _index ? _slide.value : 1;

  Future<void> _share() async {
    final boundary = _posterKey?.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _sharing = true);
    try {
      final image = await boundary.toImage(pixelRatio: 1080 / boundary.size.width);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('Gambar recap gagal dibuat');
      final dir = await getTemporaryDirectory();
      final file = File(pth.join(dir.path, '${widget.shareName}-${_square ? 'kotak' : 'story'}.png'));
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(files: [fs.XFile(file.path, mimeType: 'image/png')], text: 'Paspor lomba dari Hihu Lomba'));
    } catch (e) {
      if (mounted) showMessage(context, errorMessage(e));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  Widget _flip(Widget child, Animation<double> animation) {
    if (child.key == ValueKey(_index)) return child;
    // Halaman lama dibalik ke kiri di sekitar punggung buku.
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final v = animation.value;
        return Opacity(
          opacity: v < 0.15 ? v / 0.15 : 1,
          child: Transform(
            alignment: Alignment.centerLeft,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateY((1 - v) * -math.pi / 2),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.pages[_index];
    final last = _index == widget.pages.length - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: _desk,
        body: SafeArea(
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 6, 0),
              child: Row(children: [
                Expanded(
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, _) => Row(children: [
                      for (var i = 0; i < widget.pages.length; i++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(2)),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: i < _index ? 1 : (i == _index ? _slide.value : 0),
                              child: Container(decoration: BoxDecoration(color: _paper, borderRadius: BorderRadius.circular(2))),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup recap',
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.close_rounded, color: _paper),
                ),
              ]),
            ),
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  final w = MediaQuery.sizeOf(context).width;
                  d.localPosition.dx < w / 3 ? _go(_index - 1) : _go(_index + 1);
                },
                onLongPressStart: (_) => _pause(true),
                onLongPressEnd: (_) => _pause(false),
                child: Stack(children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: _still ? Duration.zero : const Duration(milliseconds: 560),
                        switchInCurve: Curves.linear,
                        switchOutCurve: Curves.easeInCubic,
                        layoutBuilder: (current, previous) =>
                            Stack(alignment: Alignment.center, children: [if (current != null) current, ...previous]),
                        transitionBuilder: _flip,
                        child: _PageHost(
                          key: ValueKey(_index),
                          index: _index,
                          page: page,
                          animation: _slide,
                          progressOf: _progressOf,
                          square: _square,
                          onPoster: (key) => _posterKey = key,
                        ),
                      ),
                    ),
                  ),
                  if (_paused)
                    const Positioned.fill(
                      child: IgnorePointer(
                        child: Center(child: Icon(Icons.pause_circle_filled_rounded, size: 72, color: Colors.white54)),
                      ),
                    ),
                ]),
              ),
            ),
            if (last && page.poster != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    ChoicePill(label: 'Story 9:16', selected: !_square, onTap: () => setState(() => _square = false)),
                    const SizedBox(width: 8),
                    ChoicePill(label: 'Kotak 1:1', selected: _square, onTap: () => setState(() => _square = true)),
                  ]),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(
                      child: PillButton(
                        label: 'Bagikan',
                        icon: Icons.ios_share_rounded,
                        kind: PillKind.accent,
                        large: true,
                        expand: true,
                        busy: _sharing,
                        onPressed: _share,
                      ),
                    ),
                    const SizedBox(width: 10),
                    CircleIconButton(icon: Icons.replay_rounded, tooltip: 'Putar ulang', size: 56, onPressed: () => _go(0)),
                  ]),
                ]),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Satu halaman yang diskalakan dari kanvas tetap ke ruang yang tersedia.
class _PageHost extends StatefulWidget {
  const _PageHost({
    super.key,
    required this.index,
    required this.page,
    required this.animation,
    required this.progressOf,
    required this.square,
    required this.onPoster,
  });

  final int index;
  final _Page page;
  final Animation<double> animation;
  final double Function(int index) progressOf;
  final bool square;
  final ValueChanged<GlobalKey> onPoster;

  @override
  State<_PageHost> createState() => _PageHostState();
}

class _PageHostState extends State<_PageHost> {
  final _boundary = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (widget.page.poster != null) widget.onPoster(_boundary);
  }

  @override
  Widget build(BuildContext context) {
    final page = widget.page;
    final index = widget.index;
    final square = widget.square;
    final animation = widget.animation;
    final progressOf = widget.progressOf;
    final poster = page.poster;
    final w = poster == null ? _pageW : 360.0;
    final h = poster == null ? _pageH : (square ? 360.0 : 640.0);
    return LayoutBuilder(builder: (context, box) {
      final scale = math.min(1.7, math.min(box.maxWidth / w, box.maxHeight / h));
      Widget content = SizedBox(
        width: w,
        height: h,
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) => poster == null
              ? page.build(context, progressOf(index))
              : _Poster(data: poster, square: square, t: progressOf(index)),
        ),
      );
      if (poster != null) content = RepaintBoundary(key: _boundary, child: content);
      return SizedBox(width: w * scale, height: h * scale, child: FittedBox(child: content));
    });
  }
}

// ---------------------------------------------------------------------------
// Bahan halaman
// ---------------------------------------------------------------------------

/// Muncul dengan sedikit membesar lalu menempel (untuk tempelan scrapbook).
Widget _drop(double t, double a, double b, double angle, Widget child) {
  final v = seg(t, a, b, Curves.easeOutBack);
  final o = seg(t, a, a + (b - a) * 0.4);
  return Opacity(
    opacity: o,
    child: Transform.rotate(
      angle: angle + (1 - v) * 0.18,
      child: Transform.scale(scale: 1.18 - 0.18 * v, child: child),
    ),
  );
}

Widget _fade(double t, double a, double b, Widget child, {double dy = 10}) {
  final v = seg(t, a, b);
  return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * dy), child: child));
}

/// Kertas halaman paspor: pola pengaman bergelombang, serat, dan bayangan punggung buku.
class _Paper extends StatelessWidget {
  const _Paper({required this.child, required this.seed, this.serial, this.pageNo});

  final Widget child;
  final int seed;
  final String? serial;
  final int? pageNo;

  @override
  Widget build(BuildContext context) {
    const radius = BorderRadius.only(
      topLeft: Radius.circular(4),
      bottomLeft: Radius.circular(4),
      topRight: Radius.circular(18),
      bottomRight: Radius.circular(18),
    );
    return Container(
      width: _pageW,
      height: _pageH,
      decoration: const BoxDecoration(
        color: _paper,
        borderRadius: radius,
        boxShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 18, offset: Offset(0, 8))],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: CustomPaint(painter: _PaperPainter(seed))),
          Positioned.fill(child: Padding(padding: const EdgeInsets.fromLTRB(26, 26, 22, 22), child: child)),
          if (serial != null)
            Positioned(top: 9, right: 16, child: Text('No. $serial', style: _mono(_inkRed.withValues(alpha: 0.75), 9, spacing: 1.5))),
          if (pageNo != null)
            Positioned(
              bottom: 6,
              left: 0,
              right: 0,
              child: Center(child: Text('$pageNo', style: _mono(_pencil.withValues(alpha: 0.45), 9))),
            ),
        ]),
      ),
    );
  }
}

class _PaperPainter extends CustomPainter {
  _PaperPainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(seed);
    final wave = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = _inkBlue.withValues(alpha: 0.07);
    for (var k = 0; k < 16; k++) {
      final path = Path();
      final base = size.height * 0.08 + k * size.height * 0.055;
      for (var x = 0.0; x <= size.width; x += 4) {
        final y = base + math.sin(x / size.width * math.pi * 4 + k * 0.7) * 7 + math.sin(x / 23 + k) * 1.5;
        x == 0 ? path.moveTo(x, y) : path.lineTo(x, y);
      }
      canvas.drawPath(path, wave);
    }
    final grain = Paint()..color = _pencil.withValues(alpha: 0.05);
    for (var i = 0; i < 260; i++) {
      canvas.drawCircle(Offset(r.nextDouble() * size.width, r.nextDouble() * size.height), 0.4 + r.nextDouble() * 0.5, grain);
    }
    final spine = Rect.fromLTWH(0, 0, 22, size.height);
    canvas.drawRect(
      spine,
      Paint()
        ..shader = const LinearGradient(colors: [Color(0x26000000), Color(0x00000000)]).createShader(spine),
    );
  }

  @override
  bool shouldRepaint(_PaperPainter old) => old.seed != seed;
}

/// Judul halaman: label kecil berhuruf kapital dan judul besar.
class _Heading extends StatelessWidget {
  const _Heading(this.label, this.title);

  final String label;
  final String title;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: _label(_inkRed.withValues(alpha: 0.8))),
        const SizedBox(height: 4),
        Text(title, style: _disp(_pencil, 26)),
      ]);
}

/// Cap paspor: bingkai ganda, tulisan, tanggal, dan bercak tinta tidak rata.
/// [p] 0..1 = kemajuan dibanting ke kertas.
class _Stamp extends StatelessWidget {
  const _Stamp(this.data, {this.size = 118, this.p = 1, this.angle});

  final _StampData data;
  final double size;
  final double p;
  final double? angle;

  static Size sizeOf(_Shape shape, double size) => switch (shape) {
        _Shape.rect => Size(size, size * 0.64),
        _Shape.oval => Size(size, size * 0.72),
        _ => Size(size, size),
      };

  @override
  Widget build(BuildContext context) {
    if (p <= 0) return SizedBox.fromSize(size: sizeOf(data.shape, size));
    final rnd = math.Random(data.seed);
    final tilt = angle ?? (rnd.nextDouble() - 0.5) * 0.5;
    final dim = sizeOf(data.shape, size);
    final land = seg(p, 0, 1, Curves.easeInCubic);
    final color = data.color.withValues(alpha: data.ghost ? 0.32 : 0.88);
    final round = data.shape == _Shape.circle || data.shape == _Shape.octagon;
    final pad = round ? size * 0.2 : size * 0.12;
    return Opacity(
      opacity: (p * 5).clamp(0.0, 1.0),
      child: Transform.rotate(
        angle: tilt,
        child: Transform.scale(
          scale: 1.9 - 0.9 * land,
          child: SizedBox.fromSize(
            size: dim,
            child: Stack(children: [
              Positioned.fill(child: CustomPaint(painter: _InkStampPainter(data.shape, color))),
              Positioned.fill(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: pad, vertical: pad * 0.8),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(
                      data.top.toUpperCase(),
                      maxLines: data.shape == _Shape.rect ? 1 : 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: _label(color, size: size * 0.068).copyWith(letterSpacing: 0.6, height: 1.1),
                    ),
                    SizedBox(height: size * 0.025),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(data.word, style: _disp(color, size * 0.19, spacing: 0.5))),
                    SizedBox(height: size * 0.02),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(data.date, style: _mono(color, size * 0.075, weight: FontWeight.w700))),
                  ]),
                ),
              ),
              if (!data.ghost) Positioned.fill(child: CustomPaint(painter: _WearPainter(data.seed))),
            ]),
          ),
        ),
      ),
    );
  }
}

class _InkStampPainter extends CustomPainter {
  _InkStampPainter(this.shape, this.color);

  final _Shape shape;
  final Color color;

  Path _path(Rect r) => switch (shape) {
        _Shape.circle || _Shape.oval => Path()..addOval(r),
        _Shape.rect => Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide * 0.12))),
        _Shape.octagon => _octagon(r),
      };

  Path _octagon(Rect r) {
    final c = r.shortestSide * 0.29;
    return Path()
      ..moveTo(r.left + c, r.top)
      ..lineTo(r.right - c, r.top)
      ..lineTo(r.right, r.top + c)
      ..lineTo(r.right, r.bottom - c)
      ..lineTo(r.right - c, r.bottom)
      ..lineTo(r.left + c, r.bottom)
      ..lineTo(r.left, r.bottom - c)
      ..lineTo(r.left, r.top + c)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final outer = Offset.zero & size;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = s * 0.045;
    canvas.drawPath(_path(outer.deflate(s * 0.03)), line);
    canvas.drawPath(_path(outer.deflate(s * 0.1)), line..strokeWidth = s * 0.015);
  }

  @override
  bool shouldRepaint(_InkStampPainter old) => old.shape != shape || old.color != color;
}

/// Bintik kertas di atas cap supaya tintanya tampak tidak rata.
class _WearPainter extends CustomPainter {
  _WearPainter(this.seed);

  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(seed * 7 + 3);
    final speck = Paint()..color = _paper.withValues(alpha: 0.85);
    for (var i = 0; i < 70; i++) {
      canvas.drawCircle(Offset(r.nextDouble() * size.width, r.nextDouble() * size.height), 0.3 + r.nextDouble() * 1.3, speck);
    }
    final streak = Paint()
      ..color = _paper.withValues(alpha: 0.5)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 2; i++) {
      final y = r.nextDouble() * size.height;
      canvas.drawLine(
        Offset(r.nextDouble() * size.width * 0.3, y),
        Offset(size.width * (0.5 + r.nextDouble() * 0.5), y + (r.nextDouble() - 0.5) * 6),
        streak,
      );
    }
  }

  @override
  bool shouldRepaint(_WearPainter old) => old.seed != seed;
}

/// Selotip washi bertepi bergerigi.
class _Tape extends StatelessWidget {
  const _Tape({required this.color, this.width = 58, this.angle = 0});

  final Color color;
  final double width;
  final double angle;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: angle,
        child: CustomPaint(size: Size(width, 18), painter: _TapePainter(color)),
      );
}

class _TapePainter extends CustomPainter {
  _TapePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const tooth = 3.0;
    final path = Path()..moveTo(0, 0);
    path.lineTo(size.width, 0);
    for (var y = 0.0; y < size.height; y += tooth * 2) {
      path.lineTo(size.width - tooth, y + tooth);
      path.lineTo(size.width, math.min(size.height, y + tooth * 2));
    }
    path.lineTo(0, size.height);
    for (var y = size.height; y > 0; y -= tooth * 2) {
      path.lineTo(tooth, y - tooth);
      path.lineTo(0, math.max(0, y - tooth * 2));
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TapePainter old) => old.color != color;
}

/// Foto polaroid berbingkai putih dengan selotip; tanpa foto berisi maskot.
class _Polaroid extends StatelessWidget {
  const _Polaroid({this.image, required this.caption, this.width = 140, this.tape = const Color(0xAAD2FC59)});

  final String? image;
  final String caption;
  final double width;
  final Color tape;

  @override
  Widget build(BuildContext context) {
    final pad = width * 0.07;
    final inner = width - pad * 2;
    final image = this.image;
    return Stack(clipBehavior: Clip.none, children: [
      Container(
        width: width,
        padding: EdgeInsets.fromLTRB(pad, pad, pad, pad * 0.6),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 6, offset: Offset(1, 3))],
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(
            width: inner,
            height: inner,
            child: image != null
                ? ClipRect(child: base64Image(image))
                : Container(
                    color: Brand.lavender,
                    alignment: Alignment.center,
                    child: Mascot(Pose.baca, who: Cast.semi, size: inner * 0.62, animate: false, onDark: false),
                  ),
          ),
          SizedBox(
            height: width * 0.2,
            child: Center(
              child: Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(_pencil, width * 0.075, italic: true)),
            ),
          ),
        ]),
      ),
      Positioned(top: -9, left: (width - width * 0.42) / 2, child: _Tape(color: tape, width: width * 0.42, angle: -0.05)),
    ]);
  }
}

/// Catatan tempel kuning.
class _StickyNote extends StatelessWidget {
  const _StickyNote({required this.label, required this.body, required this.footer, this.width = 142});

  final String label;
  final String body;
  final String footer;
  final double width;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, children: [
        Container(
          width: width,
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          decoration: const BoxDecoration(
            color: _sticky,
            boxShadow: [BoxShadow(color: Color(0x2E000000), blurRadius: 6, offset: Offset(2, 4))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(label, style: _label(_pencil.withValues(alpha: 0.7), size: 7.5)),
            const SizedBox(height: 6),
            Text(body, maxLines: 6, overflow: TextOverflow.ellipsis, style: _text(_pencil, 12, height: 1.32)),
            const SizedBox(height: 8),
            Text(footer, maxLines: 2, overflow: TextOverflow.ellipsis, style: _text(_pencil.withValues(alpha: 0.75), 9.5, italic: true)),
          ]),
        ),
        Positioned(top: -8, right: 14, child: _Tape(color: _tapes[1], width: 46, angle: 0.3)),
      ]);
}

/// Tiket dengan sobekan, untuk satu angka yang paling bercerita.
class _Ticket extends StatelessWidget {
  const _Ticket({required this.label, required this.big, required this.small, required this.number});

  final String label;
  final String big;
  final String small;
  final String number;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 178,
        height: 86,
        child: Stack(children: [
          Container(
            decoration: BoxDecoration(
              color: Brand.lime,
              borderRadius: BorderRadius.circular(6),
              boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 5, offset: Offset(1, 3))],
            ),
            child: Row(children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 9, 8, 9),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(label, style: _label(_pencil.withValues(alpha: 0.7), size: 7.5)),
                    const SizedBox(height: 3),
                    FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(big, style: _disp(Brand.ink, 18))),
                    const SizedBox(height: 2),
                    Text(small, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(Brand.ink, 10)),
                  ]),
                ),
              ),
              CustomPaint(size: const Size(1, 86), painter: _DashPainter()),
              SizedBox(
                width: 40,
                child: Center(child: RotatedBox(quarterTurns: 3, child: Text(number, style: _mono(Brand.ink, 10, weight: FontWeight.w700)))),
              ),
            ]),
          ),
          // Lubang sobekan di atas dan bawah garis putus.
          const Positioned(right: 33, top: -7, child: CircleAvatar(radius: 7, backgroundColor: _paper)),
          const Positioned(right: 33, bottom: -7, child: CircleAvatar(radius: 7, backgroundColor: _paper)),
        ]),
      );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Brand.ink.withValues(alpha: 0.45)
      ..strokeWidth = 1.2;
    for (var y = 10.0; y < size.height - 10; y += 6) {
      canvas.drawLine(Offset(0, y), Offset(0, y + 3), paint);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => false;
}

/// Turus pensil (empat tegak, satu coret), ditulis sebanyak [count].
class _TallyPainter extends CustomPainter {
  _TallyPainter({required this.count, required this.seed, this.color = _pencil});

  final int count;
  final int seed;
  final Color color;

  static const groupWidth = 22.0;
  static const gap = 9.0;

  static double widthFor(int count) => count <= 0 ? 0 : ((count - 1) ~/ 5 + 1) * (groupWidth + gap);

  @override
  void paint(Canvas canvas, Size size) {
    final r = math.Random(seed);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    double j() => (r.nextDouble() - 0.5) * 2.4;
    for (var i = 0; i < count; i++) {
      final g = i ~/ 5;
      final k = i % 5;
      final x0 = g * (groupWidth + gap);
      final a = j(), b = j(), c = j(), d = j();
      if (k < 4) {
        final x = x0 + 2 + k * 5.5;
        canvas.drawLine(Offset(x + a, 2 + b), Offset(x + c, size.height - 2 + d), paint);
      } else {
        canvas.drawLine(Offset(x0 - 3 + a, size.height * 0.78 + b), Offset(x0 + groupWidth + c, size.height * 0.22 + d), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_TallyPainter old) => old.count != count || old.seed != seed;
}

/// Coretan pena: lingkaran tangan atau mahkota, tergambar sesuai [p].
class _DoodlePainter extends CustomPainter {
  _DoodlePainter({required this.crown, required this.p, this.color = _inkRed});

  final bool crown;
  final double p;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    final path = Path();
    if (crown) {
      final w = size.width, h = size.height;
      path
        ..moveTo(0, h)
        ..lineTo(w * 0.05, h * 0.2)
        ..lineTo(w * 0.3, h * 0.6)
        ..lineTo(w * 0.5, 0)
        ..lineTo(w * 0.7, h * 0.6)
        ..lineTo(w * 0.95, h * 0.2)
        ..lineTo(w, h)
        ..close();
    } else {
      final c = size.center(Offset.zero);
      for (var a = 0.0; a <= math.pi * 2.25; a += 0.12) {
        final wobble = 1 + math.sin(a * 3) * 0.04;
        final pt = c + Offset(math.cos(a - 2.2) * size.width / 2 * wobble, math.sin(a - 2.2) * size.height / 2 * wobble);
        a == 0 ? path.moveTo(pt.dx, pt.dy) : path.lineTo(pt.dx, pt.dy);
      }
    }
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(metric.extractPath(0, metric.length * p.clamp(0.0, 1.0)), paint);
    }
  }

  @override
  bool shouldRepaint(_DoodlePainter old) => old.p != p || old.crown != crown;
}

/// Dua baris "zona baca mesin" di bawah halaman data, diketik bergiliran.
class _Mrz extends StatelessWidget {
  const _Mrz(this.lines, {this.t = 1, this.a = 0, this.b = 1});

  final List<String> lines;
  final double t;
  final double a;
  final double b;

  @override
  Widget build(BuildContext context) {
    final total = lines.fold<int>(0, (n, l) => n + l.length);
    var left = (total * seg(t, a, b, Curves.linear)).round();
    final typed = <String>[];
    for (final line in lines) {
      final n = left.clamp(0, line.length);
      left -= n;
      typed.add(line.substring(0, n).padRight(line.length));
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (final line in typed) Text(line, style: _mono(_pencil.withValues(alpha: 0.8), 11.5, spacing: 1.3)),
      ]),
    );
  }
}

/// Baris isian halaman data: label kecil dan nilainya.
class _Field extends StatelessWidget {
  const _Field(this.label, this.value, {this.big = false, this.maxLines = 1});

  final String label;
  final String value;
  final bool big;
  final int maxLines;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label.toUpperCase(), style: _label(_inkBlue.withValues(alpha: 0.7), size: 7.5)),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: maxLines,
            overflow: TextOverflow.ellipsis,
            style: big ? _disp(_pencil, 17, height: 1.1, spacing: -0.3) : _text(_pencil, 12.5, weight: FontWeight.w700, height: 1.25),
          ),
        ]),
      );
}

/// Tanda tangan di atas garis, dengan jabatan di bawahnya.
class _Signature extends StatelessWidget {
  const _Signature({required this.name, required this.role, this.p = 1, this.seed = 0});

  final String name;
  final String role;
  final double p;
  final int seed;

  @override
  Widget build(BuildContext context) {
    final tilt = (math.Random(seed).nextDouble() - 0.5) * 0.12 - 0.04;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
      SizedBox(
        height: 30,
        child: ClipRect(
          child: Align(
            alignment: Alignment.centerLeft,
            widthFactor: p.clamp(0.0, 1.0),
            child: Transform.rotate(
              angle: tilt,
              child: Text(_firstName(name), maxLines: 1, style: _signature(_inkBlue, 22)),
            ),
          ),
        ),
      ),
      SizedBox(width: double.infinity, height: 1, child: ColoredBox(color: _pencil.withValues(alpha: 0.5))),
      const SizedBox(height: 3),
      Text('${role.toUpperCase()} · ${name.toUpperCase()}',
          maxLines: 1, overflow: TextOverflow.ellipsis, style: _label(_pencil.withValues(alpha: 0.6), size: 7)),
    ]);
  }
}

// ---------------------------------------------------------------------------
// Halaman bersama (lomba dan tahunan)
// ---------------------------------------------------------------------------

/// Sampul paspor: kain gelap, lambang maskot, huruf emas-lime.
Widget _coverPage(BuildContext context, double t, {required String title, required String subtitle, required String serial}) {
  final rise = seg(t, 0, 0.3);
  final shine = -0.2 + 1.4 * seg(t, 0.35, 0.8, Curves.easeInOut);
  return Transform.translate(
    offset: Offset(0, (1 - rise) * 30),
    child: Opacity(
      opacity: rise,
      child: Container(
        width: _pageW,
        height: _pageH,
        decoration: const BoxDecoration(
          color: _cover,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(6),
            bottomLeft: Radius.circular(6),
            topRight: Radius.circular(20),
            bottomRight: Radius.circular(20),
          ),
          boxShadow: [BoxShadow(color: Color(0x88000000), blurRadius: 22, offset: Offset(0, 10))],
        ),
        padding: const EdgeInsets.fromLTRB(30, 34, 26, 30),
        child: Column(children: [
          Text('HIHU LOMBA', style: _label(Brand.lime.withValues(alpha: 0.85), size: 10).copyWith(letterSpacing: 4)),
          const Spacer(),
          SizedBox(
            width: 150,
            height: 150,
            child: Stack(alignment: Alignment.center, children: [
              CustomPaint(size: const Size(150, 150), painter: _EmblemPainter()),
              const Mascot(Pose.normal, who: Cast.heksa, size: 92, onDark: true),
            ]),
          ),
          const SizedBox(height: 26),
          ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (rect) => LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: const [Brand.lime, Colors.white, Brand.lime],
              stops: [(shine - 0.15).clamp(0.0, 1.0), shine.clamp(0.0, 1.0), (shine + 0.15).clamp(0.0, 1.0)],
            ).createShader(rect),
            child: Text(title, textAlign: TextAlign.center, style: _disp(Brand.lime, 34, spacing: 3)),
          ),
          const SizedBox(height: 10),
          Text(subtitle,
              textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: _text(Colors.white70, 14, weight: FontWeight.w700)),
          const Spacer(),
          Text('No. $serial', style: _mono(Brand.lime.withValues(alpha: 0.6), 10, spacing: 2)),
        ]),
      ),
    ),
  );
}

class _EmblemPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..color = Brand.lime.withValues(alpha: 0.75)
      ..strokeWidth = 2;
    canvas.drawCircle(c, size.width / 2 - 2, paint);
    canvas.drawCircle(c, size.width / 2 - 9, paint..strokeWidth = 0.8);
    final dot = Paint()..color = Brand.lime.withValues(alpha: 0.75);
    for (var i = 0; i < 24; i++) {
      final a = i / 24 * math.pi * 2;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * (size.width / 2 - 5.5), 1.1, dot);
    }
  }

  @override
  bool shouldRepaint(_EmblemPainter old) => false;
}

/// Halaman cap: cap dibanting satu per satu, tersebar di kisi 2×3.
_Page _stampsPage({
  required List<_StampData> stamps,
  required String label,
  required String title,
  required String caption,
  required int seed,
  required String serial,
  required int pageNo,
}) {
  const cellW = 146.0, cellH = 124.0, top = 74.0;
  final hits = [for (var i = 0; i < stamps.length; i++) 0.24 + i * 0.11];
  return _Page(
    seconds: 3.4 + stamps.length * 0.6,
    hits: hits,
    build: (context, t) => _Paper(
      seed: seed,
      serial: serial,
      pageNo: pageNo,
      child: Stack(clipBehavior: Clip.none, children: [
        _Heading(label, title),
        if (stamps.isEmpty)
          Positioned(
            top: 150,
            left: 0,
            right: 0,
            child: Center(
              child: _Stamp(
                _StampData(
                  top: 'Belum ada tahap',
                  word: 'KOSONG',
                  date: _stampDate(DateTime.now()),
                  color: _inkGray,
                  shape: _Shape.rect,
                  seed: seed,
                  ghost: true,
                ),
                size: 170,
                p: seg(t, 0.1, 0.3),
              ),
            ),
          ),
        for (var i = 0; i < stamps.length; i++)
          Builder(builder: (context) {
            final r = math.Random(stamps[i].seed + 11);
            final dim = _Stamp.sizeOf(stamps[i].shape, 118);
            final col = i % 2, row = i ~/ 2;
            return Positioned(
              left: col * cellW + (cellW - dim.width) / 2 + (r.nextDouble() - 0.5) * 18,
              top: top + row * cellH + (cellH - dim.height) / 2 + (r.nextDouble() - 0.5) * 14,
              child: _Stamp(stamps[i], p: seg(t, hits[i] - 0.1, hits[i], Curves.linear)),
            );
          }),
        Positioned(
          left: 0,
          right: 0,
          bottom: 4,
          child: _fade(
            t,
            0.2 + stamps.length * 0.11,
            0.35 + stamps.length * 0.11,
            Text(caption, maxLines: 3, style: _text(_pencil, 13, italic: true, height: 1.35)),
          ),
        ),
      ]),
    ),
  );
}

// ---------------------------------------------------------------------------
// Paspor satu lomba
// ---------------------------------------------------------------------------

List<_Page> _lombaPages(Map<String, dynamic> d, String cardId) {
  final title = (d['title'] as String? ?? 'Lomba').trim();
  final team = (d['team_name'] as String? ?? 'Tim').trim();
  final kind = cardKindLabels[d['kind']] ?? 'Lomba';
  final organizer = (d['organizer'] as String? ?? '').trim();
  final serial = 'HL${cardId.replaceAll('-', '').toUpperCase().padRight(6, '0').substring(0, 6)}';
  final seed = _seed(cardId);
  final created = parseTime(d['created_at']) ?? DateTime.now();
  final done = d['status'] == 'selesai';
  final finished = done ? (parseTime(d['updated_at']) ?? DateTime.now()) : DateTime.now();
  final days = math.max(1, finished.difference(created).inDays + 1);
  final stages = (d['stages'] as List).cast<Map<String, dynamic>>();
  final people = (d['people'] as List).cast<Map<String, dynamic>>();
  final members = (d['members'] as List).cast<Map<String, dynamic>>();
  final photos = (d['photo_list'] as List).cast<Map<String, dynamic>>();
  final taskDone = asIntOf(d['task_done']);
  final taskTotal = asIntOf(d['task_total']);
  final stamps = [for (var i = 0; i < stages.length; i++) _stageStamp(stages[i], i)];
  final (resultWord, resultColor, resultShape) = _resultStamp(d['result'], d['result_rank']);
  final logo = (d['logo_data'] as String?) ?? (d['team_logo'] as String?);
  final leader = members.where((m) => m['role'] == 'ketua').map((m) => m['name'] as String).firstOrNull ??
      (members.isEmpty ? team : members.first['name'] as String);

  final mrz = [
    _mrzLine('P<HIHU${_mrz(title)}<<${_mrz(team)}'),
    _mrzLine('$serial<${_yymmdd(created)}<${_yymmdd(done ? finished : null)}<${days}H<${taskDone}T'),
  ];

  // Kalimat halaman cap, dari hasil dan lama tiap tahap.
  final passed = stages.where((s) => s['outcome'] == 'lolos').length;
  final failed = stages.where((s) => s['outcome'] == 'gugur').map((s) => s['title'] as String? ?? '').firstOrNull;
  Map<String, dynamic>? longest;
  var longestDays = 0;
  for (final s in stages) {
    final a = parseTime(s['starts_at']), b = parseTime(s['due_at']);
    if (a == null || b == null) continue;
    final n = b.difference(a).inDays + 1;
    if (n > longestDays) {
      longestDays = n;
      longest = s;
    }
  }
  final stageCaption = stages.isEmpty
      ? 'Tahapan belum dicatat. Tambahkan tahap di halaman lomba supaya tiap langkah dapat cap.'
      : [
          if (passed > 0) 'Lolos $passed dari ${stages.length} tahap.' else '${stages.length} tahap dicatat.',
          if (failed != null) 'Langkah terhenti di $failed.',
          if (longest != null) 'Terpanjang: ${longest['title']} ($longestDays hari).',
        ].join(' ');

  final pages = <_Page>[];
  var pageNo = 1;

  // 1. Sampul.
  pages.add(_Page(
    seconds: 3.4,
    build: (context, t) => _coverPage(context, t, title: 'PASPOR\nLOMBA', subtitle: '$title\n$team', serial: serial),
  ));

  // 2. Halaman data.
  final bioPage = pageNo++;
  pages.add(_Page(
    seconds: 6,
    build: (context, t) => _Paper(
      seed: seed + 1,
      serial: serial,
      pageNo: bioPage,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Heading('HALAMAN DATA', 'Pemegang paspor'),
        const SizedBox(height: 16),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _drop(t, 0.05, 0.3, -0.04, _Polaroid(image: logo ?? photos.firstOrNull?['thumb_data'] as String?, caption: team, width: 104)),
          const SizedBox(width: 16),
          Expanded(
            child: _fade(
              t,
              0.15,
              0.4,
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _Field('Nama lomba', title, big: true, maxLines: 3),
                _Field('Penyelenggara', organizer.isEmpty ? '—' : organizer, maxLines: 2),
                _Field('Jenis', kind),
              ]),
            ),
          ),
        ]),
        const SizedBox(height: 8),
        _fade(
          t,
          0.3,
          0.55,
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _Field('Tim', team),
            _Field('Anggota', members.isEmpty ? '—' : members.map((m) => _firstName(m['name'] as String?)).join(', '), maxLines: 2),
            Row(children: [
              Expanded(child: _Field('Berangkat', formatDate(created))),
              Expanded(child: _Field(done ? 'Tiba' : 'Status', done ? formatDate(finished) : 'Masih berjalan')),
            ]),
            _Field('Lama perjalanan', '$days hari · $taskDone tugas beres'),
          ]),
        ),
        const Spacer(),
        _Signature(name: leader, role: 'Ketua tim', p: seg(t, 0.5, 0.7), seed: seed),
        const SizedBox(height: 12),
        _Mrz(mrz, t: t, a: 0.6, b: 0.95),
      ]),
    ),
  ));

  // 3. Cap tahapan, enam per halaman.
  final chunks = <List<_StampData>>[];
  for (var i = 0; i < stamps.length; i += 6) {
    chunks.add(stamps.sublist(i, math.min(i + 6, stamps.length)));
  }
  if (chunks.isEmpty) chunks.add(const []);
  for (var c = 0; c < chunks.length; c++) {
    pages.add(_stampsPage(
      stamps: chunks[c],
      label: chunks.length > 1 ? 'VISA · ${c + 1}/${chunks.length}' : 'VISA · ${stages.length} TAHAP',
      title: 'Cap tahapan',
      caption: c == chunks.length - 1 ? stageCaption : '',
      seed: seed + 10 + c,
      serial: serial,
      pageNo: pageNo++,
    ));
  }

  // 4. Halaman tempel: foto, hari tersibuk, keputusan.
  final busiest = DateTime.tryParse(d['busiest_day'] as String? ?? '');
  final busiestN = asIntOf(d['busiest_n']);
  final decision = (d['decision'] as String? ?? '').trim();
  final decisionAt = parseTime(d['decision_at']);
  final scrapPage = pageNo++;
  pages.add(_Page(
    seconds: 6.5,
    build: (context, t) => _Paper(
      seed: seed + 20,
      pageNo: scrapPage,
      child: Stack(clipBehavior: Clip.none, children: [
        const _Heading('HALAMAN TEMPEL', 'Catatan perjalanan'),
        Positioned(
          left: -4,
          top: 78,
          child: _drop(
            t,
            0.05,
            0.3,
            -0.07,
            _Polaroid(
              image: photos.firstOrNull?['thumb_data'] as String?,
              caption: photos.isEmpty ? 'belum ada foto' : (photos.first['title'] as String? ?? title),
              width: photos.length > 1 ? 146 : 168,
              tape: _tapes[0],
            ),
          ),
        ),
        if (photos.length > 1)
          Positioned(
            right: -2,
            top: 104,
            child: _drop(
              t,
              0.15,
              0.4,
              0.08,
              _Polaroid(image: photos[1]['thumb_data'] as String?, caption: photos[1]['title'] as String? ?? '', width: 132, tape: _tapes[2]),
            ),
          ),
        Positioned(
          left: 0,
          top: 304,
          child: _drop(
            t,
            0.3,
            0.52,
            0.03,
            busiest != null && busiestN > 0
                ? _Ticket(
                    label: 'HARI TERSIBUK',
                    big: '${_weekdays[busiest.weekday - 1]}, ${busiest.day} ${_monthsShort[busiest.month - 1]}',
                    small: '$busiestN tugas beres dalam sehari',
                    number: 'No.${busiestN.toString().padLeft(3, '0')}',
                  )
                : _Ticket(
                    label: 'TIKET PERJALANAN',
                    big: '$days hari',
                    small: '${formatDate(created)} sampai ${done ? formatDate(finished) : 'sekarang'}',
                    number: 'No.${days.toString().padLeft(3, '0')}',
                  ),
          ),
        ),
        Positioned(
          right: 0,
          top: 336,
          child: _drop(
            t,
            0.45,
            0.68,
            -0.05,
            decision.isNotEmpty
                ? _StickyNote(
                    label: d['decision_pinned'] == true ? 'KEPUTUSAN DISEMATKAN' : 'KEPUTUSAN TERAKHIR',
                    body: '“$decision”',
                    footer: '${_firstName(d['decision_by'] as String?)}, ${formatDate(decisionAt)}',
                    width: 132,
                  )
                : _StickyNote(
                    label: 'ARSIP TIM',
                    body: '${asIntOf(d['notes'])} catatan, ${asIntOf(d['feedback'])} masukan, dan ${asIntOf(d['files'])} berkas tersimpan.',
                    footer: 'Sematkan keputusan penting supaya muncul di sini.',
                    width: 132,
                  ),
          ),
        ),
        Positioned(
          left: 0,
          right: 70,
          bottom: 4,
          child: _fade(
            t,
            0.65,
            0.85,
            Text(
              '${asIntOf(d['photos'])} foto · ${asIntOf(d['files'])} berkas · ${asIntOf(d['decisions'])} keputusan',
              style: _mono(_pencil.withValues(alpha: 0.7), 10),
            ),
          ),
        ),
        Positioned(
          right: -10,
          bottom: -12,
          child: _fade(t, 0.7, 0.9, const Mascot(Pose.baca, who: Cast.koko, size: 74, onDark: false), dy: 24),
        ),
      ]),
    ),
  ));

  // 5. Turus kontribusi.
  final idle = members.map((m) => m['name'] as String).where((n) => !people.any((p) => p['name'] == n)).map(_firstName).toList();
  final contribPage = pageNo++;
  pages.add(_Page(
    seconds: 6,
    build: (context, t) => _Paper(
      seed: seed + 30,
      pageNo: contribPage,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Heading('BUKU HARIAN', 'Siapa mengerjakan apa'),
        const SizedBox(height: 6),
        Text('$taskDone dari $taskTotal tugas beres', style: _text(_pencil.withValues(alpha: 0.75), 13, weight: FontWeight.w700)),
        const SizedBox(height: 26),
        if (people.isEmpty)
          _fade(
            t,
            0.15,
            0.4,
            Text('Belum ada tugas yang ditandai selesai. Centang tugas yang beres supaya kontribusi tiap orang tercatat di sini.',
                style: _text(_pencil, 14, italic: true, height: 1.4)),
          )
        else
          for (var i = 0; i < people.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: _fade(
                t,
                0.08 + i * 0.08,
                0.25 + i * 0.08,
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  SizedBox(
                    width: 92,
                    child: Stack(clipBehavior: Clip.none, children: [
                      Text(_firstName(people[i]['name'] as String?),
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(_pencil, 15, weight: FontWeight.w800)),
                      if (i == 0)
                        Positioned(
                          left: 2,
                          top: -16,
                          child: CustomPaint(size: const Size(22, 13), painter: _DoodlePainter(crown: true, p: seg(t, 0.55, 0.75))),
                        ),
                    ]),
                  ),
                  Expanded(
                    child: Builder(builder: (context) {
                      final n = asIntOf(people[i]['n']);
                      final cap = math.min(n, 25);
                      final shown = (cap * seg(t, 0.15 + i * 0.08, 0.6 + i * 0.08, Curves.linear)).round();
                      return Row(children: [
                        CustomPaint(
                          size: Size(_TallyPainter.widthFor(cap), 22),
                          painter: _TallyPainter(count: shown, seed: seed + i),
                        ),
                        if (n > cap) Text('+${n - cap}', style: _text(_pencil, 12, weight: FontWeight.w800)),
                      ]);
                    }),
                  ),
                  SizedBox(
                    width: 34,
                    height: 30,
                    child: Stack(alignment: Alignment.center, children: [
                      Text('${asIntOf(people[i]['n'])}', style: _mono(_pencil, 13, weight: FontWeight.w800)),
                      if (i == 0)
                        CustomPaint(size: const Size(34, 28), painter: _DoodlePainter(crown: false, p: seg(t, 0.62, 0.85))),
                    ]),
                  ),
                ]),
              ),
            ),
        const Spacer(),
        if (people.isNotEmpty)
          _fade(
            t,
            0.7,
            0.9,
            Text(
              [
                '${_firstName(people.first['name'] as String?)} membereskan ${asIntOf(people.first['n'])} tugas, terbanyak di tim.',
                if (idle.isNotEmpty) 'Ikut berangkat: ${idle.take(4).join(', ')}.',
              ].join(' '),
              style: _text(_pencil, 13, italic: true, height: 1.35),
            ),
          ),
      ]),
    ),
  ));

  // 6. Halaman pengesahan: cap hasil dibanting.
  final resultData = _StampData(
    top: title,
    word: resultWord,
    date: _stampDate(done ? finished : DateTime.now()),
    color: resultColor,
    shape: resultShape,
    seed: seed + 40,
  );
  final signers = members.take(4).toList();
  final closing = switch (d['result']) {
    'juara' => '$resultWord setelah $days hari, ${stages.length} tahap, dan $taskDone tugas.',
    'finalis' => 'Sampai final setelah $days hari dan $taskDone tugas.',
    'tidak_lolos' => '$days hari, $taskDone tugas, ${asIntOf(d['decisions'])} keputusan. Semua tercatat untuk lomba berikutnya.',
    'batal' => 'Lomba dibatalkan setelah $days hari. Catatannya tetap tersimpan.',
    _ => 'Perjalanan masih berlangsung: hari ke-$days, $taskDone dari $taskTotal tugas beres.',
  };
  final resultPage = pageNo++;
  pages.add(_Page(
    seconds: 5.5,
    hits: const [0.32],
    build: (context, t) {
      final shake = t > 0.32 && t < 0.5 ? math.sin((t - 0.32) * 140) * 5 * (1 - seg(t, 0.32, 0.5)) : 0.0;
      return Transform.translate(
        offset: Offset(shake, 0),
        child: _Paper(
          seed: seed + 40,
          serial: serial,
          pageNo: resultPage,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const _Heading('PENGESAHAN', 'Hasil akhir'),
            const SizedBox(height: 22),
            Center(child: _Stamp(resultData, size: 210, p: seg(t, 0.14, 0.32, Curves.linear), angle: -0.12)),
            const SizedBox(height: 18),
            _fade(t, 0.45, 0.65, Text(closing, style: _text(_pencil, 14, italic: true, height: 1.38))),
            const Spacer(),
            Text('DISAHKAN OLEH', style: _label(_pencil.withValues(alpha: 0.55), size: 7.5)),
            const SizedBox(height: 4),
            Wrap(spacing: 16, runSpacing: 10, children: [
              for (var i = 0; i < signers.length; i++)
                SizedBox(
                  width: 128,
                  child: _Signature(
                    name: signers[i]['name'] as String,
                    role: signers[i]['role'] == 'ketua' ? 'Ketua' : 'Anggota',
                    p: seg(t, 0.55 + i * 0.08, 0.7 + i * 0.08),
                    seed: seed + i,
                  ),
                ),
            ]),
          ]),
        ),
      );
    },
  ));

  // 7. Poster.
  pages.add(_Page(
    seconds: 3,
    poster: _PosterData(
      eyebrow: '$team · $kind',
      title: title,
      result: resultData,
      stamps: stamps.take(4).toList(),
      photo: photos.firstOrNull?['thumb_data'] as String? ?? logo,
      photoCaption: photos.firstOrNull?['title'] as String? ?? team,
      stats: '$days HARI · $taskDone TUGAS · ${stages.length} TAHAP',
      mrz: mrz,
      serial: serial,
      seed: seed,
    ),
    build: (context, t) => const SizedBox.shrink(),
  ));
  return pages;
}

// ---------------------------------------------------------------------------
// Paspor tahunan
// ---------------------------------------------------------------------------

String _shortResult(Map<String, dynamic> l) => switch (l['result']) {
      'juara' => (l['result_rank'] is num) ? 'JUARA ${(l['result_rank'] as num).toInt()}' : 'JUARA',
      'finalis' => 'FINALIS',
      'tidak_lolos' => 'BELUM LOLOS',
      'batal' => 'BATAL',
      _ => l['status'] == 'selesai' ? 'SELESAI' : 'BERJALAN',
    };

List<_Page> _yearPages(Map<String, dynamic> d) {
  final year = d['year'] as int;
  final lomba = (d['lomba'] as List).cast<Map<String, dynamic>>();
  final perMonth = (d['per_month'] as List).cast<int>();
  final mates = (d['mates'] as List).cast<Map<String, dynamic>>();
  final photos = (d['photo_list'] as List).cast<Map<String, dynamic>>();
  final name = (d['my_name'] as String? ?? 'Kamu').trim();
  final serial = 'HL$year${_mrz(_firstName(name)).padRight(3, 'X').substring(0, 3)}';
  final seed = _seed('$year$name');
  final tasks = perMonth.fold<int>(0, (a, b) => a + b);
  final wins = lomba.where((l) => l['result'] == 'juara').length;
  final finals = lomba.where((l) => l['result'] == 'finalis').length;
  final passed = asIntOf(d['stages_passed']);
  var busiestMonth = 0;
  for (var m = 1; m < 12; m++) {
    if (perMonth[m] > perMonth[busiestMonth]) busiestMonth = m;
  }
  final mrz = [
    _mrzLine('P<HIHU${_mrz(name)}<<$year'),
    _mrzLine('$serial<L${lomba.length}<J$wins<F$finals<T$tasks'),
  ];

  final stamps = [
    for (var i = 0; i < lomba.length; i++)
      _lombaStamp(lomba[i], i),
  ];

  final pages = <_Page>[];
  var pageNo = 1;

  pages.add(_Page(
    seconds: 3.4,
    build: (context, t) => _coverPage(context, t, title: 'PASPOR\n$year', subtitle: name, serial: serial),
  ));

  final bioPage = pageNo++;
  pages.add(_Page(
    seconds: 5.5,
    build: (context, t) => _Paper(
      seed: seed + 1,
      serial: serial,
      pageNo: bioPage,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Heading('HALAMAN DATA', 'Pemegang paspor'),
        const SizedBox(height: 18),
        _fade(t, 0.05, 0.3, _Field('Nama', name, big: true, maxLines: 2)),
        _fade(
          t,
          0.15,
          0.4,
          Column(children: [
            Row(children: [
              Expanded(child: _Field('Lomba diikuti', '${lomba.length}')),
              Expanded(child: _Field('Tahap lolos', '$passed')),
            ]),
            Row(children: [
              Expanded(child: _Field('Juara', '$wins')),
              Expanded(child: _Field('Finalis', '$finals')),
            ]),
            Row(children: [
              Expanded(child: _Field('Tugas beres', '$tasks')),
              Expanded(child: _Field('Catatan ditulis', '${asIntOf(d['my_notes'])}')),
            ]),
            _Field('Masa berlaku', '1 Januari – 31 Desember $year'),
          ]),
        ),
        const Spacer(),
        _Signature(name: name, role: 'Pemegang', p: seg(t, 0.45, 0.65), seed: seed),
        const SizedBox(height: 12),
        _Mrz(mrz, t: t, a: 0.55, b: 0.95),
      ]),
    ),
  ));

  final chunks = <List<_StampData>>[];
  for (var i = 0; i < stamps.length; i += 6) {
    chunks.add(stamps.sublist(i, math.min(i + 6, stamps.length)));
  }
  if (chunks.isEmpty) chunks.add(const []);
  final caption = lomba.isEmpty
      ? 'Belum ada lomba tahun ini.'
      : [
          '${lomba.length} lomba di $year.',
          if (wins > 0) '$wins kali juara.',
          if (finals > 0) '$finals kali finalis.',
          if (passed > 0) '$passed tahap dilewati.',
        ].join(' ');
  for (var c = 0; c < chunks.length; c++) {
    pages.add(_stampsPage(
      stamps: chunks[c],
      label: chunks.length > 1 ? 'VISA · ${c + 1}/${chunks.length}' : 'VISA · ${lomba.length} LOMBA',
      title: 'Cap lomba $year',
      caption: c == chunks.length - 1 ? caption : '',
      seed: seed + 10 + c,
      serial: serial,
      pageNo: pageNo++,
    ));
  }

  // Kalender turus per bulan, bulan tersibuk dilingkari.
  final top = perMonth.reduce(math.max);
  final scrapPage = pageNo++;
  pages.add(_Page(
    seconds: 6,
    build: (context, t) => _Paper(
      seed: seed + 20,
      pageNo: scrapPage,
      child: Stack(clipBehavior: Clip.none, children: [
        const _Heading('HALAMAN TEMPEL', 'Tugasku per bulan'),
        Positioned(
          left: 0,
          right: 0,
          top: 76,
          child: Wrap(spacing: 6, runSpacing: 8, children: [
            for (var m = 0; m < 12; m++)
              _fade(
                t,
                0.05 + m * 0.03,
                0.2 + m * 0.03,
                SizedBox(
                  width: 92,
                  height: 52,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${_monthsShort[m].toUpperCase()} · ${perMonth[m]}', style: _label(_pencil.withValues(alpha: 0.7), size: 7.5)),
                      const SizedBox(height: 6),
                      ClipRect(
                        child: CustomPaint(
                          size: const Size(92, 18),
                          painter: _TallyPainter(
                            count: (math.min(perMonth[m], 15) * seg(t, 0.15 + m * 0.03, 0.5 + m * 0.03, Curves.linear)).round(),
                            seed: seed + m,
                          ),
                        ),
                      ),
                    ]),
                    if (top > 0 && m == busiestMonth)
                      Positioned(
                        left: -8,
                        top: -6,
                        child: CustomPaint(size: const Size(100, 50), painter: _DoodlePainter(crown: false, p: seg(t, 0.6, 0.8))),
                      ),
                  ]),
                ),
              ),
          ]),
        ),
        if (photos.isNotEmpty)
          Positioned(
            left: -2,
            bottom: 70,
            child: _drop(t, 0.4, 0.62, -0.06,
                _Polaroid(image: photos.first['thumb_data'] as String?, caption: photos.first['lomba'] as String? ?? '', width: 112, tape: _tapes[3])),
          ),
        Positioned(
          right: 0,
          bottom: 60,
          child: _drop(
            t,
            0.55,
            0.75,
            0.05,
            _StickyNote(
              label: 'BULAN TERSIBUK',
              body: top == 0 ? 'Belum ada tugas yang kamu tandai selesai tahun ini.' : '${_monthsLong[busiestMonth]}: $top tugas beres.',
              footer: tasks == 0 ? 'Centang tugas yang beres.' : 'Total $tasks tugas sepanjang $year.',
              width: photos.isEmpty ? 200 : 140,
            ),
          ),
        ),
      ]),
    ),
  ));

  // Teman seperjalanan.
  final matesPage = pageNo++;
  pages.add(_Page(
    seconds: 5,
    build: (context, t) => _Paper(
      seed: seed + 30,
      pageNo: matesPage,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Heading('BUKU TAMU', 'Teman seperjalanan'),
        const SizedBox(height: 26),
        if (mates.isEmpty)
          _fade(t, 0.1, 0.35, Text('Belum ada catatan tugas dari teman setim tahun ini.', style: _text(_pencil, 14, italic: true)))
        else
          for (var i = 0; i < mates.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 26),
              child: _Signature(
                name: mates[i]['name'] as String,
                role: '${asIntOf(mates[i]['n'])} tugas beres',
                p: seg(t, 0.1 + i * 0.15, 0.35 + i * 0.15),
                seed: seed + 50 + i,
              ),
            ),
        const Spacer(),
        if (mates.isNotEmpty)
          _fade(
            t,
            0.6,
            0.85,
            Text('${_firstName(mates.first['name'] as String?)} paling sering membereskan tugas di tim yang sama denganmu.',
                style: _text(_pencil, 13, italic: true, height: 1.35)),
          ),
      ]),
    ),
  ));

  final best = lomba.where((l) => l['result'] == 'juara').firstOrNull ?? lomba.where((l) => l['result'] == 'finalis').firstOrNull;
  final (word, color, shape) = best == null
      ? ('${lomba.length} LOMBA', _inkBlue, _Shape.oval)
      : _resultStamp(best['result'], best['result_rank']);
  pages.add(_Page(
    seconds: 3,
    poster: _PosterData(
      eyebrow: 'Paspor $year · $name',
      title: best == null ? '${lomba.length} lomba dalam setahun' : best['title'] as String? ?? 'Lomba',
      result: _StampData(top: 'Tahun $year', word: word, date: 'DES $year', color: color, shape: shape, seed: seed + 40),
      stamps: stamps.take(4).toList(),
      photo: photos.firstOrNull?['thumb_data'] as String?,
      photoCaption: photos.firstOrNull?['lomba'] as String? ?? '$year',
      stats: '${lomba.length} LOMBA · $wins JUARA · $tasks TUGAS',
      mrz: mrz,
      serial: serial,
      seed: seed,
    ),
    build: (context, t) => const SizedBox.shrink(),
  ));
  return pages;
}

/// Cap satu lomba di paspor tahunan.
_StampData _lombaStamp(Map<String, dynamic> l, int index) {
  final seed = _seed('${l['id']}');
  final (_, color, _) = _resultStamp(l['result'], l['result_rank']);
  final finished = l['status'] == 'selesai';
  return _StampData(
    top: (l['title'] as String? ?? 'Lomba').trim(),
    word: _shortResult(l),
    date: _stampDate(parseTime(finished ? l['updated_at'] : l['created_at'])),
    color: color,
    shape: _Shape.values[(seed + index) % _Shape.values.length],
    seed: seed,
  );
}

// ---------------------------------------------------------------------------
// Poster untuk dibagikan
// ---------------------------------------------------------------------------

class _PosterData {
  const _PosterData({
    required this.eyebrow,
    required this.title,
    required this.result,
    required this.stamps,
    required this.photo,
    required this.photoCaption,
    required this.stats,
    required this.mrz,
    required this.serial,
    required this.seed,
  });

  final String eyebrow;
  final String title;
  final _StampData result;
  final List<_StampData> stamps;
  final String? photo;
  final String photoCaption;
  final String stats;
  final List<String> mrz;
  final String serial;
  final int seed;
}

/// Halaman paspor ringkas: cap hasil, foto, cap tahap kecil, dan baris mesin.
/// Story 360×640 atau kotak 360×360 (diekspor 1080 piksel lebarnya).
class _Poster extends StatelessWidget {
  const _Poster({required this.data, required this.square, required this.t});

  final _PosterData data;
  final bool square;
  final double t;

  @override
  Widget build(BuildContext context) {
    final brand = Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(99)),
        child: Text('hihu', style: _text(Brand.lime, 11, weight: FontWeight.w800)),
      ),
      const SizedBox(width: 6),
      Text('Lomba', style: _text(_pencil, 11, weight: FontWeight.w800)),
    ]);
    final head = Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(data.eyebrow.toUpperCase(), maxLines: 1, overflow: TextOverflow.ellipsis, style: _label(_inkRed.withValues(alpha: 0.8))),
      const SizedBox(height: 6),
      Text(data.title, maxLines: square ? 2 : 3, overflow: TextOverflow.ellipsis, style: _disp(_pencil, square ? 22 : 28)),
    ]);
    final stats = Text(data.stats, style: _mono(_pencil.withValues(alpha: 0.75), 10.5, weight: FontWeight.w700));
    final polaroid = _drop(t, 0.0, 0.4, -0.06, _Polaroid(image: data.photo, caption: data.photoCaption, width: square ? 124 : 150, tape: _tapes[0]));
    final result = _Stamp(data.result, size: square ? 150 : 190, p: seg(t, 0.15, 0.45, Curves.linear), angle: -0.14);

    final body = square
        ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            head,
            const SizedBox(height: 10),
            Expanded(
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                polaroid,
                const Spacer(),
                result,
              ]),
            ),
            stats,
            const SizedBox(height: 6),
            Row(children: [Expanded(child: _Mrz([data.mrz.first])), const SizedBox(width: 8), brand]),
          ])
        : Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            head,
            const SizedBox(height: 18),
            SizedBox(
              height: 250,
              child: Stack(clipBehavior: Clip.none, children: [
                Positioned(left: 0, top: 10, child: polaroid),
                Positioned(right: -6, bottom: 0, child: result),
              ]),
            ),
            const SizedBox(height: 14),
            if (data.stamps.isNotEmpty)
              SizedBox(
                height: 92,
                child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  for (var i = 0; i < data.stamps.length; i++)
                    _Stamp(data.stamps[i], size: 70, p: seg(t, 0.35 + i * 0.08, 0.45 + i * 0.08, Curves.linear)),
                ]),
              ),
            const Spacer(),
            stats,
            const SizedBox(height: 10),
            _Mrz(data.mrz),
            const SizedBox(height: 12),
            brand,
          ]);

    return Container(
      color: _paper,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: _PaperPainter(data.seed + 99))),
        Positioned(top: 10, right: 16, child: Text('No. ${data.serial}', style: _mono(_inkRed.withValues(alpha: 0.75), 9, spacing: 1.5))),
        Positioned.fill(child: Padding(padding: EdgeInsets.fromLTRB(26, square ? 26 : 34, 22, square ? 16 : 22), child: body)),
      ]),
    );
  }
}

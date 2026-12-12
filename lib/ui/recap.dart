import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Recap bergaya motion graphic: slide penuh layar seperti story, setiap
/// slide punya koreografi sendiri (huruf berjatuhan, angka berputar, garis
/// tergambar, stempel dibanting, konfeti). Per lomba atau per tahun.
/// Jika "Hapus animasi" aktif di HP, slide tampil diam dan maju dengan ketukan.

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
  await Navigator.push(
    context,
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => RecapScreen(slides: _lombaSlides(data), shareName: 'recap-lomba'),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ),
  );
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
          title: 'Recap tahun berapa?',
          options: [for (final y in years) SheetOption(y, 'Recap $y', Icons.auto_awesome_rounded, tone: Tone.lime)],
        );
  if (year == null || !context.mounted) return;
  final data = await recapRepo.year(year);
  if (!context.mounted) return;
  await Navigator.push(
    context,
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 380),
      pageBuilder: (_, __, ___) => RecapScreen(slides: _yearSlides(data), shareName: 'recap-$year'),
      transitionsBuilder: (_, anim, __, child) => FadeTransition(opacity: anim, child: child),
    ),
  );
}

// ---------------------------------------------------------------------------
// Pemutar
// ---------------------------------------------------------------------------

class RecapSlide {
  const RecapSlide({required this.background, required this.ink, this.seconds = 5.5, this.poster = false, required this.build});

  final Color background;
  final Color ink;
  final double seconds;

  /// Slide terakhir: kartu ringkasan yang bisa dibagikan sebagai gambar.
  final bool poster;
  final Widget Function(BuildContext context, double t) build;
}

class RecapScreen extends StatefulWidget {
  const RecapScreen({super.key, required this.slides, required this.shareName});

  final List<RecapSlide> slides;
  final String shareName;

  @override
  State<RecapScreen> createState() => _RecapScreenState();
}

class _RecapScreenState extends State<RecapScreen> with TickerProviderStateMixin {
  late final AnimationController _slide = AnimationController(vsync: this);
  late final AnimationController _ambient = AnimationController(vsync: this, duration: const Duration(seconds: 14));
  final _posterKey = GlobalKey();
  int _index = 0;
  bool _paused = false;
  bool _still = false;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    _slide.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_still && _index < widget.slides.length - 1) _go(_index + 1);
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
    final s = widget.slides[_index];
    _slide.duration = Duration(milliseconds: (s.seconds * 1000).round());
    if (_still) {
      _ambient.stop();
      _slide.value = 1;
    } else {
      if (!_ambient.isAnimating) _ambient.repeat();
      _slide.forward(from: 0);
    }
    HapticFeedback.selectionClick();
  }

  void _go(int index) {
    if (index < 0 || index >= widget.slides.length) return;
    setState(() {
      _index = index;
      _paused = false;
    });
    _start();
  }

  void _pause(bool paused) {
    if (_still) return;
    setState(() => _paused = paused);
    if (paused) {
      _slide.stop();
      _ambient.stop();
    } else {
      _slide.forward();
      _ambient.repeat();
    }
  }

  Future<void> _share() async {
    final boundary = _posterKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _sharing = true);
    try {
      final image = await boundary.toImage(pixelRatio: 3);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      if (data == null) throw StateError('Gambar recap gagal dibuat');
      final dir = await getTemporaryDirectory();
      final file = File(p.join(dir.path, '${widget.shareName}.png'));
      await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
      await SharePlus.instance.share(ShareParams(files: [fs.XFile(file.path, mimeType: 'image/png')], text: 'Recap dari Hihu Lomba'));
    } catch (e) {
      if (mounted) showMessage(context, errorMessage(e));
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  void dispose() {
    _slide.dispose();
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slide = widget.slides[_index];
    final last = _index == widget.slides.length - 1;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: slide.background.computeLuminance() > 0.5 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: slide.background,
        // SizedBox.expand: body Scaffold hanya diberi batas longgar, jadi tanpa ini
        // Stack menyusut setinggi baris progres dan isi slide tidak kelihatan.
        body: SizedBox.expand(
          child: Stack(children: [
          Positioned.fill(
            child: AnimatedContainer(duration: const Duration(milliseconds: 420), color: slide.background),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _ambient,
                builder: (context, _) => CustomPaint(painter: _Ambient(t: _ambient.value, base: slide.background, ink: slide.ink)),
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapUp: (d) {
                final w = MediaQuery.sizeOf(context).width;
                d.localPosition.dx < w / 3 ? _go(_index - 1) : _go(_index + 1);
              },
              onLongPressStart: (_) => _pause(true),
              onLongPressEnd: (_) => _pause(false),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 56, 24, 24),
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, _) {
                      final child = slide.build(context, _slide.value);
                      return slide.poster ? RepaintBoundary(key: _posterKey, child: child) : child;
                    },
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 10, 0),
              child: Row(children: [
                Expanded(
                  child: AnimatedBuilder(
                    animation: _slide,
                    builder: (context, _) => Row(children: [
                      for (var i = 0; i < widget.slides.length; i++)
                        Expanded(
                          child: Container(
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(color: slide.ink.withValues(alpha: 0.22), borderRadius: BorderRadius.circular(2)),
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: i < _index ? 1 : (i == _index ? _slide.value : 0),
                              child: Container(decoration: BoxDecoration(color: slide.ink, borderRadius: BorderRadius.circular(2))),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Tutup recap',
                  onPressed: () => Navigator.maybePop(context),
                  icon: Icon(Icons.close_rounded, color: slide.ink),
                ),
              ]),
            ),
            ),
          ),
          if (_paused)
            Positioned.fill(
              child: IgnorePointer(
                child: Center(child: Icon(Icons.pause_circle_filled_rounded, size: 72, color: slide.ink.withValues(alpha: 0.5))),
              ),
            ),
          if (last)
            Positioned(
              left: 24,
              right: 24,
              bottom: 24,
              child: SafeArea(
                top: false,
                child: Row(children: [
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
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bahan gerak
// ---------------------------------------------------------------------------

/// Kemajuan 0..1 dari bagian [a]..[b] di garis waktu slide.
double seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

/// Gumpalan warna yang melayang pelan di latar.
class _Ambient extends CustomPainter {
  _Ambient({required this.t, required this.base, required this.ink});

  final double t;
  final Color base;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    final colors = [Brand.lime, Brand.blue, const Color(0xFFFF7A59), Brand.lavender];
    for (var i = 0; i < 3; i++) {
      final a = t * math.pi * 2 + i * 2.1;
      final center = Offset(
        size.width * (0.5 + 0.38 * math.sin(a * (1 + i * 0.3))),
        size.height * (0.45 + 0.32 * math.cos(a * (0.8 + i * 0.2))),
      );
      final paint = Paint()
        ..color = colors[(i + base.hashCode) % colors.length].withValues(alpha: base.computeLuminance() > 0.5 ? 0.22 : 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 70);
      canvas.drawCircle(center, size.width * (0.34 + 0.06 * i), paint);
    }
  }

  @override
  bool shouldRepaint(_Ambient old) => old.t != t || old.base != base;
}

/// Kata-kata muncul bergantian dari bawah.
class _Kinetic extends StatelessWidget {
  const _Kinetic(this.text, {required this.t, required this.start, this.step = 0.05, required this.style, this.align = WrapAlignment.start});

  final String text;
  final double t;
  final double start;
  final double step;
  final TextStyle? style;
  final WrapAlignment align;

  @override
  Widget build(BuildContext context) {
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    return Wrap(alignment: align, children: [
      for (var i = 0; i < words.length; i++)
        Builder(builder: (context) {
          final p = seg(t, start + i * step, start + i * step + 0.18, Curves.easeOutBack);
          return Opacity(
            opacity: p.clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, (1 - p) * 36),
              child: Text('${words[i]} ', style: style),
            ),
          );
        }),
    ]);
  }
}

/// Huruf besar yang jatuh satu per satu sambil berputar.
class _DropLetters extends StatelessWidget {
  const _DropLetters(this.text, {required this.t, required this.style, this.start = 0, this.step = 0.06});

  final String text;
  final double t;
  final TextStyle? style;
  final double start;
  final double step;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < text.length; i++)
        Builder(builder: (context) {
          final p = seg(t, start + i * step, start + i * step + 0.22, Curves.elasticOut);
          final fade = seg(t, start + i * step, start + i * step + 0.06);
          return Opacity(
            opacity: fade,
            child: Transform.translate(
              offset: Offset(0, (1 - p) * -120),
              child: Transform.rotate(angle: (1 - p) * (i.isEven ? -0.6 : 0.6), child: Text(text[i], style: style)),
            ),
          );
        }),
    ]);
  }
}

/// Angka yang berputar naik ke nilai akhirnya.
class _Counter extends StatelessWidget {
  const _Counter(this.value, {required this.t, required this.a, required this.b, required this.style, this.suffix = ''});

  final int value;
  final double t;
  final double a;
  final double b;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final p = seg(t, a, b, Curves.easeOutExpo);
    final pop = 1 + 0.12 * math.sin(seg(t, b - 0.05, b + 0.1) * math.pi);
    return Transform.scale(scale: pop, child: Text('${(value * p).round()}$suffix', style: style));
  }
}

/// Muncul dengan pegas dari kecil.
Widget _pop(double t, double a, double b, Widget child) {
  final p = seg(t, a, b, Curves.elasticOut);
  return Opacity(opacity: seg(t, a, a + 0.05), child: Transform.scale(scale: 0.2 + 0.8 * p, child: child));
}

/// Geser masuk dari samping.
Widget _slideIn(double t, double a, double b, Widget child, {double dx = 60, double dy = 0}) {
  final p = seg(t, a, b);
  return Opacity(opacity: p, child: Transform.translate(offset: Offset((1 - p) * dx, (1 - p) * dy), child: child));
}

class _Ring extends CustomPainter {
  _Ring({required this.progress, required this.color, required this.track});

  final double progress;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final stroke = size.width * 0.08;
    final r = rect.deflate(stroke / 2);
    canvas.drawArc(r, 0, math.pi * 2, false, Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke);
    canvas.drawArc(r, -math.pi / 2, math.pi * 2 * progress, false, Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke);
  }

  @override
  bool shouldRepaint(_Ring old) => old.progress != progress;
}

class _Confetti extends CustomPainter {
  _Confetti({required this.p});

  final double p;
  static final _pieces = List.generate(90, (i) {
    final r = math.Random(i * 7919);
    return (
      r.nextDouble() * math.pi * 2,
      0.35 + r.nextDouble() * 0.65,
      [Brand.lime, Brand.blue, const Color(0xFFFF7A59), Brand.lavender, Colors.white][i % 5],
      4 + r.nextDouble() * 6,
      r.nextDouble() * 10 - 5,
    );
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (p <= 0) return;
    final origin = Offset(size.width / 2, size.height * 0.42);
    for (final (angle, speed, color, side, spin) in _pieces) {
      final x = origin.dx + math.cos(angle) * speed * p * size.width * 0.7;
      final y = origin.dy + math.sin(angle) * speed * p * size.height * 0.45 + p * p * size.height * 0.55;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(spin * p * 3);
      canvas.drawRect(Rect.fromCenter(center: Offset.zero, width: side, height: side * 0.55),
          Paint()..color = color.withValues(alpha: (1 - p * 0.9).clamp(0.0, 1.0)));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Confetti old) => old.p != p;
}

TextStyle _display(BuildContext context, Color color, double size, {FontWeight weight = FontWeight.w800, double height = 1.0}) =>
    (context.tt.displayLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: height, letterSpacing: -1);

TextStyle _body(BuildContext context, Color color, {double size = 17, FontWeight weight = FontWeight.w600}) =>
    (context.tt.bodyLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: 1.3);

// ---------------------------------------------------------------------------
// Recap per lomba
// ---------------------------------------------------------------------------

String _resultLabel(Map<String, dynamic> d) => switch (d['result']) {
      'juara' => (d['result_rank'] is num) ? 'JUARA ${(d['result_rank'] as num).toInt()}' : 'JUARA',
      'finalis' => 'FINALIS',
      'tidak_lolos' => 'BELUM LOLOS',
      'batal' => 'BATAL',
      _ => 'MASIH BERJUANG',
    };

List<RecapSlide> _lombaSlides(Map<String, dynamic> d) {
  const coral = Color(0xFFFF7A59);
  final title = d['title'] as String? ?? 'Lomba';
  final created = parseTime(d['created_at']) ?? DateTime.now();
  final finished = d['status'] == 'selesai' ? (parseTime(d['updated_at']) ?? DateTime.now()) : DateTime.now();
  final days = math.max(1, finished.difference(created).inDays + 1);
  final stages = (d['stages'] as List).cast<Map<String, dynamic>>();
  final people = (d['people'] as List).cast<Map<String, dynamic>>();
  final done = asIntOf(d['task_done']);
  final total = asIntOf(d['task_total']);
  final win = d['result'] == 'juara' || d['result'] == 'finalis';
  final decision = d['decision'] as String?;
  final kind = cardKindLabels[d['kind']] ?? 'Lomba';

  return [
    // 1. Pembuka: huruf RECAP berjatuhan, judul lomba muncul per kata, trio melompat.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _slideIn(t, 0.0, 0.2, Text(kind.toUpperCase(), style: _body(context, Brand.lime, size: 14, weight: FontWeight.w800)), dx: -40),
        const SizedBox(height: 10),
        FittedBox(child: _DropLetters('RECAP', t: t, style: _display(context, Brand.lime, 96), start: 0.05)),
        const SizedBox(height: 16),
        _Kinetic(title, t: t, start: 0.35, style: _display(context, Colors.white, 34, height: 1.1)),
        const Spacer(),
        Align(
          alignment: Alignment.bottomCenter,
          child: Transform.translate(
            offset: Offset(0, (1 - seg(t, 0.55, 0.85, Curves.elasticOut)) * 220),
            child: const MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.halo), (Cast.koko, Pose.juara)], size: 190, onDark: true),
          ),
        ),
      ]),
    ),
    // 2. Durasi: cincin waktu tersapu, angka hari berputar.
    RecapSlide(
      background: Brand.blue,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Kinetic('Perjalanan tim ini', t: t, start: 0.0, style: _display(context, Colors.white, 32, height: 1.1)),
        const Spacer(),
        Center(
          child: SizedBox(
            width: 250,
            height: 250,
            child: CustomPaint(
              painter: _Ring(progress: seg(t, 0.12, 0.7, Curves.easeInOutCubic), color: Brand.lime, track: Colors.white24),
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  _Counter(days, t: t, a: 0.12, b: 0.7, style: _display(context, Colors.white, 84)),
                  Text('hari', style: _body(context, Colors.white70, size: 20)),
                ]),
              ),
            ),
          ),
        ),
        const Spacer(),
        _slideIn(
          t,
          0.6,
          0.85,
          Text(
            '${formatDate(created)} → ${d['status'] == 'selesai' ? formatDate(finished) : 'hari ini'}',
            style: _body(context, Colors.white, size: 18),
          ),
        ),
      ]),
    ),
    // 3. Tahapan: garis tergambar ke bawah, simpul muncul bergiliran.
    RecapSlide(
      background: Brand.lavender,
      ink: Brand.ink,
      build: (context, t) {
        final shown = stages.take(6).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic(shown.isEmpty ? 'Belum ada tahapan tercatat' : 'Tahap demi tahap', t: t, start: 0, style: _display(context, Brand.ink, 34, height: 1.1)),
          const SizedBox(height: 28),
          Expanded(
            child: Stack(children: [
              Positioned(
                left: 15,
                top: 8,
                child: Container(
                  width: 4,
                  height: (shown.length * 76.0 - 40.0).clamp(0.0, 600.0) * seg(t, 0.12, 0.75, Curves.easeInOutCubic),
                  decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              Column(children: [
                for (var i = 0; i < shown.length; i++)
                  SizedBox(
                    height: 76,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      _pop(
                        t,
                        0.15 + i * 0.1,
                        0.35 + i * 0.1,
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: switch (shown[i]['outcome']) { 'lolos' => Brand.lime, 'gugur' => coral, _ => Colors.white },
                            shape: BoxShape.circle,
                            border: Border.all(color: Brand.ink, width: 3),
                          ),
                          child: Icon(
                            switch (shown[i]['outcome']) {
                              'lolos' => Icons.check_rounded,
                              'gugur' => Icons.close_rounded,
                              _ => Icons.more_horiz_rounded,
                            },
                            size: 18,
                            color: Brand.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _slideIn(
                          t,
                          0.2 + i * 0.1,
                          0.4 + i * 0.1,
                          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(shown[i]['title'] as String? ?? '', style: _body(context, Brand.ink, size: 18, weight: FontWeight.w800)),
                            Text(
                              switch (shown[i]['outcome']) {
                                'lolos' => 'Lolos',
                                'gugur' => 'Gugur',
                                _ => parseTime(shown[i]['due_at']) == null ? '—' : formatDate(parseTime(shown[i]['due_at'])),
                              },
                              style: _body(context, Brand.ink.withValues(alpha: 0.6), size: 14),
                            ),
                          ]),
                        ),
                      ),
                    ]),
                  ),
              ]),
            ]),
          ),
        ]);
      },
    ),
    // 4. Tugas: angka besar, batang kontribusi tumbuh, mahkota bergoyang.
    RecapSlide(
      background: Brand.lime,
      ink: Brand.ink,
      build: (context, t) {
        final top = people.isEmpty ? 1 : asIntOf(people.first['n']);
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _Counter(done, t: t, a: 0.0, b: 0.4, style: _display(context, Brand.ink, 96)),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: _slideIn(t, 0.3, 0.5, Text('dari $total\ntugas selesai', style: _body(context, Brand.ink, size: 18, weight: FontWeight.w800))),
            ),
          ]),
          const SizedBox(height: 28),
          if (people.isEmpty)
            _Kinetic('Tandai tugas selesai supaya kontribusi tiap orang terlihat di recap.', t: t, start: 0.4, style: _body(context, Brand.ink))
          else
            for (var i = 0; i < people.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    if (i == 0)
                      Transform.rotate(
                        angle: math.sin(t * math.pi * 10) * 0.25 * seg(t, 0.6, 0.7),
                        child: _pop(t, 0.55, 0.75, const Icon(Icons.emoji_events_rounded, color: Brand.ink, size: 26)),
                      ),
                    if (i == 0) const SizedBox(width: 6),
                    Expanded(
                      child: Text(people[i]['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                          style: _body(context, Brand.ink, weight: FontWeight.w800)),
                    ),
                    Text('${asIntOf(people[i]['n'])}', style: _body(context, Brand.ink, weight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, box) => Container(
                      height: 14,
                      width: box.maxWidth * (asIntOf(people[i]['n']) / top) * seg(t, 0.35 + i * 0.07, 0.75 + i * 0.07, Curves.easeOutCubic),
                      decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(7)),
                    ),
                  ),
                ]),
              ),
        ]);
      },
    ),
    // 5. Jejak: kartu angka berputar masuk, kutipan keputusan diketik.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      seconds: 6.5,
      build: (context, t) {
        final tiles = [
          ('Catatan', asIntOf(d['notes']), Brand.lime),
          ('Keputusan', asIntOf(d['decisions']), Brand.lavender),
          ('Berkas', asIntOf(d['files']), Brand.blue),
          ('Foto', asIntOf(d['photos']), coral),
        ];
        final quote = decision ?? '';
        final typed = quote.isEmpty ? '' : quote.substring(0, (quote.length * seg(t, 0.45, 0.9, Curves.linear)).round().clamp(0, quote.length));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic('Jejak yang ditinggalkan', t: t, start: 0, style: _display(context, Colors.white, 32, height: 1.1)),
          const SizedBox(height: 22),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              for (var i = 0; i < tiles.length; i++)
                Builder(builder: (context) {
                  final p = seg(t, 0.1 + i * 0.07, 0.35 + i * 0.07, Curves.easeOutBack);
                  return Opacity(
                    opacity: seg(t, 0.1 + i * 0.07, 0.2 + i * 0.07),
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0015)
                        ..rotateX((1 - p) * math.pi / 2),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: tiles[i].$3, borderRadius: BorderRadius.circular(24)),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                          Text(tiles[i].$1, style: _body(context, Brand.ink, size: 15, weight: FontWeight.w800)),
                          _Counter(tiles[i].$2, t: t, a: 0.15 + i * 0.07, b: 0.5 + i * 0.07, style: _display(context, Brand.ink, 40)),
                        ]),
                      ),
                    ),
                  );
                }),
            ],
          ),
          const Spacer(),
          if (quote.isNotEmpty)
            _slideIn(
              t,
              0.4,
              0.5,
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(border: Border.all(color: Colors.white24), borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('KEPUTUSAN', style: _body(context, Brand.lime, size: 12, weight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  Text('“$typed${typed.length < quote.length ? '▍' : '”'}',
                      maxLines: 5, overflow: TextOverflow.ellipsis, style: _body(context, Colors.white, size: 18)),
                ]),
              ),
              dy: 40,
              dx: 0,
            ),
        ]);
      },
    ),
    // 6. Hasil: stempel dibanting, layar bergetar, konfeti meledak.
    RecapSlide(
      background: win ? Brand.lime : coral,
      ink: Brand.ink,
      build: (context, t) {
        final slam = seg(t, 0.18, 0.36, Curves.easeInCubic);
        final shake = t > 0.36 ? math.sin((t - 0.36) * 120) * 10 * (1 - seg(t, 0.36, 0.55)) : 0.0;
        return Stack(children: [
          if (win) Positioned.fill(child: CustomPaint(painter: _Confetti(p: seg(t, 0.36, 1.0, Curves.easeOutQuad)))),
          Transform.translate(
            offset: Offset(shake, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              _Kinetic('Hasil akhir', t: t, start: 0, style: _display(context, Brand.ink, 32)),
              const Spacer(),
              Center(
                child: Opacity(
                  opacity: seg(t, 0.18, 0.22),
                  child: Transform.scale(
                    scale: 3.2 - 2.2 * slam,
                    child: Transform.rotate(
                      angle: -0.12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        decoration: BoxDecoration(border: Border.all(color: Brand.ink, width: 6), borderRadius: BorderRadius.circular(18)),
                        child: FittedBox(child: Text(_resultLabel(d), style: _display(context, Brand.ink, 58))),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Center(
                child: _pop(t, 0.5, 0.75, Mascot(win ? Pose.juara : Pose.senang, who: win ? Cast.koko : Cast.semi, size: 150)),
              ),
              const Spacer(),
              _Kinetic(
                win ? 'Kerja keras terbayar. Rayakan dulu!' : 'Setiap lomba menambah jam terbang. Lanjut ke berikutnya!',
                t: t,
                start: 0.6,
                style: _body(context, Brand.ink, size: 20, weight: FontWeight.w800),
              ),
            ]),
          ),
        ]);
      },
    ),
    // 7. Poster ringkasan untuk dibagikan.
    RecapSlide(
      background: const Color(0xFFF4F3F7),
      ink: Brand.ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _pop(
        t,
        0.0,
        0.5,
        _Poster(
          eyebrow: '${d['team_name'] ?? 'Tim'} · $kind',
          title: title,
          badge: _resultLabel(d),
          win: win,
          stats: [('$days', 'hari'), ('$done', 'tugas'), ('${asIntOf(d['decisions'])}', 'keputusan')],
        ),
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Recap per tahun
// ---------------------------------------------------------------------------

List<RecapSlide> _yearSlides(Map<String, dynamic> d) {
  const coral = Color(0xFFFF7A59);
  final year = d['year'] as int;
  final lomba = (d['lomba'] as List).cast<Map<String, dynamic>>();
  final perMonth = (d['per_month'] as List).cast<int>();
  final mates = (d['mates'] as List).cast<Map<String, dynamic>>();
  final name = (d['my_name'] as String? ?? '').split(' ').first;
  final tasks = perMonth.fold<int>(0, (a, b) => a + b);
  final wins = lomba.where((l) => l['result'] == 'juara').toList();
  final finalis = lomba.where((l) => l['result'] == 'finalis').length;
  final lost = lomba.where((l) => l['result'] == 'tidak_lolos' || l['result'] == 'batal').length;
  final running = lomba.where((l) => l['status'] != 'selesai').length;
  final bestMonth = tasks == 0 ? -1 : perMonth.indexOf(perMonth.reduce(math.max));
  final peak = perMonth.reduce(math.max);
  const monthNames = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];
  const longMonths = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  final kinds = <String, int>{};
  for (final l in lomba) {
    kinds.update(l['kind'] as String? ?? 'lainnya', (v) => v + 1, ifAbsent: () => 1);
  }

  return [
    // 1. Tahun berputar seperti mesin slot.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Kinetic(name.isEmpty ? 'Recap tahunmu' : 'Halo, $name. Ini tahunmu', t: t, start: 0, style: _display(context, Colors.white, 30, height: 1.1)),
        const Spacer(),
        Center(child: _SlotNumber(year, t: t, style: _display(context, Brand.lime, 110))),
        const SizedBox(height: 12),
        Center(child: _slideIn(t, 0.55, 0.75, Text('di Hihu Lomba', style: _body(context, Colors.white70, size: 20)), dx: 0, dy: 30)),
        const Spacer(),
        Center(
          child: Transform.translate(
            offset: Offset(0, (1 - seg(t, 0.6, 0.9, Curves.elasticOut)) * 220),
            child: const MascotGroup([(Cast.semi, Pose.halo), (Cast.heksa, Pose.senang), (Cast.koko, Pose.senang)], size: 170, onDark: true),
          ),
        ),
      ]),
    ),
    // 2. Jumlah lomba dan jenisnya.
    RecapSlide(
      background: Brand.blue,
      ink: Colors.white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Counter(lomba.length, t: t, a: 0, b: 0.4, style: _display(context, Colors.white, 120)),
        _Kinetic('lomba kamu jalani bersama tim', t: t, start: 0.25, style: _display(context, Colors.white, 30, height: 1.1)),
        const SizedBox(height: 28),
        for (final (i, e) in kinds.entries.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _slideIn(
              t,
              0.4 + i * 0.08,
              0.6 + i * 0.08,
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(99)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('${e.value}×', style: _body(context, Brand.lime, size: 20, weight: FontWeight.w800)),
                  const SizedBox(width: 10),
                  Text(cardKindLabels[e.key] ?? e.key, style: _body(context, Colors.white, size: 18)),
                ]),
              ),
              dx: -80,
            ),
          ),
      ]),
    ),
    // 3. Hasil: kolom tumbuh, daftar juara mengalir.
    RecapSlide(
      background: Brand.lime,
      ink: Brand.ink,
      seconds: 6,
      build: (context, t) {
        final bars = [('Juara', wins.length, Brand.ink), ('Finalis', finalis, Brand.blue), ('Belum lolos', lost, coral), ('Berjalan', running, Colors.white)];
        final maxBar = math.max(1, bars.map((b) => b.$2).reduce(math.max));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _Kinetic('Hasil yang dipetik', t: t, start: 0, style: _display(context, Brand.ink, 34, height: 1.1)),
          const SizedBox(height: 24),
          SizedBox(
            height: 230,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              for (var i = 0; i < bars.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                      _Counter(bars[i].$2, t: t, a: 0.15 + i * 0.08, b: 0.5 + i * 0.08, style: _display(context, Brand.ink, 30)),
                      const SizedBox(height: 6),
                      Container(
                        height: 150 * (bars[i].$2 / maxBar) * seg(t, 0.15 + i * 0.08, 0.5 + i * 0.08, Curves.easeOutBack) + 6,
                        decoration: BoxDecoration(color: bars[i].$3, borderRadius: BorderRadius.circular(14)),
                      ),
                      const SizedBox(height: 8),
                      Text(bars[i].$1, textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 13, weight: FontWeight.w800)),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 22),
          for (final (i, w) in wins.take(4).indexed)
            _slideIn(
              t,
              0.55 + i * 0.07,
              0.75 + i * 0.07,
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '🏆 ${w['title']}${w['result_rank'] is num ? ' (Juara ${(w['result_rank'] as num).toInt()})' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _body(context, Brand.ink, weight: FontWeight.w800),
                ),
              ),
            ),
        ]);
      },
    ),
    // 4. Peta panas tugas per bulan.
    RecapSlide(
      background: Brand.ink,
      ink: Colors.white,
      seconds: 6,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Counter(tasks, t: t, a: 0, b: 0.45, style: _display(context, Brand.lime, 104)),
        _Kinetic('tugas kamu selesaikan', t: t, start: 0.2, style: _display(context, Colors.white, 30, height: 1.1)),
        const SizedBox(height: 26),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var m = 0; m < 12; m++)
              Builder(builder: (context) {
                final p = seg(t, 0.25 + m * 0.035, 0.4 + m * 0.035, Curves.easeOutBack);
                final heat = peak == 0 ? 0.0 : perMonth[m] / peak;
                return Transform.scale(
                  scale: 0.4 + 0.6 * p,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Color.lerp(Colors.white10, Brand.lime, heat * p),
                      borderRadius: BorderRadius.circular(14),
                      border: m == bestMonth ? Border.all(color: Colors.white, width: 2) : null,
                    ),
                    alignment: Alignment.center,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Text(monthNames[m], style: _body(context, heat > 0.5 ? Brand.ink : Colors.white, size: 12, weight: FontWeight.w800)),
                      Text('${perMonth[m]}', style: _body(context, heat > 0.5 ? Brand.ink : Colors.white70, size: 13)),
                    ]),
                  ),
                );
              }),
          ],
        ),
        const Spacer(),
        if (bestMonth >= 0)
          _Kinetic('Bulan paling produktif: ${longMonths[bestMonth]}.', t: t, start: 0.75, style: _body(context, Colors.white, size: 20, weight: FontWeight.w800)),
      ]),
    ),
    // 5. Rekan setim: podium naik.
    RecapSlide(
      background: Brand.lavender,
      ink: Brand.ink,
      build: (context, t) {
        final order = mates.length >= 3 ? [mates[1], mates[0], mates[2]] : mates;
        final heights = mates.length >= 3 ? [120.0, 170.0, 90.0] : [170.0, 120.0, 90.0];
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _Kinetic(mates.isEmpty ? 'Tahun depan, ajak tim lebih banyak!' : 'Rekan setim paling rajin', t: t, start: 0,
              style: _display(context, Brand.ink, 34, height: 1.1)),
          const Spacer(),
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var i = 0; i < order.length; i++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    _pop(t, 0.45 + i * 0.1, 0.7 + i * 0.1, Avatar(order[i]['name'] as String?, size: 58)),
                    const SizedBox(height: 6),
                    _slideIn(
                      t,
                      0.5 + i * 0.1,
                      0.7 + i * 0.1,
                      Text(order[i]['name'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 14, weight: FontWeight.w800)),
                      dx: 0,
                      dy: 20,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: heights[i] * seg(t, 0.15 + i * 0.08, 0.5 + i * 0.08, Curves.easeOutBack),
                      alignment: Alignment.topCenter,
                      padding: const EdgeInsets.only(top: 10),
                      decoration: BoxDecoration(color: Brand.ink, borderRadius: const BorderRadius.vertical(top: Radius.circular(16))),
                      child: Text('${asIntOf(order[i]['n'])}', style: _body(context, Brand.lime, size: 22, weight: FontWeight.w800)),
                    ),
                  ]),
                ),
              ),
          ]),
          const SizedBox(height: 12),
          if (mates.isNotEmpty)
            _slideIn(t, 0.75, 0.95, Text('tugas selesai tahun ini', textAlign: TextAlign.center, style: _body(context, Brand.ink, size: 15)),
                dx: 0, dy: 20),
        ]);
      },
    ),
    // 6. Poster.
    RecapSlide(
      background: const Color(0xFFF4F3F7),
      ink: Brand.ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _pop(
        t,
        0.0,
        0.5,
        _Poster(
          eyebrow: name.isEmpty ? 'Recap Hihu Lomba' : 'Recap $name',
          title: 'Tahun $year',
          badge: wins.isNotEmpty ? '${wins.length}× JUARA' : (finalis > 0 ? '$finalis× FINALIS' : '${lomba.length} LOMBA'),
          win: wins.isNotEmpty || finalis > 0,
          stats: [('${lomba.length}', 'lomba'), ('$tasks', 'tugas'), ('${asIntOf(d['stages_passed'])}', 'tahap lolos')],
        ),
      ),
    ),
  ];
}

/// Angka tahun yang tiap digitnya berputar seperti mesin slot.
class _SlotNumber extends StatelessWidget {
  const _SlotNumber(this.value, {required this.t, required this.style});

  final int value;
  final double t;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    final digits = '$value'.split('');
    final h = (style.fontSize ?? 100) * 1.05;
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < digits.length; i++)
        Builder(builder: (context) {
          final target = int.parse(digits[i]);
          final spins = 2 + i;
          final p = seg(t, 0.05 + i * 0.07, 0.45 + i * 0.07, Curves.easeOutCubic);
          final position = (spins * 10 + target) * p;
          return SizedBox(
            height: h,
            child: ClipRect(
              child: Stack(children: [
                for (final offset in [0, 1])
                  Transform.translate(
                    offset: Offset(0, ((position.floor() + offset) - position) * h),
                    child: Text('${(position.floor() + offset) % 10}', style: style.copyWith(height: 1.05)),
                  ),
              ]),
            ),
          );
        }),
    ]);
  }
}

/// Kartu ringkasan yang dijadikan gambar saat dibagikan.
class _Poster extends StatelessWidget {
  const _Poster({required this.eyebrow, required this.title, required this.badge, required this.win, required this.stats});

  final String eyebrow;
  final String title;
  final String badge;
  final bool win;
  final List<(String, String)> stats;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AspectRatio(
        aspectRatio: 4 / 5,
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(color: Brand.ink, borderRadius: BorderRadius.circular(32)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Brand.lime, borderRadius: BorderRadius.circular(99)),
                child: Text('hihu', style: _body(context, Brand.ink, size: 13, weight: FontWeight.w800)),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(eyebrow, maxLines: 1, overflow: TextOverflow.ellipsis, style: _body(context, Colors.white70, size: 13)),
              ),
            ]),
            const SizedBox(height: 14),
            Text(title, maxLines: 3, overflow: TextOverflow.ellipsis, style: _display(context, Colors.white, 30, height: 1.1)),
            const SizedBox(height: 12),
            Transform.rotate(
              angle: -0.06,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(border: Border.all(color: win ? Brand.lime : Colors.white54, width: 3), borderRadius: BorderRadius.circular(12)),
                child: Text(badge, style: _display(context, win ? Brand.lime : Colors.white, 24)),
              ),
            ),
            const Spacer(),
            const Align(
              alignment: Alignment.center,
              child: MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)], size: 120, onDark: true, animate: false),
            ),
            const Spacer(),
            Row(children: [
              for (final (value, label) in stats)
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(value, style: _display(context, Brand.lime, 30)),
                    Text(label, style: _body(context, Colors.white70, size: 13)),
                  ]),
                ),
            ]),
          ]),
        ),
      ),
    );
  }
}

int asIntOf(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

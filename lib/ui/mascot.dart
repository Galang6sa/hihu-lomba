import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

part 'mascot_data.dart';

/// Pose maskot. Bentuk tiap maskot (Cast) berasal dari tool/mascot.py,
/// sumber yang sama dengan ikon app dan gambar pratinjau di docs/gambar.
///
/// Siapa tampil di mana:
/// * Semi: tab Tim, anggota, undangan. Wajah tim.
/// * Heksa: tab Hari ini, catatan, simpan dari WhatsApp.
/// * Koko: tab Lomba, isi card (tahap, deadline, hasil), dan error.
/// * Bersama ([MascotGroup]): layar masuk, belum punya tim, card juara/finalis.
enum Pose { normal, halo, senang, mikir, panik, tidur, juara, baca }

class _Layer {
  const _Layer(this.role, this.d, {this.stroke = 0, this.alpha = 1, this.prop = false});

  final String role;
  final String d;
  final double stroke;
  final double alpha;

  /// Hiasan (konfeti, tanda tanya, zz). Disembunyikan saat props = false.
  final bool prop;
}

class _Eyes {
  const _Eyes(this.style, this.dx, this.dy);

  /// 'open', 'lid' (atas terpotong datar), 'wide', 'happy', 'closed', atau
  /// 'none' (wajah digambar lewat lapisan biasa).
  final String style;

  /// Arah pandang sebagai vektor satuan; (0, 0) = lurus ke depan.
  final double dx;
  final double dy;
}

class _EyeSpot {
  const _EyeSpot(this.x, this.y, this.r);

  final double x;
  final double y;
  final double r;
}

class _PoseData {
  const _PoseData({required this.eyes, required this.tilt, required this.layers});

  final _Eyes eyes;
  final double tilt;
  final List<_Layer> layers;
}

class _CastData {
  const _CastData({
    required this.name,
    required this.eyeMode,
    required this.eyeSpots,
    required this.pupilRatio,
    required this.lidCut,
    required this.arcHalf,
    required this.arcLift,
    required this.arcStroke,
    required this.variants,
    required this.poses,
  });

  final String name;

  /// 'sclera' (mata putih + pupil) atau 'dot' (mata titik tinta).
  final String eyeMode;
  final List<_EyeSpot> eyeSpots;
  final double pupilRatio;
  final double lidCut;
  final double arcHalf;
  final double arcLift;
  final double arcStroke;
  final Map<String, Map<String, int>> variants;
  final Map<Pose, _PoseData> poses;
}

/// Nama maskot untuk teks dan pembaca layar.
extension CastName on Cast {
  String get label => _cast[this]!.name;
}

final Map<String, Path> _pathCache = {};

/// Parser kecil untuk path dari tool/mascot.py: M, L, C, Q, Z, dan E (elips).
Path _parsePath(String d) => _pathCache.putIfAbsent(d, () {
      final path = Path();
      final t = d.split(' ');
      var i = 0;
      double n() => double.parse(t[i++]);
      while (i < t.length) {
        final cmd = t[i++];
        switch (cmd) {
          case 'M':
            path.moveTo(n(), n());
          case 'L':
            path.lineTo(n(), n());
          case 'C':
            path.cubicTo(n(), n(), n(), n(), n(), n());
          case 'Q':
            path.quadraticBezierTo(n(), n(), n(), n());
          case 'Z':
            path.close();
          case 'E':
            final cx = n();
            final cy = n();
            final rx = n();
            final ry = n();
            path.addOval(Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2));
        }
      }
      return path;
    });

class _MascotPainter extends CustomPainter {
  _MascotPainter({
    required this.who,
    required this.pose,
    required this.variant,
    required this.blink,
    required this.lift,
    required this.stretch,
    required this.look,
    required this.props,
  });

  final Cast who;
  final Pose pose;
  final String variant;
  final double blink;
  final double lift;
  final double stretch;
  final Offset? look;
  final bool props;

  _CastData get _data => _cast[who]!;

  Color _color(String role) => Color(_data.variants[variant]?[role] ?? 0xFF000000);

  @override
  void paint(Canvas canvas, Size size) {
    final data = _data.poses[pose]!;
    final s = size.shortestSide / 300;
    canvas.save();
    canvas.translate((size.width - 300 * s) / 2, (size.height - 300 * s) / 2);
    canvas.scale(s);

    canvas.translate(150, 262 - lift);
    canvas.rotate(data.tilt * math.pi / 180);
    canvas.scale(1 / stretch, stretch);
    canvas.translate(-150, -262);

    // Lapisan bernama 'eyes' menandai urutan mata (di atas badan, di bawah aksesori).
    for (final l in data.layers) {
      if (l.role == 'eyes') {
        _drawEyes(canvas, data.eyes);
      } else if (props || !l.prop) {
        _drawLayer(canvas, l);
      }
    }
    canvas.restore();
  }

  void _drawLayer(Canvas canvas, _Layer l) {
    final paint = Paint()
      ..isAntiAlias = true
      ..color = _color(l.role).withValues(alpha: l.alpha);
    if (l.stroke > 0) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = l.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    canvas.drawPath(_parsePath(l.d), paint);
  }

  void _drawEyes(Canvas canvas, _Eyes e) {
    if (e.style == 'none') return;
    final cast = _data;
    final white = Paint()..color = _color('eyeWhite');
    final ink = Paint()..color = _color('pupil');
    // Arah pandang dari luar (mis. melirik teman dalam MascotGroup) hanya untuk mata terbuka.
    final dir = (look != null && (e.style == 'open' || e.style == 'lid')) ? look! : Offset(e.dx, e.dy);
    final open = 1 - 0.92 * blink;
    for (final spot in cast.eyeSpots) {
      final c = Offset(spot.x, spot.y);
      final r = spot.r;
      if (e.style == 'happy' || e.style == 'closed') {
        final half = r * cast.arcHalf;
        final lift = half * cast.arcLift * 2;
        final p = Path();
        if (e.style == 'happy') {
          p
            ..moveTo(c.dx - half, c.dy + lift / 2)
            ..cubicTo(c.dx - half * 0.6, c.dy - lift, c.dx + half * 0.6, c.dy - lift, c.dx + half, c.dy + lift / 2);
        } else {
          p
            ..moveTo(c.dx - half, c.dy)
            ..cubicTo(c.dx - half * 0.6, c.dy + lift, c.dx + half * 0.6, c.dy + lift, c.dx + half, c.dy);
        }
        canvas.drawPath(
          p,
          Paint()
            ..color = _color('eyeStroke')
            ..style = PaintingStyle.stroke
            ..strokeWidth = cast.arcStroke
            ..strokeCap = StrokeCap.round,
        );
        continue;
      }
      canvas.save();
      if (e.style == 'lid') {
        // Kelopak setengah turun: bagian atas mata terpotong datar.
        canvas.clipRect(Rect.fromLTRB(c.dx - r * 2, c.dy - r * cast.lidCut, c.dx + r * 2, c.dy + r * 3));
      }
      if (e.style == 'wide') {
        // Kaget: mata putih membesar, pupil mengecil di tengah.
        final rw = r * (cast.eyeMode == 'sclera' ? 1.12 : 1.75);
        final oval = Rect.fromCenter(center: c, width: rw * 2, height: rw * 2 * open);
        canvas.drawOval(oval, white);
        canvas.clipPath(Path()..addOval(oval));
        canvas.drawCircle(c, rw * 0.28, ink);
      } else if (cast.eyeMode == 'sclera') {
        // Mata putih; pupil menempel di tepi sesuai arah pandang.
        final oval = Rect.fromCenter(center: c, width: r * 2, height: r * 2 * open);
        canvas.drawOval(oval, white);
        canvas.clipPath(Path()..addOval(oval));
        final pr = r * cast.pupilRatio;
        canvas.drawCircle(c + dir * (r - pr), pr, ink);
      } else {
        // Mata titik tinta.
        canvas.drawOval(
          Rect.fromCenter(center: c + dir * (r * 0.35), width: r * 2, height: r * 2.3 * open),
          ink,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_MascotPainter old) =>
      old.who != who ||
      old.pose != pose ||
      old.variant != variant ||
      old.blink != blink ||
      old.lift != lift ||
      old.stretch != stretch ||
      old.look != look ||
      old.props != props;
}

/// Satu maskot. Berkedip sesekali, dan melompat kecil saat diketuk.
/// Varian warna otomatis mengikuti latar terang atau gelap.
class Mascot extends StatefulWidget {
  const Mascot(
    this.pose, {
    super.key,
    this.who = Cast.semi,
    this.size = 96,
    this.onDark,
    this.animate = true,
    this.look,
    this.props = true,
    this.phase = 0,
    this.semanticLabel,
    this.interactive = true,
  });

  final Pose pose;
  final Cast who;
  final double size;

  /// null = ikut tema (mode gelap memakai varian 'gelap').
  final bool? onDark;
  final bool animate;

  /// Arah pandang pengganti (vektor satuan), untuk melirik maskot lain.
  final Offset? look;

  /// false = tanpa hiasan (konfeti, tanda tanya, zz).
  final bool props;

  /// Awal gerak mengambang (0..1), supaya beberapa maskot tidak bergerak serempak.
  final double phase;
  final String? semanticLabel;

  /// false = maskot tidak menangkap ketukan (dipakai di dalam tombol, avatar,
  /// dan kartu yang bisa diketuk, supaya ketukan sampai ke tombolnya).
  final bool interactive;

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with TickerProviderStateMixin {
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2800), value: widget.phase);
  late final AnimationController _blink =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 140));
  late final AnimationController _hop =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 520));
  final _random = math.Random();
  Timer? _blinkTimer;
  bool _reduced = false;

  bool get _alive => widget.animate && !_reduced;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(Mascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate || oldWidget.size != widget.size) _sync();
  }

  void _sync() {
    if (_alive) {
      // Mengambang pelan hanya untuk maskot besar, supaya list tetap tenang.
      if (widget.size >= 110 && !_idle.isAnimating) _idle.repeat();
      if (widget.size < 110 && _idle.isAnimating) _idle.stop();
      _blinkTimer ??= _scheduleBlink();
    } else {
      _idle.stop();
      _blinkTimer?.cancel();
      _blinkTimer = null;
    }
  }

  Timer _scheduleBlink() => Timer(Duration(milliseconds: 2400 + _random.nextInt(3200)), () async {
        if (!mounted) return;
        await _blink.forward();
        if (!mounted) return;
        await _blink.reverse();
        if (!mounted) return;
        _blinkTimer = _alive ? _scheduleBlink() : null;
      });

  void _onTap() {
    if (!_alive) return;
    HapticFeedback.selectionClick();
    _hop.forward(from: 0);
  }

  @override
  void dispose() {
    _blinkTimer?.cancel();
    _idle.dispose();
    _blink.dispose();
    _hop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = widget.onDark ?? Theme.of(context).brightness == Brightness.dark;
    final variant = dark ? 'gelap' : 'terang';
    return Semantics(
      image: true,
      label: widget.semanticLabel ?? '${widget.who.label}, maskot Hihu Lomba',
      child: GestureDetector(
        // Tanpa onTap, maskot tidak ikut berebut ketukan dengan tombol di luarnya.
        onTap: widget.interactive && _alive ? _onTap : null,
        behavior: widget.interactive && _alive ? HitTestBehavior.opaque : HitTestBehavior.deferToChild,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: Listenable.merge([_idle, _blink, _hop]),
            builder: (context, _) {
              final hop = math.sin(math.pi * _hop.value);
              final bob = _idle.isAnimating ? 3 * math.sin(2 * math.pi * _idle.value) : 0.0;
              return CustomPaint(
                size: Size.square(widget.size),
                painter: _MascotPainter(
                  who: widget.who,
                  pose: widget.pose,
                  variant: variant,
                  blink: _blink.value,
                  lift: bob + 26 * hop,
                  stretch: 1 + 0.06 * hop,
                  look: widget.look,
                  props: widget.props,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Dua atau tiga maskot tampil bersama, berdiri berdempetan.
///
/// Urutan kiri ke kanan. Pada trio, yang di tengah paling besar dan paling depan;
/// pada duo, yang kanan. Hanya yang paling depan memakai hiasan; yang lain
/// melirik ke arahnya. Tiap maskot tetap bisa diketuk sendiri-sendiri.
class MascotGroup extends StatelessWidget {
  const MascotGroup(this.members, {super.key, this.size = 150, this.onDark, this.animate = true, this.semanticLabel});

  final List<(Cast, Pose)> members;

  /// Tinggi kelompok (= ukuran maskot paling depan).
  final double size;
  final bool? onDark;
  final bool animate;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final n = members.length;
    final front = n.isOdd ? n ~/ 2 : n - 1;
    final sizes = [for (var i = 0; i < n; i++) (i == front || n < 3) ? size : size * _groupSide];
    final lefts = <double>[];
    var x = 0.0;
    for (final s in sizes) {
      lefts.add(x);
      x += s * (1 - _groupOverlap);
    }
    final width = lefts.last + sizes.last;
    final order = [for (var i = 0; i < n; i++) if (i != front) i, front];
    return Semantics(
      image: true,
      label: semanticLabel ?? '${members.map((m) => m.$1.label).join(', ')}, maskot Hihu Lomba',
      child: ExcludeSemantics(
        child: SizedBox(
          width: width,
          height: size,
          child: Stack(clipBehavior: Clip.none, children: [
            for (final i in order)
              Positioned(
                left: lefts[i],
                bottom: 0,
                child: Mascot(
                  members[i].$2,
                  who: members[i].$1,
                  size: sizes[i],
                  onDark: onDark,
                  animate: animate,
                  props: i == front,
                  look: i == front ? null : Offset(i < front ? 0.925 : -0.925, -0.381),
                  phase: i / n,
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

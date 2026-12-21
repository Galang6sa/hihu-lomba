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
import 'parts.dart' show base64Image;
import 'theme.dart';
import 'widgets.dart';

/// Recap per lomba dan per tahun: slide penuh layar seperti story.
///
/// Gaya sengaja tenang supaya enak dibagikan: latar warna polos (tanpa
/// gumpalan atau kilau), satu gagasan per slide, angka besar dengan satu
/// kalimat dari data, dan gerak singkat (memudar sambil naik sedikit, angka
/// menghitung). Tanpa huruf berjatuhan, kartu berputar, efek ketik, atau konfeti.
/// Poster terakhir bisa dibagikan sebagai story 9:16 atau kotak 1:1.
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
  final _posterKey = GlobalKey();
  bool _square = false;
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
      _slide.value = 1;
    } else {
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
    } else {
      _slide.forward();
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
            child: AnimatedContainer(duration: const Duration(milliseconds: 300), color: slide.background),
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
                  // Slide poster diberi ruang bawah untuk pilihan format dan tombol Bagikan.
                  padding: EdgeInsets.fromLTRB(24, 56, 24, slide.poster ? 150 : 24),
                  child: _PosterScope(
                    square: _square,
                    boundary: _posterKey,
                    child: AnimatedBuilder(
                      animation: _slide,
                      builder: (context, _) => slide.build(context, _slide.value),
                    ),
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
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Bahan tampilan
// ---------------------------------------------------------------------------

/// Kemajuan 0..1 dari bagian [a]..[b] di garis waktu slide.
double seg(double t, double a, double b, [Curve curve = Curves.easeOutCubic]) =>
    curve.transform(((t - a) / (b - a)).clamp(0.0, 1.0));

int asIntOf(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

const _ink = Brand.ink;
const _lime = Brand.lime;
const _blue = Brand.blue;
const _lavender = Brand.lavender;
const _paper = Color(0xFFF3F3F7);
const _coral = Color(0xFFFF7B67);
const _white = Colors.white;

/// Muncul: memudar masuk sambil naik 14 px. [i] = urutan, jedanya kecil.
Widget _rise(double t, int i, Widget child) {
  final v = seg(t, 0.03 + i * 0.07, 0.28 + i * 0.07);
  return Opacity(opacity: v, child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: child));
}

TextStyle _big(BuildContext context, Color color, double size) =>
    (context.tt.displayLarge ?? const TextStyle()).copyWith(
      color: color,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.02,
      letterSpacing: -size * 0.03,
    );

TextStyle _text(BuildContext context, Color color, {double size = 18, FontWeight weight = FontWeight.w600}) =>
    (context.tt.bodyLarge ?? const TextStyle()).copyWith(color: color, fontSize: size, fontWeight: weight, height: 1.35);

TextStyle _label(BuildContext context, Color color) => (context.tt.labelMedium ?? const TextStyle())
    .copyWith(color: color, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1.6);

/// Label kecil berhuruf kapital di atas tiap slide.
Widget _eyebrow(BuildContext context, double t, String text, Color color) =>
    _rise(t, 0, Text(text.toUpperCase(), style: _label(context, color)));

/// Angka yang menghitung naik dengan pelan lalu berhenti.
class _Count extends StatelessWidget {
  const _Count(this.value, {required this.t, required this.style, this.a = 0.05, this.b = 0.5});

  final int value;
  final double t;
  final TextStyle style;
  final double a;
  final double b;

  @override
  Widget build(BuildContext context) => Text('${(value * seg(t, a, b)).round()}', style: style);
}

/// Angka besar yang mengecil sendiri kalau layarnya sempit.
Widget _hero(Widget child) => FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: child);

Widget _photo(String data, {double radius = 16}) =>
    ClipRRect(borderRadius: BorderRadius.circular(radius), child: SizedBox.expand(child: base64Image(data)));

String _resultWord(Object? result, Object? rank) => switch (result) {
      'juara' => rank is num ? 'Juara ${rank.toInt()}' : 'Juara',
      'finalis' => 'Finalis',
      'tidak_lolos' => 'Belum lolos',
      'batal' => 'Batal',
      _ => 'Masih berjalan',
    };

// ---------------------------------------------------------------------------
// Recap per lomba
// ---------------------------------------------------------------------------

List<RecapSlide> _lombaSlides(Map<String, dynamic> d) {
  final title = d['title'] as String? ?? 'Lomba';
  final team = (d['team_name'] as String? ?? 'Tim').trim();
  final created = parseTime(d['created_at']) ?? DateTime.now();
  final finishedCard = d['status'] == 'selesai';
  final finished = finishedCard ? (parseTime(d['updated_at']) ?? DateTime.now()) : DateTime.now();
  final days = math.max(1, finished.difference(created).inDays + 1);
  final stages = (d['stages'] as List).cast<Map<String, dynamic>>();
  final people = (d['people'] as List).cast<Map<String, dynamic>>();
  final done = asIntOf(d['task_done']);
  final total = asIntOf(d['task_total']);
  final win = d['result'] == 'juara' || d['result'] == 'finalis';
  final kind = cardKindLabels[d['kind']] ?? 'Lomba';
  final decision = (d['decision'] as String?)?.trim();
  final decisionBy = d['decision_by'] as String?;
  final decisionAt = parseTime(d['decision_at']);
  final photos = ((d['photo_list'] as List?) ?? const [])
      .cast<Map<String, dynamic>>()
      .map((p) => p['thumb_data'] as String?)
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .toList();
  final busiest = DateTime.tryParse(d['busiest_day'] as String? ?? '');
  final busiestN = asIntOf(d['busiest_n']);
  final decisions = asIntOf(d['decisions']);
  final passed = stages.where((s) => s['outcome'] == 'lolos').length;
  final stoppedAt = stages.where((s) => s['outcome'] == 'gugur').map((s) => s['title'] as String?).whereType<String>().firstOrNull;
  final now = DateTime.now();
  final next = stages.where((s) => s['outcome'] == null && (parseTime(s['due_at'])?.isAfter(now) ?? false)).firstOrNull;
  final word = _resultWord(d['result'], d['result_rank']);
  final range = '${formatDate(created)} sampai ${finishedCard ? formatDate(finished) : 'hari ini'}';

  // Kalimat penutup dari data lomba ini.
  final closing = switch (d['result']) {
    'juara' || 'finalis' => '$done tugas dan $decisions keputusan dalam $days hari.',
    'tidak_lolos' => stoppedAt != null
        ? 'Berhenti di tahap $stoppedAt. Catatan dan berkasnya tetap tersimpan untuk lomba berikutnya.'
        : 'Catatan dan berkasnya tetap tersimpan untuk lomba berikutnya.',
    'batal' => 'Dibatalkan setelah $days hari, dengan $done tugas sempat selesai.',
    _ => next != null
        ? 'Berikutnya ${next['title']}, ${formatDate(parseTime(next['due_at']))}.'
        : (passed > 0 ? '$passed tahap sudah lolos sejauh ini.' : 'Lomba ini masih berjalan.'),
  };

  return [
    // 1. Sampul.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Recap · $kind', _lime),
        const SizedBox(height: 18),
        _rise(t, 1, Text(title, maxLines: 4, overflow: TextOverflow.ellipsis, style: _big(context, _white, 40))),
        const SizedBox(height: 14),
        _rise(t, 2, Text(team, style: _text(context, _white.withValues(alpha: 0.7), size: 18))),
        const SizedBox(height: 24),
        if (photos.isNotEmpty) Expanded(child: _rise(t, 3, _photo(photos.first, radius: 22))) else const Spacer(),
        const SizedBox(height: 20),
        _rise(
          t,
          4,
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Text(range, style: _text(context, _white.withValues(alpha: 0.7), size: 16))),
            if (photos.isEmpty)
              const Mascot(Pose.halo, who: Cast.koko, size: 88, animate: false, interactive: false, props: false, onDark: true),
          ]),
        ),
      ]),
    ),
    // 2. Durasi.
    RecapSlide(
      background: _blue,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Durasi', _white.withValues(alpha: 0.8)),
        const Spacer(),
        _rise(t, 1, _hero(_Count(days, t: t, style: _big(context, _white, 168)))),
        _rise(t, 1, Text('hari', style: _big(context, _white, 44))),
        const SizedBox(height: 24),
        _rise(t, 2, Text('$range.', style: _text(context, _white, size: 18))),
        if (busiest != null && busiestN > 0) ...[
          const SizedBox(height: 6),
          _rise(
            t,
            3,
            Text('Hari tersibuk ${formatDate(busiest)}: $busiestN tugas beres.',
                style: _text(context, _lime, size: 18, weight: FontWeight.w800)),
          ),
        ],
        const Spacer(flex: 2),
      ]),
    ),
    // 3. Tahapan.
    RecapSlide(
      background: _paper,
      ink: _ink,
      build: (context, t) {
        final shown = stages.take(6).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Tahapan', _ink.withValues(alpha: 0.55)),
          const SizedBox(height: 14),
          _rise(
            t,
            1,
            Text(
              shown.isEmpty ? 'Belum ada tahapan tercatat' : '$passed dari ${stages.length} tahap lolos',
              style: _big(context, _ink, 36),
            ),
          ),
          const SizedBox(height: 26),
          for (var i = 0; i < shown.length; i++)
            _rise(
              t,
              i + 2,
              Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.12)))),
                child: Row(children: [
                  _StageChip(shown[i]['outcome'] as String?),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(shown[i]['title'] as String? ?? '',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w700)),
                  ),
                  const SizedBox(width: 10),
                  Text(formatDate(parseTime(shown[i]['due_at'])), style: _text(context, _ink.withValues(alpha: 0.55), size: 14)),
                ]),
              ),
            ),
        ]);
      },
    ),
    // 4. Tugas dan kontribusi.
    RecapSlide(
      background: _lime,
      ink: _ink,
      build: (context, t) {
        final top = people.isEmpty ? 1 : math.max(1, asIntOf(people.first['n']));
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Tugas', _ink.withValues(alpha: 0.6)),
          const SizedBox(height: 10),
          _rise(
            t,
            1,
            _hero(Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
              _Count(done, t: t, style: _big(context, _ink, 120)),
              Text(' / $total', style: _big(context, _ink.withValues(alpha: 0.45), 44)),
            ])),
          ),
          _rise(t, 1, Text('tugas selesai', style: _text(context, _ink, size: 20, weight: FontWeight.w800))),
          const SizedBox(height: 30),
          if (people.isEmpty)
            _rise(t, 2, Text('Tandai tugas selesai supaya kontribusi tiap orang terlihat di sini.', style: _text(context, _ink)))
          else
            for (var i = 0; i < people.length && i < 5; i++)
              _rise(
                t,
                i + 2,
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(
                        child: Text(people[i]['name'] as String? ?? '',
                            maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w800)),
                      ),
                      Text('${asIntOf(people[i]['n'])}', style: _text(context, _ink, size: 17, weight: FontWeight.w800)),
                    ]),
                    const SizedBox(height: 6),
                    LayoutBuilder(
                      builder: (context, box) => Container(
                        height: 8,
                        width: box.maxWidth * (asIntOf(people[i]['n']) / top) * seg(t, 0.25 + i * 0.07, 0.7 + i * 0.07),
                        decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ]),
                ),
              ),
        ]);
      },
    ),
    // 5. Jejak: catatan, keputusan, berkas, foto.
    RecapSlide(
      background: _ink,
      ink: _white,
      seconds: 6,
      build: (context, t) {
        Widget stat(int i, int value, String label) => Expanded(
              child: _rise(
                t,
                i,
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  _Count(value, t: t, a: 0.08 + i * 0.05, b: 0.45 + i * 0.05, style: _big(context, _lime, 44)),
                  const SizedBox(height: 2),
                  Text(label, style: _text(context, _white.withValues(alpha: 0.65), size: 15)),
                ]),
              ),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Jejak tim', _lime),
          const SizedBox(height: 20),
          Row(children: [stat(1, asIntOf(d['notes']), 'catatan'), stat(2, decisions, 'keputusan')]),
          const SizedBox(height: 18),
          Row(children: [stat(3, asIntOf(d['files']), 'berkas'), stat(4, asIntOf(d['photos']), 'foto')]),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 24),
            _rise(
              t,
              5,
              SizedBox(
                height: 104,
                child: Row(children: [
                  for (var i = 0; i < photos.length && i < 3; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(child: _photo(photos[i], radius: 14)),
                  ],
                ]),
              ),
            ),
          ],
          const SizedBox(height: 28),
          if (decision != null && decision.isNotEmpty)
            _rise(
              t,
              6,
              Container(
                padding: const EdgeInsets.only(left: 14),
                decoration: const BoxDecoration(border: Border(left: BorderSide(color: _lime, width: 3))),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('KEPUTUSAN', style: _label(context, _lime)),
                  const SizedBox(height: 6),
                  Text(decision, maxLines: photos.isEmpty ? 5 : 3, overflow: TextOverflow.ellipsis, style: _text(context, _white, size: 18)),
                  if (decisionBy != null) ...[
                    const SizedBox(height: 6),
                    Text('$decisionBy${decisionAt == null ? '' : ', ${formatDate(decisionAt)}'}',
                        style: _text(context, _white.withValues(alpha: 0.6), size: 14)),
                  ],
                ]),
              ),
            ),
          const Spacer(),
        ]);
      },
    ),
    // 6. Hasil.
    RecapSlide(
      background: win ? _lime : _lavender,
      ink: _ink,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Hasil', _ink.withValues(alpha: 0.6)),
        const Spacer(),
        _rise(t, 1, _hero(Text(word, style: _big(context, _ink, 76)))),
        const SizedBox(height: 18),
        _rise(t, 2, Text(closing, style: _text(context, _ink, size: 20, weight: FontWeight.w700))),
        const Spacer(),
        Align(
          alignment: Alignment.bottomRight,
          child: _rise(
            t,
            3,
            Mascot(win ? Pose.juara : Pose.senang, who: Cast.koko, size: 104, animate: false, interactive: false, props: false, onDark: false),
          ),
        ),
      ]),
    ),
    // 7. Poster untuk dibagikan.
    RecapSlide(
      background: _paper,
      ink: _ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _rise(
        t,
        0,
        _Poster(
          eyebrow: '$team · $kind',
          title: title,
          badge: word,
          win: win,
          photo: photos.firstOrNull,
          stats: [('$days', 'hari'), ('$done', 'tugas'), ('$decisions', 'keputusan')],
        ),
      ),
    ),
  ];
}

/// Status tahap dalam pil kecil: Lolos, Gugur, atau Menanti.
class _StageChip extends StatelessWidget {
  const _StageChip(this.outcome);

  final String? outcome;

  @override
  Widget build(BuildContext context) {
    final (label, bg, fg) = switch (outcome) {
      'lolos' => ('Lolos', _lime, _ink),
      'gugur' => ('Gugur', _coral, _ink),
      _ => ('Menanti', _white, _ink),
    };
    return Container(
      width: 78,
      padding: const EdgeInsets.symmetric(vertical: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
        border: outcome == null ? Border.all(color: _ink.withValues(alpha: 0.2)) : null,
      ),
      child: Text(label, style: _text(context, fg, size: 13, weight: FontWeight.w800)),
    );
  }
}

// ---------------------------------------------------------------------------
// Recap per tahun
// ---------------------------------------------------------------------------

List<RecapSlide> _yearSlides(Map<String, dynamic> d) {
  final year = d['year'] as int;
  final lomba = (d['lomba'] as List).cast<Map<String, dynamic>>();
  final perMonth = (d['per_month'] as List).cast<int>();
  final mates = (d['mates'] as List).cast<Map<String, dynamic>>();
  final name = (d['my_name'] as String? ?? '').trim().split(' ').first;
  final tasks = perMonth.fold<int>(0, (a, b) => a + b);
  final wins = lomba.where((l) => l['result'] == 'juara').toList();
  final finalis = lomba.where((l) => l['result'] == 'finalis').length;
  final lost = lomba.where((l) => l['result'] == 'tidak_lolos' || l['result'] == 'batal').length;
  final running = lomba.where((l) => l['status'] != 'selesai').length;
  final peak = perMonth.isEmpty ? 0 : perMonth.reduce(math.max);
  final bestMonth = tasks == 0 ? -1 : perMonth.indexOf(peak);
  final photos = ((d['photo_list'] as List?) ?? const [])
      .cast<Map<String, dynamic>>()
      .map((p) => p['thumb_data'] as String?)
      .whereType<String>()
      .where((s) => s.isNotEmpty)
      .toList();
  const months = ['J', 'F', 'M', 'A', 'M', 'J', 'J', 'A', 'S', 'O', 'N', 'D'];
  const longMonths = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
  final kinds = <String, int>{};
  for (final l in lomba) {
    kinds.update(l['kind'] as String? ?? 'lainnya', (v) => v + 1, ifAbsent: () => 1);
  }
  final badge = wins.isNotEmpty ? '${wins.length}× juara' : (finalis > 0 ? '$finalis× finalis' : '${lomba.length} lomba');

  return [
    // 1. Sampul.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Recap tahunan', _lime),
        const Spacer(),
        _rise(t, 1, _hero(Text('$year', style: _big(context, _lime, 150)))),
        const SizedBox(height: 10),
        _rise(t, 2, Text(name.isEmpty ? 'Lomba-lombamu tahun ini' : 'Lomba-lomba $name tahun ini', style: _text(context, _white, size: 22, weight: FontWeight.w700))),
        const Spacer(),
        _rise(
          t,
          3,
          const Align(
            alignment: Alignment.bottomRight,
            child: MascotGroup([(Cast.semi, Pose.halo), (Cast.heksa, Pose.senang), (Cast.koko, Pose.senang)], size: 120, onDark: true, animate: false),
          ),
        ),
      ]),
    ),
    // 2. Jumlah lomba dan jenisnya.
    RecapSlide(
      background: _blue,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Lomba', _white.withValues(alpha: 0.8)),
        const Spacer(),
        _rise(t, 1, _hero(_Count(lomba.length, t: t, style: _big(context, _white, 168)))),
        _rise(t, 1, Text('lomba diikuti bersama tim', style: _text(context, _white, size: 20, weight: FontWeight.w800))),
        const SizedBox(height: 24),
        for (final (i, e) in kinds.entries.indexed)
          _rise(
            t,
            i + 2,
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: _white.withValues(alpha: 0.2)))),
              child: Row(children: [
                Expanded(child: Text(cardKindLabels[e.key] ?? e.key, style: _text(context, _white, size: 18))),
                Text('${e.value}', style: _text(context, _lime, size: 18, weight: FontWeight.w800)),
              ]),
            ),
          ),
        const Spacer(),
      ]),
    ),
    // 3. Hasil.
    RecapSlide(
      background: _lime,
      ink: _ink,
      build: (context, t) {
        final rows = [('Juara', wins.length), ('Finalis', finalis), ('Belum lolos', lost), ('Masih berjalan', running)];
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _eyebrow(context, t, 'Hasil', _ink.withValues(alpha: 0.6)),
          const SizedBox(height: 14),
          _rise(t, 1, Text(badge[0].toUpperCase() + badge.substring(1), style: _big(context, _ink, 52))),
          const SizedBox(height: 24),
          for (final (i, r) in rows.indexed)
            _rise(
              t,
              i + 2,
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.15)))),
                child: Row(children: [
                  Expanded(child: Text(r.$1, style: _text(context, _ink, size: 18))),
                  Text('${r.$2}', style: _text(context, _ink, size: 18, weight: FontWeight.w800)),
                ]),
              ),
            ),
          const SizedBox(height: 18),
          for (final (i, w) in wins.take(3).indexed)
            _rise(
              t,
              i + 6,
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  '${w['title']}${w['result_rank'] is num ? ', juara ${(w['result_rank'] as num).toInt()}' : ''}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _text(context, _ink, size: 16, weight: FontWeight.w700),
                ),
              ),
            ),
        ]);
      },
    ),
    // 4. Tugas per bulan.
    RecapSlide(
      background: _ink,
      ink: _white,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Tugas', _lime),
        const SizedBox(height: 10),
        _rise(t, 1, _hero(_Count(tasks, t: t, style: _big(context, _lime, 120)))),
        _rise(t, 1, Text('tugas kamu selesaikan', style: _text(context, _white, size: 20, weight: FontWeight.w800))),
        const Spacer(),
        SizedBox(
          height: 170,
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            for (var m = 0; m < 12; m++)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                    Container(
                      height: 4 + 130 * (peak == 0 ? 0 : perMonth[m] / peak) * seg(t, 0.2 + m * 0.025, 0.6 + m * 0.025),
                      decoration: BoxDecoration(
                        color: m == bestMonth ? _lime : _white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(months[m], style: _text(context, _white.withValues(alpha: 0.6), size: 12, weight: FontWeight.w700)),
                  ]),
                ),
              ),
          ]),
        ),
        const SizedBox(height: 20),
        if (bestMonth >= 0)
          _rise(t, 3, Text('Paling sibuk di ${longMonths[bestMonth]}: $peak tugas.', style: _text(context, _white, size: 18, weight: FontWeight.w700))),
      ]),
    ),
    // 5. Rekan setim.
    RecapSlide(
      background: _lavender,
      ink: _ink,
      build: (context, t) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _eyebrow(context, t, 'Rekan setim', _ink.withValues(alpha: 0.6)),
        const SizedBox(height: 14),
        _rise(
          t,
          1,
          Text(mates.isEmpty ? 'Belum ada tugas rekan yang tercatat selesai' : 'Yang paling banyak membereskan tugas',
              style: _big(context, _ink, 32)),
        ),
        const SizedBox(height: 24),
        for (var i = 0; i < mates.length && i < 5; i++)
          _rise(
            t,
            i + 2,
            Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(border: Border(top: BorderSide(color: _ink.withValues(alpha: 0.12)))),
              child: Row(children: [
                SizedBox(width: 28, child: Text('${i + 1}', style: _text(context, _ink.withValues(alpha: 0.5), size: 16, weight: FontWeight.w800))),
                Avatar(mates[i]['name'] as String?, size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(mates[i]['name'] as String? ?? '',
                      maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _ink, size: 17, weight: FontWeight.w700)),
                ),
                Text('${asIntOf(mates[i]['n'])} tugas', style: _text(context, _ink, size: 15, weight: FontWeight.w800)),
              ]),
            ),
          ),
      ]),
    ),
    // 6. Poster.
    RecapSlide(
      background: _paper,
      ink: _ink,
      poster: true,
      seconds: 3,
      build: (context, t) => _rise(
        t,
        0,
        _Poster(
          eyebrow: name.isEmpty ? 'Recap tahunan' : 'Recap tahunan $name',
          title: 'Tahun $year',
          badge: badge[0].toUpperCase() + badge.substring(1),
          win: wins.isNotEmpty || finalis > 0,
          photo: photos.firstOrNull,
          stats: [('${lomba.length}', 'lomba'), ('$tasks', 'tugas'), ('${asIntOf(d['stages_passed'])}', 'tahap lolos')],
        ),
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Poster
// ---------------------------------------------------------------------------

/// Format poster (9:16 atau 1:1) dan kunci gambar untuk dibagikan, diteruskan
/// dari layar recap ke poster di slide terakhir.
class _PosterScope extends InheritedWidget {
  const _PosterScope({required this.square, required this.boundary, required super.child});

  final bool square;
  final GlobalKey boundary;

  static _PosterScope? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_PosterScope>();

  @override
  bool updateShouldNotify(_PosterScope old) => old.square != square || old.boundary != boundary;
}

/// Kartu ringkasan yang dibagikan: judul, hasil, foto dokumentasi (atau trio
/// maskot), dan tiga angka. Rapi di story 9:16 maupun kotak 1:1.
class _Poster extends StatelessWidget {
  const _Poster({required this.eyebrow, required this.title, required this.badge, required this.win, required this.stats, this.photo});

  final String eyebrow;
  final String title;
  final String badge;
  final bool win;
  final List<(String, String)> stats;
  final String? photo;

  @override
  Widget build(BuildContext context) {
    final scope = _PosterScope.of(context);
    final square = scope?.square ?? false;
    final image = photo;
    return Center(
      child: AspectRatio(
        aspectRatio: square ? 1 : 9 / 16,
        child: RepaintBoundary(
          key: scope?.boundary,
          child: Container(
            padding: EdgeInsets.all(square ? 18 : 22),
            decoration: BoxDecoration(color: _ink, borderRadius: BorderRadius.circular(28)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Text('HIHU LOMBA', style: _label(context, _lime)),
                const Spacer(),
                Text('RECAP', style: _label(context, _white.withValues(alpha: 0.5))),
              ]),
              SizedBox(height: square ? 12 : 20),
              Text(title, maxLines: square ? 2 : 3, overflow: TextOverflow.ellipsis, style: _big(context, _white, square ? 24 : 30)),
              const SizedBox(height: 6),
              Text(eyebrow, maxLines: 1, overflow: TextOverflow.ellipsis, style: _text(context, _white.withValues(alpha: 0.6), size: 13)),
              SizedBox(height: square ? 10 : 16),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: win ? _lime : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  border: win ? null : Border.all(color: _white.withValues(alpha: 0.4)),
                ),
                child: Text(badge, style: _big(context, win ? _ink : _white, square ? 18 : 22)),
              ),
              SizedBox(height: square ? 12 : 18),
              Expanded(
                child: image != null
                    ? _photo(image, radius: 18)
                    : const Center(
                        child: MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)],
                            size: 110, onDark: true, animate: false),
                      ),
              ),
              SizedBox(height: square ? 12 : 18),
              Row(children: [
                for (final (value, label) in stats)
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(value, style: _big(context, _lime, square ? 22 : 28)),
                      const SizedBox(height: 2),
                      Text(label, style: _text(context, _white.withValues(alpha: 0.6), size: 12)),
                    ]),
                  ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'mascot.dart';
import 'theme.dart';

/// Komponen dasar Hihu Lomba. Desain datar ala acuan: tanpa bayangan,
/// sudut membulat besar, umpan balik tekan berupa skala (bukan riak).

const double hGap = 12;
const double hPage = 20;
const double hRadius = 28;

/// Jarak bawah list supaya isi tidak tertutup nav mengambang.
const double hNavClearance = 128;

// ---------------------------------------------------------------------------
// Interaksi
// ---------------------------------------------------------------------------

/// Elemen yang bisa ditekan: sedikit mengecil saat ditekan, seperti tombol fisik.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.97,
    this.haptic = false,
    this.semanticLabel,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool haptic;
  final String? semanticLabel;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  void _set(bool value) {
    if (_down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      enabled: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => _set(true) : null,
        onTapUp: enabled ? (_) => _set(false) : null,
        onTapCancel: enabled ? () => _set(false) : null,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) HapticFeedback.selectionClick();
                widget.onTap!();
              },
        onLongPress: widget.onLongPress == null
            ? null
            : () {
                HapticFeedback.mediumImpact();
                widget.onLongPress!();
              },
        child: AnimatedScale(
          scale: _down ? widget.scale : 1,
          duration: const Duration(milliseconds: 110),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Animasi masuk (hanya saat layar baru dibuka, menghormati "kurangi animasi")
// ---------------------------------------------------------------------------

/// Menandai awal sebuah layar. Elemen [Appear] di dalamnya hanya dianimasikan
/// dalam 700 ms pertama, jadi list yang digulir tetap ringan.
class AppearScope extends StatefulWidget {
  const AppearScope({super.key, required this.child});

  final Widget child;

  @override
  State<AppearScope> createState() => _AppearScopeState();
}

class _AppearScopeState extends State<AppearScope> {
  final DateTime _start = DateTime.now();

  @override
  Widget build(BuildContext context) => _AppearStart(start: _start, child: widget.child);
}

class _AppearStart extends InheritedWidget {
  const _AppearStart({required this.start, required super.child});

  final DateTime start;

  @override
  bool updateShouldNotify(_AppearStart oldWidget) => oldWidget.start != start;
}

class Appear extends StatefulWidget {
  const Appear({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  bool _decided = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_decided) return;
    _decided = true;
    final scope = context.dependOnInheritedWidgetOfExactType<_AppearStart>();
    final reduced = MediaQuery.disableAnimationsOf(context);
    final fresh = scope != null && DateTime.now().difference(scope.start).inMilliseconds < 700;
    if (reduced || !fresh) {
      _c.value = 1;
    } else {
      Future<void>.delayed(Duration(milliseconds: 40 * math.min(math.max(widget.index, 0), 8)), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) {
        final v = Curves.easeOutCubic.transform(_c.value);
        return Opacity(
          opacity: v,
          child: Transform.translate(offset: Offset(0, (1 - v) * 18), child: child),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Permukaan
// ---------------------------------------------------------------------------

/// Kartu datar. Warna teks & ikon di dalamnya otomatis menyesuaikan latar.
class FlatCard extends StatelessWidget {
  const FlatCard({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.onLongPress,
    this.padding = const EdgeInsets.all(18),
    this.radius = hRadius,
    this.border = false,
    this.semanticLabel,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool border;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = color ?? hc.card;
    final fg = color == null ? hc.ink : onColor(bg);
    Widget box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(radius),
        border: border ? Border.all(color: hc.line) : null,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: fg),
        child: IconTheme.merge(data: IconThemeData(color: fg), child: child),
      ),
    );
    if (onTap != null || onLongPress != null) {
      box = Pressable(onTap: onTap, onLongPress: onLongPress, semanticLabel: semanticLabel, child: box);
    }
    return box;
  }
}

/// Warna teks sekunder di dalam konteks saat ini (mis. di dalam kartu berwarna).
Color mutedText(BuildContext context, [double alpha = 0.66]) {
  final base = DefaultTextStyle.of(context).style.color ?? context.hc.ink;
  return base.withValues(alpha: alpha);
}

// ---------------------------------------------------------------------------
// Tombol
// ---------------------------------------------------------------------------

enum PillKind { primary, accent, soft, ghost, danger, onAnchor }

class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.kind = PillKind.primary,
    this.large = false,
    this.busy = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final PillKind kind;
  final bool large;
  final bool busy;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final (Color bg, Color fg) = switch (kind) {
      PillKind.primary => (hc.ink, hc.paper),
      PillKind.accent => (Brand.lime, Brand.ink),
      PillKind.soft => (hc.muted, hc.ink),
      PillKind.ghost => (Colors.transparent, hc.ink),
      PillKind.danger => (hc.tone(Tone.coral).soft, hc.tone(Tone.coral).ink),
      PillKind.onAnchor => (hc.onAnchor.withValues(alpha: 0.12), hc.onAnchor),
    };
    final enabled = onPressed != null && !busy;
    final text = Text(
      label,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: context.tt.labelLarge?.copyWith(color: fg, fontSize: large ? 16 : 14),
    );
    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy)
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
        else if (icon != null)
          Icon(icon, size: 20, color: fg),
        if (busy || icon != null) const SizedBox(width: 8),
        // Flexible hanya saat lebar pasti terbatas (expand); di Row bebas
        // Flexible tanpa batas lebar membuat layout error.
        if (expand) Flexible(child: text) else text,
      ],
    );
    return Opacity(
      opacity: onPressed == null ? 0.4 : 1,
      child: Pressable(
        onTap: enabled ? onPressed : null,
        haptic: true,
        scale: 0.95,
        child: Container(
          constraints: BoxConstraints(minHeight: large ? 58 : 48, minWidth: 48),
          padding: EdgeInsets.symmetric(horizontal: large ? 24 : 20, vertical: 10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
          alignment: expand ? Alignment.center : null,
          child: content,
        ),
      ),
    );
  }
}

/// Tombol ikon bulat 48 dp (target sentuh nyaman) dengan tooltip dan lencana angka.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.background,
    this.foreground,
    this.badge = 0,
    this.size = 48,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color? background;
  final Color? foreground;
  final int badge;
  final double size;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = background ?? hc.card;
    final fg = foreground ?? onColor(bg == Colors.transparent ? hc.paper : bg);
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onPressed,
        semanticLabel: tooltip,
        scale: 0.92,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
              child: Icon(icon, size: size * 0.46, color: fg),
            ),
            if (badge > 0)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: hc.tone(Tone.coral).strong,
                    borderRadius: BorderRadius.circular(99),
                    border: Border.all(color: hc.paper, width: 2),
                  ),
                  child: Text(badge > 99 ? '99+' : '$badge', style: context.tt.labelSmall?.copyWith(color: Brand.ink)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Label, chip, judul
// ---------------------------------------------------------------------------

class Tag extends StatelessWidget {
  const Tag(this.text, {super.key, this.tone = Tone.neutral, this.icon, this.strong = false, this.leading});

  final String text;
  final Tone tone;
  final IconData? icon;
  final bool strong;

  /// Pengganti ikon, mis. avatar tim kecil.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    final bg = strong ? t.strong : t.soft;
    final fg = strong ? t.onStrong : t.ink;
    return Container(
      padding: EdgeInsets.fromLTRB(leading != null ? 4 : (icon == null ? 10 : 8), 4, 10, 4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null)
            ...[leading!, const SizedBox(width: 5)]
          else if (icon != null)
            ...[Icon(icon, size: 14, color: fg), const SizedBox(width: 4)],
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 220),
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.tt.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Pil pilihan (filter, jenis catatan, tenggat cepat).
class ChoicePill extends StatelessWidget {
  const ChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
    this.icon,
    this.leading,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final int? count;
  final IconData? icon;

  /// Pengganti ikon, mis. avatar tim kecil.
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final bg = selected ? hc.ink : hc.card;
    final fg = selected ? hc.paper : hc.ink;
    return Pressable(
      onTap: onTap,
      haptic: true,
      scale: 0.94,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        constraints: const BoxConstraints(minHeight: 40),
        padding: EdgeInsets.fromLTRB(leading != null ? 8 : 16, 9, 16, 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: selected ? hc.ink : hc.line),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (leading != null)
              ...[leading!, const SizedBox(width: 8)]
            else if (icon != null)
              ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
            Text(label, style: context.tt.labelLarge?.copyWith(color: fg)),
            if (count != null) ...[
              const SizedBox(width: 6),
              Text('$count', style: context.tt.labelMedium?.copyWith(color: fg.withValues(alpha: 0.6))),
            ],
          ],
        ),
      ),
    );
  }
}

/// Deretan pil yang bisa digeser ke samping.
class PillRow extends StatelessWidget {
  const PillRow({super.key, required this.children, this.padding = const EdgeInsets.symmetric(horizontal: hPage)});

  final List<Widget> children;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: padding,
      child: Row(children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          children[i],
        ],
      ]),
    );
  }
}

class ScreenTitle extends StatelessWidget {
  const ScreenTitle(this.title, {super.key, this.subtitle, this.trailing = const []});

  final String title;
  final String? subtitle;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: context.tt.displayLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: context.tt.bodyMedium?.copyWith(color: context.hc.ink3)),
              ],
            ],
          ),
        ),
        for (final w in trailing) ...[const SizedBox(width: 8), w],
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.count, this.action, this.onAction, this.top = 24});

  final String text;
  final int? count;
  final String? action;
  final VoidCallback? onAction;
  final double top;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Padding(
      padding: EdgeInsets.only(top: top, bottom: 10),
      child: Row(
        children: [
          // Judul + jumlah mengisi semua sisa ruang, jadi tombol aksi selalu
          // menempel di kanan. (Flexible + Spacer membagi ruang separuh-separuh
          // sehingga tombol jatuh ke tengah.)
          Expanded(
            child: Row(children: [
              Flexible(child: Text(text, style: context.tt.titleLarge, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (count != null) ...[
                const SizedBox(width: 8),
                Container(
                  constraints: const BoxConstraints(minWidth: 26),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: hc.ink, borderRadius: BorderRadius.circular(99)),
                  child: Text('$count', textAlign: TextAlign.center, style: context.tt.labelMedium?.copyWith(color: hc.paper)),
                ),
              ],
            ]),
          ),
          if (action != null && onAction != null)
            Pressable(
              onTap: onAction,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                child: Text(action!, style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.blue).ink)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tile ikon berwarna (gaya ikon flex: latar pastel + glyph gelap senada).
class IconTile extends StatelessWidget {
  const IconTile(this.icon, {super.key, this.tone = Tone.neutral, this.size = 44, this.strong = false});

  final IconData icon;
  final Tone tone;
  final double size;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: strong ? t.strong : t.soft,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(icon, size: size * 0.52, color: strong ? t.onStrong : t.ink),
    );
  }
}

// ---------------------------------------------------------------------------
// Progres
// ---------------------------------------------------------------------------

/// Progres bersegmen (Goal-Gradient): tiap segmen satu tugas, jadi sisa
/// pekerjaan terlihat makin sedikit. Lebih dari 12 tugas: bilah biasa.
class ProgressSegments extends StatelessWidget {
  const ProgressSegments({
    super.key,
    required this.done,
    required this.total,
    this.fill,
    this.track,
    this.height = 8,
  });

  final int done;
  final int total;
  final Color? fill;
  final Color? track;
  final double height;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final f = fill ?? Brand.blue;
    final tr = track ?? hc.muted;
    if (total <= 0) {
      return Container(height: height, decoration: BoxDecoration(color: tr, borderRadius: BorderRadius.circular(99)));
    }
    if (total > 12) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(99),
        child: Stack(children: [
          Container(height: height, color: tr),
          FractionallySizedBox(
            widthFactor: (done / total).clamp(0.0, 1.0).toDouble(),
            child: Container(height: height, color: f),
          ),
        ]),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < total; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: Duration(milliseconds: 220 + i * 30),
              height: height,
              decoration: BoxDecoration(color: i < done ? f : tr, borderRadius: BorderRadius.circular(99)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Kalimat penyemangat sesuai sisa pekerjaan.
String progressLine(int done, int total) {
  if (total == 0) return 'Belum ada tugas';
  final left = total - done;
  if (left == 0) return 'Semua $total tugas beres';
  if (left <= 2) return 'Tinggal $left lagi dari $total';
  return '$done dari $total tugas selesai';
}

// ---------------------------------------------------------------------------
// Orang
// ---------------------------------------------------------------------------

String initials(String? name) {
  final parts = (name ?? '').trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  final first = parts.first.characters.first;
  final second = parts.length > 1 ? parts[1].characters.first : '';
  return (first + second).toUpperCase();
}

Tone toneFor(String? seed) {
  const tones = [Tone.lavender, Tone.lime, Tone.blue, Tone.coral];
  final s = seed ?? '';
  var h = 0;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return tones[h % tones.length];
}

/// Tampilan foto profil satu orang.
class AvatarLook {
  const AvatarLook({this.photo, this.cast, this.tone, this.googleUrl});

  /// Foto dari galeri (JPEG).
  final Uint8List? photo;

  /// Karakter trio dengan warna latar.
  final Cast? cast;
  final Tone? tone;

  /// Foto akun Google (butuh internet).
  final String? googleUrl;
}

/// Warna latar yang boleh dipilih untuk foto profil karakter.
const avatarTones = [Tone.lime, Tone.blue, Tone.lavender, Tone.coral];

/// Foto profil semua orang yang tersinkron. Diisi dari tabel profiles lewat
/// [listen] setelah login; dipakai [Avatar] di seluruh app.
abstract final class AvatarBook {
  static final ValueNotifier<int> version = ValueNotifier(0);
  static final Map<String, AvatarLook> _byId = {};

  /// Nama -> tampilan, hanya untuk nama yang unik (null = dipakai >1 orang).
  static final Map<String, AvatarLook?> _byName = {};
  static final Map<String, Uint8List> _decoded = {};
  static StreamSubscription<List<Map<String, dynamic>>>? _sub;

  static void listen(Stream<List<Map<String, dynamic>>> profiles) {
    _sub?.cancel();
    _sub = profiles.listen(_update, onError: (Object _) {});
  }

  static AvatarLook? parse({String? photo, String? preset, String? googleUrl}) {
    if (photo != null && photo.isNotEmpty) {
      var bytes = _decoded[photo];
      if (bytes == null) {
        bytes = _safeDecode(photo);
        if (bytes != null) _decoded[photo] = bytes;
      }
      if (bytes != null) return AvatarLook(photo: bytes);
    }
    // Belum memilih apa pun: foto akun Google jika ada. "inisial:nama" = inisial.
    if (preset == null || preset.isEmpty || preset == 'google:foto') {
      return googleUrl != null && googleUrl.startsWith('http') ? AvatarLook(googleUrl: googleUrl) : null;
    }
    final parts = preset.split(':');
    if (parts.length == 2) {
      final cast = Cast.values.where((c) => c.name == parts[0]).firstOrNull;
      final tone = avatarTones.where((t) => t.name == parts[1]).firstOrNull;
      if (cast != null) return AvatarLook(cast: cast, tone: tone ?? Tone.lime);
    }
    return null;
  }

  static Uint8List? _safeDecode(String data) {
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  static void _update(List<Map<String, dynamic>> rows) {
    _byId.clear();
    _byName.clear();
    final used = <String>{};
    for (final r in rows) {
      final look = parse(
        photo: r['avatar_data'] as String?,
        preset: r['avatar_preset'] as String?,
        googleUrl: r['avatar_url'] as String?,
      );
      final name = (r['display_name'] as String? ?? '').trim().toLowerCase();
      if (name.isNotEmpty) {
        _byName[name] = _byName.containsKey(name) ? null : look;
      }
      if (look == null) continue;
      final id = r['id'] as String?;
      if (id != null) _byId[id] = look;
      if (r['avatar_data'] is String) used.add(r['avatar_data'] as String);
    }
    _decoded.removeWhere((k, _) => !used.contains(k));
    version.value++;
  }

  static AvatarLook? find({String? userId, String? name}) {
    if (userId != null) return _byId[userId];
    final key = (name ?? '').trim().toLowerCase();
    return key.isEmpty ? null : _byName[key];
  }
}

/// Foto profil bulat: foto galeri, karakter trio, foto Google, atau inisial.
/// [userId] paling tepat; tanpa itu dicari dari [name] jika namanya unik.
class Avatar extends StatelessWidget {
  const Avatar(this.name, {super.key, this.size = 40, this.ring, this.userId, this.look});

  final String? name;
  final double size;
  final Color? ring;
  final String? userId;

  /// Paksa tampilan tertentu (pratinjau di pemilih foto profil).
  final AvatarLook? look;

  @override
  Widget build(BuildContext context) {
    if (look != null) return _build(context, look);
    return ValueListenableBuilder<int>(
      valueListenable: AvatarBook.version,
      builder: (context, _, __) => _build(context, AvatarBook.find(userId: userId, name: name)),
    );
  }

  Widget _initials(BuildContext context) {
    final t = context.hc.tone(toneFor(name));
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      color: t.strong,
      child: Text(
        initials(name),
        style: context.tt.labelLarge?.copyWith(color: t.onStrong, fontSize: size * 0.36, height: 1),
      ),
    );
  }

  Widget _build(BuildContext context, AvatarLook? look) {
    final px = (size * MediaQuery.devicePixelRatioOf(context)).round();
    final Widget face;
    if (look?.photo != null) {
      face = Image.memory(look!.photo!, width: size, height: size, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: px);
    } else if (look?.cast != null) {
      face = AvatarCharacter(cast: look!.cast!, tone: look.tone ?? Tone.lime, size: size);
    } else if (look?.googleUrl != null) {
      face = Image.network(
        look!.googleUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        cacheWidth: px,
        errorBuilder: (context, _, __) => _initials(context),
      );
    } else {
      face = _initials(context);
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: ring == null ? null : Border.all(color: ring!, width: 2),
      ),
      child: ClipOval(child: face),
    );
  }
}

/// Karakter trio di dalam lingkaran berwarna (foto profil karakter).
class AvatarCharacter extends StatelessWidget {
  const AvatarCharacter({super.key, required this.cast, required this.tone, required this.size});

  final Cast cast;
  final Tone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    final mascot = size * 1.25;
    return Container(
      width: size,
      height: size,
      color: t.strong,
      child: OverflowBox(
        maxWidth: mascot,
        maxHeight: mascot,
        alignment: const Alignment(0, -0.1),
        child: Transform.translate(
          offset: Offset(0, size * 0.12),
          child: Mascot(Pose.normal, who: cast, size: mascot, animate: false, props: false, interactive: false, onDark: t.strong.computeLuminance() < 0.4),
        ),
      ),
    );
  }
}

/// Tumpukan avatar (maks 4, sisanya "+n").
class AvatarStack extends StatelessWidget {
  const AvatarStack(this.names, {super.key, this.size = 30, this.ring});

  final List<String> names;
  final double size;
  final Color? ring;

  @override
  Widget build(BuildContext context) {
    final shown = names.take(4).toList();
    final extra = names.length - shown.length;
    final step = size * 0.68;
    final count = shown.length + (extra > 0 ? 1 : 0);
    if (count == 0) return const SizedBox.shrink();
    return SizedBox(
      height: size,
      width: step * (count - 1) + size,
      child: Stack(children: [
        for (var i = 0; i < shown.length; i++)
          Positioned(left: i * step, child: Avatar(shown[i], size: size, ring: ring ?? context.hc.card)),
        if (extra > 0)
          Positioned(
            left: shown.length * step,
            child: Container(
              width: size,
              height: size,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: context.hc.ink,
                shape: BoxShape.circle,
                border: Border.all(color: ring ?? context.hc.card, width: 2),
              ),
              child: Text('+$extra', style: context.tt.labelSmall?.copyWith(color: context.hc.paper)),
            ),
          ),
      ]),
    );
  }
}

// ---------------------------------------------------------------------------
// Kosong, rayakan, cap prestasi
// ---------------------------------------------------------------------------

/// Keadaan kosong yang memberi arah (bukan sekadar "tidak ada data").
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.pose,
    this.who = Cast.semi,
    this.group,
    required this.title,
    required this.message,
    this.action,
    this.compact = false,
    this.animateMascot = true,
  });

  final Pose pose;

  /// Maskot yang tampil (lihat pembagian di mascot.dart).
  final Cast who;

  /// Jika diisi, beberapa maskot tampil bersama (hanya pada versi tidak ringkas).
  final List<(Cast, Pose)>? group;
  final String title;
  final String message;
  final Widget? action;
  final bool compact;
  final bool animateMascot;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    if (compact) {
      return FlatCard(
        color: hc.card,
        padding: const EdgeInsets.fromLTRB(14, 12, 18, 12),
        child: Row(children: [
          Mascot(pose, who: who, size: 64, animate: animateMascot),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleMedium),
              const SizedBox(height: 2),
              Text(message, style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
              if (action != null) ...[const SizedBox(height: 10), action!],
            ]),
          ),
        ]),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (group != null)
            MascotGroup(group!, size: 140, animate: animateMascot)
          else
            Mascot(pose, who: who, size: 148, animate: animateMascot),
          const SizedBox(height: 16),
          Text(title, textAlign: TextAlign.center, style: context.tt.titleLarge),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
          if (action != null) ...[const SizedBox(height: 20), action!],
        ],
      ),
    );
  }
}

/// Cap prestasi bergerigi (ala perangko).
class Stamp extends StatelessWidget {
  const Stamp({super.key, required this.label, required this.caption, required this.icon, this.tone = Tone.lime, this.width = 120});

  final String label;
  final String caption;
  final IconData icon;
  final Tone tone;
  final double width;

  @override
  Widget build(BuildContext context) {
    final t = context.hc.tone(tone);
    return SizedBox(
      width: width,
      child: CustomPaint(
        painter: _StampPainter(color: t.soft),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: width - 44,
                width: double.infinity,
                decoration: BoxDecoration(color: t.strong, borderRadius: BorderRadius.circular(6)),
                child: Icon(icon, size: (width - 44) * 0.5, color: t.onStrong),
              ),
              const SizedBox(height: 8),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelLarge?.copyWith(color: t.ink, fontWeight: FontWeight.w800)),
              Text(caption, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.labelSmall?.copyWith(color: t.ink.withValues(alpha: 0.75))),
            ],
          ),
        ),
      ),
    );
  }
}

class _StampPainter extends CustomPainter {
  const _StampPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const r = 4.0;
    const gap = 11.0;
    final body = Path()..addRect(Offset.zero & size);
    final holes = Path();
    for (var x = gap / 2; x < size.width; x += gap) {
      holes.addOval(Rect.fromCircle(center: Offset(x, 0), radius: r));
      holes.addOval(Rect.fromCircle(center: Offset(x, size.height), radius: r));
    }
    for (var y = gap / 2; y < size.height; y += gap) {
      holes.addOval(Rect.fromCircle(center: Offset(0, y), radius: r));
      holes.addOval(Rect.fromCircle(center: Offset(size.width, y), radius: r));
    }
    canvas.drawPath(Path.combine(PathOperation.difference, body, holes), Paint()..color = color);
  }

  @override
  bool shouldRepaint(_StampPainter oldDelegate) => oldDelegate.color != color;
}

// ---------------------------------------------------------------------------
// Isian teks
// ---------------------------------------------------------------------------

InputDecoration fieldDecoration(BuildContext context, {String? hint, String? label, Widget? prefixIcon}) {
  final hc = context.hc;
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: width == 0 ? BorderSide.none : BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    labelText: label,
    prefixIcon: prefixIcon,
    filled: true,
    fillColor: hc.card,
    hintStyle: context.tt.bodyLarge?.copyWith(color: hc.ink3),
    labelStyle: context.tt.bodyMedium?.copyWith(color: hc.ink3),
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: border(hc.line, 0),
    enabledBorder: border(hc.line, 1),
    focusedBorder: border(Brand.blue, 2),
  );
}

// ---------------------------------------------------------------------------
// Sheet dan pesan
// ---------------------------------------------------------------------------

/// Semua dialog app memakai sheet bawah: dekat jempol (Fitts) dan bisa digeser tutup.
Future<T?> showHihuSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
      child: builder(sheetContext),
    ),
  );
}

/// Kerangka isi sheet: judul, keterangan opsional, isi, lalu tombol di bawah.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.title, this.message, this.children = const [], this.actions = const [], this.leading});

  final String title;
  final String? message;
  final List<Widget> children;
  final List<Widget> actions;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, hPage),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading != null) ...[Center(child: leading!), const SizedBox(height: 12)],
          Text(title, style: context.tt.displaySmall),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(message!, style: context.tt.bodyLarge?.copyWith(color: context.hc.ink2)),
          ],
          if (children.isNotEmpty) const SizedBox(height: 18),
          ...children,
          if (actions.isNotEmpty) const SizedBox(height: 22),
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            actions[i],
          ],
        ],
      ),
    );
  }
}

class SheetOption<T> {
  const SheetOption(this.value, this.label, this.icon, {this.subtitle, this.tone = Tone.neutral, this.danger = false, this.leading});

  final T value;
  final String label;
  final IconData icon;
  final String? subtitle;
  final Tone tone;
  final bool danger;

  /// Pengganti ubin ikon, mis. avatar tim.
  final Widget? leading;
}

/// Daftar pilihan aksi. Mengembalikan nilai pilihan, atau null jika ditutup.
Future<T?> showOptionsSheet<T>(BuildContext context, {required String title, String? message, required List<SheetOption<T>> options}) {
  return showHihuSheet<T>(
    context,
    builder: (sheetContext) => SheetBody(
      title: title,
      message: message,
      children: [
        for (final o in options)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              radius: 20,
              onTap: () => Navigator.pop(sheetContext, o.value),
              child: Row(children: [
                o.leading ?? IconTile(o.icon, tone: o.danger ? Tone.coral : o.tone, size: 40),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(
                      o.label,
                      style: sheetContext.tt.titleMedium?.copyWith(
                        color: o.danger ? sheetContext.hc.tone(Tone.coral).ink : null,
                      ),
                    ),
                    if (o.subtitle != null)
                      Text(o.subtitle!, style: sheetContext.tt.bodyMedium?.copyWith(color: sheetContext.hc.ink3)),
                  ]),
                ),
              ]),
            ),
          ),
      ],
    ),
  );
}

/// Pesan yang tetap muncul walau layar asalnya sudah ditutup (mis. hasil
/// unggahan yang selesai di latar).
final appMessenger = GlobalKey<ScaffoldMessengerState>();

void showGlobalMessage(String message, {String? actionLabel, VoidCallback? onAction}) {
  appMessenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: Duration(milliseconds: onAction == null ? 3200 : 5000),
      action: onAction == null ? null : SnackBarAction(label: actionLabel ?? 'Buka', onPressed: onAction),
    ));
}

void showMessage(BuildContext context, String message, {String? actionLabel, VoidCallback? onAction}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      duration: Duration(milliseconds: onAction == null ? 2600 : 4500),
      action: onAction == null ? null : SnackBarAction(label: actionLabel ?? 'Batal', onPressed: onAction),
    ));
}

/// Perayaan singkat untuk momen puncak (Peak-End Rule): maskot, judul, satu tombol.
/// Momen besar tim memakai [group] (duo/trio); momen pribadi cukup satu maskot.
Future<void> showCelebration(
  BuildContext context, {
  required String title,
  required String message,
  Pose pose = Pose.senang,
  Cast who = Cast.semi,
  List<(Cast, Pose)>? group,
}) {
  HapticFeedback.heavyImpact();
  final mascot = group != null
      ? MascotGroup(group, size: 130, onDark: true)
      : Mascot(pose, who: who, size: 170, onDark: true);
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Tutup',
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 320),
    pageBuilder: (dialogContext, _, __) => Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Material(
          color: Colors.transparent,
          child: FlatCard(
            color: dialogContext.hc.anchor,
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                mascot,
                const SizedBox(height: 12),
                Text(title, textAlign: TextAlign.center, style: dialogContext.tt.displaySmall?.copyWith(color: dialogContext.hc.onAnchor)),
                const SizedBox(height: 6),
                Text(message, textAlign: TextAlign.center, style: dialogContext.tt.bodyLarge?.copyWith(color: dialogContext.hc.onAnchorMuted)),
                const SizedBox(height: 20),
                PillButton(label: 'Mantap', kind: PillKind.accent, expand: true, onPressed: () => Navigator.pop(dialogContext)),
              ],
            ),
          ),
        ),
      ),
    ),
    transitionBuilder: (dialogContext, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutBack);
      return FadeTransition(
        opacity: animation,
        child: ScaleTransition(scale: Tween<double>(begin: 0.85, end: 1).animate(curved), child: child),
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Memuat
// ---------------------------------------------------------------------------

/// Indikator yang baru muncul setelah 400 ms (Doherty Threshold): data lokal
/// biasanya sudah siap lebih cepat, jadi layar tidak berkedip spinner.
class DelayedSpinner extends StatefulWidget {
  const DelayedSpinner({super.key});

  @override
  State<DelayedSpinner> createState() => _DelayedSpinnerState();
}

class _DelayedSpinnerState extends State<DelayedSpinner> {
  bool _show = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 400), () {
      if (mounted) setState(() => _show = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_show) return const SizedBox(height: 48);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2.5, color: context.hc.ink3),
        ),
      ),
    );
  }
}

/// Lingkaran centang besar (target sentuh 48 dp, lingkaran 26 dp).
class CheckCircle extends StatelessWidget {
  const CheckCircle({super.key, required this.checked, required this.onChanged, this.semanticLabel});

  final bool checked;
  final ValueChanged<bool>? onChanged;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Semantics(
      checked: checked,
      label: semanticLabel,
      child: Pressable(
        onTap: onChanged == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onChanged!(!checked);
              },
        scale: 0.85,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutBack,
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: checked ? Brand.lime : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(color: checked ? Brand.lime : hc.ink3, width: 2),
              ),
              child: checked ? const Icon(Icons.check_rounded, size: 18, color: Brand.ink) : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Titik status kecil (mis. di samping tanggal).
class Dot extends StatelessWidget {
  const Dot(this.color, {super.key, this.size = 8});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Membatasi angka hari untuk ditampilkan besar ("3", "hari lagi").
(String, String) countdownParts(DateTime due, {DateTime? now}) {
  final today = DateUtils.dateOnly(now ?? DateTime.now());
  final days = DateUtils.dateOnly(due).difference(today).inDays;
  if (days == 0) return ('Hari', 'ini');
  if (days == 1) return ('Besok', '');
  if (days > 1) return ('$days', 'hari lagi');
  return ('${math.min(-days, 999)}', 'hari lewat');
}

import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:powersync/powersync.dart' hide Column;

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'sync_sheet.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Bagian layar yang dipakai di beberapa tempat.

int asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);

// ---------------------------------------------------------------------------
// Status sinkron
// ---------------------------------------------------------------------------

/// Pil kecil status sinkron. Data selalu tersimpan di HP dulu, jadi pengguna
/// tidak pernah menunggu server (Doherty Threshold). "Gagal sinkron" dibedakan
/// dari "Offline"; ketuk untuk alasan dan detailnya.
class SyncChip extends StatelessWidget {
  const SyncChip({super.key});

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return StreamBuilder<SyncStatus>(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final state = syncStateOf(snapshot.data);
        final dot = switch (state) {
          SyncState.tersinkron => hc.dark ? Brand.lime : const Color(0xFF7DB500),
          SyncState.menyinkron || SyncState.menyambung => Brand.blue,
          SyncState.offline => hc.ink3,
          SyncState.gagal => hc.tone(Tone.coral).strong,
        };
        final label = syncLabel(state);
        return Pressable(
          onTap: () => showSyncSheet(context),
          semanticLabel: 'Status sinkron: $label. Ketuk untuk detail.',
          // Area ketuk 48 dp, tampilan chip tetap ramping.
          child: SizedBox(
            height: 48,
            child: Center(
              widthFactor: 1,
              child: Container(
            constraints: const BoxConstraints(minHeight: 32),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: state == SyncState.gagal ? hc.tone(Tone.coral).soft : hc.card,
              borderRadius: BorderRadius.circular(99),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Dot(dot),
              const SizedBox(width: 6),
              Text(
                label,
                style: context.tt.labelMedium?.copyWith(
                  color: state == SyncState.gagal ? hc.tone(Tone.coral).ink : hc.ink2,
                ),
              ),
            ]),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Card lomba di daftar
// ---------------------------------------------------------------------------

/// Satu card lomba di daftar: jenis, tim, tahap berikutnya, progres.
/// Semua informasi dalam satu wilayah kartu (Law of Common Region).
class CompetitionCard extends StatelessWidget {
  const CompetitionCard({super.key, required this.card, required this.onTap, this.showTeam = true});

  final Map<String, dynamic> card;
  final VoidCallback onTap;
  final bool showTeam;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = kindVisual(card['kind'] as String?);
    final status = card['status'] as String?;
    final done = asInt(card['task_done']);
    final total = asInt(card['task_total']);
    final nextStage = card['next_stage'] as String?;
    final nextDue = parseTime(card['next_due']);
    final archived = card['archived_at'] != null;
    final role = card['my_role'] as String?;
    final finished = status == 'selesai';
    final meta = [
      if (showTeam) card['team_name'] as String? ?? '',
      cardKindLabels[card['kind']] ?? '',
    ].where((s) => s.isNotEmpty).join(' · ');

    return Opacity(
      opacity: archived ? 0.6 : 1,
      child: FlatCard(
        onTap: onTap,
        padding: const EdgeInsets.all(16),
        semanticLabel: 'Buka ${card['title']}',
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(kind.icon, tone: kind.tone, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(card['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium),
                const SizedBox(height: 2),
                Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
            ),
            const SizedBox(width: 8),
            if (role == 'pembimbing')
              const Tag('Pembimbing', tone: Tone.lavender, icon: Icons.school_rounded)
            else if (role == 'tamu')
              const Tag('Tamu', tone: Tone.lavender)
            else if (archived)
              const Tag('Arsip', icon: Icons.inventory_2_rounded)
            else
              Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone),
          ]),
          if (finished && card['result'] != null) ...[
            const SizedBox(height: 14),
            Tag(
              resultText(card['result'] as String?, card['result_rank']),
              tone: resultVisual(card['result'] as String?).tone,
              icon: resultVisual(card['result'] as String?).icon,
              strong: true,
            ),
          ] else ...[
            if (nextStage != null) ...[
              const SizedBox(height: 14),
              Row(children: [
                Icon(Icons.flag_rounded, size: 16, color: hc.ink3),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(nextStage, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium?.copyWith(color: hc.ink2)),
                ),
                const SizedBox(width: 8),
                if (nextDue != null)
                  Tag(relativeDays(nextDue), tone: dueTone(nextDue))
                else
                  const Tag('Belum bertanggal', icon: Icons.event_rounded),
              ]),
            ],
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: ProgressSegments(done: done, total: total, height: 6)),
              const SizedBox(width: 10),
              Text('$done/$total', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            ]),
          ],
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Folder berwarna (card di-pin, tim)
// ---------------------------------------------------------------------------

class FolderClipper extends CustomClipper<Path> {
  const FolderClipper();

  @override
  Path getClip(Size s) {
    const r = 22.0;
    const tab = 14.0;
    final tabW = s.width * 0.46;
    return Path()
      ..moveTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(tabW - 14, 0)
      ..quadraticBezierTo(tabW - 2, 0, tabW + 6, tab * 0.6)
      ..quadraticBezierTo(tabW + 12, tab, tabW + 26, tab)
      ..lineTo(s.width - r, tab)
      ..quadraticBezierTo(s.width, tab, s.width, tab + r)
      ..lineTo(s.width, s.height - r)
      ..quadraticBezierTo(s.width, s.height, s.width - r, s.height)
      ..lineTo(r, s.height)
      ..quadraticBezierTo(0, s.height, 0, s.height - r)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

/// Kartu berbentuk map (folder), warnanya dari [color].
class FolderCard extends StatelessWidget {
  const FolderCard({super.key, required this.color, required this.child, this.onTap, this.semanticLabel});

  final Color color;
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fg = onColor(color);
    return Pressable(
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: ClipPath(
        clipper: const FolderClipper(),
        child: Container(
          color: color,
          padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: fg),
            child: IconTheme.merge(data: IconThemeData(color: fg), child: child),
          ),
        ),
      ),
    );
  }
}

/// Menyusun anak dalam dua kolom dengan tinggi baris yang sama.
class TwoColumnGrid extends StatelessWidget {
  const TwoColumnGrid({super.key, required this.children, this.gap = hGap});

  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(child: children[i]),
          SizedBox(width: gap),
          Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox.shrink()),
        ]),
      ));
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: rows);
  }
}

// ---------------------------------------------------------------------------
// Baris tugas
// ---------------------------------------------------------------------------

/// Baris tugas: lingkaran centang besar di kiri (Fitts), judul, lalu keterangan.
/// Persyaratan berlampiran memakai tombol klip, bukan centang.
const settingSwipeTip = 'tip_geser';

/// Tip sekali: cara geser tugas. Hilang setelah ditutup atau setelah
/// pertama kali menggeser.
class SwipeTip extends StatefulWidget {
  const SwipeTip({super.key});

  @override
  State<SwipeTip> createState() => _SwipeTipState();
}

class _SwipeTipState extends State<SwipeTip> {
  late final Stream<String?> _seen = accountRepo.watchSetting(settingSwipeTip);

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return StreamBuilder<String?>(
      stream: _seen,
      builder: (context, snap) {
        // Tampil hanya setelah dipastikan belum pernah ditutup.
        if (snap.connectionState != ConnectionState.active || snap.data != null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
            decoration: BoxDecoration(color: hc.tone(Tone.lavender).soft, borderRadius: BorderRadius.circular(18)),
            child: Row(children: [
              Icon(Icons.swipe_rounded, color: hc.tone(Tone.lavender).ink),
              const SizedBox(width: 10),
              Expanded(
                child: Text('Geser tugas ke kanan untuk selesai, ke kiri untuk tunda ke besok.',
                    style: context.tt.bodySmall?.copyWith(color: hc.tone(Tone.lavender).ink)),
              ),
              IconButton(
                tooltip: 'Tutup tip',
                onPressed: () => accountRepo.setSetting(settingSwipeTip, 'selesai'),
                icon: Icon(Icons.close_rounded, size: 18, color: hc.tone(Tone.lavender).ink),
              ),
            ]),
          ),
        );
      },
    );
  }
}

/// Geser tugas: ke kanan = selesai (atau lampirkan berkas), ke kiri = tunda.
/// Baris kembali ke tempatnya; perubahan terlihat dari datanya.
class SwipeTask extends StatelessWidget {
  const SwipeTask({
    super.key,
    required this.id,
    required this.child,
    this.onRight,
    this.onLeft,
    this.rightLabel = 'Selesai',
    this.rightIcon = Icons.check_rounded,
    this.leftLabel = 'Besok',
  });

  final String id;
  final Widget child;
  final Future<void> Function()? onRight;
  final Future<void> Function()? onLeft;
  final String rightLabel;
  final IconData rightIcon;
  final String leftLabel;

  Widget _bg(BuildContext context, {required bool start}) {
    final hc = context.hc;
    final tone = hc.tone(start ? Tone.lime : Tone.lavender);
    final content = [
      Icon(start ? rightIcon : Icons.schedule_rounded, color: tone.ink, size: 22),
      const SizedBox(width: 8),
      Text(start ? rightLabel : leftLabel, style: context.tt.labelLarge?.copyWith(color: tone.ink)),
    ];
    return Container(
      decoration: BoxDecoration(color: tone.soft, borderRadius: BorderRadius.circular(16)),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      alignment: start ? Alignment.centerLeft : Alignment.centerRight,
      child: Row(mainAxisSize: MainAxisSize.min, children: start ? content : content.reversed.toList()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final right = onRight;
    final left = onLeft;
    if (right == null && left == null) return child;
    final DismissDirection direction;
    if (right != null && left != null) {
      direction = DismissDirection.horizontal;
    } else if (right != null) {
      direction = DismissDirection.startToEnd;
    } else {
      direction = DismissDirection.endToStart;
    }
    return Dismissible(
      key: ValueKey('geser-$id'),
      direction: direction,
      dismissThresholds: const {DismissDirection.startToEnd: 0.3, DismissDirection.endToStart: 0.3},
      background: _bg(context, start: right != null),
      secondaryBackground: right != null && left != null ? _bg(context, start: false) : null,
      confirmDismiss: (dir) async {
        HapticFeedback.mediumImpact();
        unawaited(accountRepo.setSetting(settingSwipeTip, 'selesai'));
        if (dir == DismissDirection.startToEnd && right != null) {
          await right();
        } else if (dir == DismissDirection.endToStart && left != null) {
          await left();
        }
        return false;
      },
      child: child,
    );
  }
}

class TaskRow extends StatelessWidget {
  const TaskRow({
    super.key,
    required this.title,
    required this.done,
    this.onToggle,
    this.needsAttachment = false,
    this.onAttach,
    this.onTap,
    this.meta = const [],
  });

  final String title;
  final bool done;
  final ValueChanged<bool>? onToggle;
  final bool needsAttachment;
  final VoidCallback? onAttach;
  final VoidCallback? onTap;
  final List<Widget> meta;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final leading = needsAttachment && !done
        ? Tooltip(
            message: 'Lampirkan link',
            child: Pressable(
              onTap: onAttach,
              semanticLabel: 'Lampirkan link untuk $title',
              scale: 0.88,
              child: const SizedBox(
                width: 48,
                height: 48,
                child: Center(child: IconTile(Icons.attach_file_rounded, tone: Tone.lavender, size: 30)),
              ),
            ),
          )
        : CheckCircle(checked: done, onChanged: onToggle, semanticLabel: title);
    return Pressable(
      onTap: onTap,
      scale: 0.985,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          leading,
          const SizedBox(width: 4),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: done ? hc.ink3 : hc.ink,
                    decoration: done ? TextDecoration.lineThrough : null,
                    decorationColor: hc.ink3,
                  ),
                ),
                if (meta.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(spacing: 6, runSpacing: 6, children: meta),
                ],
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Tag tenggat dengan nada sesuai kedekatan waktu.
Widget dueTag(DateTime? due, {bool done = false}) {
  if (due == null) return const SizedBox.shrink();
  return Tag(relativeDays(due), tone: dueTone(due, done: done), icon: Icons.schedule_rounded);
}

// ---------------------------------------------------------------------------
// Profil di semua tab
// ---------------------------------------------------------------------------

/// Diisi HomeShell: membuka Profil & pengaturan dari tab mana pun.
VoidCallback? openProfileHook;

/// Foto profil di pojok kanan atas setiap tab, dengan tanda gerigi supaya
/// jelas bahwa pengaturan ada di sini. Area sentuh 56 dp dan berjarak dari
/// tombol lain.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key});

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Tooltip(
      message: 'Profil & pengaturan',
      child: Pressable(
        onTap: () => openProfileHook?.call(),
        semanticLabel: 'Profil dan pengaturan',
        child: SizedBox(
          width: 56,
          height: 56,
          child: Stack(alignment: Alignment.center, children: [
            Live<String?>(
              stream: todayRepo.watchMyName,
              builder: (context, name) => Avatar(name, userId: currentUserId, size: 46),
            ),
            Positioned(
              right: 2,
              bottom: 2,
              child: Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: hc.anchor,
                  shape: BoxShape.circle,
                  border: Border.all(color: hc.paper, width: 2),
                ),
                child: Icon(Icons.settings_rounded, size: 12, color: hc.onAnchor),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Gambar kecil dari base64 (thumbnail berkas, logo)
// ---------------------------------------------------------------------------

final _thumbCache = <int, Uint8List>{};

/// Gambar dari teks base64 yang disimpan di database. Hasil decode disimpan
/// (maks. 200 gambar) supaya daftar panjang tidak decode ulang saat digulir.
Widget base64Image(String data, {BoxFit fit = BoxFit.cover}) {
  final key = data.hashCode ^ data.length;
  var bytes = _thumbCache[key];
  if (bytes == null) {
    try {
      bytes = base64Decode(data);
    } catch (_) {
      return const SizedBox.shrink();
    }
    if (_thumbCache.length > 200) _thumbCache.remove(_thumbCache.keys.first);
    _thumbCache[key] = bytes;
  }
  return Image.memory(bytes, fit: fit, gaplessPlayback: true, errorBuilder: (_, __, ___) => const SizedBox.shrink());
}

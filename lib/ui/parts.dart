import 'package:flutter/material.dart';
import 'package:powersync/powersync.dart' hide Column;

import '../data/backend.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'sync_sheet.dart';
import 'theme.dart';
import 'visuals.dart';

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

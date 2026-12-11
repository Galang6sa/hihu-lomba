import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Mengatur isi lomba: kategori tugas dan tempat sampah.

/// Sheet "Atur kategori": tambah, ganti nama, urutkan, dan hapus.
Future<void> showCategoryManager(BuildContext context, {required String cardId, required String teamId}) {
  return showHihuSheet<void>(
    context,
    builder: (sheetContext) => Live<Rows>(
      stream: () => taskRepo.watchCategories(cardId),
      builder: (context, cats) => SheetBody(
        title: 'Kategori tugas',
        message: 'Menghapus kategori tidak menghapus tugasnya; tugas pindah ke "Tanpa kategori".',
        children: [
          for (var i = 0; i < cats.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FlatCard(
                radius: 20,
                padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
                child: Row(children: [
                  Expanded(child: Text(cats[i]['name'] as String? ?? '', style: context.tt.titleSmall)),
                  CircleIconButton(
                    icon: Icons.arrow_upward_rounded,
                    tooltip: 'Naikkan',
                    size: 36,
                    onPressed: i == 0
                        ? null
                        : () => runAction(context, () => taskRepo.moveCategory(cardId, cats[i]['id'] as String, -1)),
                  ),
                  CircleIconButton(
                    icon: Icons.arrow_downward_rounded,
                    tooltip: 'Turunkan',
                    size: 36,
                    onPressed: i == cats.length - 1
                        ? null
                        : () => runAction(context, () => taskRepo.moveCategory(cardId, cats[i]['id'] as String, 1)),
                  ),
                  CircleIconButton(
                    icon: Icons.edit_rounded,
                    tooltip: 'Ganti nama',
                    size: 36,
                    onPressed: () async {
                      final name = await askText(context,
                          title: 'Ganti nama kategori', initial: cats[i]['name'] as String?, confirm: 'Simpan');
                      if (name != null && context.mounted) {
                        await runAction(context, () => taskRepo.renameCategory(cats[i]['id'] as String, name));
                      }
                    },
                  ),
                  CircleIconButton(
                    icon: Icons.delete_outline_rounded,
                    tooltip: 'Hapus kategori',
                    size: 36,
                    onPressed: () async {
                      final ok = await confirmDialog(
                        context,
                        title: 'Hapus "${cats[i]['name']}"?',
                        message: 'Tugas di kategori ini tetap ada.',
                        confirm: 'Hapus kategori',
                      );
                      if (ok && context.mounted) {
                        await runAction(context, () => taskRepo.deleteCategory(cats[i]['id'] as String));
                      }
                    },
                  ),
                ]),
              ),
            ),
        ],
        actions: [
          PillButton(
            label: 'Tambah kategori',
            icon: Icons.add_rounded,
            kind: PillKind.accent,
            large: true,
            expand: true,
            onPressed: () async {
              final name = await askText(context, title: 'Kategori baru', hint: 'Mis. Desain poster', confirm: 'Tambah');
              if (name != null && context.mounted) {
                await runAction(context, () => taskRepo.addCategory(cardId: cardId, teamId: teamId, name: name));
              }
            },
          ),
        ],
      ),
    ),
  );
}

/// Memindahkan lomba ke tempat sampah (khusus ketua).
Future<bool> moveToTrashFlow(BuildContext context, {required String cardId, required String title}) async {
  final ok = await confirmDialog(
    context,
    title: 'Hapus "$title"?',
    message: 'Lomba pindah ke tempat sampah tim dan terhapus permanen setelah 30 hari. '
        'Selama itu, ketua bisa memulihkannya.',
    confirm: 'Pindah ke tempat sampah',
    pose: Pose.panik,
    who: Cast.koko,
  );
  if (!ok || !context.mounted) return false;
  return runAction(context, () => cardRepo.moveToTrash(cardId), success: 'Dipindah ke tempat sampah');
}

/// Tempat sampah satu tim: lomba yang dihapus ketua dalam 30 hari terakhir.
class TrashScreen extends StatelessWidget {
  const TrashScreen({super.key, required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<String?>(
          stream: () => teamRepo.watchMyRole(teamId),
          builder: (context, role) {
            final leader = role == 'ketua';
            return Live<Rows>(
              stream: () => cardRepo.watchTrash(teamId),
              builder: (context, cards) => ListView(
                padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text('Tempat sampah', style: context.tt.displayLarge),
                  const SizedBox(height: 6),
                  Text(
                    leader
                        ? 'Lomba di sini terhapus permanen 30 hari setelah dihapus. Pulihkan jika masih dibutuhkan.'
                        : 'Hanya ketua yang bisa memulihkan atau menghapus permanen.',
                    style: context.tt.bodyLarge?.copyWith(color: hc.ink3),
                  ),
                  const SizedBox(height: 18),
                  if (cards.isEmpty)
                    const EmptyState(
                      pose: Pose.tidur,
                      who: Cast.koko,
                      title: 'Kosong',
                      message: 'Tidak ada lomba yang dihapus.',
                    )
                  else
                    for (final c in cards) _TrashRow(card: c, leader: leader),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrashRow extends StatelessWidget {
  const _TrashRow({required this.card, required this.leader});

  final Map<String, dynamic> card;
  final bool leader;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final deleted = parseTime(card['deleted_at']);
    final daysLeft = deleted == null ? null : 30 - DateTime.now().difference(deleted).inDays;
    final kind = kindVisual(card['kind'] as String?);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: FlatCard(
        padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
        child: Row(children: [
          IconTile(kind.icon, tone: Tone.neutral, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(card['title'] as String? ?? '', style: context.tt.titleSmall),
              if (daysLeft != null)
                Text(
                  daysLeft > 0 ? 'Terhapus permanen dalam $daysLeft hari' : 'Segera terhapus permanen',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                ),
            ]),
          ),
          if (leader)
            CircleIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'Pilihan',
              size: 40,
              onPressed: () => _options(context),
            ),
        ]),
      ),
    );
  }

  Future<void> _options(BuildContext context) async {
    final id = card['id'] as String;
    final choice = await showOptionsSheet<String>(
      context,
      title: card['title'] as String? ?? 'Lomba',
      options: const [
        SheetOption('restore', 'Pulihkan', Icons.restore_from_trash_rounded, tone: Tone.lime),
        SheetOption('delete', 'Hapus permanen', Icons.delete_forever_rounded,
            subtitle: 'Tugas, catatan, dan berkasnya ikut hilang', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    if (choice == 'restore') {
      await runAction(context, () => cardRepo.restoreFromTrash(id), success: 'Lomba dipulihkan');
      return;
    }
    final ok = await confirmDialog(
      context,
      title: 'Hapus permanen?',
      message: 'Tidak bisa dibatalkan. Berkas unggahannya juga dihapus. Butuh internet.',
      confirm: 'Hapus permanen',
      pose: Pose.panik,
      who: Cast.koko,
    );
    if (ok && context.mounted) {
      await runAction(context, () => cardRepo.deletePermanently(id), success: 'Lomba dihapus permanen');
    }
  }
}

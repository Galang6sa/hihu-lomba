import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'kit.dart';
import 'theme.dart';

/// Isi panel tombol +: delapan aksi dalam kotak 4 kolom. Urutan mengikuti
/// seberapa sering dipakai (tugas dan berkas di baris pertama).
const actionPanelItems = <(String, String, IconData)>[
  ('tugas', 'Tugas', Icons.add_task_rounded),
  ('unggah', 'Unggah', Icons.upload_file_rounded),
  ('catatan', 'Catatan', Icons.sticky_note_2_rounded),
  ('todo_ai', 'To-do AI', Icons.auto_awesome_rounded),
  ('lomba', 'Lomba', Icons.emoji_events_rounded),
  ('guidebook', 'Guidebook', Icons.menu_book_rounded),
  ('tim', 'Buat tim', Icons.group_add_rounded),
  ('gabung', 'Gabung', Icons.login_rounded),
];

const _actionHints = {
  'tugas': 'Tugas baru di lomba pilihanmu',
  'unggah': 'Unggah berkas ke lomba',
  'catatan': 'Tulis catatan atau keputusan',
  'todo_ai': 'Susun to-do dengan AI',
  'lomba': 'Lomba baru',
  'guidebook': 'Lomba baru dari guidebook dengan AI',
  'tim': 'Buat tim baru',
  'gabung': 'Gabung tim atau lomba dengan kode',
};

/// Tab bar yang memanjang ke atas menjadi panel aksi (tombol + jadi ×).
class ActionPanel extends StatelessWidget {
  const ActionPanel({super.key, required this.onPick, required this.width});

  final ValueChanged<String> onPick;
  final double width;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Container(
      width: width,
      padding: const EdgeInsets.fromLTRB(10, 14, 10, 10),
      decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(30)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
          child: Text('Buat atau tambah', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
        ),
        for (var row = 0; row < actionPanelItems.length; row += 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              for (final item in actionPanelItems.skip(row).take(4))
                Expanded(child: _Tile(id: item.$1, label: item.$2, icon: item.$3, onTap: () => onPick(item.$1))),
            ]),
          ),
      ]),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.id, required this.label, required this.icon, required this.onTap});

  final String id;
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Semantics(
      button: true,
      label: _actionHints[id] ?? label,
      excludeSemantics: true,
      child: Pressable(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        scale: 0.92,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: hc.onAnchor.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(icon, color: hc.onAnchor, size: 24),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted),
            ),
          ]),
        ),
      ),
    );
  }
}

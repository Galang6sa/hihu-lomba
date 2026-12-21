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

/// Isi panel tombol + di dalam wadah tab bar (lihat _MorphBar di home_shell.dart).
/// Ubin muncul berurutan saat [visible] menjadi true, dan memudar bersama
/// saat false (sebelum wadahnya menyusut).
class ActionPanel extends StatefulWidget {
  const ActionPanel({super.key, required this.onPick, required this.visible});

  final ValueChanged<String> onPick;
  final bool visible;

  @override
  State<ActionPanel> createState() => _ActionPanelState();
}

class _ActionPanelState extends State<ActionPanel> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 340),
    reverseDuration: const Duration(milliseconds: 140),
  );

  @override
  void initState() {
    super.initState();
    if (widget.visible) _c.forward();
  }

  @override
  void didUpdateWidget(ActionPanel old) {
    super.didUpdateWidget(old);
    if (widget.visible != old.visible) widget.visible ? _c.forward() : _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Ubin ke-[i]: masuk 20 ms setelah ubin sebelumnya, naik sedikit sambil muncul.
  Widget _staggered(int i, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = (0.15 + i * 0.06).clamp(0.0, 0.7);
    final anim = CurvedAnimation(parent: _c, curve: Interval(start, (start + 0.4).clamp(0.0, 1.0), curve: Curves.easeOutCubic));
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(position: Tween(begin: const Offset(0, 0.25), end: Offset.zero).animate(anim), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 6),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _staggered(
          0,
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 10),
            child: Text('Buat atau tambah', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
          ),
        ),
        for (var row = 0; row < actionPanelItems.length; row += 4)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Row(children: [
              for (final (i, item) in actionPanelItems.indexed.skip(row).take(4))
                Expanded(
                  child: _staggered(
                    i + 1,
                    _Tile(id: item.$1, label: item.$2, icon: item.$3, onTap: () => widget.onPick(item.$1)),
                  ),
                ),
            ]),
          ),
        Divider(height: 14, color: hc.onAnchor.withValues(alpha: 0.12)),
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

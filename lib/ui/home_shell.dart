import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../update/update_check.dart';
import 'cards_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'share_intake.dart';
import 'sync_sheet.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import 'widgets.dart';

/// Kerangka utama: tiga tab + tombol tambah, di nav mengambang bawah
/// (jangkauan jempol, Fitts's Law). Pola tab bawah dipakai karena sudah akrab
/// dari app lain (Jakob's Law).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

enum _Tab { today, cards, teams }

class _HomeShellState extends State<HomeShell> {
  _Tab _tab = _Tab.today;
  AvailableUpdate? _update;

  @override
  void initState() {
    super.initState();
    checkForUpdate().then((update) {
      if (mounted && update != null) setState(() => _update = update);
    });
  }

  Future<void> _openUpdate(AvailableUpdate update) async {
    final ok = await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka link unduhan');
  }

  @override
  Widget build(BuildContext context) {
    return ShareIntake(
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: IndexedStack(
                index: _tab.index,
                children: [
                  TodayScreen(
                    update: _update,
                    onUpdate: _openUpdate,
                    onDismissUpdate: () => setState(() => _update = null),
                    onProfile: () => showProfileSheet(context),
                  ),
                  const CardsScreen(),
                  const TeamsScreen(),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _FloatingNav(current: _tab, onSelect: (t) => setState(() => _tab = t)),
                      const SizedBox(width: 10),
                      // Satu-satunya elemen lime di bar: aksi utama mudah ditemukan (Von Restorff).
                      CircleIconButton(
                        icon: Icons.add_rounded,
                        tooltip: 'Tambah',
                        size: 64,
                        background: Brand.lime,
                        foreground: Brand.ink,
                        onPressed: () => showAddMenu(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FloatingNav extends StatelessWidget {
  const _FloatingNav({required this.current, required this.onSelect});

  final _Tab current;
  final ValueChanged<_Tab> onSelect;

  static const _items = [
    (_Tab.today, 'Hari ini', Icons.today_rounded),
    (_Tab.cards, 'Lomba', Icons.emoji_events_rounded),
    (_Tab.teams, 'Tim', Icons.groups_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    // Layar sempit atau huruf diperbesar: label disembunyikan supaya bar tidak meluber.
    final compact = MediaQuery.sizeOf(context).width < 370 || MediaQuery.textScalerOf(context).scale(14) > 16;
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(99)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final item in _items) ...[
            if (item.$1 != _Tab.today) const SizedBox(width: 4),
            _NavItem(
              label: item.$2,
              icon: item.$3,
              selected: item.$1 == current,
              showLabel: !compact,
              onTap: () => onSelect(item.$1),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final fg = selected ? hc.anchor : hc.onAnchorMuted;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        haptic: true,
        scale: 0.92,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          height: 52,
          padding: EdgeInsets.symmetric(horizontal: selected ? 18 : 15),
          decoration: BoxDecoration(
            color: selected ? hc.onAnchor : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 22, color: fg),
            // Label hanya pada tab aktif: posisi jelas tanpa memenuhi bar.
            AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              child: selected && showLabel
                  ? Padding(
                      padding: const EdgeInsets.only(left: 8),
                      child: Text(label, style: context.tt.labelLarge?.copyWith(color: fg)),
                    )
                  : const SizedBox.shrink(),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Profil: siapa yang login, status kiriman, dan keluar.
Future<void> showProfileSheet(BuildContext context) async {
  final pending = await pendingUploadCount();
  if (!context.mounted) return;
  final email = supabase.auth.currentUser?.email ?? '';
  final action = await showHihuSheet<String>(
    context,
    builder: (sheetContext) => Live<String?>(
      stream: todayRepo.watchMyName,
      builder: (context, name) => SheetBody(
        leading: Avatar(name ?? email, size: 72),
        title: name ?? 'Akunku',
        message: email,
        children: [
          FlatCard(
            padding: const EdgeInsets.all(14),
            onTap: () => Navigator.pop(sheetContext, 'sync'),
            child: Row(children: [
              IconTile(
                pending > 0 ? Icons.sync_rounded : Icons.cloud_done_rounded,
                tone: pending > 0 ? Tone.blue : Tone.lime,
                size: 40,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  pending > 0
                      ? '$pending perubahan menunggu dikirim. Akan terkirim otomatis saat online.'
                      : 'Semua perubahanmu sudah terkirim.',
                  style: context.tt.bodyMedium,
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: context.hc.ink3),
            ]),
          ),
        ],
        actions: [
          PillButton(
            label: 'Keluar dari akun',
            icon: Icons.logout_rounded,
            kind: PillKind.danger,
            large: true,
            expand: true,
            onPressed: () => Navigator.pop(sheetContext, 'logout'),
          ),
        ],
      ),
    ),
  );
  if (action == 'sync' && context.mounted) {
    await showSyncSheet(context);
    return;
  }
  if (action != 'logout' || !context.mounted) return;
  final ok = await confirmDialog(
    context,
    title: 'Keluar dari akun?',
    message: pending > 0
        ? '$pending perubahan belum terkirim dan akan HILANG jika kamu keluar sekarang. '
            'Sambungkan internet dulu supaya terkirim.'
        : 'Data di HP ini dihapus. Data tim tetap aman di server.',
    confirm: pending > 0 ? 'Tetap keluar' : 'Keluar',
    pose: pending > 0 ? Pose.panik : Pose.tidur,
    who: Cast.heksa,
  );
  if (ok) await signOut();
}

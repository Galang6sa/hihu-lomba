import 'dart:async';

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../services/app_events.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import '../services/upload_queue.dart';
import '../update/update_check.dart';
import 'account_screen.dart';
import 'action_panel.dart';
import 'card_screen.dart';
import 'cards_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'reminder_prompt.dart';
import 'parts.dart';
import 'share_intake.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'today_screen.dart';
import 'tutorial.dart';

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
  bool _menuOpen = false;

  @override
  void initState() {
    super.initState();
    checkForUpdate().then((update) {
      if (mounted && update != null) setState(() => _update = update);
    });
    pendingOpenCard.addListener(_handleOpenCard);
    pendingJoinCode.addListener(_handleJoinCode);
    openProfileHook = _openAccount;
    onReminderAction = showGlobalMessage;
    AvatarBook.listen(accountRepo.watchAvatars());
    unawaited(_startServices());
    // Notifikasi atau link yang membuka app sebelum layar ini siap.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _handleOpenCard();
      _handleJoinCode();
      unawaited(_firstPrompts());
    });
  }

  /// Setelah masuk: izin notifikasi (dengan penjelasan, sekali saja), baru
  /// push disambungkan, lalu tips gestur. Berurutan supaya dialog tidak bertumpuk.
  Future<void> _firstPrompts() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted && ModalRoute.of(context)?.isCurrent == true) await askReminderPermissionOnce(context);
    await startPush();
    if (mounted && ModalRoute.of(context)?.isCurrent == true) await showGestureTutorialOnce(context);
  }

  @override
  void dispose() {
    pendingOpenCard.removeListener(_handleOpenCard);
    pendingJoinCode.removeListener(_handleJoinCode);
    if (openProfileHook == _openAccount) openProfileHook = null;
    super.dispose();
  }

  /// Layanan yang butuh login: pengingat, push, dan pembersihan berkas offline.
  Future<void> _startServices() async {
    startReminderSync();
    unawaited(rescheduleReminders());
    unawaited(offlineFiles.cleanUp());
    // Antrean unggah: hasilnya diumumkan walau layar asalnya sudah ditutup.
    uploadQueue.onFinished = (job, error) => showGlobalMessage(error == null
        ? (job.taskId == null ? 'Terunggah: ${job.title}' : 'Terunggah: ${job.title}. Persyaratan ditandai selesai.')
        : 'Gagal mengunggah ${job.title}. Buka Berkas lomba untuk mencoba lagi.');
    unawaited(uploadQueue.start());
    // Push disambungkan di _firstPrompts, setelah izin notifikasi ditanyakan.
  }

  /// Notifikasi diketuk: buka lomba di tab yang tepat, dan tugas yang
  /// dimaksud langsung ditampilkan.
  void _handleOpenCard() {
    final target = OpenTarget.decode(pendingOpenCard.value);
    if (target == null || !mounted) return;
    pendingOpenCard.value = null;
    unawaited(openCard(
      context,
      target.cardId,
      tab: target.taskId != null ? cardTabTodo : (target.noteId != null ? cardTabNotes : cardTabSummary),
      focusTaskId: target.taskId,
    ));
  }

  void _handleJoinCode() {
    final code = pendingJoinCode.value;
    if (code == null || !mounted) return;
    pendingJoinCode.value = null;
    unawaited(joinFromLink(context, code));
  }

  void _openAccount() => Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => AccountScreen(
            onUpdate: (update) {
              setState(() => _update = update);
              unawaited(_openUpdate(update));
            },
          ),
        ),
      );

  Future<void> _openUpdate(AvailableUpdate update) async {
    final ok = await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka link unduhan');
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_menuOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeMenu();
      },
      child: ShareIntake(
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
                    onProfile: _openAccount,
                  ),
                  const CardsScreen(),
                  const TeamsScreen(),
                ],
              ),
            ),
            // Layar diredupkan saat panel + terbuka; ketuk di luar untuk menutup.
            Positioned.fill(
              child: IgnorePointer(
                ignoring: !_menuOpen,
                child: AnimatedOpacity(
                  opacity: _menuOpen ? 1 : 0,
                  duration: const Duration(milliseconds: 200),
                  child: GestureDetector(
                    onTap: _closeMenu,
                    child: ColoredBox(color: Colors.black.withValues(alpha: 0.45)),
                  ),
                ),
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
                  child: LayoutBuilder(builder: (context, box) {
                    final panelWidth = (box.maxWidth - 74).clamp(240.0, 420.0);
                    return Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Satu wadah gelap: tab bar yang sama tumbuh ke atas menjadi
                        // panel aksi, jadi mata mengikuti satu benda (opsi A).
                        _MorphBar(
                          open: _menuOpen,
                          panelWidth: panelWidth,
                          onPick: _pick,
                          nav: _FloatingNav(current: _tab, onSelect: (t) => setState(() => _tab = t)),
                        ),
                        const SizedBox(width: 10),
                        // Satu-satunya elemen lime di bar: aksi utama mudah ditemukan (Von Restorff).
                        // Tombol + berputar menjadi × selama panel terbuka.
                        AnimatedRotation(
                          turns: _menuOpen ? 0.125 : 0,
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOutBack,
                          child: CircleIconButton(
                            icon: Icons.add_rounded,
                            tooltip: _menuOpen ? 'Tutup' : 'Tambah',
                            size: 64,
                            background: Brand.lime,
                            foreground: Brand.ink,
                            onPressed: () => setState(() => _menuOpen = !_menuOpen),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  void _closeMenu() {
    if (_menuOpen) setState(() => _menuOpen = false);
  }

  Future<void> _pick(String action) async {
    _closeMenu();
    await runPanelAction(context, action);
  }
}

/// Wadah gelap tab bar. Saat tombol + ditekan, wadah yang sama melebar dan
/// meninggi; ubin aksi muncul berurutan di atas baris tab. Saat ditutup, ubin
/// memudar dulu, lalu wadah menyusut kembali.
class _MorphBar extends StatefulWidget {
  const _MorphBar({required this.open, required this.panelWidth, required this.onPick, required this.nav});

  final bool open;
  final double panelWidth;
  final ValueChanged<String> onPick;
  final Widget nav;

  @override
  State<_MorphBar> createState() => _MorphBarState();
}

class _MorphBarState extends State<_MorphBar> {
  static const _grow = Duration(milliseconds: 320);
  static const _fadeOut = Duration(milliseconds: 140);

  late bool _panel = widget.open;
  Timer? _hide;

  @override
  void didUpdateWidget(_MorphBar old) {
    super.didUpdateWidget(old);
    if (widget.open == old.open) return;
    _hide?.cancel();
    if (widget.open) {
      setState(() => _panel = true);
    } else {
      // Ubin memudar dulu, baru wadahnya menyusut.
      _hide = Timer(_fadeOut, () {
        if (mounted) setState(() => _panel = false);
      });
    }
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedContainer(
      duration: reduce ? Duration.zero : const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(_panel ? 30 : 99)),
      child: AnimatedSize(
        duration: reduce ? Duration.zero : _grow,
        curve: Curves.easeOutCubic,
        alignment: Alignment.bottomCenter,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          if (_panel)
            SizedBox(
              width: widget.panelWidth - 12,
              child: ActionPanel(visible: widget.open, onPick: widget.onPick),
            ),
          widget.nav,
        ]),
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
    // Layar sempit atau huruf diperbesar: label disembunyikan supaya bar tidak meluber.
    final compact = MediaQuery.sizeOf(context).width < 370 || MediaQuery.textScalerOf(context).scale(14) > 16;
    return Row(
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

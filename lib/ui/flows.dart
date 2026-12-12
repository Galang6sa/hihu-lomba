import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/repositories.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'steppers.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'timeline_screen.dart';
import 'widgets.dart';

/// Alur yang bisa dimulai dari beberapa layar (tombol +, layar kosong, dll.).

Future<void> openCard(BuildContext context, String cardId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId)));

Future<void> openTeam(BuildContext context, String teamId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));

/// Tombol + di nav: tiga pilihan besar (Hick's Law), lomba baru paling
/// menonjol karena paling sering dipakai, plus dua jalan pintas kecil.
Future<void> showAddMenu(BuildContext context) async {
  final choice = await showHihuSheet<String>(context, builder: (_) => const _AddMenu());
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'card':
      await startNewCard(context);
    case 'ai':
      await startNewCard(context, withImport: true);
    case 'team':
      await createTeamFlow(context);
    case 'join':
      await joinFlow(context);
    case 'schedule':
      await openTimeline(context, title: 'Jadwal semua lomba');
  }
}

class _AddMenu extends StatefulWidget {
  const _AddMenu();

  @override
  State<_AddMenu> createState() => _AddMenuState();
}

class _AddMenuState extends State<_AddMenu> with SingleTickerProviderStateMixin {
  late final AnimationController _in = AnimationController(vsync: this, duration: const Duration(milliseconds: 720));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _in.value = 1;
    } else if (!_in.isAnimating && _in.value == 0) {
      _in.forward();
    }
  }

  @override
  void dispose() {
    _in.dispose();
    super.dispose();
  }

  /// Masuk bergiliran: naik sedikit sambil memantul.
  Widget _stagger(int i, Widget child) => AnimatedBuilder(
        animation: _in,
        child: child,
        builder: (context, child) {
          final start = (i * 0.11).clamp(0.0, 0.6);
          final t = Curves.easeOutBack.transform(((_in.value - start) / 0.45).clamp(0.0, 1.0));
          final o = ((_in.value - start) / 0.2).clamp(0.0, 1.0);
          return Opacity(opacity: o, child: Transform.translate(offset: Offset(0, (1 - t) * 36), child: Transform.scale(scale: 0.92 + 0.08 * t, child: child)));
        },
      );

  void _pick(String value) {
    HapticFeedback.selectionClick();
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, hPage),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        _stagger(0, Text('Mau mulai apa?', style: context.tt.displaySmall)),
        const SizedBox(height: 16),
        _stagger(
          1,
          _BigTile(
            height: 150,
            color: Brand.lime,
            title: 'Lomba baru',
            subtitle: 'Tahap, tugas, dan persyaratan langsung disiapkan dari template',
            icon: Icons.emoji_events_rounded,
            mascot: const Mascot(Pose.juara, who: Cast.koko, size: 128, animate: false),
            onTap: () => _pick('card'),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: _stagger(
              2,
              _BigTile(
                height: 150,
                color: Brand.blue,
                title: 'Buat tim',
                subtitle: 'Kamu jadi ketuanya',
                icon: Icons.group_add_rounded,
                mascot: const Mascot(Pose.halo, who: Cast.semi, size: 96, animate: false, onDark: true),
                onTap: () => _pick('team'),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _stagger(
              3,
              _BigTile(
                height: 150,
                color: Brand.lavender,
                title: 'Gabung',
                subtitle: 'Pakai kode tim atau undangan',
                icon: Icons.key_rounded,
                mascot: const Mascot(Pose.senang, who: Cast.heksa, size: 96, animate: false),
                onTap: () => _pick('join'),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 16),
        _stagger(
          4,
          Wrap(spacing: 8, runSpacing: 8, children: [
            _Shortcut(icon: Icons.auto_awesome_rounded, label: 'Lomba dari guidebook (AI)', onTap: () => _pick('ai')),
            _Shortcut(icon: Icons.view_timeline_rounded, label: 'Jadwal semua lomba', onTap: () => _pick('schedule')),
          ]),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: _stagger(5, Text('Tip: tahan lama lomba atau tim untuk memilih beberapa sekaligus.',
              style: context.tt.bodySmall?.copyWith(color: hc.ink3))),
        ),
      ]),
    );
  }
}

/// Ubin besar berwarna dengan maskot mengintip dari pojok kanan bawah.
class _BigTile extends StatelessWidget {
  const _BigTile({
    required this.height,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.mascot,
    required this.onTap,
  });

  final double height;
  final Color color;
  final String title;
  final String subtitle;
  final IconData icon;
  final Widget mascot;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = onColor(color);
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: title,
      child: Container(
        height: height,
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(right: -14, bottom: -30, child: ExcludeSemantics(child: mascot)),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: fg.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(icon, color: fg, size: 22),
              ),
              const Spacer(),
              Text(title, style: context.tt.titleLarge?.copyWith(color: fg)),
              const SizedBox(height: 2),
              FractionallySizedBox(
                widthFactor: 0.68,
                alignment: Alignment.centerLeft,
                child: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
                    style: context.tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.78))),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99), border: Border.all(color: hc.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 18, color: hc.ink),
          const SizedBox(width: 8),
          Text(label, style: context.tt.labelLarge),
        ]),
      ),
    );
  }
}

Future<void> createTeamFlow(BuildContext context) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const CreateTeamStepper()));

/// Satu kolom untuk kode tim maupun token undangan (Tesler's Law: app yang
/// membedakan, bukan pengguna).
Future<void> joinFlow(BuildContext context) async {
  final input = await askText(
    context,
    title: 'Gabung',
    message: 'Tempel kode tim (6 huruf/angka) dari ketua, atau token undangan untuk satu lomba.',
    hint: 'Mis. K7PQ2M',
    confirm: 'Gabung',
    capitalization: TextCapitalization.characters,
  );
  if (input == null || !context.mounted) return;
  await _join(context, input);
}

/// Link undangan yang membuka app: tampilkan kodenya dan minta konfirmasi
/// dulu, supaya pengguna tidak tergabung tanpa sengaja.
Future<void> joinFromLink(BuildContext context, String code) async {
  final ok = await confirmDialog(
    context,
    title: 'Gabung lewat undangan?',
    message: code.length <= 8
        ? 'Kamu diundang ke sebuah tim dengan kode ${code.toUpperCase()}.'
        : 'Kamu diundang ke sebuah lomba. Token undangan hanya berlaku untuk satu orang.',
    confirm: 'Gabung',
    danger: false,
    pose: Pose.halo,
    who: Cast.semi,
  );
  if (ok && context.mounted) await _join(context, code);
}

Future<void> _join(BuildContext context, String input) async {
  String? teamId;
  final ok = await runAction(context, () async => teamId = await teamRepo.joinWithCodeOrToken(input));
  if (!ok || !context.mounted) return;
  if (teamId != null) {
    await openTeam(context, teamId!);
  } else {
    showMessage(context, 'Undangan diterima. Lombanya muncul setelah sinkron.');
  }
}

/// Mulai lomba baru lewat stepper. Belum punya tim: ajak buat tim dulu.
/// [withImport]: langsung buka bedah guidebook dengan AI.
Future<void> startNewCard(BuildContext context, {String? teamId, bool withImport = false}) async {
  final teams = await teamRepo.watchMyTeams().first;
  if (!context.mounted) return;
  if (teams.isEmpty) {
    final create = await confirmDialog(
      context,
      title: 'Buat tim dulu',
      message: 'Setiap lomba milik satu tim, supaya tugas dan catatannya bisa dibagi.',
      confirm: 'Buat tim',
      danger: false,
      pose: Pose.mikir,
      who: Cast.semi,
    );
    if (create && context.mounted) await createTeamFlow(context);
    return;
  }
  await Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => NewLombaStepper(teams: teams, teamId: teamId, withImport: withImport)),
  );
}

/// Sheet card baru: nama + jenis. Template mengisi sisanya (Tesler's Law), dan
/// isinya ditampilkan sebelum dibuat supaya tidak ada kejutan.
/// Melampirkan link ke persyaratan; persyaratannya langsung selesai.
Future<void> attachLinkFlow(
  BuildContext context, {
  required String cardId,
  required String teamId,
  required String taskId,
  required String title,
}) async {
  final url = await askText(
    context,
    title: 'Lampirkan link',
    message: '"$title". Tempel link Google Drive atau lainnya. Pastikan aksesnya dibuka untuk tim.',
    hint: 'drive.google.com/...',
    confirm: 'Lampirkan',
    capitalization: TextCapitalization.none,
    keyboardType: TextInputType.url,
  );
  if (url == null || !context.mounted) return;
  await runAction(
    context,
    () => fileRepo.attachLink(
      cardId: cardId,
      teamId: teamId,
      title: title,
      url: url,
      category: 'administrasi',
      taskId: taskId,
    ),
    success: 'Terlampir. Persyaratan ditandai selesai.',
  );
}

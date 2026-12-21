import 'dart:async';

import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../services/device_status.dart';
import '../services/push.dart';
import '../services/reminders.dart';
import 'battery_guide.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Satu layar untuk menjawab "kenapa notifikasinya tidak muncul?": izin,
/// pengingat, penghemat baterai, push dari tim, dan tombol kirim tes.
class NotifCheckScreen extends StatefulWidget {
  const NotifCheckScreen({super.key});

  @override
  State<NotifCheckScreen> createState() => _NotifCheckScreenState();
}

class _NotifCheckScreenState extends State<NotifCheckScreen> with WidgetsBindingObserver {
  bool? _allowed;
  bool? _battery;
  String? _reminder;
  bool _sendingPush = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_load());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari setelan HP: baca ulang statusnya.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_load());
  }

  Future<void> _load() async {
    final allowed = await notificationsAllowed();
    final battery = await batteryUnrestricted();
    final on = await accountRepo.getSetting(settingReminders);
    final hour = int.tryParse(await accountRepo.getSetting(settingReminderHour) ?? '') ?? 7;
    final days = int.tryParse(await accountRepo.getSetting(settingReminderDays) ?? '') ?? 1;
    if (!mounted) return;
    setState(() {
      _allowed = allowed;
      _battery = battery;
      _reminder = on == 'mati' ? null : 'Jam ${hour.toString().padLeft(2, '0')}.00, H-$days dan di hari-H';
    });
  }

  Future<void> _allow() async {
    final ok = await requestNotificationPermission();
    if (!ok) await openNotificationSettings();
    await _load();
  }

  Future<void> _testLocal() async {
    if (_allowed != true) {
      showMessage(context, 'Izinkan notifikasi dulu, lalu coba lagi.');
      return;
    }
    await showActivityNotification(
      title: 'Notifikasi tes',
      body: 'Pengingat tenggat akan muncul seperti ini.',
      kind: 'deadline',
    );
    if (mounted) showMessage(context, 'Terkirim. Lihat bilah notifikasi di atas layar.');
  }

  Future<void> _testPush() async {
    setState(() => _sendingPush = true);
    final message = await sendTestPush();
    if (!mounted) return;
    setState(() => _sendingPush = false);
    showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pushState = !pushAvailable
        ? _Check.off
        : (pushActive && pushTokenSaved ? _Check.ok : _Check.problem);
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
            ),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text('Cek notifikasi', style: context.tt.displayLarge)),
              const Mascot(Pose.mikir, who: Cast.heksa, size: 76),
            ]),
            const SizedBox(height: 6),
            Text(
              'Kalau ada baris merah, notifikasi bisa tidak muncul atau telat. Perbaiki dari atas ke bawah.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
            ),
            const SizedBox(height: 16),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _StatusRow(
                  state: _allowed == null ? _Check.unknown : (_allowed! ? _Check.ok : _Check.problem),
                  title: 'Izin notifikasi',
                  detail: _allowed == false ? 'Diblokir. Semua pengingat dan kabar tim tidak muncul.' : 'Diizinkan',
                  action: _allowed == false ? PillButton(label: 'Izinkan', onPressed: _allow) : null,
                ),
                _StatusRow(
                  state: _reminder == null ? _Check.off : _Check.ok,
                  title: 'Pengingat tenggat',
                  detail: _reminder ?? 'Mati. Nyalakan di Profil > Pengingat deadline.',
                  divider: true,
                ),
                _StatusRow(
                  state: _battery == null ? _Check.unknown : (_battery! ? _Check.ok : _Check.problem),
                  title: 'Penghemat baterai',
                  detail: _battery == true
                      ? 'Tidak dibatasi'
                      : (_battery == false
                          ? 'Dibatasi. Pengingat bisa telat sampai HP dibuka.'
                          : 'Tidak bisa dibaca di HP ini.'),
                  divider: true,
                  action: _battery == true
                      ? null
                      : PillButton(
                          label: 'Panduan',
                          kind: PillKind.soft,
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => const BatteryGuideScreen()),
                          ),
                        ),
                ),
                _StatusRow(
                  state: pushState,
                  title: 'Kabar dari tim',
                  detail: switch (pushState) {
                    _Check.ok => 'Tersambung: ditugaskan, disebut, dan review dikirim ke HP ini.',
                    _Check.off => 'Belum diatur di versi app ini. Pengingat tenggat tetap jalan.',
                    _ => 'Belum tersambung. Buka ulang app saat online.',
                  },
                  divider: true,
                ),
              ]),
            ),
            const SizedBox(height: 16),
            PillButton(
              label: 'Kirim notifikasi tes',
              icon: Icons.notifications_active_rounded,
              kind: PillKind.soft,
              expand: true,
              onPressed: _testLocal,
            ),
            if (pushAvailable) ...[
              const SizedBox(height: 10),
              PillButton(
                label: 'Kirim push tes dari server',
                icon: Icons.cloud_done_rounded,
                kind: PillKind.soft,
                expand: true,
                busy: _sendingPush,
                onPressed: _sendingPush ? null : _testPush,
              ),
              const SizedBox(height: 6),
              Text(
                'Push tes dikirim ke HP ini sendiri, jadi bisa dicoba tanpa HP kedua.',
                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
              ),
            ],
            const SizedBox(height: 10),
            PillButton(
              label: 'Atur per jenis notifikasi',
              icon: Icons.tune_rounded,
              kind: PillKind.ghost,
              expand: true,
              onPressed: openNotificationSettings,
            ),
          ],
        ),
      ),
    );
  }
}

enum _Check { ok, problem, off, unknown }

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.state, required this.title, required this.detail, this.action, this.divider = false});

  final _Check state;
  final String title;
  final String detail;
  final Widget? action;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final (icon, tone, label) = switch (state) {
      _Check.ok => (Icons.check_circle_rounded, Tone.lime, 'Beres'),
      _Check.problem => (Icons.error_rounded, Tone.coral, 'Perlu diperbaiki'),
      _Check.off => (Icons.remove_circle_rounded, Tone.neutral, 'Mati'),
      _Check.unknown => (Icons.help_rounded, Tone.neutral, 'Belum diketahui'),
    };
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (divider) Divider(height: 1, indent: 66, color: hc.line),
      Semantics(
        label: '$title: $label. $detail',
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(icon, tone: tone, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.tt.titleSmall),
                const SizedBox(height: 2),
                Text(detail, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
            ),
            if (action != null) ...[const SizedBox(width: 8), action!],
          ]),
        ),
      ),
    ]);
  }
}

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../services/push.dart';
import '../services/links.dart';
import '../services/pdf_export.dart';
import '../services/reminders.dart';
import '../services/upload_queue.dart';
import '../update/update_check.dart';
import 'battery_guide.dart';
import 'export_pdf.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'lomba_files.dart';
import 'notif_check.dart';
import 'mascot.dart';
import 'personalize.dart';
import 'recap.dart';
import 'sync_sheet.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'tutorial.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kunci pengaturan tampilan: 'sistem' (bawaan), 'terang', atau 'gelap'.
const settingTheme = 'tema';

ThemeMode themeModeOf(String? value) => switch (value) {
      'terang' => ThemeMode.light,
      'gelap' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

/// Layar Akun: profil, tim, prestasi, pengaturan di HP ini, dan keluar.
/// Pengaturan dikelompokkan per topik (Law of Common Region) dan setiap
/// pilihan langsung tersimpan tanpa tombol Simpan.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key, this.onUpdate});

  /// Dipanggil saat cek pembaruan menemukan versi baru.
  final ValueChanged<AvailableUpdate>? onUpdate;

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> with WidgetsBindingObserver {
  bool? _notifAllowed;
  bool _checkingUpdate = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refreshPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Kembali dari Pengaturan HP: status izin mungkin berubah.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshPermission();
  }

  Future<void> _refreshPermission() async {
    final allowed = await notificationsAllowed();
    if (mounted) setState(() => _notifAllowed = allowed);
  }

  Future<void> _rename(String? current) async {
    final name = await askText(
      context,
      title: 'Nama tampilan',
      message: 'Nama ini dilihat anggota tim, pembimbing, dan tamu.',
      initial: current,
      capitalization: TextCapitalization.words,
    );
    if (name == null || name.trim().isEmpty || !mounted) return;
    await runAction(context, () => accountRepo.rename(name), success: 'Nama diganti');
  }

  Future<void> _setReminder(String key, String value) async {
    await accountRepo.setSetting(key, value);
    await rescheduleReminders();
  }

  Future<void> _askPermission() async {
    final granted = await requestNotificationPermission();
    if (!granted) await openNotificationSettings();
    await _refreshPermission();
    await rescheduleReminders();
  }

  Future<void> _pickHour(int current) async {
    final picked = await showOptionsSheet<int>(
      context,
      title: 'Jam pengingat',
      message: 'Pengingat dikirim pada jam ini, H-sekian dan di hari deadline.',
      options: [
        for (final h in const [6, 7, 9, 12, 16, 19, 21])
          SheetOption(h, _hourLabel(h), Icons.schedule_rounded, tone: h == current ? Tone.lime : Tone.neutral),
      ],
    );
    if (picked != null) await _setReminder(settingReminderHour, '$picked');
  }

  Future<void> _pickSummary(String? current) async {
    final picked = await showOptionsSheet<String>(
      context,
      title: 'Ringkasan pagi',
      message: 'Satu notifikasi tenang berisi tenggat hari itu, tugas yang lewat, dan tahap yang dekat. '
          'Hari tanpa apa-apa tidak dikirim.',
      options: [
        for (final h in const ['5', '6', '7', '8'])
          SheetOption(h, 'Jam ${_hourLabel(int.parse(h))}', Icons.wb_sunny_rounded,
              tone: (current ?? '6') == h ? Tone.lime : Tone.neutral),
        SheetOption('mati', 'Matikan ringkasan', Icons.notifications_off_rounded, tone: current == 'mati' ? Tone.lime : Tone.neutral),
      ],
    );
    if (picked != null) await _setReminder(settingMorningSummary, picked);
  }

  Future<void> _checkUpdate() async {
    if (githubRepo.isEmpty || appBuild == 0) {
      showMessage(context, 'Cek pembaruan hanya ada di APK dari GitHub Releases.');
      return;
    }
    setState(() => _checkingUpdate = true);
    final update = await checkForUpdate();
    if (!mounted) return;
    setState(() => _checkingUpdate = false);
    if (update == null) {
      showMessage(context, 'Sudah versi terbaru (build $appBuild).');
      return;
    }
    if (widget.onUpdate != null) {
      widget.onUpdate!(update);
    } else {
      await launchUrl(Uri.parse(update.url), mode: LaunchMode.externalApplication);
    }
  }

  /// Laporan masalah lewat WA, email, atau app lain (lewat menu bagikan HP),
  /// lengkap dengan info diagnosa. Tidak perlu akun GitHub.
  Future<void> _report() async {
    final what = await askText(
      context,
      title: 'Laporkan masalah',
      message: 'Ceritakan apa yang terjadi dan langkah sebelum masalah muncul. Info diagnosa ditambahkan otomatis.',
      hint: 'Mis. RAB tidak tersimpan setelah menekan Simpan',
      maxLines: 5,
      confirm: 'Lanjut kirim',
    );
    if (what == null || !mounted) return;
    final status = db.currentStatus;
    final pending = await pendingUploadCount();
    final text = [
      'Laporan masalah Hihu Lomba',
      what.trim(),
      '',
      '--- Info diagnosa ---',
      'Build: $appBuild',
      'Sinkron: ${status.connected ? 'tersambung' : 'tidak tersambung'}${status.anyError == null ? '' : ' (error: ${status.anyError})'}',
      'Perubahan belum terkirim: $pending',
      'Antrean unggah: ${uploadQueue.jobs.value.length}',
      if (lastUiError != null) 'Error tampilan terakhir: $lastUiError',
    ].join('\n');
    await SharePlus.instance.share(ShareParams(text: text, subject: 'Laporan masalah Hihu Lomba'));
  }

  Future<void> _portfolio() async {
    final name = await todayRepo.watchMyName().first;
    final rows = await reportRepo.portfolio();
    if (!mounted) return;
    if (rows.isEmpty) {
      showMessage(context, 'Belum ada lomba yang selesai. Tandai hasil lomba dulu di halaman lombanya.');
      return;
    }
    File? file;
    final ok = await runAction(context, () async => file = await buildPortfolioPdf(name: name ?? 'Saya', rows: rows));
    if (ok && file != null && mounted) await showPdfReady(context, file!);
  }

  Future<void> _privacy() async {
    final link = privacyLink();
    if (link == null) {
      showMessage(context, 'Halaman privasi belum tersedia di build ini');
      return;
    }
    final ok = await launchUrl(Uri.parse(link), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka halaman privasi');
  }

  Future<void> _clearOffline() async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus semua salinan offline?',
      message: 'Berkas aslinya tetap aman di server. Kamu perlu internet untuk membukanya lagi.',
      confirm: 'Hapus salinan',
    );
    if (ok && mounted) await runAction(context, offlineFiles.removeAll, success: 'Salinan offline dihapus');
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final email = supabase.auth.currentUser?.email ?? '';
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 48),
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
            Text('Profil & pengaturan', style: context.tt.displayLarge),
            const SizedBox(height: 16),

            // Profil
            Live<Rows>(
              stream: accountRepo.watchMyProfile,
              builder: (context, rows) {
                final profile = rows.isEmpty ? <String, dynamic>{'id': currentUserId} : rows.first;
                final name = profile['display_name'] as String?;
                return FlatCard(
                color: hc.anchor,
                padding: const EdgeInsets.all(18),
                child: Row(children: [
                  Pressable(
                    onTap: () => changeAvatarFlow(context, profile),
                    semanticLabel: 'Ganti foto profil',
                    child: Stack(clipBehavior: Clip.none, children: [
                      Avatar(name ?? email, userId: currentUserId, size: 64),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: Brand.lime, shape: BoxShape.circle, border: Border.all(color: hc.anchor, width: 2)),
                          child: const Icon(Icons.photo_camera_rounded, size: 14, color: Brand.ink),
                        ),
                      ),
                    ]),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(
                        name ?? 'Tanpa nama',
                        style: context.tt.titleLarge?.copyWith(color: hc.onAnchor),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(email, style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                    ]),
                  ),
                  CircleIconButton(
                    icon: Icons.edit_rounded,
                    tooltip: 'Ganti nama',
                    size: 44,
                    background: hc.onAnchor.withValues(alpha: 0.12),
                    foreground: hc.onAnchor,
                    onPressed: () => _rename(name),
                  ),
                ]),
              );
              },
            ),

            // Tim
            Live<Rows>(
              stream: teamRepo.watchMyTeams,
              builder: (context, teams) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SectionTitle('Timku', count: teams.isEmpty ? null : teams.length),
                if (teams.isEmpty)
                  Text('Belum gabung tim. Buat atau gabung dari tombol + di bawah.',
                      style: context.tt.bodyMedium?.copyWith(color: hc.ink3))
                else
                  FlatCard(
                    padding: EdgeInsets.zero,
                    child: Column(children: [
                      for (var i = 0; i < teams.length; i++)
                        _Row(
                          icon: Icons.groups_rounded,
                          tone: toneFor(teams[i]['name'] as String?),
                          leading: TeamAvatar(
                              name: teams[i]['name'] as String?, logo: teams[i]['logo_data'] as String?, size: 40, radius: 12),
                          title: teams[i]['name'] as String? ?? 'Tim',
                          subtitle: teams[i]['role'] == 'ketua' ? 'Ketua' : 'Anggota',
                          divider: i > 0,
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teams[i]['id'] as String)),
                          ),
                        ),
                    ]),
                  ),
              ]),
            ),

            // Recap tahunan
            const SizedBox(height: 18),
            FlatCard(
              color: hc.anchor,
              padding: const EdgeInsets.all(16),
              onTap: () => openYearRecap(context),
              child: Row(children: [
                const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Recap tahunan', style: context.tt.titleMedium?.copyWith(color: hc.onAnchor)),
                    Text('Lomba, hasil, tugas, dan rekan terbaik tahun ini dalam animasi.',
                        style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                  ]),
                ),
                const Icon(Icons.play_circle_fill_rounded, color: Brand.lime, size: 36),
              ]),
            ),

            // Prestasi
            Live<Rows>(
              stream: accountRepo.watchAchievements,
              builder: (context, wins) {
                if (wins.isEmpty) return const SizedBox.shrink();
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  SectionTitle('Prestasi', count: wins.length),
                  SizedBox(
                    height: 170,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: wins.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, i) {
                        final w = wins[i];
                        final juara = w['result'] == 'juara';
                        return Stamp(
                          // Peringkat disimpan sebagai angka (INTEGER), jadi jangan dibaca sebagai teks.
                          label: juara ? resultText('juara', w['result_rank']) : 'Finalis',
                          caption: w['title'] as String? ?? '',
                          icon: juara ? Icons.emoji_events_rounded : Icons.military_tech_rounded,
                          tone: juara ? Tone.lime : Tone.lavender,
                        );
                      },
                    ),
                  ),
                ]);
              },
            ),

            // Tampilan
            const SizedBox(height: 10),
            FlatCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.workspace_premium_rounded,
                tone: Tone.lime,
                title: 'Portofolio prestasi (PDF)',
                subtitle: 'Semua lomba selesai milikmu, untuk SKPI, beasiswa, atau CV',
                onTap: _portfolio,
              ),
            ),
            const SectionTitle('Tampilan'),
            Live<String?>(
              stream: () => accountRepo.watchSetting(settingTheme),
              builder: (context, theme) => Wrap(spacing: 8, runSpacing: 8, children: [
                for (final (value, label, icon) in const [
                  ('sistem', 'Ikut HP', Icons.brightness_auto_rounded),
                  ('terang', 'Terang', Icons.light_mode_rounded),
                  ('gelap', 'Gelap', Icons.dark_mode_rounded),
                ])
                  ChoicePill(
                    label: label,
                    icon: icon,
                    selected: (theme ?? 'sistem') == value,
                    onTap: () => accountRepo.setSetting(settingTheme, value == 'sistem' ? null : value),
                  ),
              ]),
            ),
            const SizedBox(height: 10),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _Row(
                  icon: Icons.face_retouching_natural_rounded,
                  tone: Tone.lime,
                  title: 'Foto profil',
                  subtitle: 'Dari galeri, karakter trio, atau foto Google',
                  onTap: () async {
                    final rows = await accountRepo.watchMyProfile().first;
                    if (context.mounted && rows.isNotEmpty) await changeAvatarFlow(context, rows.first);
                  },
                ),
                _Row(
                  icon: Icons.apps_rounded,
                  tone: Tone.blue,
                  title: 'Ikon app',
                  subtitle: 'Semi, Heksa, Koko, atau Trio di layar utama',
                  divider: true,
                  onTap: () => changeAppIconFlow(context),
                ),
              ]),
            ),

            // Pengingat
            const SectionTitle('Pengingat deadline'),
            Live<String?>(
              stream: () => accountRepo.watchSetting(settingReminders),
              builder: (context, onValue) => Live<String?>(
                stream: () => accountRepo.watchSetting(settingReminderHour),
                builder: (context, hourValue) => Live<String?>(
                  stream: () => accountRepo.watchSetting(settingReminderDays),
                  builder: (context, daysValue) {
                    final on = onValue != 'mati';
                    final hour = int.tryParse(hourValue ?? '') ?? 7;
                    final days = int.tryParse(daysValue ?? '') ?? 1;
                    return FlatCard(
                      padding: EdgeInsets.zero,
                      child: Column(children: [
                        _Row(
                          icon: on ? Icons.notifications_active_rounded : Icons.notifications_off_rounded,
                          tone: on ? Tone.lime : Tone.neutral,
                          title: on ? 'Pengingat nyala' : 'Pengingat mati',
                          subtitle: on
                              ? 'Tugasmu dan tahap lomba, H-$days dan di hari-H'
                              : 'Tidak ada pengingat dari HP ini',
                          trailing: Switch(
                            value: on,
                            onChanged: (v) => _setReminder(settingReminders, v ? 'nyala' : 'mati'),
                          ),
                        ),
                        if (on) ...[
                          _Row(
                            icon: Icons.schedule_rounded,
                            tone: Tone.blue,
                            title: 'Jam pengingat',
                            subtitle: _hourLabel(hour),
                            divider: true,
                            onTap: () => _pickHour(hour),
                          ),
                          Live<String?>(
                            stream: () => accountRepo.watchSetting(settingMorningSummary),
                            builder: (context, summary) => _Row(
                              icon: Icons.wb_sunny_rounded,
                              tone: summary == 'mati' ? Tone.neutral : Tone.lime,
                              title: 'Ringkasan pagi',
                              subtitle: summary == 'mati'
                                  ? 'Mati'
                                  : 'Jam ${_hourLabel(int.tryParse(summary ?? '') ?? 6)}, hanya di hari yang ada tenggat',
                              divider: true,
                              onTap: () => _pickSummary(summary),
                            ),
                          ),
                          _Row(
                            icon: Icons.event_repeat_rounded,
                            tone: Tone.blue,
                            title: 'Ingatkan lebih awal',
                            divider: true,
                            below: Padding(
                              padding: const EdgeInsets.only(top: 10),
                              child: Wrap(spacing: 8, runSpacing: 8, children: [
                                for (final d in const [1, 2, 3, 7])
                                  ChoicePill(
                                    label: 'H-$d',
                                    selected: days == d,
                                    onTap: () => _setReminder(settingReminderDays, '$d'),
                                  ),
                              ]),
                            ),
                          ),
                          _Row(
                            icon: Icons.battery_alert_rounded,
                            tone: Tone.coral,
                            title: 'Pengingat sering telat?',
                            subtitle: 'Panduan untuk Xiaomi, OPPO, vivo, Samsung',
                            divider: true,
                            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const BatteryGuideScreen())),
                          ),
                          if (_notifAllowed == false)
                            _Row(
                              icon: Icons.warning_amber_rounded,
                              tone: Tone.coral,
                              title: 'Notifikasi diblokir',
                              subtitle: 'Pengingat tidak akan muncul sampai diizinkan',
                              divider: true,
                              trailing: PillButton(label: 'Izinkan', kind: PillKind.primary, onPressed: _askPermission),
                            ),
                        ],
                      ]),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 8),
            FlatCard(
              padding: EdgeInsets.zero,
              child: _Row(
                icon: Icons.fact_check_rounded,
                tone: pushAvailable && !pushActive ? Tone.coral : Tone.blue,
                title: 'Cek notifikasi',
                subtitle: pushAvailable
                    ? (pushActive ? 'Izin, baterai, dan kirim tes. Kabar dari tim tersambung' : 'Kabar dari tim belum tersambung. Cek di sini')
                    : 'Izin, baterai, dan kirim notifikasi tes',
                onTap: () async {
                  await Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const NotifCheckScreen()));
                  unawaited(_refreshPermission());
                },
              ),
            ),

            // Data
            const SectionTitle('Data dan sinkron'),
            Live<int>(
              stream: offlineFiles.watchTotalBytes,
              builder: (context, bytes) => FlatCard(
                padding: EdgeInsets.zero,
                child: Column(children: [
                  _Row(
                    icon: Icons.sync_rounded,
                    tone: Tone.blue,
                    title: 'Status sinkron',
                    subtitle: 'Cek koneksi ke server dan salin info diagnosa',
                    onTap: () => showSyncSheet(context),
                  ),
                  _Row(
                    icon: Icons.download_done_rounded,
                    tone: bytes > offlineWarnBytes ? Tone.coral : Tone.lavender,
                    title: 'Berkas offline',
                    subtitle: bytes == 0
                        ? 'Belum ada berkas yang disimpan di HP'
                        : '${formatBytes(bytes)} tersimpan di HP${bytes > offlineWarnBytes ? '. Sudah besar, hapus yang tidak perlu' : ''}',
                    divider: true,
                    trailing: bytes == 0
                        ? null
                        : PillButton(label: 'Hapus', kind: PillKind.soft, onPressed: _clearOffline),
                  ),
                ]),
              ),
            ),

            // Tentang
            const SectionTitle('Tentang'),
            FlatCard(
              padding: EdgeInsets.zero,
              child: Column(children: [
                _Row(
                  icon: Icons.system_update_rounded,
                  tone: Tone.lime,
                  title: 'Cek pembaruan',
                  subtitle: appBuild == 0 ? 'Build lokal' : 'Versi terpasang: build $appBuild',
                  trailing: _checkingUpdate
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5))
                      : null,
                  onTap: _checkingUpdate ? null : _checkUpdate,
                ),
                _Row(
                  icon: Icons.bug_report_rounded,
                  tone: Tone.coral,
                  title: 'Laporkan masalah',
                  subtitle: 'Kirim lewat WA, email, atau app lain',
                  divider: true,
                  onTap: _report,
                ),
                _Row(
                  icon: Icons.swipe_rounded,
                  tone: Tone.blue,
                  title: 'Tips gestur',
                  subtitle: 'Geser tugas, tahan lama, dan tombol +',
                  divider: true,
                  onTap: () => showGestureTutorial(context),
                ),
                _Row(
                  icon: Icons.privacy_tip_rounded,
                  tone: Tone.lavender,
                  title: 'Kebijakan privasi',
                  subtitle: 'Data apa yang disimpan dan siapa yang bisa melihat',
                  divider: true,
                  onTap: _privacy,
                ),
              ]),
            ),
            const SizedBox(height: 28),
            PillButton(
              label: 'Keluar dari akun',
              icon: Icons.logout_rounded,
              kind: PillKind.danger,
              large: true,
              expand: true,
              onPressed: () => confirmSignOut(context),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => _deleteAccount(context),
                child: Text('Hapus akun', style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.coral).ink)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _hourLabel(int h) => '${h.toString().padLeft(2, '0')}.00';

/// Satu baris pengaturan: ikon, judul, keterangan, dan kontrol di kanan.
class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.tone,
    required this.title,
    this.subtitle,
    this.trailing,
    this.below,
    this.onTap,
    this.divider = false,
    this.leading,
  });

  /// Pengganti ubin ikon, mis. avatar tim.
  final Widget? leading;
  final IconData icon;
  final Tone tone;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final Widget? below;
  final VoidCallback? onTap;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final content = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        leading ?? IconTile(icon, tone: tone, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleSmall),
              if (subtitle != null)
                Text(subtitle!, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              if (below != null) below!,
            ]),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!]
        else if (onTap != null) Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Icon(Icons.chevron_right_rounded, color: hc.ink3),
        ),
      ]),
    );
    return Column(mainAxisSize: MainAxisSize.min, children: [
      if (divider) Divider(height: 1, indent: 66, color: hc.line),
      onTap == null
          ? content
          : Pressable(onTap: onTap, semanticLabel: title, child: content),
    ]);
  }
}

/// Konfirmasi keluar. Memperingatkan jika masih ada perubahan yang belum
/// terkirim, karena data di HP dihapus saat keluar.
Future<void> confirmSignOut(BuildContext context) async {
  final pending = await pendingUploadCount();
  if (!context.mounted) return;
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
  if (!ok) return;
  if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  await signOut();
}

/// Hapus akun: dua kali konfirmasi, wajib online, lalu keluar.
Future<void> _deleteAccount(BuildContext context) async {
  final first = await confirmDialog(
    context,
    title: 'Hapus akun?',
    message: 'Kamu keluar dari semua tim dan lomba. Tugas dan catatanmu tetap ada untuk tim, '
        'atas nama "Pengguna terhapus". Akun tidak bisa dipulihkan.',
    confirm: 'Lanjut',
    pose: Pose.panik,
    who: Cast.semi,
  );
  if (!first || !context.mounted) return;
  final typed = await askText(
    context,
    title: 'Ketik HAPUS untuk konfirmasi',
    hint: 'HAPUS',
    confirm: 'Hapus akun',
    capitalization: TextCapitalization.characters,
  );
  if (typed?.trim().toUpperCase() != 'HAPUS' || !context.mounted) return;
  final ok = await runAction(context, deleteMyAccount);
  if (!ok || !context.mounted) return;
  Navigator.of(context).popUntil((r) => r.isFirst);
  await signOut();
}

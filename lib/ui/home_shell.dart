import 'package:flutter/material.dart';
import 'package:powersync/powersync.dart' hide Column;
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../update/update_check.dart';
import 'share_intake.dart';
import 'teams_screen.dart';
import 'today_screen.dart';
import 'widgets.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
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

  Future<void> _logout() async {
    final pending = await pendingUploadCount();
    if (!mounted) return;
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: pending > 0
          ? '$pending perubahan belum terkirim ke server dan akan HILANG jika kamu keluar sekarang. '
              'Sambungkan internet dulu supaya terkirim.'
          : 'Data di HP ini akan dihapus. Data tim tetap aman di server.',
      confirm: pending > 0 ? 'Tetap keluar' : 'Keluar',
    );
    if (ok) await signOut();
  }

  @override
  Widget build(BuildContext context) {
    final update = _update;
    return ShareIntake(
      child: Scaffold(
      appBar: AppBar(
        title: Text(_tab == 0 ? 'Hari ini' : 'Tim'),
        actions: [
          const SyncStatusIcon(),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') _logout();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'logout', child: Text('Keluar dari akun')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (update != null)
            MaterialBanner(
              leading: const Icon(Icons.system_update),
              content: Text('Versi baru tersedia (${update.tag}).'),
              actions: [
                TextButton(onPressed: () => _openUpdate(update), child: const Text('Unduh')),
                TextButton(onPressed: () => setState(() => _update = null), child: const Text('Nanti')),
              ],
            ),
          const RejectedChangesBanner(),
          Expanded(
            child: IndexedStack(
              index: _tab,
              children: const [TodayScreen(), TeamsScreen()],
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.today_outlined), label: 'Hari ini'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Tim'),
        ],
      ),
      ),
    );
  }
}

/// Ikon kecil di app bar: online/offline dan sedang sinkron atau tidak.
class SyncStatusIcon extends StatelessWidget {
  const SyncStatusIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncStatus>(
      stream: db.statusStream,
      initialData: db.currentStatus,
      builder: (context, snapshot) {
        final status = snapshot.data;
        final IconData icon;
        final String tip;
        if (status == null || !status.connected) {
          icon = Icons.cloud_off_outlined;
          tip = 'Offline: perubahan disimpan di HP dan dikirim saat online';
        } else if (status.uploading || status.downloading) {
          icon = Icons.sync;
          tip = 'Sedang sinkron';
        } else {
          icon = Icons.cloud_done_outlined;
          tip = 'Tersinkron';
        }
        return IconButton(
          icon: Icon(icon),
          tooltip: tip,
          onPressed: () => showMessage(context, tip),
        );
      },
    );
  }
}

/// Memberi tahu jika ada perubahan yang ditolak server (mis. dikeluarkan dari
/// tim saat offline, atau card sudah diarsipkan orang lain).
class RejectedChangesBanner extends StatelessWidget {
  const RejectedChangesBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: rejectedRepo.watch,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return MaterialBanner(
          leading: const Icon(Icons.warning_amber_rounded),
          content: Text('${rows.length} perubahan ditolak server dan tidak tersimpan.'),
          actions: [
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Perubahan yang ditolak'),
                  content: SizedBox(
                    width: double.maxFinite,
                    child: ListView(
                      shrinkWrap: true,
                      children: [
                        for (final r in rows)
                          ListTile(
                            dense: true,
                            title: Text('${r['message'] ?? 'Ditolak'}'),
                            subtitle: Text('${r['table_name']} · ${r['operation']}'),
                          ),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
                  ],
                ),
              ),
              child: const Text('Lihat'),
            ),
            TextButton(onPressed: rejectedRepo.clear, child: const Text('Mengerti')),
          ],
        );
      },
    );
  }
}

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/material.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Panduan supaya pengingat tidak telat di HP yang agresif menghemat baterai.
class BatteryGuideScreen extends StatelessWidget {
  const BatteryGuideScreen({super.key});

  static const _package = 'com.hihu.hihu_lomba';

  static const _brands = [
    (
      'Xiaomi / Redmi / POCO',
      [
        'Setelan > Aplikasi > Kelola aplikasi > Hihu Lomba.',
        'Penghemat baterai: pilih "Tidak ada batasan".',
        'Aktifkan "Mulai otomatis" (Autostart).',
        'Di layar aplikasi terbaru, tahan kartu Hihu Lomba lalu ketuk ikon gembok.',
      ]
    ),
    (
      'OPPO / realme',
      [
        'Setelan > Baterai > Lainnya > Optimalkan penggunaan baterai > Hihu Lomba: jangan optimalkan.',
        'Setelan > Aplikasi > Hihu Lomba > Penggunaan baterai: izinkan aktivitas latar belakang dan mulai otomatis.',
        'Kunci app di layar aplikasi terbaru.',
      ]
    ),
    (
      'vivo / iQOO',
      [
        'Setelan > Baterai > Konsumsi daya latar belakang tinggi: izinkan Hihu Lomba.',
        'i Manager > Manajer aplikasi > Mulai otomatis: aktifkan Hihu Lomba.',
      ]
    ),
    (
      'Samsung',
      [
        'Setelan > Baterai > Batas penggunaan latar belakang: pastikan Hihu Lomba tidak ada di "Aplikasi tidur".',
        'Setelan > Aplikasi > Hihu Lomba > Baterai: pilih "Tidak dibatasi".',
      ]
    ),
    (
      'HP lain (Android bawaan)',
      [
        'Setelan > Aplikasi > Hihu Lomba > Baterai: pilih "Tidak dibatasi" atau "Tanpa pengoptimalan".',
      ]
    ),
  ];

  Future<void> _open(BuildContext context, AndroidIntent intent) async {
    try {
      await intent.launch();
    } catch (_) {
      if (context.mounted) showMessage(context, 'Setelan ini tidak tersedia di HP ini. Ikuti langkah manual di bawah.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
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
              Expanded(child: Text('Pengingat telat?', style: context.tt.displayLarge)),
              const Mascot(Pose.tidur, who: Cast.heksa, size: 76),
            ]),
            const SizedBox(height: 6),
            Text(
              'Beberapa merek HP "menidurkan" app supaya baterai awet, sehingga pengingat datang terlambat. '
              'Izinkan Hihu Lomba berjalan di latar belakang.',
              style: context.tt.bodyLarge?.copyWith(color: hc.ink3),
            ),
            const SizedBox(height: 16),
            Wrap(spacing: 8, runSpacing: 8, children: [
              PillButton(
                label: 'Buka setelan app',
                icon: Icons.settings_rounded,
                kind: PillKind.accent,
                onPressed: () => _open(
                  context,
                  AndroidIntent(action: 'android.settings.APPLICATION_DETAILS_SETTINGS', data: 'package:$_package'),
                ),
              ),
              PillButton(
                label: 'Optimasi baterai',
                icon: Icons.battery_saver_rounded,
                kind: PillKind.soft,
                onPressed: () => _open(context, AndroidIntent(action: 'android.settings.IGNORE_BATTERY_OPTIMIZATION_SETTINGS')),
              ),
            ]),
            const SectionTitle('Langkah per merek'),
            for (final (brand, steps) in _brands)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FlatCard(
                  padding: EdgeInsets.zero,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      title: Text(brand, style: context.tt.titleSmall),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                      expandedCrossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Text('${i + 1}. ${steps[i]}', style: context.tt.bodyMedium),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 8),
            Text('Nama menu bisa sedikit berbeda tergantung versi sistemnya.', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
          ],
        ),
      ),
    );
  }
}

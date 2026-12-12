import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

const settingGestureTutorial = 'tutorial_gestur';

const _cards = <(IconData, String, String, Cast, Pose)>[
  (
    Icons.swipe_rounded,
    'Geser tugas',
    'Geser ke kanan untuk selesai, ke kiri untuk menunda ke besok. Bisa dibatalkan.',
    Cast.semi,
    Pose.halo,
  ),
  (
    Icons.checklist_rounded,
    'Pilih banyak sekaligus',
    'Tahan lama lomba, tugas, berkas, atau catatan untuk memilih beberapa, lalu jalankan aksinya sekaligus. '
        'Bisa juga lewat tombol centang di kanan atas.',
    Cast.koko,
    Pose.mikir,
  ),
  (
    Icons.add_circle_rounded,
    'Tombol +',
    'Tugas baru, unggah berkas, catatan, to-do dengan AI, lomba baru, dan tim ada di satu panel.',
    Cast.heksa,
    Pose.senang,
  ),
];

/// Tiga kartu singkat tentang gestur, sekali saja setelah pertama masuk.
/// Bisa dibuka lagi dari Profil & pengaturan.
Future<void> showGestureTutorialOnce(BuildContext context) async {
  final seen = await accountRepo.getSetting(settingGestureTutorial);
  if (seen != null || !context.mounted) return;
  await showGestureTutorial(context);
}

Future<void> showGestureTutorial(BuildContext context) async {
  await showHihuSheet<void>(context, builder: (_) => const _Tutorial());
  await accountRepo.setSetting(settingGestureTutorial, 'selesai');
}

class _Tutorial extends StatefulWidget {
  const _Tutorial();

  @override
  State<_Tutorial> createState() => _TutorialState();
}

class _TutorialState extends State<_Tutorial> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final last = _index == _cards.length - 1;
    return SheetBody(
      title: 'Tiga hal yang mempercepat',
      children: [
        SizedBox(
          height: 250,
          child: PageView(
            controller: _pages,
            onPageChanged: (i) => setState(() => _index = i),
            children: [
              for (final (icon, title, text, who, pose) in _cards)
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Mascot(pose, who: who, size: 110),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(icon, color: hc.tone(Tone.blue).strong),
                    const SizedBox(width: 8),
                    Text(title, style: context.tt.titleMedium),
                  ]),
                  const SizedBox(height: 8),
                  Text(text, textAlign: TextAlign.center, style: context.tt.bodyMedium?.copyWith(color: hc.ink2)),
                ]),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < _cards.length; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == _index ? 18 : 7,
              height: 7,
              decoration: BoxDecoration(
                color: i == _index ? hc.ink : hc.line,
                borderRadius: BorderRadius.circular(99),
              ),
            ),
        ]),
      ],
      actions: [
        PillButton(
          label: last ? 'Mengerti' : 'Lanjut',
          large: true,
          expand: true,
          onPressed: () {
            if (last) {
              Navigator.pop(context);
            } else {
              _pages.nextPage(duration: const Duration(milliseconds: 260), curve: Curves.easeOutCubic);
            }
          },
        ),
      ],
    );
  }
}

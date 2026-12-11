import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';

/// Perkenalan trio: tiga layar singkat sebelum masuk pertama kali. Disimpan
/// sebagai berkas kecil (bukan di database) supaya tidak muncul lagi setelah logout.
Future<File> _flag() async => File(p.join((await getApplicationSupportDirectory()).path, 'perkenalan_selesai'));

Future<bool> introSeen() async {
  try {
    return (await _flag()).existsSync();
  } catch (_) {
    return true;
  }
}

Future<void> markIntroSeen() async {
  try {
    await (await _flag()).writeAsString('1');
  } catch (_) {}
}

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> {
  final _pages = PageController();
  int _page = 0;

  static const _slides = [
    (
      Cast.heksa,
      Pose.halo,
      Tone.lime,
      'Halo, aku Heksa',
      'Aku menjaga halaman Hari ini: tugasmu, deadline terdekat, dan apa yang baru di tim.',
    ),
    (
      Cast.koko,
      Pose.senang,
      Tone.coral,
      'Aku Koko, si kartu lomba',
      'Setiap lomba punya halaman sendiri: tahapan, tugas, berkas, catatan, dan keputusan. Tidak tenggelam di grup chat.',
    ),
    (
      Cast.semi,
      Pose.juara,
      Tone.blue,
      'Dan aku Semi',
      'Aku urusan tim: ajak anggota lewat link, bagi tugas, lalu rayakan hasilnya lewat recap.',
    ),
  ];

  Future<void> _finish() async {
    await markIntroSeen();
    widget.onDone();
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final last = _page == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(onPressed: _finish, child: const Text('Lewati')),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) {
                final (who, pose, tone, title, body) = _slides[i];
                return AnimatedBuilder(
                  animation: _pages,
                  builder: (context, child) {
                    final offset = _pages.hasClients && _pages.position.haveDimensions ? (_pages.page ?? 0.0) - i : 0.0;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Transform.translate(
                          offset: Offset(offset * -120, 0),
                          child: Container(
                            width: 250,
                            height: 250,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: hc.tone(tone).soft, shape: BoxShape.circle),
                            child: Mascot(pose, who: who, size: 190),
                          ),
                        ),
                        const SizedBox(height: 34),
                        Opacity(
                          opacity: (1 - offset.abs()).clamp(0.0, 1.0),
                          child: Column(children: [
                            Text(title, textAlign: TextAlign.center, style: context.tt.displayMedium),
                            const SizedBox(height: 12),
                            Text(body, textAlign: TextAlign.center, style: context.tt.bodyLarge?.copyWith(color: hc.ink2)),
                          ]),
                        ),
                      ]),
                    );
                  },
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < _slides.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: i == _page ? 26 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(color: i == _page ? hc.ink : hc.line, borderRadius: BorderRadius.circular(4)),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 20, hPage, 16),
            child: PillButton(
              label: last ? 'Mulai' : 'Lanjut',
              icon: Icons.arrow_forward_rounded,
              kind: PillKind.accent,
              large: true,
              expand: true,
              onPressed: last
                  ? _finish
                  : () => _pages.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic),
            ),
          ),
        ]),
      ),
    );
  }
}

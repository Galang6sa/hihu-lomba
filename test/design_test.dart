import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/ui/kit.dart';
import 'package:hihu_lomba/ui/mascot.dart';
import 'package:hihu_lomba/ui/parts.dart';
import 'package:hihu_lomba/ui/theme.dart';

/// Memastikan semua komponen design system bisa dirender di tema terang dan
/// gelap tanpa error layout (dijalankan oleh workflow Build Android).
Widget _app(Widget child, Brightness brightness) => MaterialApp(
      theme: buildTheme(brightness),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

final _card = <String, dynamic>{
  'id': 'c1',
  'team_id': 't1',
  'title': 'LKTI OLIVIA 2027 dengan judul yang cukup panjang untuk dua baris',
  'kind': 'karya_tulis',
  'status': 'berjalan',
  'team_name': 'Tim Riset',
  'my_role': 'anggota',
  'task_done': 3,
  'task_total': 8,
  'next_stage': 'Pengumpulan full paper',
  'next_due': DateTime.now().add(const Duration(days: 2)).toUtc().toIso8601String(),
  'archived_at': null,
};

void main() {
  for (final brightness in Brightness.values) {
    testWidgets('komponen dasar tampil tanpa error ($brightness)', (tester) async {
      await tester.pumpWidget(_app(
        Column(children: [
          for (final who in Cast.values)
            for (final pose in Pose.values) Mascot(pose, who: who, size: 80, animate: false),
          const MascotGroup([(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)],
              size: 120, animate: false),
          const MascotGroup([(Cast.semi, Pose.senang), (Cast.koko, Pose.senang)], size: 120, animate: false),
          const PillButton(label: 'Simpan', onPressed: null),
          PillButton(label: 'Buat card', onPressed: () {}, kind: PillKind.accent, expand: true, icon: Icons.add_rounded),
          Row(children: [PillButton(label: 'Dalam baris', onPressed: () {}, kind: PillKind.soft)]),
          const Tag('Lewat tenggat', tone: Tone.coral, icon: Icons.warning_rounded),
          ChoicePill(label: 'Aktif', selected: true, count: 3, onTap: () {}),
          PillRow(children: [for (var i = 0; i < 6; i++) ChoicePill(label: 'Filter $i', selected: i == 0, onTap: () {})]),
          const ProgressSegments(done: 3, total: 8),
          const ProgressSegments(done: 3, total: 20),
          const Avatar('Raka Pratama'),
          Row(children: [
            for (final who in Cast.values) Avatar('X', size: 48, look: AvatarLook(cast: who, tone: Tone.blue)),
            const AvatarCharacter(cast: Cast.koko, tone: Tone.lime, size: 64),
          ]),
          const AvatarStack(['Raka', 'Sinta', 'Dewi', 'Bima', 'Ayu']),
          const Stamp(label: 'Juara 1', caption: 'OLIVIA 2027', icon: Icons.emoji_events_rounded),
          CheckCircle(checked: true, onChanged: (_) {}),
          TaskRow(title: 'Abstrak', done: false, onToggle: (_) {}, meta: const [Tag('besok')]),
          TaskRow(title: 'Surat orisinalitas', done: false, needsAttachment: true, onAttach: () {}),
          const EmptyState(pose: Pose.mikir, title: 'Kosong', message: 'Belum ada', animateMascot: false),
          const EmptyState(compact: true, pose: Pose.tidur, title: 'Kosong', message: 'Belum ada', animateMascot: false),
          TwoColumnGrid(children: [
            FolderCard(color: Brand.lime, child: const Text('Map satu')),
            FolderCard(color: Brand.blue, child: const Text('Map dua\ndengan dua baris')),
            FolderCard(color: Brand.lavender, child: const Text('Map tiga')),
          ]),
          CompetitionCard(card: _card, onTap: () {}),
          CompetitionCard(card: {..._card, 'status': 'selesai', 'result': 'juara', 'result_rank': 1}, onTap: () {}),
        ]),
        brightness,
      ));
      await tester.pump(const Duration(milliseconds: 500));
      expect(tester.takeException(), isNull);
    });
  }

  test('pembulatan teks progres', () {
    expect(progressLine(0, 0), 'Belum ada tugas');
    expect(progressLine(6, 8), 'Tinggal 2 lagi dari 8');
    expect(progressLine(8, 8), 'Semua 8 tugas beres');
  });

  test('kode foto profil', () {
    expect(AvatarBook.parse(preset: 'semi:lime')?.cast, Cast.semi);
    expect(AvatarBook.parse(preset: 'koko:biru')?.tone, Tone.lime);
    expect(AvatarBook.parse(preset: 'inisial:nama'), isNull);
    expect(AvatarBook.parse(googleUrl: 'https://contoh.id/a.jpg')?.googleUrl, 'https://contoh.id/a.jpg');
    expect(AvatarBook.parse(preset: 'inisial:nama', googleUrl: 'https://contoh.id/a.jpg'), isNull);
  });

  test('inisial nama', () {
    expect(initials('raka pratama'), 'RP');
    expect(initials(null), '?');
  });
}

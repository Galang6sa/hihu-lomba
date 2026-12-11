import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'steppers.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'widgets.dart';

/// Alur yang bisa dimulai dari beberapa layar (tombol +, layar kosong, dll.).

Future<void> openCard(BuildContext context, String cardId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId)));

Future<void> openTeam(BuildContext context, String teamId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));

/// Tombol + di nav: hanya tiga pilihan (Hick's Law).
Future<void> showAddMenu(BuildContext context) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: 'Tambah',
    options: const [
      SheetOption('card', 'Lomba baru', Icons.emoji_events_rounded,
          subtitle: 'Tahap, tugas, dan persyaratan dibuat dari template', tone: Tone.lime),
      SheetOption('team', 'Buat tim', Icons.group_add_rounded, subtitle: 'Kamu jadi ketuanya', tone: Tone.blue),
      SheetOption('join', 'Gabung tim atau lomba', Icons.key_rounded,
          subtitle: 'Pakai kode tim atau token undangan', tone: Tone.lavender),
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'card':
      await startNewCard(context);
    case 'team':
      await createTeamFlow(context);
    case 'join':
      await joinFlow(context);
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
Future<void> startNewCard(BuildContext context, {String? teamId}) async {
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
    MaterialPageRoute<void>(builder: (_) => NewLombaStepper(teams: teams, teamId: teamId)),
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

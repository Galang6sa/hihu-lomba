import 'package:flutter/material.dart';

import '../data/repositories.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'task_sheet.dart';
import 'todo_ai.dart';
import 'visuals.dart';
import 'steppers.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'widgets.dart';

/// Alur yang bisa dimulai dari beberapa layar (tombol +, layar kosong, dll.).

/// Buka halaman lomba, opsional langsung ke tab tertentu. Lomba yang dibuka
/// diingat supaya muncul paling atas saat memilih lomba dari panel +.
Future<void> openCard(BuildContext context, String cardId, {int tab = cardTabSummary, String? focusTaskId}) {
  accountRepo.setSetting(_settingLastLomba, cardId);
  return Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: cardId, initialTab: tab, focusTaskId: focusTaskId)),
  );
}

Future<void> openTeam(BuildContext context, String teamId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));

/// Aksi dari panel tombol + (lihat action_panel.dart).
Future<void> runPanelAction(BuildContext context, String action) async {
  switch (action) {
    case 'tugas':
      final card = await pickLomba(context, title: 'Tugas baru untuk lomba mana?');
      if (card != null && context.mounted) {
        await openNewTaskSheet(context, cardId: card['id'] as String, teamId: card['team_id'] as String);
      }
    case 'unggah':
      final card = await pickLomba(context, title: 'Unggah ke lomba mana?');
      if (card != null && context.mounted) {
        await uploadChoiceFlow(context, cardId: card['id'] as String, teamId: card['team_id'] as String);
      }
    case 'catatan':
      final card = await pickLomba(context, title: 'Catatan untuk lomba mana?');
      if (card != null && context.mounted) await openCard(context, card['id'] as String, tab: cardTabNotes);
    case 'todo_ai':
      final card = await pickLomba(context, title: 'Susun to-do untuk lomba mana?');
      if (card != null && context.mounted) await openTodoAi(context, card['id'] as String);
    case 'lomba':
      await startNewCard(context);
    case 'guidebook':
      await startNewCard(context, withImport: true);
    case 'tim':
      await createTeamFlow(context);
    case 'gabung':
      await joinFlow(context);
  }
}

const _settingLastLomba = 'lomba_terakhir';

/// Pilih lomba tujuan. Satu lomba: langsung dipakai. Lomba yang terakhir
/// dibuka ditaruh paling atas.
Future<Map<String, dynamic>?> pickLomba(BuildContext context, {required String title}) async {
  final cards = await shareTargetRepo.watchWritableCards().first;
  final last = await accountRepo.getSetting(_settingLastLomba);
  if (!context.mounted) return null;
  if (cards.isEmpty) {
    showMessage(context, 'Belum ada lomba. Buat dulu lewat tombol + lalu Lomba.');
    return null;
  }
  if (cards.length == 1) return cards.first;
  final sorted = [...cards]..sort((a, b) => (b['id'] == last ? 1 : 0) - (a['id'] == last ? 1 : 0));
  final id = await showOptionsSheet<String>(
    context,
    title: title,
    options: [
      for (final c in sorted)
        SheetOption(
          c['id'] as String,
          c['title'] as String? ?? 'Lomba',
          kindVisual(c['kind'] as String?).icon,
          subtitle: c['id'] == last ? 'Terakhir dibuka · ${c['team_name'] ?? 'Tim'}' : c['team_name'] as String?,
          tone: kindVisual(c['kind'] as String?).tone,
        ),
    ],
  );
  if (id == null) return null;
  for (final c in cards) {
    if (c['id'] == id) return c;
  }
  return null;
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

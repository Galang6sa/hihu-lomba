import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/templates.dart';
import 'card_screen.dart';
import 'kit.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'visuals.dart';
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

Future<void> createTeamFlow(BuildContext context) async {
  final name = await askText(
    context,
    title: 'Buat tim',
    message: 'Nama tim yang dikenal anggota, mis. "Tim Riset Kampus". Kode untuk mengundang dibuat otomatis.',
    hint: 'Nama tim',
    confirm: 'Buat tim',
    capitalization: TextCapitalization.words,
  );
  if (name == null || !context.mounted) return;
  String? teamId;
  final ok = await runAction(context, () async => teamId = await teamRepo.createTeam(name));
  if (ok && teamId != null && context.mounted) await openTeam(context, teamId!);
}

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

/// Mulai card baru. Tanpa [teamId]: pilih tim dulu (langsung jika hanya satu).
Future<void> startNewCard(BuildContext context, {String? teamId}) async {
  var target = teamId;
  if (target == null) {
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
    if (teams.length == 1) {
      target = teams.first['id'] as String;
    } else {
      target = await showOptionsSheet<String>(
        context,
        title: 'Untuk tim mana?',
        options: [
          for (final t in teams)
            SheetOption(t['id'] as String, t['name'] as String? ?? 'Tim', Icons.groups_rounded,
                tone: toneFor(t['name'] as String?)),
        ],
      );
    }
  }
  if (target == null || !context.mounted) return;
  final cardId = await showHihuSheet<String>(context, builder: (_) => NewCardSheet(teamId: target!));
  if (cardId != null && context.mounted) await openCard(context, cardId);
}

/// Sheet card baru: nama + jenis. Template mengisi sisanya (Tesler's Law), dan
/// isinya ditampilkan sebelum dibuat supaya tidak ada kejutan.
class NewCardSheet extends StatefulWidget {
  const NewCardSheet({super.key, required this.teamId});

  final String teamId;

  @override
  State<NewCardSheet> createState() => _NewCardSheetState();
}

class _NewCardSheetState extends State<NewCardSheet> {
  final _title = TextEditingController();
  String _kind = 'karya_tulis';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    setState(() => _busy = true);
    String? id;
    final ok = await runAction(context, () async {
      id = await cardRepo.createCard(teamId: widget.teamId, title: title, kind: _kind);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, id);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final template = templateFor(_kind);
    final requirements = template.tasks.where((t) => t.category == adminCategory).length;
    return SheetBody(
      title: 'Lomba baru',
      children: [
        TextField(
          controller: _title,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: 'Nama lomba, mis. LKTI OLIVIA 2027'),
          onSubmitted: (_) => _create(),
        ),
        const SizedBox(height: 18),
        Text('Jenis lomba', style: context.tt.titleSmall),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final e in cardKindLabels.entries)
              _KindChoice(
                label: e.value,
                visual: kindVisual(e.key),
                selected: _kind == e.key,
                onTap: () => setState(() => _kind = e.key),
              ),
          ],
        ),
        const SizedBox(height: 18),
        FlatCard(
          color: hc.tone(Tone.lime).soft,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              'Otomatis dibuat: ${template.stages.length} tahap, ${template.tasks.length} tugas, '
              '$requirements persyaratan',
              style: context.tt.titleSmall,
            ),
            const SizedBox(height: 10),
            Wrap(spacing: 6, runSpacing: 6, children: [
              for (final s in template.stages) Tag(s, tone: Tone.lime, strong: true),
            ]),
            const SizedBox(height: 8),
            Text('Tahap dan tugas bisa ditambah dan diatur nanti.', style: context.tt.bodySmall),
          ]),
        ),
      ],
      actions: [
        PillButton(
          label: 'Buat lomba',
          icon: Icons.add_rounded,
          kind: PillKind.accent,
          large: true,
          expand: true,
          busy: _busy,
          onPressed: _title.text.trim().isEmpty ? null : _create,
        ),
      ],
    );
  }
}

class _KindChoice extends StatelessWidget {
  const _KindChoice({required this.label, required this.visual, required this.selected, required this.onTap});

  final String label;
  final Visual visual;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 150,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 36, strong: selected),
          const SizedBox(width: 10),
          Expanded(child: Text(label, style: context.tt.titleSmall, maxLines: 2)),
        ]),
      ),
    );
  }
}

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

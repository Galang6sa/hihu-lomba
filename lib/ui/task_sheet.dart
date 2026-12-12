import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/schedule.dart';
import '../domain/stages.dart';
import '../domain/templates.dart';
import 'card_screen.dart' show pickDeadline;
import 'kit.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Sheet tugas baru, bisa dibuka dari halaman lomba maupun panel tombol +.
/// Kategori, anggota, dan tahap diambil sendiri dari data lokal.
Future<void> openNewTaskSheet(
  BuildContext context, {
  required String cardId,
  required String teamId,
  String? categoryId,
  String? stageId,
}) async {
  final categories = await taskRepo.watchCategories(cardId).first;
  final members = await taskRepo.watchAssignable(cardId, teamId).first;
  final stages = await taskRepo.watchStages(cardId).first;
  final card = await cardRepo.watchCard(cardId).first;
  if (!context.mounted) return;
  await showHihuSheet<void>(
    context,
    builder: (_) => NewTaskSheet(
      cardId: cardId,
      teamId: teamId,
      categories: categories,
      members: members,
      stages: stages,
      categoryId: categoryId,
      stageId: stageId ?? pickCurrentStage(stages, manualId: card?['current_stage_id'] as String?).id,
    ),
  );
}

/// Geser kiri pada tugas: tunda ke besok (atau +1 hari). Kalau tenggat baru
/// melewati deadline tahapnya, tanya dulu supaya tidak terlewat diam-diam.
Future<void> postponeTaskFlow(BuildContext context, Map<String, dynamic> task) async {
  final id = task['id'] as String;
  final old = parseTime(task['due_at']);
  final next = postponeDue(old);
  final stageDue = parseTime(task['stage_due']);
  if (stageDue != null && next.isAfter(stageDue)) {
    final go = await confirmDialog(
      context,
      title: 'Lewat deadline tahap?',
      message: 'Tenggat baru ${formatDate(next)} melewati deadline ${task['stage_title'] ?? 'tahap'} '
          '(${formatDate(stageDue, withTime: true)}).',
      confirm: 'Tetap tunda',
      danger: true,
    );
    if (!go || !context.mounted) return;
  }
  final ok = await runAction(context, () => taskRepo.setDue(id, next));
  if (ok && context.mounted) {
    showMessage(context, 'Ditunda ke ${formatDate(next, withTime: next.hour != 23)}',
        actionLabel: 'Batal', onAction: () => taskRepo.setDue(id, old));
  }
}

/// Tambah tugas dengan isian bawaan yang masuk akal (Tesler's Law): kategori
/// dari tempat tombol ditekan, penanggung jawab = aku, tenggat = H-1 tahap
/// (Parkinson's Law: pekerjaan punya batas waktu sejak awal).
class NewTaskSheet extends StatefulWidget {
  const NewTaskSheet({
    required this.cardId,
    required this.teamId,
    required this.categories,
    required this.members,
    required this.stages,
    this.categoryId,
    this.stageId,
  });

  final String cardId;
  final String teamId;
  final Rows categories;
  final Rows members;
  final Rows stages;
  final String? categoryId;

  /// Tahap tugas baru. Null = tahap aktif lomba.
  final String? stageId;

  @override
  State<NewTaskSheet> createState() => _NewTaskSheetState();
}

enum _DueChoice { none, today, tomorrow, threeDays, beforeStage, custom }

class _NewTaskSheetState extends State<NewTaskSheet> {
  final _title = TextEditingController();
  final _focus = FocusNode();
  String? _categoryId;
  String? _assigneeId;
  _DueChoice _due = _DueChoice.none;
  DateTime? _custom;
  DateTime? _stageDue;
  String? _stageId;
  int _added = 0;

  @override
  void initState() {
    super.initState();
    final cats = widget.categories;
    if (widget.categoryId != null) {
      _categoryId = widget.categoryId;
    } else if (cats.isNotEmpty) {
      // Bawaan: kategori kedua (setelah Administrasi, yang berisi persyaratan).
      _categoryId = (cats.length > 1 && cats.first['name'] == adminCategory ? cats[1] : cats.first)['id'] as String;
    }
    if (widget.members.any((m) => m['user_id'] == currentUserId)) _assigneeId = currentUserId;

    _stageId = widget.stageId ?? pickCurrentStage(widget.stages).id;
    _applyStage(initial: true);
    _title.addListener(() => setState(() {}));
  }

  /// Tenggat bawaan ikut tahap yang dipilih: H-1 deadline tahap.
  void _applyStage({bool initial = false}) {
    DateTime? stageDue;
    for (final s in widget.stages) {
      if (s['id'] == _stageId) stageDue = parseTime(s['due_at']);
    }
    if (stageDue != null && stageDue.difference(DateTime.now()).inHours > 36) {
      _stageDue = stageDue.subtract(const Duration(days: 1));
      if (initial || _due == _DueChoice.beforeStage || _due == _DueChoice.none) _due = _DueChoice.beforeStage;
    } else {
      _stageDue = null;
      if (_due == _DueChoice.beforeStage) _due = _DueChoice.none;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _focus.dispose();
    super.dispose();
  }

  DateTime? get _dueAt {
    final now = DateTime.now();
    DateTime endOf(DateTime d) => DateTime(d.year, d.month, d.day, 23, 59);
    return switch (_due) {
      _DueChoice.none => null,
      _DueChoice.today => endOf(now),
      _DueChoice.tomorrow => endOf(now.add(const Duration(days: 1))),
      _DueChoice.threeDays => endOf(now.add(const Duration(days: 3))),
      _DueChoice.beforeStage => _stageDue,
      _DueChoice.custom => _custom,
    };
  }

  Future<void> _save({required bool again}) async {
    final title = _title.text.trim();
    if (title.isEmpty) return;
    final ok = await runAction(
      context,
      () => taskRepo.addTask(
        cardId: widget.cardId,
        teamId: widget.teamId,
        title: title,
        categoryId: _categoryId,
        stageId: _stageId,
        assigneeId: _assigneeId,
        dueAt: _dueAt,
      ),
    );
    if (!ok || !mounted) return;
    if (again) {
      // Tetap di sheet untuk tugas berikutnya; pilihan lain dipertahankan (Flow).
      setState(() => _added++);
      _title.clear();
      _focus.requestFocus();
    } else {
      Navigator.pop(context);
    }
  }

  Future<void> _pickCustom() async {
    final picked = await pickDeadline(context, help: 'Tenggat tugas', initial: _custom);
    if (picked != null && mounted) {
      setState(() {
        _custom = picked;
        _due = _DueChoice.custom;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasTitle = _title.text.trim().isNotEmpty;
    Widget label(String text) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 8),
          child: Text(text, style: context.tt.titleSmall),
        );
    return SheetBody(
      title: 'Tugas baru',
      message: _added == 0 ? null : '$_added tugas ditambahkan. Lanjut yang berikutnya?',
      children: [
        TextField(
          controller: _title,
          focusNode: _focus,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.done,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, hint: 'Apa yang harus dikerjakan?'),
          onSubmitted: (_) => _save(again: true),
        ),
        if (widget.categories.isNotEmpty) ...[
          label('Kategori'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final c in widget.categories)
              ChoicePill(
                label: c['name'] as String? ?? '',
                selected: _categoryId == c['id'],
                onTap: () => setState(() => _categoryId = c['id'] as String),
              ),
          ]),
        ],
        if (widget.stages.isNotEmpty) ...[
          label('Tahap'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in orderStages(widget.stages))
              ChoicePill(
                label: s['title'] as String? ?? 'Tahap',
                selected: _stageId == s['id'],
                onTap: () => setState(() {
                  _stageId = s['id'] as String;
                  _applyStage();
                }),
              ),
            ChoicePill(label: 'Umum', selected: _stageId == null, onTap: () => setState(() {
              _stageId = null;
              _applyStage();
            })),
          ]),
        ],
        label('Penanggung jawab'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final m in widget.members)
            ChoicePill(
              label: m['user_id'] == currentUserId ? 'Aku' : personLabel(m),
              count: asInt(m['open_tasks']),
              selected: _assigneeId == m['user_id'],
              onTap: () => setState(() => _assigneeId = m['user_id'] as String),
            ),
          ChoicePill(label: 'Belum ada', selected: _assigneeId == null, onTap: () => setState(() => _assigneeId = null)),
        ]),
        label('Tenggat'),
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (_stageDue != null)
            ChoicePill(
              label: 'H-1 tahap (${formatDate(_stageDue)})',
              selected: _due == _DueChoice.beforeStage,
              onTap: () => setState(() => _due = _DueChoice.beforeStage),
            ),
          ChoicePill(label: 'Hari ini', selected: _due == _DueChoice.today, onTap: () => setState(() => _due = _DueChoice.today)),
          ChoicePill(label: 'Besok', selected: _due == _DueChoice.tomorrow, onTap: () => setState(() => _due = _DueChoice.tomorrow)),
          ChoicePill(label: '3 hari', selected: _due == _DueChoice.threeDays, onTap: () => setState(() => _due = _DueChoice.threeDays)),
          ChoicePill(
            label: _due == _DueChoice.custom && _custom != null ? formatDate(_custom) : 'Pilih tanggal',
            icon: Icons.event_rounded,
            selected: _due == _DueChoice.custom,
            onTap: _pickCustom,
          ),
          ChoicePill(label: 'Tanpa tenggat', selected: _due == _DueChoice.none, onTap: () => setState(() => _due = _DueChoice.none)),
        ]),
      ],
      actions: [
        PillButton(
          label: 'Simpan',
          large: true,
          expand: true,
          onPressed: hasTitle ? () => _save(again: false) : null,
        ),
        PillButton(
          label: 'Simpan & tambah lagi',
          kind: PillKind.soft,
          large: true,
          expand: true,
          onPressed: hasTitle ? () => _save(again: true) : null,
        ),
      ],
    );
  }
}

/// Beban kerja untuk pemilih penanggung jawab: "3 tugas aktif".
String loadLabel(Map<String, dynamic> person) {
  final n = asInt(person['open_tasks']);
  return n == 0 ? 'Belum pegang tugas aktif' : '$n tugas aktif';
}

String personLabel(Map<String, dynamic> person) {
  final name = person['display_name'] as String? ?? 'Pengguna';
  return person['kind'] == 'tamu' ? '$name (tamu)' : name;
}

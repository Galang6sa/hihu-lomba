# Perbaikan analisis: import yang kurang (task_sheet, jadwal)

Dibuat dari commit 543064d sampai 274b0ea. Upload file ini ke akar repo; workflow
"Terapkan update.md" menerapkannya, menggambar ulang maskot, lalu menjalankan build.

### `lib/ui/task_sheet.dart`
```dart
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
```

### `lib/ui/timeline_screen.dart`
```dart
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart' show SemanticsProperties;
import 'package:path/path.dart' as pth;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import 'calendar_picker.dart';
import 'card_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Jadwal: Gantt (batang per hari; tahap = berlian, atau batang jika punya
/// periode) dan kalender bulan dengan batang lintas tanggal.
/// [cardId] null = gabungan semua lomba aktif (tahapnya) dan tugasku.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key, this.cardId, this.title});

  final String? cardId;
  final String? title;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  bool _calendar = false;

  /// Dua lapisan dalam satu kalender: jadwal resmi lomba (tahap) dan rencana
  /// tim (tugas). Lapisan yang tidak dicentang tampil samar, bukan hilang,
  /// supaya rencana tim tetap bisa dicek terhadap deadline resmi.
  static const _settingLayers = 'lapisan_jadwal';

  String _layers = 'keduanya';

  @override
  void initState() {
    super.initState();
    accountRepo.getSetting(_settingLayers).then((v) {
      if (v != null && mounted) setState(() => _layers = v);
    });
  }

  bool get _showLomba => _layers != 'tim';
  bool get _showTeam => _layers != 'lomba';

  void _toggle({required bool lomba}) {
    var showLomba = _showLomba, showTeam = _showTeam;
    if (lomba) {
      showLomba = !showLomba;
    } else {
      showTeam = !showTeam;
    }
    // Minimal satu lapisan menyala.
    if (!showLomba && !showTeam) {
      showLomba = !lomba;
      showTeam = lomba;
    }
    final next = showLomba && showTeam ? 'keduanya' : (showLomba ? 'lomba' : 'tim');
    setState(() => _layers = next);
    accountRepo.setSetting(_settingLayers, next);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: () => timelineRepo.watch(cardId: widget.cardId),
          builder: (context, rows) {
            final items = rows.map(_Item.from).whereType<_Item>().toList();
            for (final i in items) {
              i.ghost = i.stage ? !_showLomba : !_showTeam;
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
                child: Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const Spacer(),
                  CircleIconButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Bagikan jadwal sebagai gambar',
                    onPressed: () => _shareSchedule(context, items: items, showLomba: widget.cardId == null, title: widget.title ?? 'Jadwal'),
                  ),
                  const SizedBox(width: 8),
                  CircleIconButton(
                    icon: Icons.event_available_rounded,
                    tooltip: 'Tambah ke kalender HP',
                    onPressed: () => addToPhoneCalendarFlow(context, cardId: widget.cardId),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      _Segment(label: 'Gantt', icon: Icons.view_timeline_rounded, selected: !_calendar, onTap: () => setState(() => _calendar = false)),
                      _Segment(label: 'Kalender', icon: Icons.calendar_month_rounded, selected: _calendar, onTap: () => setState(() => _calendar = true)),
                    ]),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 4),
                child: Text(widget.title ?? 'Jadwal', style: context.tt.displayLarge, maxLines: 2, overflow: TextOverflow.ellipsis),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 8),
                child: Text(
                  widget.cardId == null
                      ? 'Jadwal resmi lomba dan rencana tim dalam satu kalender. Ketuk untuk membuka lombanya.'
                      : 'Jadwal resmi lomba dan rencana tim dalam satu kalender. Ketuk untuk mengatur tanggal.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
                ),
              ),
              PillRow(children: [
                _LayerChip(
                  label: 'Timeline lomba',
                  color: hc.tone(Tone.blue).strong,
                  on: _showLomba,
                  onTap: () => _toggle(lomba: true),
                ),
                _LayerChip(
                  label: widget.cardId == null ? 'Timeline tim (tugasku)' : 'Timeline tim',
                  color: hc.tone(Tone.lime).strong,
                  on: _showTeam,
                  onTap: () => _toggle(lomba: false),
                ),
              ]),
              const SizedBox(height: 10),
              Expanded(
                child: items.isEmpty
                    ? ListView(padding: const EdgeInsets.symmetric(horizontal: hPage), children: const [
                        EmptyState(
                          pose: Pose.mikir,
                          who: Cast.heksa,
                          title: 'Belum ada tanggal',
                          message: 'Atur deadline tahap dan tenggat tugas, nanti semuanya tersusun di sini.',
                        ),
                      ])
                    : _calendar
                        ? _MonthCalendar(items: items, showLomba: widget.cardId == null)
                        : _Gantt(items: items, showLomba: widget.cardId == null),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Centang satu lapisan kalender. Yang tidak dicentang tampil samar.
class _LayerChip extends StatelessWidget {
  const _LayerChip({required this.label, required this.color, required this.on, required this.onTap});

  final String label;
  final Color color;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Semantics(
      checked: on,
      button: true,
      label: label,
      excludeSemantics: true,
      child: Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: on ? hc.card : Colors.transparent,
            borderRadius: BorderRadius.circular(99),
            border: Border.all(color: on ? color : hc.line, width: on ? 2 : 1),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(on ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded, size: 20, color: on ? color : hc.ink3),
            const SizedBox(width: 6),
            Text(label, style: context.tt.labelLarge?.copyWith(color: on ? hc.ink : hc.ink3)),
          ]),
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.label, required this.icon, required this.selected, required this.onTap});

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(color: selected ? hc.ink : Colors.transparent, borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 16, color: selected ? hc.paper : hc.ink2),
          const SizedBox(width: 6),
          Text(label, style: context.tt.labelLarge?.copyWith(color: selected ? hc.paper : hc.ink2)),
        ]),
      ),
    );
  }
}

class _Item {
  _Item({
    required this.id,
    required this.cardId,
    required this.cardTitle,
    required this.stage,
    required this.title,
    required this.start,
    required this.end,
    required this.done,
    required this.outcome,
    required this.assignee,
    required this.hasStart,
  });

  final String id;
  final String cardId;
  final String cardTitle;
  final bool stage;
  final String title;
  final DateTime start;
  final DateTime end;
  final bool done;
  final String? outcome;
  final String? assignee;
  final bool hasStart;

  /// Lapisannya tidak dicentang: tetap digambar, tapi samar seperti bayangan.
  bool ghost = false;

  bool get overdue => !done && outcome == null && end.isBefore(DateTime.now());

  /// Berlangsung lebih dari satu hari (digambar sebagai batang).
  bool get spans => _day(start) != _day(end);

  /// Aktif pada [day] (antara hari mulai dan hari deadline).
  bool covers(DateTime day) => !day.isBefore(_day(start)) && !day.isAfter(_day(end));

  static _Item? from(Map<String, dynamic> r) {
    final end = parseTime(r['due_at']);
    if (end == null) return null;
    final stage = r['type'] == 'tahap';
    final explicit = parseTime(r['starts_at']);
    // Tahap tanpa tanggal mulai = satu titik di deadline; tugas tanpa tanggal
    // mulai dianggap mulai saat dibuat.
    var start = stage ? (explicit ?? end) : (explicit ?? parseTime(r['created_at']) ?? end);
    if (start.isAfter(end)) start = end;
    return _Item(
      id: r['id'] as String,
      cardId: r['card_id'] as String,
      cardTitle: r['card_title'] as String? ?? '',
      stage: stage,
      title: r['title'] as String? ?? '',
      start: start,
      end: end,
      done: r['done_at'] != null,
      outcome: r['outcome'] as String?,
      assignee: r['assignee_name'] as String?,
      hasStart: explicit != null,
    );
  }
}

DateTime _day(DateTime t) => DateTime(t.year, t.month, t.day);

Future<void> _itemActions(BuildContext context, _Item item, bool showLomba) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: item.title,
    message: [
      if (showLomba) item.cardTitle,
      item.stage
          ? 'Tahap · ${item.spans ? formatPeriod(item.start, item.end) : formatDate(item.end, withTime: item.end.hour != 23)}'
          : 'Tugas · ${formatPeriod(item.start, item.end)}',
      if (item.assignee != null) 'PJ: ${item.assignee}',
    ].join('\n'),
    options: [
      const SheetOption('open', 'Buka lomba', Icons.open_in_new_rounded, tone: Tone.blue),
      if (item.stage)
        const SheetOption('period', 'Atur tanggal atau periode', Icons.date_range_rounded,
            subtitle: 'Mis. pendaftaran 7–14 Sep', tone: Tone.lime),
      if (!item.stage) ...[
        SheetOption('start', item.hasStart ? 'Ubah tanggal mulai' : 'Atur tanggal mulai', Icons.play_arrow_rounded,
            subtitle: 'Menentukan awal batang Gantt', tone: Tone.lime),
        if (item.hasStart) const SheetOption('clear', 'Hapus tanggal mulai', Icons.backspace_rounded),
      ],
    ],
  );
  if (choice == null || !context.mounted) return;
  switch (choice) {
    case 'open':
      await openCard(context, item.cardId);
    case 'start':
      final now = DateTime.now();
      final picked = await showDatePicker(
        context: context,
        helpText: 'Mulai "${item.title}"',
        initialDate: item.start.isAfter(item.end) ? item.end : item.start,
        firstDate: DateTime(now.year - 2),
        lastDate: item.end,
      );
      if (picked != null && context.mounted) await runAction(context, () => lombaExtras.setStart(item.id, picked));
    case 'clear':
      await runAction(context, () => lombaExtras.setStart(item.id, null));
    case 'period':
      final picked = await pickStageSchedule(context, title: item.title, start: item.hasStart ? item.start : null, due: item.end);
      if (picked != null && context.mounted) {
        await runAction(context, () => taskRepo.setStageSchedule(item.id, picked.$1, picked.$2));
      }
  }
}

// ---------------------------------------------------------------------------
// Gantt
// ---------------------------------------------------------------------------

/// Rentang hari Gantt: semua item plus hari ini, dengan sedikit ruang.
(DateTime, int) _ganttRange(List<_Item> items) {
  final today = _day(DateTime.now());
  var from = items.map((i) => _day(i.start)).reduce((a, b) => a.isBefore(b) ? a : b);
  var to = items.map((i) => _day(i.end)).reduce((a, b) => a.isAfter(b) ? a : b);
  if (today.isBefore(from)) from = today;
  if (today.isAfter(to)) to = today;
  from = from.subtract(const Duration(days: 2));
  to = to.add(const Duration(days: 3));
  return (from, math.max(14, to.difference(from).inDays + 1));
}

/// Gambar seluruh Gantt (bukan hanya yang terlihat di layar) lalu bagikan,
/// misalnya ke grup WA tim.
Future<void> _shareSchedule(BuildContext context, {required List<_Item> items, required bool showLomba, required String title}) async {
  if (items.isEmpty) {
    showMessage(context, 'Belum ada tanggal untuk dibagikan.');
    return;
  }
  final hc = context.hc;
  final labelStyle = context.tt.labelSmall ?? const TextStyle(fontSize: 11);
  final titleStyle = (context.tt.titleLarge ?? const TextStyle(fontSize: 20)).copyWith(color: hc.ink, fontWeight: FontWeight.w800);
  final itemStyle = (context.tt.labelLarge ?? const TextStyle(fontSize: 13)).copyWith(color: hc.ink);
  final subStyle = labelStyle.copyWith(color: hc.ink3);
  final background = Theme.of(context).scaffoldBackgroundColor;
  await runAction(context, () async {
    final (from, days) = _ganttRange(items);
    const top = 64.0, labelWidth = 160.0;
    const dayWidth = _GanttState._dayWidth, rowHeight = _GanttState._rowHeight, header = _GanttState._header;
    final chartWidth = days * dayWidth;
    final chartHeight = header + items.length * rowHeight + 16;
    final width = labelWidth + chartWidth + 16;
    final height = top + chartHeight + 36;
    final scale = math.min(2.0, 4000 / math.max(width, height));
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(scale);
    canvas.drawRect(Rect.fromLTWH(0, 0, width, height), Paint()..color = background);
    void text(String value, Offset at, TextStyle style, double maxWidth) {
      final tp = TextPainter(
        text: TextSpan(text: value, style: style),
        textDirection: TextDirection.ltr,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);
      tp.paint(canvas, at);
    }

    text(title, const Offset(16, 18), titleStyle, width - 32);
    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final y = top + header + i * rowHeight;
      final color = item.ghost || item.done ? hc.ink3 : hc.ink;
      text(item.title, Offset(16, y + 7), itemStyle.copyWith(color: color, fontWeight: item.stage ? FontWeight.w800 : FontWeight.w500),
          labelWidth - 24);
      final sub = showLomba ? item.cardTitle : item.assignee;
      if (sub != null) text(sub, Offset(16, y + 25), subStyle, labelWidth - 24);
    }
    canvas.save();
    canvas.translate(labelWidth, top);
    _GanttPainter(
      items: items,
      from: from,
      days: days,
      dayWidth: dayWidth,
      rowHeight: rowHeight,
      header: header,
      hc: hc,
      labelStyle: labelStyle,
    ).paint(canvas, Size(chartWidth, chartHeight));
    canvas.restore();
    text('Dibuat dengan Hihu Lomba', Offset(16, height - 26), subStyle, 300);
    final image = await recorder.endRecording().toImage((width * scale).ceil(), (height * scale).ceil());
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (data == null) throw StateError('Gambar jadwal gagal dibuat');
    final dir = await getTemporaryDirectory();
    final file = File(pth.join(dir.path, 'jadwal-hihu.png'));
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    await SharePlus.instance.share(ShareParams(files: [fs.XFile(file.path, mimeType: 'image/png')], text: title));
  });
}

class _Gantt extends StatefulWidget {
  const _Gantt({required this.items, required this.showLomba});

  final List<_Item> items;
  final bool showLomba;

  @override
  State<_Gantt> createState() => _GanttState();
}

class _GanttState extends State<_Gantt> {
  static const _dayWidth = 38.0;
  static const _rowHeight = 44.0;
  static const _header = 50.0;
  static const _labelWidth = 132.0;
  ScrollController? _horizontal;

  late DateTime _from;
  late int _days;

  void _range() => (_from, _days) = _ganttRange(widget.items);

  @override
  void initState() {
    super.initState();
    _range();
    final todayOffset = _day(DateTime.now()).difference(_from).inDays;
    _horizontal = ScrollController(initialScrollOffset: math.max(0, (todayOffset - 2) * _dayWidth));
  }

  @override
  void didUpdateWidget(_Gantt oldWidget) {
    super.didUpdateWidget(oldWidget);
    _range();
  }

  @override
  void dispose() {
    _horizontal?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final items = widget.items;
    final height = _header + items.length * _rowHeight + 16;
    final width = _days * _dayWidth;
    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 32),
      child: SizedBox(
        height: height,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          // Kolom label tetap di kiri.
          SizedBox(
            width: _labelWidth,
            child: Column(children: [
              const SizedBox(height: _header),
              for (final item in items)
                SizedBox(
                  height: _rowHeight,
                  child: InkWell(
                    onTap: () => _itemActions(context, item, widget.showLomba),
                    child: Padding(
                      padding: const EdgeInsets.only(left: hPage, right: 8),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: (item.stage ? context.tt.labelLarge : context.tt.bodySmall)?.copyWith(
                            color: item.done ? hc.ink3 : hc.ink,
                            fontWeight: item.stage ? FontWeight.w800 : null,
                            decoration: item.done ? TextDecoration.lineThrough : null,
                          ),
                        ),
                        if (widget.showLomba || item.assignee != null)
                          Text(
                            widget.showLomba ? item.cardTitle : item.assignee!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.labelSmall?.copyWith(color: hc.ink3),
                          ),
                      ]),
                    ),
                  ),
                ),
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              controller: _horizontal,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: hPage),
              child: GestureDetector(
                onTapUp: (d) {
                  final row = ((d.localPosition.dy - _header) / _rowHeight).floor();
                  if (row >= 0 && row < items.length) _itemActions(context, items[row], widget.showLomba);
                },
                child: CustomPaint(
                  size: Size(width, height),
                  painter: _GanttPainter(
                    items: items,
                    from: _from,
                    days: _days,
                    dayWidth: _dayWidth,
                    rowHeight: _rowHeight,
                    header: _header,
                    hc: hc,
                    labelStyle: context.tt.labelSmall ?? const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _GanttPainter extends CustomPainter {
  _GanttPainter({
    required this.items,
    required this.from,
    required this.days,
    required this.dayWidth,
    required this.rowHeight,
    required this.header,
    required this.hc,
    required this.labelStyle,
  });

  final List<_Item> items;
  final DateTime from;
  final int days;
  final double dayWidth;
  final double rowHeight;
  final double header;
  final Hc hc;
  final TextStyle labelStyle;

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

  double _x(DateTime t) {
    final day = _day(t);
    final dayIndex = day.difference(from).inDays;
    final fraction = (t.hour * 60 + t.minute) / (24 * 60);
    return (dayIndex + fraction) * dayWidth;
  }

  void _text(Canvas canvas, String text, Offset at, TextStyle style, {bool center = true}) {
    final tp = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr)..layout();
    tp.paint(canvas, center ? at - Offset(tp.width / 2, 0) : at);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final today = _day(DateTime.now());
    final weekend = Paint()..color = hc.muted.withValues(alpha: hc.dark ? 0.55 : 0.8);
    final grid = Paint()
      ..color = hc.line
      ..strokeWidth = 1;

    // Kolom hari, akhir pekan diarsir, label tanggal dan bulan.
    for (var i = 0; i < days; i++) {
      final day = from.add(Duration(days: i));
      final x = i * dayWidth;
      if (day.weekday == DateTime.saturday || day.weekday == DateTime.sunday) {
        canvas.drawRect(Rect.fromLTWH(x, header - 6, dayWidth, size.height - header + 6), weekend);
      }
      final isToday = _day(day) == today;
      _text(
        canvas,
        '${day.day}',
        Offset(x + dayWidth / 2, 22),
        labelStyle.copyWith(
          color: isToday ? hc.tone(Tone.blue).ink : hc.ink3,
          fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
        ),
      );
      if (day.day == 1 || i == 0) {
        _text(canvas, '${_months[day.month - 1]} ${day.year}', Offset(x + 4, 2), labelStyle.copyWith(color: hc.ink2, fontWeight: FontWeight.w700),
            center: false);
      }
    }
    canvas.drawLine(Offset(0, header - 6), Offset(size.width, header - 6), grid);

    // Garis hari ini.
    final todayX = _x(DateTime.now());
    final todayPaint = Paint()
      ..color = hc.tone(Tone.blue).strong
      ..strokeWidth = 2;
    for (var y = header - 6; y < size.height; y += 8) {
      canvas.drawLine(Offset(todayX, y), Offset(todayX, math.min(y + 4, size.height)), todayPaint);
    }

    // Baris lapisan yang tidak dicentang digambar samar dalam satu lapisan transparan.
    for (final ghostPass in const [false, true]) {
      if (ghostPass) {
        if (!items.any((i) => i.ghost)) break;
        canvas.saveLayer(Offset.zero & size, Paint()..color = const Color(0x40000000));
      }
    for (var r = 0; r < items.length; r++) {
      final item = items[r];
      if (item.ghost != ghostPass) continue;
      final cy = header + r * rowHeight + rowHeight / 2;
      canvas.drawLine(Offset(0, header + (r + 1) * rowHeight), Offset(size.width, header + (r + 1) * rowHeight),
          grid..color = hc.line.withValues(alpha: 0.5));
      if (item.stage) {
        final x = _x(item.end);
        final color = switch (item.outcome) {
          'lolos' => hc.tone(Tone.lime).strong,
          'gugur' => hc.tone(Tone.coral).strong,
          _ => item.overdue ? hc.tone(Tone.coral).strong : hc.tone(Tone.blue).strong,
        };
        if (item.spans) {
          // Periode tahap: batang penuh dari hari mulai sampai akhir hari deadline.
          final left = _day(item.start).difference(from).inDays * dayWidth + 3;
          final right = (_day(item.end).difference(from).inDays + 1) * dayWidth - 3;
          final bar = RRect.fromRectAndRadius(Rect.fromLTRB(left, cy - 11, right, cy + 11), const Radius.circular(11));
          canvas.drawRRect(bar, Paint()..color = color);
          final title = TextPainter(
            text: TextSpan(text: item.title, style: labelStyle.copyWith(color: onColor(color), fontWeight: FontWeight.w800)),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: math.max(0.0, right - left - 16));
          if (right - left > 40) title.paint(canvas, Offset(left + 8, cy - title.height / 2));
          _text(canvas, '${formatShort(item.start)} – ${formatShort(item.end)}', Offset(right + 6, cy - 8),
              labelStyle.copyWith(color: hc.ink2), center: false);
          continue;
        }
        final path = Path()
          ..moveTo(x, cy - 10)
          ..lineTo(x + 10, cy)
          ..lineTo(x, cy + 10)
          ..lineTo(x - 10, cy)
          ..close();
        canvas.drawPath(path, Paint()..color = color);
        _text(canvas, formatShort(item.end), Offset(x + 14, cy - 8), labelStyle.copyWith(color: hc.ink2), center: false);
      } else {
        final left = _day(item.start).difference(from).inDays * dayWidth + 3;
        final right = (_day(item.end).difference(from).inDays + 1) * dayWidth - 3;
        final tone = item.done ? Tone.neutral : (item.overdue ? Tone.coral : Tone.lime);
        final rect = RRect.fromRectAndRadius(Rect.fromLTRB(left, cy - 10, right, cy + 10), const Radius.circular(10));
        canvas.drawRRect(rect, Paint()..color = item.done ? hc.muted : hc.tone(tone).soft);
        canvas.drawRRect(
          rect,
          Paint()
            ..color = item.done ? hc.line : hc.tone(tone).strong
            ..style = PaintingStyle.stroke
            ..strokeWidth = item.hasStart ? 1.5 : 1,
        );
        if (right - left > 60) {
          final title = TextPainter(
            text: TextSpan(
              text: item.title,
              style: labelStyle.copyWith(color: item.done ? hc.ink3 : hc.tone(tone).ink, fontWeight: FontWeight.w700),
            ),
            textDirection: TextDirection.ltr,
            maxLines: 1,
            ellipsis: '…',
          )..layout(maxWidth: right - left - 16);
          title.paint(canvas, Offset(left + 8, cy - title.height / 2));
        }
        _text(canvas, item.spans ? '${formatShort(item.start)} – ${formatShort(item.end)}' : formatShort(item.end),
            Offset(right + 6, cy - 8), labelStyle.copyWith(color: hc.ink3), center: false);
      }
    }
      if (ghostPass) canvas.restore();
    }
  }

  static String formatShort(DateTime t) => '${t.day} ${_months[t.month - 1]}';

  @override
  bool shouldRepaint(_GanttPainter old) => old.items != items || old.from != from || old.days != days || old.hc != hc;

  /// Gantt digambar manual, jadi label untuk pembaca layar disusun di sini:
  /// satu label per baris tahap atau tugas.
  @override
  SemanticsBuilderCallback get semanticsBuilder => (Size size) => [
        for (var r = 0; r < items.length; r++)
          CustomPainterSemantics(
            rect: Rect.fromLTWH(0, header + r * rowHeight, size.width, rowHeight),
            properties: SemanticsProperties(
              label: '${items[r].stage ? 'Tahap' : 'Tugas'} ${items[r].title}, '
                  '${items[r].spans ? formatPeriod(items[r].start, items[r].end) : formatDate(items[r].end)}'
                  '${items[r].outcome != null ? ', ${items[r].outcome}' : ''}${items[r].done ? ', selesai' : ''}',
              textDirection: TextDirection.ltr,
            ),
          ),
      ];

  @override
  bool shouldRebuildSemantics(_GanttPainter old) => shouldRepaint(old);
}

// ---------------------------------------------------------------------------
// Kalender bulan
// ---------------------------------------------------------------------------

class _MonthCalendar extends StatefulWidget {
  const _MonthCalendar({required this.items, required this.showLomba});

  final List<_Item> items;
  final bool showLomba;

  @override
  State<_MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<_MonthCalendar> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);
  late DateTime _selected = _day(DateTime.now());

  static const _names = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];

  void _shift(int months) => setState(() => _month = DateTime(_month.year, _month.month + months));

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final first = DateTime(_month.year, _month.month);
    final lead = (first.weekday + 6) % 7; // Senin = 0
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final weeks = ((lead + daysInMonth) / 7).ceil();
    final gridStart = first.subtract(Duration(days: lead));
    final selectedItems = widget.items.where((i) => i.covers(_selected)).toList()
      ..sort((a, b) => a.end.compareTo(b.end));
    return ListView(padding: const EdgeInsets.fromLTRB(hPage, 0, hPage, 40), children: [
      Row(children: [
        CircleIconButton(icon: Icons.chevron_left_rounded, tooltip: 'Bulan sebelumnya', size: 40, onPressed: () => _shift(-1)),
        Expanded(
          child: Text('${_names[_month.month - 1]} ${_month.year}', textAlign: TextAlign.center, style: context.tt.titleMedium),
        ),
        CircleIconButton(icon: Icons.chevron_right_rounded, tooltip: 'Bulan berikutnya', size: 40, onPressed: () => _shift(1)),
      ]),
      const SizedBox(height: 10),
      Row(children: [
        for (final d in const ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'])
          Expanded(child: Text(d, textAlign: TextAlign.center, style: context.tt.labelSmall?.copyWith(color: hc.ink3))),
      ]),
      const SizedBox(height: 6),
      // Geser kiri/kanan untuk ganti bulan.
      GestureDetector(
        onHorizontalDragEnd: (d) {
          final v = d.primaryVelocity ?? 0;
          if (v.abs() > 250) _shift(v < 0 ? 1 : -1);
        },
        child: Container(
          decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(22)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (var w = 0; w < weeks; w++)
              _WeekRow(
                start: gridStart.add(Duration(days: w * 7)),
                month: _month.month,
                items: widget.items,
                selected: _selected,
                last: w == weeks - 1,
                onSelect: (day) => setState(() {
                  _selected = day;
                  if (day.month != _month.month) _month = DateTime(day.year, day.month);
                }),
              ),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      Wrap(spacing: 14, runSpacing: 6, children: [
        _Legend(color: hc.tone(Tone.blue).strong, label: 'Tahap lomba'),
        _Legend(color: hc.tone(Tone.lime).strong, label: 'Tugas'),
        _Legend(color: hc.tone(Tone.coral).strong, label: 'Lewat deadline'),
      ]),
      const SizedBox(height: 18),
      Text(formatDate(_selected), style: context.tt.titleMedium),
      const SizedBox(height: 8),
      if (selectedItems.isEmpty)
        Text('Tidak ada jadwal.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3))
      else
        for (final item in selectedItems)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Opacity(
              opacity: item.ghost ? 0.4 : 1,
              child: FlatCard(
              padding: const EdgeInsets.all(12),
              radius: 20,
              onTap: () => _itemActions(context, item, widget.showLomba),
              child: Row(children: [
                IconTile(item.stage ? Icons.flag_rounded : Icons.task_alt_rounded,
                    tone: item.stage ? Tone.blue : (item.overdue ? Tone.coral : Tone.lime), size: 38),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(item.title, style: context.tt.titleSmall?.copyWith(decoration: item.done ? TextDecoration.lineThrough : null)),
                    Text(
                      [
                        if (widget.showLomba) item.cardTitle,
                        item.spans
                            ? formatPeriod(item.start, item.end)
                            : (item.end.hour != 23 ? 'pukul ${formatDate(item.end, withTime: true).split(', ').last}' : 'deadline hari ini'),
                        if (item.spans && _day(item.end) == _selected) 'hari terakhir',
                        if (item.assignee != null) item.assignee!,
                      ].join(' · '),
                      style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                    ),
                  ]),
                ),
              ]),
            ),
            ),
          ),
    ]);
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 18, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))),
      const SizedBox(width: 6),
      Text(label, style: context.tt.labelSmall?.copyWith(color: context.hc.ink3)),
    ]);
  }
}

/// Satu minggu di kalender: angka tanggal, lalu batang jadwal yang membentang
/// lintas hari (seperti kalender Google). Paling banyak tiga lajur; sisanya
/// ditulis "+n" di hari itu.
class _WeekRow extends StatelessWidget {
  const _WeekRow({
    required this.start,
    required this.month,
    required this.items,
    required this.selected,
    required this.last,
    required this.onSelect,
  });

  final DateTime start;
  final int month;
  final List<_Item> items;
  final DateTime selected;
  final bool last;
  final ValueChanged<DateTime> onSelect;

  static const _lanes = 3;
  static const _dayHeight = 30.0;
  static const _laneHeight = 21.0;
  static const _moreHeight = 15.0;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final today = _day(DateTime.now());
    final end = start.add(const Duration(days: 6));
    final days = [for (var i = 0; i < 7; i++) DateTime(start.year, start.month, start.day + i)];

    // Potongan batang di minggu ini, ditata ke lajur (yang mulai duluan dan
    // lebih panjang di atas; tahap sebelum tugas).
    final segments = <_Segment7>[];
    final visible = items.where((i) => !_day(i.end).isBefore(start) && !_day(i.start).isAfter(end)).toList()
      ..sort((a, b) {
        final s = _day(a.start).compareTo(_day(b.start));
        if (s != 0) return s;
        final len = _day(b.end).difference(_day(b.start)).compareTo(_day(a.end).difference(_day(a.start)));
        if (len != 0) return len;
        return (a.stage ? 0 : 1).compareTo(b.stage ? 0 : 1);
      });
    final laneEnd = List<int>.filled(_lanes, -1);
    final hidden = List<int>.filled(7, 0);
    for (final item in visible) {
      final s = _day(item.start).isBefore(start) ? start : _day(item.start);
      final e = _day(item.end).isAfter(end) ? end : _day(item.end);
      final c0 = s.difference(start).inDays;
      final c1 = e.difference(start).inDays;
      var lane = -1;
      for (var l = 0; l < _lanes; l++) {
        if (laneEnd[l] < c0) {
          lane = l;
          break;
        }
      }
      if (lane < 0) {
        for (var c = c0; c <= c1; c++) {
          hidden[c]++;
        }
        continue;
      }
      laneEnd[lane] = c1;
      segments.add(_Segment7(
        item: item,
        lane: lane,
        c0: c0,
        c1: c1,
        cutLeft: _day(item.start).isBefore(start),
        cutRight: _day(item.end).isAfter(end),
      ));
    }
    final usedLanes = segments.isEmpty ? 0 : segments.map((s) => s.lane).reduce(math.max) + 1;
    final anyHidden = hidden.any((n) => n > 0);
    final height = _dayHeight + math.max(1, usedLanes) * _laneHeight + (anyHidden ? _moreHeight : 0) + 6;

    return Container(
      height: height,
      decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: hc.line.withValues(alpha: 0.6)))),
      child: LayoutBuilder(builder: (context, box) {
        final cell = box.maxWidth / 7;
        return Stack(children: [
          // Sel hari: ketuk untuk melihat agendanya.
          Row(children: [
            for (final day in days)
              Expanded(
                child: Semantics(
                  button: true,
                  label: '${formatDate(day)}, ${items.where((i) => i.covers(day)).length} jadwal',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onSelect(day),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      color: day == selected ? hc.tone(Tone.blue).soft.withValues(alpha: 0.55) : Colors.transparent,
                    ),
                  ),
                ),
              ),
          ]),
          // Angka tanggal.
          for (var i = 0; i < 7; i++)
            Positioned(
              left: i * cell,
              width: cell,
              top: 4,
              child: IgnorePointer(
                child: Center(
                  child: Container(
                    width: 24,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: days[i] == selected ? hc.ink : (days[i] == today ? hc.tone(Tone.blue).strong : null),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${days[i].day}',
                      style: context.tt.labelMedium?.copyWith(
                        color: days[i] == selected
                            ? hc.paper
                            : days[i] == today
                                ? onColor(hc.tone(Tone.blue).strong)
                                : (days[i].month != month ? hc.ink3.withValues(alpha: 0.5) : (i >= 5 ? hc.ink3 : hc.ink)),
                        fontWeight: days[i] == today || days[i] == selected ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Batang jadwal.
          for (final seg in segments)
            Positioned(
              left: seg.c0 * cell + (seg.cutLeft ? 0 : 2),
              width: (seg.c1 - seg.c0 + 1) * cell - (seg.cutLeft ? 0 : 2) - (seg.cutRight ? 0 : 2),
              top: _dayHeight + seg.lane * _laneHeight + 2,
              height: _laneHeight - 4,
              child: IgnorePointer(child: _Bar(segment: seg)),
            ),
          // Jadwal yang tidak muat.
          if (anyHidden)
            for (var i = 0; i < 7; i++)
              if (hidden[i] > 0)
                Positioned(
                  left: i * cell,
                  width: cell,
                  top: _dayHeight + math.max(1, usedLanes) * _laneHeight + 1,
                  child: IgnorePointer(
                    child: Text('+${hidden[i]}',
                        textAlign: TextAlign.center, style: context.tt.labelSmall?.copyWith(color: hc.ink2, fontWeight: FontWeight.w800)),
                  ),
                ),
        ]);
      }),
    );
  }
}

class _Segment7 {
  const _Segment7({required this.item, required this.lane, required this.c0, required this.c1, required this.cutLeft, required this.cutRight});

  final _Item item;
  final int lane;
  final int c0;
  final int c1;

  /// Batang berlanjut dari minggu sebelumnya / ke minggu berikutnya.
  final bool cutLeft;
  final bool cutRight;
}

class _Bar extends StatelessWidget {
  const _Bar({required this.segment});

  final _Segment7 segment;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final item = segment.item;
    final Color bg;
    final Color fg;
    if (item.stage) {
      final tone = switch (item.outcome) { 'lolos' => Tone.lime, 'gugur' => Tone.coral, _ => item.overdue ? Tone.coral : Tone.blue };
      bg = hc.tone(tone).strong;
      fg = onColor(bg);
    } else if (item.done) {
      bg = hc.muted;
      fg = hc.ink3;
    } else {
      final tone = item.overdue ? Tone.coral : Tone.lime;
      bg = hc.tone(tone).soft;
      fg = hc.tone(tone).ink;
    }
    const r = Radius.circular(7);
    return Opacity(
      opacity: item.ghost ? 0.28 : 1,
      child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.horizontal(
          left: segment.cutLeft ? Radius.zero : r,
          right: segment.cutRight ? Radius.zero : r,
        ),
      ),
      child: Text(
        item.title,
        maxLines: 1,
        overflow: TextOverflow.clip,
        softWrap: false,
        style: context.tt.labelSmall?.copyWith(
          color: fg,
          fontSize: 10.5,
          height: 1.1,
          fontWeight: FontWeight.w700,
          decoration: item.done ? TextDecoration.lineThrough : null,
        ),
      ),
      ),
    );
  }
}

/// Membuka jadwal satu lomba.
Future<void> openTimeline(BuildContext context, {String? cardId, String? title}) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => TimelineScreen(cardId: cardId, title: title)),
    );
```

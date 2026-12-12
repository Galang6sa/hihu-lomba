import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/stages.dart';
import '../domain/todo_ai.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

Future<void> openTodoAi(BuildContext context, String cardId) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => TodoAiScreen(cardId: cardId)));

/// Susun to-do dengan AI: pilih fokus, salin prompt yang sudah berisi data
/// lomba, tempel jawaban AI, lalu pilih tugas yang mau ditambahkan.
class TodoAiScreen extends StatefulWidget {
  const TodoAiScreen({super.key, required this.cardId});

  final String cardId;

  @override
  State<TodoAiScreen> createState() => _TodoAiScreenState();
}

class _TodoAiScreenState extends State<TodoAiScreen> with WidgetsBindingObserver {
  TodoFocus _focus = TodoFocus.tahap;
  final _extra = TextEditingController();
  final _answer = TextEditingController();
  List<AiTask>? _tasks;
  final _picked = <int>{};
  String? _error;
  String? _prompt;
  bool _busy = false;

  // Data lomba untuk prompt dan pencocokan.
  Map<String, dynamic>? _card;
  Rows _stages = const [];
  Rows _categories = const [];
  Rows _members = const [];
  Rows _existing = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _extra.dispose();
    _answer.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final card = await cardRepo.watchCard(widget.cardId).first;
    if (card == null) return;
    final teamId = card['team_id'] as String;
    final stages = await taskRepo.watchStages(widget.cardId).first;
    final categories = await taskRepo.watchCategories(widget.cardId).first;
    final members = await taskRepo.watchAssignable(widget.cardId, teamId).first;
    final tasks = await taskRepo.watchTasks(widget.cardId).first;
    if (!mounted) return;
    setState(() {
      _card = card;
      _stages = stages;
      _categories = categories;
      _members = members;
      _existing = tasks;
    });
  }

  String? get _activeStageId => pickCurrentStage(_stages, manualId: _card?['current_stage_id'] as String?).id;

  String _buildPrompt() => buildTodoPrompt(
        focus: _focus,
        card: _card ?? const {},
        stages: orderStages(_stages),
        activeStageId: _activeStageId,
        categories: [for (final c in _categories) c['name'] as String? ?? ''],
        members: [for (final m in _members) m['display_name'] as String? ?? ''],
        existingTasks: [for (final t in _existing) t['title'] as String? ?? ''],
        extra: _extra.text,
      );

  Future<void> _copyPrompt() async {
    final prompt = _buildPrompt();
    _prompt = prompt;
    await Clipboard.setData(ClipboardData(text: prompt));
    if (mounted) showMessage(context, 'Prompt disalin. Tempel di app AI, lalu salin jawabannya.');
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _answer.text.trim().isNotEmpty || _tasks != null) return;
    Clipboard.getData(Clipboard.kTextPlain).then((data) {
      final text = data?.text ?? '';
      if (!mounted || text == _prompt || !text.contains('{') || !text.contains('tugas')) return;
      _answer.text = text;
      _read();
      if (_tasks != null) showMessage(context, 'Jawaban AI dari clipboard sudah dibaca.');
    });
  }

  Future<void> _paste() async {
    final text = (await Clipboard.getData(Clipboard.kTextPlain))?.text;
    if (text == null || text.isEmpty) {
      if (mounted) showMessage(context, 'Clipboard kosong');
      return;
    }
    _answer.text = text;
    _read();
  }

  void _read() {
    setState(() {
      try {
        _tasks = parseTodoJson(_answer.text);
        _picked
          ..clear()
          ..addAll(List.generate(_tasks!.length, (i) => i));
        _error = null;
      } on FormatException catch (e) {
        _tasks = null;
        _error = e.message;
      }
    });
  }

  Future<void> _add() async {
    final tasks = _tasks;
    final card = _card;
    if (tasks == null || card == null || _picked.isEmpty) return;
    final teamId = card['team_id'] as String;
    final stageByName = {for (final s in _stages) (s['title'] as String? ?? '').toLowerCase(): s['id'] as String};
    final categoryByName = {for (final c in _categories) (c['name'] as String? ?? '').toLowerCase(): c['id'] as String};
    final memberByName = {for (final m in _members) (m['display_name'] as String? ?? '').toLowerCase(): m['user_id'] as String};
    final active = _activeStageId;
    setState(() => _busy = true);
    final ok = await runAction(context, () async {
      for (final i in _picked.toList()..sort()) {
        final t = tasks[i];
        await taskRepo.addTask(
          cardId: widget.cardId,
          teamId: teamId,
          title: t.title,
          stageId: matchName(t.stage, stageByName) ?? active,
          categoryId: matchName(t.category, categoryByName),
          assigneeId: matchName(t.assignee, memberByName),
          startsAt: t.start,
          dueAt: t.due,
          description: t.note,
        );
      }
    }, success: '${_picked.length} tugas ditambahkan');
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka $url');
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final tasks = _tasks;
    Widget step(int n, String title, String text, List<Widget> actions) => Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            CircleAvatar(radius: 14, backgroundColor: hc.ink, child: Text('$n', style: TextStyle(color: hc.paper, fontSize: 13))),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.tt.titleSmall),
                const SizedBox(height: 2),
                Text(text, style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: actions),
              ]),
            ),
          ]),
        );
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
          children: [
            Row(children: [
              CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
            ]),
            const SizedBox(height: 12),
            Text('Susun to-do dengan AI', style: context.tt.displayLarge),
            const SizedBox(height: 4),
            Text(
              _card == null ? 'Memuat data lomba…' : 'Untuk ${_card!['title'] ?? 'lomba ini'}. Gratis, pakai akun AI-mu sendiri.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
            ),
            const SizedBox(height: 16),
            Text('Fokus', style: context.tt.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final f in TodoFocus.values)
                ChoicePill(label: todoFocusLabels[f]!, selected: _focus == f, onTap: () => setState(() => _focus = f)),
            ]),
            const SizedBox(height: 12),
            TextField(
              controller: _extra,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: fieldDecoration(context, label: 'Konteks tambahan (opsional)', hint: 'Mis. Andi sibuk UTS minggu depan'),
            ),
            const SizedBox(height: 18),
            step(1, 'Salin prompt', 'Sudah berisi tahapan, goal, kriteria, anggota, dan tugas yang ada.', [
              PillButton(
                label: 'Salin prompt',
                icon: Icons.content_copy_rounded,
                kind: PillKind.accent,
                onPressed: _card == null ? null : _copyPrompt,
              ),
            ]),
            step(2, 'Kirim ke AI', 'Tempel prompt di salah satu app ini, lalu salin seluruh jawabannya.', [
              PillButton(label: 'ChatGPT', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://chatgpt.com')),
              PillButton(label: 'Gemini', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://gemini.google.com/app')),
              PillButton(label: 'Claude', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://claude.ai')),
            ]),
            step(3, 'Tempel jawaban', 'Saat kembali ke app, jawaban di clipboard dibaca otomatis.', [
              PillButton(label: 'Tempel dari clipboard', icon: Icons.content_paste_rounded, kind: PillKind.accent, onPressed: _paste),
            ]),
            TextField(
              controller: _answer,
              minLines: 3,
              maxLines: 6,
              decoration: fieldDecoration(context, hint: 'Atau tempel jawaban AI di sini'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 10),
            PillButton(
              label: 'Baca jawaban',
              icon: Icons.auto_awesome_rounded,
              expand: true,
              onPressed: _answer.text.trim().isEmpty ? null : _read,
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              EmptyState(compact: true, pose: Pose.panik, who: Cast.koko, title: 'Belum terbaca', message: _error!),
            ],
            if (tasks != null) ...[
              SectionTitle('Pratinjau', count: tasks.length, action: _picked.length == tasks.length ? 'Kosongkan' : 'Pilih semua',
                  onAction: () => setState(() {
                        if (_picked.length == tasks.length) {
                          _picked.clear();
                        } else {
                          _picked.addAll(List.generate(tasks.length, (i) => i));
                        }
                      })),
              FlatCard(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(children: [
                  for (var i = 0; i < tasks.length; i++)
                    CheckboxListTile(
                      value: _picked.contains(i),
                      onChanged: (v) => setState(() => v == true ? _picked.add(i) : _picked.remove(i)),
                      title: Text(tasks[i].title, style: context.tt.titleSmall),
                      subtitle: Text(
                        [
                          if (tasks[i].stage != null) tasks[i].stage!,
                          if (tasks[i].assignee != null) 'PJ ${tasks[i].assignee}',
                          if (tasks[i].due != null) 'tenggat ${formatDate(tasks[i].due)}',
                          if (tasks[i].note.isNotEmpty) tasks[i].note,
                        ].join(' · '),
                        style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                      ),
                    ),
                ]),
              ),
              const SizedBox(height: 14),
              PillButton(
                label: 'Tambahkan ${_picked.length} tugas',
                icon: Icons.playlist_add_rounded,
                kind: PillKind.primary,
                large: true,
                expand: true,
                busy: _busy,
                onPressed: _picked.isEmpty || _busy ? null : _add,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

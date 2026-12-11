import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/progress.dart';
import '../domain/templates.dart';
import 'widgets.dart';

/// Card lomba: Ringkasan (tujuan, tahap, progres), To-do, dan Catatan.
///
/// Peran menentukan apa yang bisa dilakukan:
///  * anggota tim  : semuanya, termasuk mengundang pembimbing/tamu
///  * tamu         : menulis di card ini (to-do, catatan, tahap), tanpa mengundang
///  * pembimbing   : membaca + komentar/masukan
class CardScreen extends StatelessWidget {
  const CardScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context) {
    return Live<Map<String, dynamic>?>(
      stream: () => cardRepo.watchCard(cardId),
      builder: (context, card) {
        if (card == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Card belum tersedia di HP ini. Tunggu sinkron, atau card sudah dihapus.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        final teamId = card['team_id'] as String;
        return Live<String?>(
          stream: () => cardRepo.watchMyRole(cardId, teamId),
          builder: (context, role) => _CardView(card: card, role: role),
        );
      },
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({required this.card, required this.role});

  final Map<String, dynamic> card;

  /// 'anggota', 'tamu', 'pembimbing', atau null (akses sudah dicabut).
  final String? role;

  String get _cardId => card['id'] as String;
  String get _teamId => card['team_id'] as String;

  Future<void> _invite(BuildContext context, String kind) async {
    String? token;
    final ok = await runAction(
      context,
      () async => token = await cardRepo.createCardInvite(teamId: _teamId, cardId: _cardId, kind: kind),
    );
    if (!ok || token == null || !context.mounted) return;
    final label = kind == 'pembimbing' ? 'pembimbing' : 'tamu';
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Undangan $label'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SelectableText(token!, style: const TextStyle(fontFamily: 'monospace')),
            const SizedBox(height: 12),
            Text(
              'Kirim token ini ke $label lewat WA. Penerima membuka Tim > + > Pakai token undangan. '
              'Token hanya bisa dipakai satu orang dan berlaku 7 hari.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: token!));
              if (dialogContext.mounted) Navigator.pop(dialogContext);
              if (context.mounted) showMessage(context, 'Token disalin');
            },
            child: const Text('Salin'),
          ),
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final archived = card['archived_at'] != null;
    final pinned = (card['pinned'] as int? ?? 0) == 1;
    final isMember = role == 'anggota';
    final canWrite = (isMember || role == 'tamu') && !archived;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(card['title'] as String),
          actions: [
            IconButton(
              tooltip: pinned ? 'Lepas pin' : 'Pin ke beranda',
              icon: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
              onPressed: () => runAction(context, () => cardRepo.setPinned(_cardId, _teamId, !pinned)),
            ),
            if (isMember || role == 'tamu')
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'archive') {
                    runAction(context, () => cardRepo.setArchived(_cardId, !archived));
                  } else if (value == 'invite_pembimbing') {
                    _invite(context, 'pembimbing');
                  } else if (value == 'invite_tamu') {
                    _invite(context, 'tamu');
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(archived ? 'Pulihkan dari arsip' : 'Arsipkan card'),
                  ),
                  if (isMember && !archived) ...[
                    const PopupMenuItem(value: 'invite_pembimbing', child: Text('Undang pembimbing')),
                    const PopupMenuItem(value: 'invite_tamu', child: Text('Undang tamu (anggota khusus lomba ini)')),
                  ],
                ],
              ),
          ],
          bottom: const TabBar(
            tabs: [Tab(text: 'Ringkasan'), Tab(text: 'To-do'), Tab(text: 'Catatan')],
          ),
        ),
        body: Column(
          children: [
            if (archived)
              MaterialBanner(
                content: const Text('Card ini diarsipkan dan hanya bisa dibaca.'),
                actions: [
                  if (isMember || role == 'tamu')
                    TextButton(
                      onPressed: () => runAction(context, () => cardRepo.setArchived(_cardId, false)),
                      child: const Text('Pulihkan'),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              )
            else if (role == 'pembimbing')
              const MaterialBanner(
                content: Text('Kamu pembimbing lomba ini: bisa membaca dan memberi masukan di tab Catatan.'),
                actions: [SizedBox.shrink()],
              )
            else if (role == null)
              const MaterialBanner(
                content: Text('Aksesmu ke card ini sudah tidak aktif.'),
                actions: [SizedBox.shrink()],
              ),
            Expanded(
              child: TabBarView(
                children: [
                  _SummaryTab(card: card, readOnly: !canWrite, canManagePeople: isMember && !archived),
                  _TasksTab(cardId: _cardId, teamId: _teamId, readOnly: !canWrite),
                  _NotesTab(
                    cardId: _cardId,
                    teamId: _teamId,
                    readOnly: archived || role == null,
                    advisorMode: role == 'pembimbing',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Ringkasan
// ---------------------------------------------------------------------------

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({required this.card, required this.readOnly, required this.canManagePeople});

  final Map<String, dynamic> card;
  final bool readOnly;
  final bool canManagePeople;

  String get _cardId => card['id'] as String;

  Future<void> _editField(BuildContext context, String column, String title) async {
    final value = await askText(
      context,
      title: title,
      initial: card[column] as String?,
      maxLines: column == 'guidebook_url' ? 1 : 4,
    );
    if (value == null || !context.mounted) return;
    await runAction(context, () => cardRepo.updateFields(_cardId, {column: value}));
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (status != 'selesai') {
      await runAction(context, () => cardRepo.setStatus(_cardId, status));
      return;
    }
    final result = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Hasil lomba'),
        children: [
          for (final e in cardResultLabels.entries)
            SimpleDialogOption(onPressed: () => Navigator.pop(context, e.key), child: Text(e.value)),
        ],
      ),
    );
    if (result == null || !context.mounted) return;
    int? rank;
    if (result == 'juara') {
      final text = await askText(context, title: 'Juara berapa?', label: 'Angka, mis. 1');
      rank = int.tryParse(text ?? '');
      if (!context.mounted) return;
    }
    await runAction(context, () => cardRepo.setStatus(_cardId, 'selesai', result: result, rank: rank));
  }

  Future<void> _addStage(BuildContext context) async {
    final title = await askText(context, title: 'Tahap baru', label: 'Mis. Pengumpulan abstrak', confirm: 'Lanjut');
    if (title == null || !context.mounted) return;
    final date = await showDatePicker(
      context: context,
      helpText: 'Deadline tahap (boleh dilewati)',
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (!context.mounted) return;
    // Deadline dianggap akhir hari (23.59 waktu HP).
    final due = date == null ? null : DateTime(date.year, date.month, date.day, 23, 59);
    await runAction(
      context,
      () => taskRepo.addStage(cardId: _cardId, teamId: card['team_id'] as String, title: title, dueAt: due),
    );
  }

  Widget _field(BuildContext context, String column, String label, String empty) {
    final value = card[column] as String?;
    return ListTile(
      title: Text(label),
      subtitle: Text(value == null || value.isEmpty ? empty : value),
      trailing: readOnly ? null : const Icon(Icons.edit_outlined, size: 20),
      onTap: readOnly ? null : () => _editField(context, column, label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = card['status'] as String? ?? 'diincar';
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Live<Rows>(
          stream: () => taskRepo.watchStages(_cardId),
          builder: (context, stages) => Live<Rows>(
            stream: () => taskRepo.watchTasks(_cardId),
            builder: (context, tasks) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ProgressPanel(progress: computeProgress(stages: stages, tasks: tasks)),
                const SectionHeader('Status'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final e in cardStatusLabels.entries)
                        ChoiceChip(
                          label: Text(e.value),
                          selected: status == e.key,
                          onSelected: readOnly || status == e.key ? null : (_) => _changeStatus(context, e.key),
                        ),
                    ],
                  ),
                ),
                if (status == 'selesai' && card['result'] != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                    child: Text(
                      'Hasil: ${cardResultLabels[card['result']]}'
                      '${card['result_rank'] != null ? ' ${card['result_rank']}' : ''}',
                    ),
                  ),
                const SectionHeader('Objektif'),
                _field(context, 'target', 'Target', 'Mis. lolos final, juara 1'),
                _field(context, 'main_idea', 'Ide atau judul utama', 'Satu kalimat'),
                _field(context, 'criteria', 'Kriteria penilaian', 'Salin dari guidebook'),
                _field(context, 'organizer', 'Penyelenggara', '-'),
                _field(context, 'guidebook_url', 'Link guidebook', '-'),
                SectionHeader(
                  'Timeline tahapan',
                  trailing: readOnly
                      ? null
                      : TextButton.icon(
                          onPressed: () => _addStage(context),
                          icon: const Icon(Icons.add),
                          label: const Text('Tahap'),
                        ),
                ),
                if (stages.isEmpty) const EmptyHint('Belum ada tahap. Tambahkan dari guidebook lomba.'),
                for (final s in stages) _StageTile(stage: s, readOnly: readOnly),
                _PeopleSection(cardId: _cardId, canManage: canManagePeople),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Pembimbing dan tamu (anggota khusus lomba ini).
class _PeopleSection extends StatelessWidget {
  const _PeopleSection({required this.cardId, required this.canManage});

  final String cardId;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: () => cardRepo.watchCardPeople(cardId),
      builder: (context, people) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeader('Pembimbing dan tamu'),
          if (people.isEmpty)
            EmptyHint(canManage
                ? 'Belum ada. Undang lewat menu di kanan atas.'
                : 'Belum ada pembimbing atau tamu.'),
          for (final p in people)
            ListTile(
              leading: Icon(p['role'] == 'pembimbing' ? Icons.school_outlined : Icons.person_add_alt),
              title: Text(p['display_name'] as String? ?? 'Pengguna'),
              subtitle: Text(p['role'] == 'pembimbing' ? 'Pembimbing' : 'Tamu (anggota khusus lomba ini)'),
              trailing: canManage
                  ? IconButton(
                      tooltip: 'Cabut akses',
                      icon: const Icon(Icons.person_remove_outlined),
                      onPressed: () async {
                        final ok = await confirmDialog(
                          context,
                          title: 'Cabut akses ${p['display_name'] ?? ''}?',
                          message: 'Tugas tamu yang belum selesai menjadi belum ditugaskan.',
                          confirm: 'Cabut',
                        );
                        if (ok && context.mounted) {
                          await runAction(context, () => cardRepo.removeCardAccess(p['id'] as String));
                        }
                      },
                    )
                  : null,
            ),
        ],
      ),
    );
  }
}

class _ProgressPanel extends StatelessWidget {
  const _ProgressPanel({required this.progress});

  final CardProgress progress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final due = progress.stageDue;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              progress.stageTitle == null ? 'Belum ada tahap aktif' : 'Tahap: ${progress.stageTitle}',
              style: text.titleMedium,
            ),
            if (due != null) Text('Deadline ${formatDate(due)} (${relativeDays(due)})'),
            const SizedBox(height: 8),
            Text('${progress.doneInStage} dari ${progress.totalInStage} tugas tahap ini selesai'),
            if (progress.overdueCount > 0)
              Text('${progress.overdueCount} tugas lewat tenggat', style: TextStyle(color: scheme.error)),
            if (progress.missingRequirements > 0)
              Text(
                '${progress.missingRequirements} persyaratan belum ada lampirannya',
                style: TextStyle(color: scheme.error),
              ),
          ],
        ),
      ),
    );
  }
}

class _StageTile extends StatelessWidget {
  const _StageTile({required this.stage, required this.readOnly});

  final Map<String, dynamic> stage;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    return ListTile(
      leading: Icon(
        outcome == 'lolos'
            ? Icons.check_circle_outline
            : outcome == 'gugur'
                ? Icons.cancel_outlined
                : Icons.radio_button_unchecked,
      ),
      title: Text(stage['title'] as String),
      subtitle: Text([
        if (due != null) '${formatDate(due)} · ${relativeDays(due)}',
        if (outcome != null) stageOutcomeLabels[outcome] ?? outcome,
      ].join(' · ')),
      trailing: readOnly
          ? null
          : PopupMenuButton<String>(
              onSelected: (value) => runAction(
                context,
                () => taskRepo.setStageOutcome(stage['id'] as String, value == 'reset' ? null : value),
              ),
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'lolos', child: Text('Tandai lolos')),
                PopupMenuItem(value: 'gugur', child: Text('Tandai gugur')),
                PopupMenuItem(value: 'reset', child: Text('Belum ada hasil')),
              ],
            ),
    );
  }
}

// ---------------------------------------------------------------------------
// To-do per kategori
// ---------------------------------------------------------------------------

class _TasksTab extends StatelessWidget {
  const _TasksTab({required this.cardId, required this.teamId, required this.readOnly});

  final String cardId;
  final String teamId;
  final bool readOnly;

  Future<void> _addTask(BuildContext context, Rows categories, Rows members) async {
    final result = await showDialog<_NewTask>(
      context: context,
      builder: (_) => _NewTaskDialog(categories: categories, members: members),
    );
    if (result == null || !context.mounted) return;
    await runAction(
      context,
      () => taskRepo.addTask(
        cardId: cardId,
        teamId: teamId,
        title: result.title,
        categoryId: result.categoryId,
        assigneeId: result.assigneeId,
        dueAt: result.dueAt,
      ),
    );
  }

  Future<void> _taskActions(BuildContext context, Map<String, dynamic> task, Rows members) async {
    final requiresAttachment = (task['requires_attachment'] as int? ?? 0) == 1;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (requiresAttachment && task['done_at'] == null)
              ListTile(
                leading: const Icon(Icons.link),
                title: const Text('Lampirkan link (mis. Google Drive)'),
                onTap: () => Navigator.pop(sheetContext, 'attach'),
              ),
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: const Text('Tugaskan ke...'),
              onTap: () => Navigator.pop(sheetContext, 'assign'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Hapus tugas'),
              onTap: () => Navigator.pop(sheetContext, 'delete'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;

    if (action == 'attach') {
      final url = await askText(context, title: 'Link lampiran', label: 'https://...', confirm: 'Lampirkan');
      if (url == null || !context.mounted) return;
      await runAction(
        context,
        () => fileRepo.attachLink(
          cardId: cardId,
          teamId: teamId,
          title: task['title'] as String,
          url: url,
          category: 'administrasi',
          taskId: task['id'] as String,
        ),
      );
    } else if (action == 'assign') {
      final picked = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Tugaskan ke'),
          children: [
            SimpleDialogOption(onPressed: () => Navigator.pop(context, ''), child: const Text('Belum ditugaskan')),
            for (final m in members)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, m['user_id'] as String),
                child: Text(_personLabel(m)),
              ),
          ],
        ),
      );
      if (picked == null || !context.mounted) return;
      await runAction(context, () => taskRepo.assign(task['id'] as String, picked.isEmpty ? null : picked));
    } else if (action == 'delete') {
      final ok = await confirmDialog(
        context,
        title: 'Hapus tugas?',
        message: '"${task['title']}" akan dihapus dari card ini.',
        confirm: 'Hapus',
      );
      if (ok && context.mounted) await runAction(context, () => taskRepo.softDelete(task['id'] as String));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: () => taskRepo.watchCategories(cardId),
      builder: (context, categories) => Live<Rows>(
        stream: () => taskRepo.watchAssignable(cardId, teamId),
        builder: (context, members) {
          return Live<Rows>(
            stream: () => taskRepo.watchTasks(cardId),
            builder: (context, tasks) {
              final groups = <String?, List<Map<String, dynamic>>>{};
              for (final t in tasks) {
                groups.putIfAbsent(t['category_id'] as String?, () => []).add(t);
              }
              return Scaffold(
                body: ListView(
                  padding: const EdgeInsets.only(bottom: 88),
                  children: [
                    for (final c in categories) ...[
                      SectionHeader(c['name'] as String),
                      if ((groups[c['id']] ?? const []).isEmpty) const EmptyHint('Belum ada tugas.'),
                      for (final t in groups[c['id']] ?? const <Map<String, dynamic>>[])
                        _TaskTile(
                          task: t,
                          readOnly: readOnly,
                          onMore: () => _taskActions(context, t, members),
                        ),
                    ],
                    if ((groups[null] ?? const []).isNotEmpty) ...[
                      const SectionHeader('Tanpa kategori'),
                      for (final t in groups[null]!)
                        _TaskTile(task: t, readOnly: readOnly, onMore: () => _taskActions(context, t, members)),
                    ],
                  ],
                ),
                floatingActionButton: readOnly
                    ? null
                    : FloatingActionButton(
                        heroTag: 'task-fab-$cardId',
                        tooltip: 'Tambah tugas',
                        onPressed: () => _addTask(context, categories, members),
                        child: const Icon(Icons.add_task),
                      ),
              );
            },
          );
        },
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({required this.task, required this.readOnly, required this.onMore});

  final Map<String, dynamic> task;
  final bool readOnly;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final done = task['done_at'] != null;
    final requiresAttachment = (task['requires_attachment'] as int? ?? 0) == 1;
    final due = parseTime(task['due_at']);
    final details = [
      if (task['assignee_name'] != null) task['assignee_name'] as String else 'Belum ditugaskan',
      if (due != null) relativeDays(due),
      if (requiresAttachment && !done) 'perlu lampiran',
    ].join(' · ');
    return CheckboxListTile(
      value: done,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(
        task['title'] as String,
        style: done ? const TextStyle(decoration: TextDecoration.lineThrough) : null,
      ),
      subtitle: Text(details),
      secondary: readOnly ? null : IconButton(icon: const Icon(Icons.more_vert), onPressed: onMore),
      // Persyaratan selesai lewat lampiran, bukan dicentang manual.
      onChanged: readOnly || (requiresAttachment && !done)
          ? null
          : (v) => runAction(context, () => taskRepo.setDone(task['id'] as String, v ?? false)),
    );
  }
}

class _NewTask {
  const _NewTask(this.title, this.categoryId, this.assigneeId, this.dueAt);

  final String title;
  final String? categoryId;
  final String? assigneeId;
  final DateTime? dueAt;
}

class _NewTaskDialog extends StatefulWidget {
  const _NewTaskDialog({required this.categories, required this.members});

  final Rows categories;
  final Rows members;

  @override
  State<_NewTaskDialog> createState() => _NewTaskDialogState();
}

class _NewTaskDialogState extends State<_NewTaskDialog> {
  final _title = TextEditingController();
  String? _categoryId;
  String? _assigneeId;
  DateTime? _due;

  @override
  void initState() {
    super.initState();
    // Default: kategori kedua (setelah Administrasi), tugas untuk diri sendiri.
    final cats = widget.categories;
    if (cats.isNotEmpty) {
      _categoryId = (cats.length > 1 && cats.first['name'] == adminCategory ? cats[1] : cats.first)['id'] as String;
    }
    if (widget.members.any((m) => m['user_id'] == currentUserId)) {
      _assigneeId = currentUserId;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (date != null) setState(() => _due = DateTime(date.year, date.month, date.day, 23, 59));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Tugas baru'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Apa yang harus dikerjakan?'),
            ),
            const SizedBox(height: 16),
            const Text('Kategori'),
            DropdownButton<String?>(
              value: _categoryId,
              isExpanded: true,
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Tanpa kategori')),
                for (final c in widget.categories)
                  DropdownMenuItem<String?>(value: c['id'] as String, child: Text(c['name'] as String)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
            const SizedBox(height: 8),
            const Text('Penanggung jawab'),
            DropdownButton<String?>(
              value: _assigneeId,
              isExpanded: true,
              items: [
                const DropdownMenuItem<String?>(value: null, child: Text('Belum ditugaskan')),
                for (final m in widget.members)
                  DropdownMenuItem<String?>(
                    value: m['user_id'] as String,
                    child: Text(_personLabel(m)),
                  ),
              ],
              onChanged: (v) => setState(() => _assigneeId = v),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.event),
              label: Text(_due == null ? 'Tambah tenggat' : 'Tenggat: ${formatDate(_due)}'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            final title = _title.text.trim();
            if (title.isEmpty) return;
            Navigator.pop(context, _NewTask(title, _categoryId, _assigneeId, _due));
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Catatan dan keputusan
// ---------------------------------------------------------------------------

class _NotesTab extends StatefulWidget {
  const _NotesTab({
    required this.cardId,
    required this.teamId,
    required this.readOnly,
    required this.advisorMode,
  });

  final String cardId;
  final String teamId;
  final bool readOnly;

  /// Pembimbing hanya menulis komentar/masukan dan tidak menyematkan.
  final bool advisorMode;

  @override
  State<_NotesTab> createState() => _NotesTabState();
}

class _NotesTabState extends State<_NotesTab> {
  final _body = TextEditingController();
  late String _kind = _kinds.first;

  List<String> get _kinds => widget.advisorMode ? const ['masukan', 'komentar'] : const ['catatan', 'keputusan'];

  @override
  void dispose() {
    _body.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: widget.cardId, teamId: widget.teamId, kind: _kind, body: body),
    );
    if (ok && mounted) {
      _body.clear();
      setState(() => _kind = _kinds.first);
    }
  }

  Future<void> _noteActions(Map<String, dynamic> note) async {
    final pinned = note['pinned_at'] != null;
    final mine = note['author_id'] == currentUserId;
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!widget.advisorMode)
              ListTile(
                leading: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined),
                title: Text(pinned ? 'Lepas sematan' : 'Sematkan di atas'),
                onTap: () => Navigator.pop(sheetContext, 'pin'),
              ),
            if (mine)
              ListTile(
                leading: const Icon(Icons.delete_outline),
                title: const Text('Hapus catatanku'),
                onTap: () => Navigator.pop(sheetContext, 'delete'),
              ),
          ],
        ),
      ),
    );
    if (!mounted || action == null) return;
    final id = note['id'] as String;
    if (action == 'pin') {
      await runAction(context, () => noteRepo.setPinned(id, !pinned));
    } else if (action == 'delete') {
      await runAction(context, () => noteRepo.softDelete(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Expanded(
          child: Live<Rows>(
            stream: () => noteRepo.watchNotes(widget.cardId),
            builder: (context, notes) {
              if (notes.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Catat hasil rapat dan keputusan di sini supaya tidak hilang di grup chat.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: notes.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final n = notes[i];
                  final isDecision = n['kind'] == 'keputusan';
                  return ListTile(
                    leading: Icon(
                      n['pinned_at'] != null
                          ? Icons.push_pin
                          : isDecision
                              ? Icons.gavel_outlined
                              : Icons.notes_outlined,
                      color: isDecision ? scheme.primary : null,
                    ),
                    title: Text(n['body'] as String),
                    subtitle: Text(
                      '${noteKindLabels[n['kind']] ?? ''} · ${n['author_name'] ?? 'Pengguna terhapus'} · '
                      '${formatDate(parseTime(n['created_at']), withTime: true)}',
                    ),
                    onLongPress: widget.readOnly ? null : () => _noteActions(n),
                  );
                },
              );
            },
          ),
        ),
        if (!widget.readOnly)
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final kind in _kinds)
                        ChoiceChip(
                          label: Text(noteKindLabels[kind]!),
                          selected: _kind == kind,
                          onSelected: (_) => setState(() => _kind = kind),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _body,
                          minLines: 1,
                          maxLines: 4,
                          textCapitalization: TextCapitalization.sentences,
                          decoration: InputDecoration(
                            hintText: switch (_kind) {
                              'keputusan' => 'Apa yang diputuskan?',
                              'masukan' => 'Masukan untuk tim...',
                              'komentar' => 'Tulis komentar...',
                              _ => 'Tulis catatan...',
                            },
                          ),
                        ),
                      ),
                      IconButton(onPressed: _send, icon: const Icon(Icons.send), tooltip: 'Kirim'),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

String _personLabel(Map<String, dynamic> person) {
  final name = person['display_name'] as String? ?? 'Pengguna';
  return person['kind'] == 'tamu' ? '$name (tamu)' : name;
}

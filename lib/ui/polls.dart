import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../services/device_actions.dart';
import 'kit.dart';
import 'parts.dart';
import 'theme.dart';
import 'widgets.dart';

/// Ajakan ketemu: 2–4 pilihan waktu, anggota memilih (boleh lebih dari satu),
/// lalu satu waktu ditetapkan. Khusus anggota tim, sesuai aturan di server.
class PollsSection extends StatelessWidget {
  const PollsSection({super.key, required this.cardId, required this.teamId, required this.canEdit});

  final String cardId;
  final String teamId;
  final bool canEdit;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => pollRepo.watchPolls(cardId),
      builder: (context, polls) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SectionTitle(
          'Ajakan ketemu',
          count: polls.isEmpty ? null : polls.length,
          action: canEdit ? '+ Ajakan' : null,
          onAction: canEdit ? () => _newPoll(context) : null,
        ),
        if (polls.isEmpty)
          Text(
            canEdit
                ? 'Jadwal sering nabrak? Ajukan 2–4 pilihan waktu, biar tim memilih yang bisa.'
                : 'Belum ada ajakan ketemu.',
            style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
          )
        else
          for (final poll in polls)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PollCard(poll: poll, teamId: teamId, canEdit: canEdit),
            ),
      ]),
    );
  }

  Future<void> _newPoll(BuildContext context) async {
    await showHihuSheet<void>(context, builder: (_) => _NewPollSheet(cardId: cardId, teamId: teamId));
  }
}

class _PollCard extends StatelessWidget {
  const _PollCard({required this.poll, required this.teamId, required this.canEdit});

  final Map<String, dynamic> poll;
  final String teamId;
  final bool canEdit;

  String get _id => poll['id'] as String;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final decided = parseTime(poll['decided_at']);
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
      child: Live<Rows>(
        stream: () => pollRepo.watchOptions(_id),
        builder: (context, options) {
          final top = options.fold<int>(0, (m, o) => asInt(o['votes']) > m ? asInt(o['votes']) : m);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(poll['title'] as String? ?? 'Ajakan ketemu', style: context.tt.titleMedium),
                  Text(
                    decided != null
                        ? 'Disepakati: ${formatDate(decided, withTime: true)}'
                        : 'Ketuk waktu yang kamu bisa${poll['creator_name'] == null ? '' : ' · dari ${poll['creator_name']}'}',
                    style: context.tt.bodySmall?.copyWith(color: decided != null ? hc.tone(Tone.lime).ink : hc.ink3),
                  ),
                ]),
              ),
              if (canEdit)
                CircleIconButton(
                  icon: Icons.more_horiz_rounded,
                  tooltip: 'Pilihan ajakan',
                  size: 40,
                  onPressed: () => _options(context, options),
                ),
            ]),
            const SizedBox(height: 8),
            for (final o in options)
              _OptionRow(
                option: o,
                leading: top > 0 && asInt(o['votes']) == top,
                decided: poll['decided_option_id'] == o['id'],
                onTap: !canEdit || decided != null
                    ? null
                    : () => runAction(context, () => pollRepo.toggleVote(pollId: _id, optionId: o['id'] as String, teamId: teamId)),
              ),
            if (decided != null) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: PillButton(
                  label: 'Tambah ke kalender',
                  icon: Icons.event_rounded,
                  kind: PillKind.soft,
                  onPressed: () => runAction(
                    context,
                    () => addToCalendar(title: poll['title'] as String? ?? 'Ketemu tim', start: decided),
                  ),
                ),
              ),
            ],
          ]);
        },
      ),
    );
  }

  Future<void> _options(BuildContext context, Rows options) async {
    final mine = poll['created_by'] == currentUserId;
    final decided = poll['decided_option_id'] != null;
    final choice = await showOptionsSheet<String>(
      context,
      title: poll['title'] as String? ?? 'Ajakan ketemu',
      options: [
        if (!decided && options.isNotEmpty)
          const SheetOption('decide', 'Tetapkan waktu', Icons.event_available_rounded, tone: Tone.lime),
        if (decided) const SheetOption('reopen', 'Buka lagi pilihan', Icons.how_to_vote_rounded, tone: Tone.blue),
        if (mine) const SheetOption('delete', 'Hapus ajakan', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'decide':
        final picked = await showOptionsSheet<String>(
          context,
          title: 'Waktu yang disepakati',
          options: [
            for (final o in options)
              SheetOption(
                o['id'] as String,
                formatDate(parseTime(o['starts_at']), withTime: true),
                Icons.schedule_rounded,
                subtitle: '${asInt(o['votes'])} bisa',
                tone: Tone.lime,
              ),
          ],
        );
        if (picked != null && context.mounted) {
          await runAction(context, () => pollRepo.decide(_id, picked), success: 'Waktu ditetapkan');
        }
      case 'reopen':
        await runAction(context, () => pollRepo.decide(_id, null));
      case 'delete':
        final ok = await confirmDialog(context, title: 'Hapus ajakan ini?', message: 'Pilihan dan suara ikut terhapus.', confirm: 'Hapus');
        if (ok && context.mounted) await runAction(context, () => pollRepo.delete(_id), success: 'Ajakan dihapus');
    }
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({required this.option, required this.leading, required this.decided, required this.onTap});

  final Map<String, dynamic> option;
  final bool leading;
  final bool decided;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final mine = asInt(option['mine']) == 1;
    final votes = asInt(option['votes']);
    final voters = option['voters'] as String?;
    return Pressable(
      onTap: onTap,
      semanticLabel: '${formatDate(parseTime(option['starts_at']), withTime: true)}, $votes bisa${mine ? ', termasuk kamu' : ''}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          CheckCircle(checked: mine || decided, onChanged: onTap == null ? null : (_) => onTap!()),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                formatDate(parseTime(option['starts_at']), withTime: true),
                style: context.tt.titleSmall?.copyWith(fontWeight: leading ? FontWeight.w800 : null),
              ),
              if (voters != null && voters.isNotEmpty)
                Text(voters, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          Tag('$votes bisa', tone: leading ? Tone.lime : Tone.neutral, strong: leading),
          const SizedBox(width: 8),
        ]),
      ),
    );
  }
}

class _NewPollSheet extends StatefulWidget {
  const _NewPollSheet({required this.cardId, required this.teamId});

  final String cardId;
  final String teamId;

  @override
  State<_NewPollSheet> createState() => _NewPollSheetState();
}

class _NewPollSheetState extends State<_NewPollSheet> {
  final _title = TextEditingController(text: 'Rapat tim');
  final _times = <DateTime>[];
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _addTime() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      helpText: 'Tanggal',
      initialDate: now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 180)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 19, minute: 0), helpText: 'Jam');
    if (time == null || !mounted) return;
    final at = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    if (_times.any((t) => t.isAtSameMomentAs(at))) return;
    setState(() => _times
      ..add(at)
      ..sort());
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => pollRepo.create(
        cardId: widget.cardId,
        teamId: widget.teamId,
        title: _title.text.trim().isEmpty ? 'Rapat tim' : _title.text.trim(),
        options: _times,
      ),
      success: 'Ajakan dibuat',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: 'Ajakan ketemu',
      message: 'Ajukan 2–4 pilihan waktu. Setiap anggota menandai waktu yang mereka bisa.',
      children: [
        TextField(
          controller: _title,
          textCapitalization: TextCapitalization.sentences,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Judul', hint: 'Mis. Rapat bab 3'),
        ),
        const SizedBox(height: 14),
        for (final t in _times)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              radius: 20,
              child: Row(children: [
                const Icon(Icons.schedule_rounded, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(formatDate(t, withTime: true), style: context.tt.titleSmall)),
                CircleIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Hapus pilihan ini',
                  size: 36,
                  onPressed: () => setState(() => _times.remove(t)),
                ),
              ]),
            ),
          ),
        if (_times.length < 4)
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(label: 'Tambah waktu', icon: Icons.add_rounded, kind: PillKind.soft, onPressed: _addTime),
          ),
      ],
      actions: [
        PillButton(
          label: 'Buat ajakan',
          icon: Icons.how_to_vote_rounded,
          kind: PillKind.accent,
          large: true,
          expand: true,
          busy: _busy,
          onPressed: _times.length >= 2 ? _create : null,
        ),
      ],
    );
  }
}

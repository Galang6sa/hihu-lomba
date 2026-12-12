import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../services/phone_calendar.dart';
import 'kit.dart';
import 'theme.dart';

/// Tambah tahap dan tugas ke kalender HP: pilih beberapa atau semua sekaligus.
/// [cardId] null = semua lomba aktif (tahap) ditambah tugasku.
Future<void> addToPhoneCalendarFlow(BuildContext context, {String? cardId}) async {
  if (!canUsePhoneCalendar) {
    showMessage(context, 'Tambah ke kalender HP hanya tersedia di Android.');
    return;
  }
  final rows = await timelineRepo.watch(cardId: cardId).first;
  if (!context.mounted) return;
  final from = DateTime.now().subtract(const Duration(days: 1));
  final items = rows.where((r) {
    final due = parseTime(r['due_at']);
    return due != null && due.isAfter(from) && r['done_at'] == null && r['outcome'] == null;
  }).toList();
  if (items.isEmpty) {
    showMessage(context, 'Belum ada jadwal bertanggal yang akan datang.');
    return;
  }
  await showHihuSheet<void>(context, builder: (_) => _CalendarSheet(items: items, showLomba: cardId == null));
}

const _settingCalendar = 'kalender_hp';

class _CalendarSheet extends StatefulWidget {
  const _CalendarSheet({required this.items, required this.showLomba});

  final List<Map<String, dynamic>> items;
  final bool showLomba;

  @override
  State<_CalendarSheet> createState() => _CalendarSheetState();
}

class _CalendarSheetState extends State<_CalendarSheet> {
  // Bawaan: semua tahap dan tugasku.
  late final Set<String> _picked = {
    for (final r in widget.items)
      if (r['type'] == 'tahap' || r['assignee_id'] == currentUserId) _key(r),
  };
  int? _reminder = 24 * 60;
  bool _busy = false;

  String _key(Map<String, dynamic> r) => '${r['type']}:${r['id']}';

  Future<PhoneCalendar?> _pickCalendar() async {
    final calendars = await phoneCalendars();
    if (!mounted) return null;
    if (calendars.isEmpty) {
      showMessage(context, 'Tidak ada kalender yang bisa diisi. Tambahkan akun Google di Pengaturan HP.');
      return null;
    }
    final saved = int.tryParse(await accountRepo.getSetting(_settingCalendar) ?? '');
    final known = calendars.where((c) => c.id == saved).firstOrNull;
    if (known != null) return known;
    if (calendars.length == 1) return calendars.first;
    calendars.sort((a, b) => (b.primary ? 1 : 0) - (a.primary ? 1 : 0));
    if (!mounted) return null;
    final id = await showOptionsSheet<int>(
      context,
      title: 'Simpan ke kalender mana?',
      options: [
        for (final c in calendars)
          SheetOption(c.id, c.name, Icons.event_rounded, subtitle: c.account, tone: c.primary ? Tone.blue : Tone.neutral),
      ],
    );
    if (id == null) return null;
    await accountRepo.setSetting(_settingCalendar, '$id');
    return calendars.firstWhere((c) => c.id == id);
  }

  Future<void> _add() async {
    final chosen = widget.items.where((r) => _picked.contains(_key(r))).toList();
    if (chosen.isEmpty) return;
    setState(() => _busy = true);
    try {
      final allowed = await requestCalendarPermission();
      if (!mounted) return;
      if (!allowed) {
        showMessage(context, 'Izin kalender ditolak. Bisa diizinkan lagi di Pengaturan HP > Aplikasi > Hihu Lomba.');
        return;
      }
      final calendar = await _pickCalendar();
      if (calendar == null || !mounted) return;
      final events = [
        for (final r in chosen)
          calendarEventFor(
            key: _key(r),
            title: r['type'] == 'tahap' ? '${r['title']} · ${r['card_title']}' : 'Tugas: ${r['title']}',
            lomba: r['card_title'] as String? ?? 'Lomba',
            start: parseTime(r['starts_at']),
            due: parseTime(r['due_at'])!,
            reminderMinutes: _reminder,
          ),
      ];
      final (added, updated) = await addToPhoneCalendar(calendar.id, events);
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      Navigator.pop(context);
      final parts = [if (added > 0) '$added ditambahkan', if (updated > 0) '$updated diperbarui'];
      showMessage(context, 'Kalender ${calendar.name}: ${parts.isEmpty ? 'tidak ada yang berubah' : parts.join(', ')}');
    } on PlatformException catch (e) {
      if (mounted) showMessage(context, e.message ?? 'Gagal menulis ke kalender');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final all = _picked.length == widget.items.length;
    return SheetBody(
      title: 'Tambah ke kalender HP',
      message: 'Pilih jadwalnya. Menambah ulang hanya memperbarui acara yang sama, tidak dobel.',
      children: [
        Row(children: [
          Expanded(child: Text('${_picked.length} dari ${widget.items.length} dipilih', style: context.tt.labelLarge)),
          TextButton(
            onPressed: () => setState(() {
              if (all) {
                _picked.clear();
              } else {
                _picked.addAll(widget.items.map(_key));
              }
            }),
            child: Text(all ? 'Kosongkan' : 'Pilih semua'),
          ),
        ]),
        for (final r in widget.items)
          Builder(builder: (context) {
            final key = _key(r);
            final stage = r['type'] == 'tahap';
            final due = parseTime(r['due_at'])!;
            final start = parseTime(r['starts_at']);
            return Pressable(
              onTap: () => setState(() {
                if (!_picked.remove(key)) _picked.add(key);
              }),
              semanticLabel: r['title'] as String?,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(children: [
                  Icon(
                    _picked.contains(key) ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                    color: _picked.contains(key) ? hc.tone(Tone.blue).strong : hc.ink3,
                  ),
                  const SizedBox(width: 10),
                  IconTile(stage ? Icons.flag_rounded : Icons.task_alt_rounded, tone: stage ? Tone.blue : Tone.lime, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(r['title'] as String? ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                      Text(
                        [
                          if (widget.showLomba || !stage) r['card_title'] as String? ?? '',
                          stage && start != null ? formatPeriod(start, due) : formatDate(due, withTime: due.hour != 23),
                          if (!stage && r['assignee_name'] != null)
                            r['assignee_id'] == currentUserId ? 'kamu' : r['assignee_name'] as String,
                        ].where((x) => x.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                      ),
                    ]),
                  ),
                ]),
              ),
            );
          }),
        const SizedBox(height: 12),
        Text('Pengingat di kalender', style: context.tt.labelLarge),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (label, minutes) in const [('Tanpa', null), ('1 jam sebelum', 60), ('1 hari sebelum', 1440)])
            ChoicePill(label: label, selected: _reminder == minutes, onTap: () => setState(() => _reminder = minutes)),
        ]),
        const SizedBox(height: 16),
        PillButton(
          label: _picked.isEmpty ? 'Pilih jadwal dulu' : 'Tambah ${_picked.length} ke kalender',
          icon: Icons.event_available_rounded,
          kind: PillKind.primary,
          expand: true,
          busy: _busy,
          onPressed: _busy || _picked.isEmpty ? null : _add,
        ),
      ],
    );
  }
}

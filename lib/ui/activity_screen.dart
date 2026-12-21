import 'dart:async';

import 'package:flutter/material.dart';

import '../data/backend.dart' show currentUserId;
import '../data/repositories.dart';
import '../domain/labels.dart';
import 'card_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kapan layar Aktivitas terakhir dibuka (untuk titik merah di lonceng).
const settingActivitySeen = 'aktivitas_dilihat';

/// Item yang lebih baru dari waktu ini dianggap belum dilihat.
/// Belum pernah dibuka: hanya dua hari terakhir yang dihitung.
DateTime _seenOrDefault(String? seen) =>
    parseTime(seen) ?? DateTime.now().subtract(const Duration(days: 2));

bool _isNew(Map<String, dynamic> row, DateTime seen) => parseTime(row['at'])?.isAfter(seen) ?? false;

/// Lonceng di kanan atas Hari ini, dengan jumlah kabar yang belum dilihat.
class ActivityBell extends StatefulWidget {
  const ActivityBell({super.key});

  @override
  State<ActivityBell> createState() => _ActivityBellState();
}

class _ActivityBellState extends State<ActivityBell> {
  late final Stream<Rows> _feed = activityRepo.watchFeed();
  late final Stream<String?> _seen = accountRepo.watchSetting(settingActivitySeen);

  @override
  Widget build(BuildContext context) {
    // Error di sini cukup membuat lonceng tanpa angka; tidak perlu kartu error di header.
    return StreamBuilder<String?>(
      stream: _seen,
      builder: (context, seenSnap) => StreamBuilder<Rows>(
        stream: _feed,
        builder: (context, feedSnap) {
          final seen = _seenOrDefault(seenSnap.data);
          final unseen = (feedSnap.data ?? const []).where((r) => _isNew(r, seen)).length;
          return CircleIconButton(
            icon: unseen > 0 ? Icons.notifications_active_rounded : Icons.notifications_none_rounded,
            tooltip: unseen > 0 ? 'Aktivitas, $unseen baru' : 'Aktivitas',
            size: 44,
            badge: unseen,
            onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ActivityScreen())),
          );
        },
      ),
    );
  }
}

/// Riwayat kabar yang menyangkut aku: ditugaskan, disebut, review, catatan,
/// tugas selesai, dan berkas baru. Dari data di HP, jadi tetap terbuka offline.
class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  DateTime? _seenBefore;

  @override
  void initState() {
    super.initState();
    unawaited(_markSeen());
  }

  Future<void> _markSeen() async {
    final before = _seenOrDefault(await accountRepo.getSetting(settingActivitySeen));
    if (mounted) setState(() => _seenBefore = before);
    await accountRepo.setSetting(settingActivitySeen, DateTime.now().toUtc().toIso8601String());
  }

  Future<void> _open(Map<String, dynamic> r) {
    final cardId = r['card_id'] as String;
    final id = r['id'] as String?;
    return switch (r['type']) {
      'ditugaskan' || 'review' || 'selesai' => openCard(context, cardId, tab: cardTabTodo, focusTaskId: id),
      'disebut' || 'catatan' => openCard(context, cardId, tab: cardTabNotes),
      'berkas' => openCard(context, cardId, tab: cardTabFiles),
      _ => openCard(context, cardId),
    };
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Rows>(
          stream: activityRepo.watchFeed,
          builder: (context, rows) {
            final seen = _seenBefore;
            final groups = <String, List<Map<String, dynamic>>>{};
            for (final r in rows) {
              groups.putIfAbsent(_dayLabel(parseTime(r['at'])), () => []).add(r);
            }
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: CircleIconButton(
                      icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                ),
                const SizedBox(height: 10),
                Text('Aktivitas', style: context.tt.displayLarge),
                const SizedBox(height: 6),
                Text(
                  'Kabar dari tim selama 14 hari terakhir: tugas untukmu, sebutan, review, catatan, dan berkas.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.ink2),
                ),
                if (rows.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: EmptyState(
                      pose: Pose.tidur,
                      who: Cast.koko,
                      title: 'Belum ada kabar',
                      message: 'Saat rekan menugaskanmu, menyebut namamu, atau menambah berkas, kabarnya muncul di sini.',
                    ),
                  ),
                for (final entry in groups.entries) ...[
                  SectionTitle(entry.key, top: 20),
                  FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                    child: Column(children: [
                      for (var i = 0; i < entry.value.length; i++) ...[
                        if (i > 0) Divider(height: 1, indent: 58, color: hc.line),
                        _ActivityRow(
                          row: entry.value[i],
                          isNew: seen != null && _isNew(entry.value[i], seen),
                          onTap: () => _open(entry.value[i]),
                        ),
                      ],
                    ]),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Jam kejadian (mis. "21.30"); tanggalnya sudah ada di judul kelompok.
String _clock(DateTime? t) {
  if (t == null) return '';
  final l = t.toLocal();
  return '${l.hour.toString().padLeft(2, '0')}.${l.minute.toString().padLeft(2, '0')}';
}

String _dayLabel(DateTime? t) {
  if (t == null) return 'Lainnya';
  final now = DateTime.now();
  final day = DateTime(t.year, t.month, t.day);
  final today = DateTime(now.year, now.month, now.day);
  final diff = today.difference(day).inDays;
  if (diff == 0) return 'Hari ini';
  if (diff == 1) return 'Kemarin';
  return longDate(t);
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.row, required this.isNew, required this.onTap});

  final Map<String, dynamic> row;
  final bool isNew;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Avatar(row['who'] as String?, userId: row['who_id'] as String?, size: 36),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                activityLine(row),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: isNew ? context.tt.bodyMedium?.copyWith(fontWeight: FontWeight.w700) : context.tt.bodyMedium,
              ),
              const SizedBox(height: 2),
              Text(
                '${row['card_title'] ?? ''} · ${_clock(parseTime(row['at']))}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
              ),
            ]),
          ),
          if (isNew)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 6),
              child: Semantics(label: 'Baru', child: Dot(hc.tone(Tone.coral).strong)),
            ),
        ]),
      ),
    );
  }
}

/// Satu kalimat untuk satu kabar, dengan nama pelakunya.
String activityLine(Map<String, dynamic> r) {
  final who = r['who_id'] == currentUserId ? 'Kamu' : (r['who'] as String? ?? 'Seseorang');
  final text = (r['text'] as String? ?? '').replaceAll('\n', ' ').trim();
  return switch (r['type']) {
    'ditugaskan' => '$who memberimu tugas "$text"',
    'disebut' => '$who menyebutmu: $text',
    'review' => '$who minta kamu me-review "$text"',
    'catatan' => switch (r['sub']) {
        'keputusan' => '$who memutuskan: $text',
        'masukan' => '$who memberi masukan: $text',
        'komentar' => '$who berkomentar: $text',
        _ => '$who menulis: $text',
      },
    'selesai' => '$who menyelesaikan "$text"',
    'berkas' => '$who menambah berkas "$text"',
    _ => text,
  };
}

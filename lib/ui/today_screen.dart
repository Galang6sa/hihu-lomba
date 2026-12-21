import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/schedule.dart';
import '../domain/stages.dart';
import '../update/update_check.dart';
import 'activity_screen.dart';
import 'flows.dart';
import 'kit.dart';
import 'lomba_files.dart';
import 'mascot.dart';
import 'parts.dart';
import 'search_screen.dart';
import 'timeline_screen.dart';
import 'task_sheet.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Beranda "Hari ini": satu kalimat ringkasan dulu (yang paling penting di
/// posisi pertama, Serial Position Effect), lalu tugasku, deadline, dan card
/// yang di-pin. Setiap bagian dibatasi supaya mudah dipindai (Miller's Law).
class TodayScreen extends StatefulWidget {
  const TodayScreen({
    super.key,
    required this.update,
    required this.onUpdate,
    required this.onDismissUpdate,
    required this.onProfile,
  });

  final AvailableUpdate? update;
  final ValueChanged<AvailableUpdate> onUpdate;
  final VoidCallback onDismissUpdate;
  final VoidCallback onProfile;

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  static const _taskLimit = 5;
  bool _allTasks = false;

  Future<void> _toggle(Map<String, dynamic> task, bool done, int openCount) async {
    final id = task['id'] as String;
    final ok = await runAction(context, () => taskRepo.setDone(id, done));
    if (!ok || !mounted || !done) return;
    if (openCount == 1) {
      // Tugas terakhir beres: momen puncak dirayakan (Peak-End Rule).
      await showCelebration(context,
          title: 'Tugasmu habis', message: 'Semua tugas yang dibagi ke kamu sudah selesai.', who: Cast.heksa);
    } else {
      showMessage(context, 'Tugas selesai', actionLabel: 'Batal', onAction: () => taskRepo.setDone(id, false));
    }
  }

  @override
  Widget build(BuildContext context) {
    final update = widget.update;
    return SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<String?>(
          stream: todayRepo.watchMyName,
          builder: (context, name) => Live<Rows>(
            stream: teamRepo.watchMyTeams,
            builder: (context, teams) => Live<int>(
              stream: todayRepo.watchActiveCount,
              builder: (context, activeCount) => Live<Rows>(
            stream: todayRepo.watchMyOpenTasks,
            builder: (context, tasks) => Live<Rows>(
              stream: todayRepo.watchUpcomingStages,
              builder: (context, stages) {
                final shown = _allTasks ? tasks : tasks.take(_taskLimit).toList();
                final top = <Widget>[
                  Appear(index: 0, child: const _Header()),
                  if (update != null) ...[
                    const SizedBox(height: 16),
                    _UpdateCard(
                      update: update,
                      onUpdate: () => widget.onUpdate(update),
                      onDismiss: widget.onDismissUpdate,
                    ),
                  ],
                  const _RejectedCard(),
                  const SizedBox(height: 16),
                ];
                // Belum punya tim: satu sambutan saja, tanpa bagian kosong.
                if (teams.isEmpty) {
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
                    children: [...top, const _ReviewQueue(), const Appear(index: 1, child: _Welcome())],
                  );
                }
                return ListView(
                  padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
                  children: [
                    ...top,
                    Appear(index: 1, child: _Hero(name: name, tasks: tasks, stages: stages, activeCount: activeCount)),
                    // Belum ada lomba berjalan: satu ajakan, bukan tiga bagian kosong.
                    if (activeCount == 0) ...[
                      const SizedBox(height: 12),
                      const Appear(index: 2, child: _StartLomba()),
                    ],
                    if (tasks.isNotEmpty) ...[
                      Appear(
                        index: 2,
                        child: SectionTitle(
                          'Tugasku',
                          count: tasks.length,
                          action: tasks.length > _taskLimit ? (_allTasks ? 'Ringkas' : 'Semua') : null,
                          onAction: () => setState(() => _allTasks = !_allTasks),
                        ),
                      ),
                      const SwipeTip(),
                      Appear(
                        index: 3,
                        child: FlatCard(
                          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
                          child: Column(children: [
                            for (var i = 0; i < shown.length; i++) ...[
                              if (i > 0) Divider(height: 1, indent: 52, color: context.hc.line),
                              _myTaskRow(shown[i], tasks.length),
                            ],
                          ]),
                        ),
                      ),
                      if (!_allTasks && tasks.length > _taskLimit)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            '+${tasks.length - _taskLimit} tugas lain',
                            textAlign: TextAlign.center,
                            style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
                          ),
                        ),
                    ],
                    const _ReviewQueue(),
                    // Tahap aktif tiap lomba: fokus tahap langsung terlihat.
                    const _StageNow(),
                    const _Unassigned(),
                    // Bagian tanpa isi disembunyikan.
                    if (stages.isNotEmpty) ...[
                      Appear(index: 4, child: const SectionTitle('Deadline terdekat')),
                      Appear(index: 5, child: _Deadlines(stages: stages)),
                    ],
                    const Appear(index: 6, child: _Pinned()),
                    const _Activity(),
                  ],
                );
              },
            ),
          ),
            ),
          ),
        ),
      ),
    );
  }


  Widget _myTaskRow(Map<String, dynamic> t, int openCount) {
    final needs = asInt(t['requires_attachment']) == 1;
    final attach = () => attachFlow(
          context,
          cardId: t['card_id'] as String,
          teamId: t['team_id'] as String,
          taskId: t['id'] as String,
          title: t['title'] as String? ?? '',
        );
    return SwipeTask(
      id: t['id'] as String,
      onRight: needs ? attach : () => _toggle(t, true, openCount),
      rightLabel: needs ? 'Lampirkan' : 'Selesai',
      rightIcon: needs ? Icons.attach_file_rounded : Icons.check_rounded,
      onLeft: () => postponeTaskFlow(context, t),
      leftLabel: postponeLabel(parseTime(t['due_at'])),
      child: TaskRow(
      title: t['title'] as String? ?? '',
      done: false,
      needsAttachment: needs,
      onToggle: (v) => _toggle(t, v, openCount),
      onAttach: attach,
      onTap: () => openCard(context, t['card_id'] as String),
      meta: [
        Text(
          t['card_title'] as String? ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
        ),
        if (parseTime(t['due_at']) != null) dueTag(parseTime(t['due_at'])),
      ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final now = DateTime.now();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Expanded(child: Text('Hari ini', style: context.tt.displayLarge)),
        CircleIconButton(
          icon: Icons.search_rounded,
          tooltip: 'Cari',
          size: 44,
          onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
        ),
        const SizedBox(width: 6),
        // Lonceng menggantikan ikon jadwal; jadwal dibuka dari judul "Tahap
        // sekarang" dan dari panel tombol +.
        const ActivityBell(),
        const SizedBox(width: 12),
        const ProfileButton(),
      ]),
      const SizedBox(height: 6),
      Row(children: [
        Dot(hc.tone(Tone.coral).strong),
        const SizedBox(width: 8),
        Expanded(child: Text(longDate(now), style: context.tt.titleSmall?.copyWith(color: hc.ink2))),
        const SyncChip(),
      ]),
    ]);
  }
}

/// Kartu jangkar gelap: satu kalimat yang merangkum hari ini (Chunking +
/// Selective Attention). Bagian penting ditulis terang, sisanya redup.
class _Hero extends StatelessWidget {
  const _Hero({required this.name, required this.tasks, required this.stages, required this.activeCount});

  final String? name;
  final Rows tasks;
  final Rows stages;

  /// Jumlah lomba yang masih berjalan.
  final int activeCount;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final now = DateTime.now();
    final open = tasks.length;
    final overdue = tasks.where((t) {
      final due = parseTime(t['due_at']);
      return due != null && due.isBefore(now);
    }).length;
    final next = stages.isEmpty ? null : stages.first;
    final nextDue = next == null ? null : parseTime(next['due_at']);

    final coral = hc.tone(Tone.coral).strong;
    TextSpan plain(String s) => TextSpan(text: s);
    TextSpan hi(String s, [Color? color]) =>
        TextSpan(text: s, style: TextStyle(color: color ?? hc.onAnchor, fontWeight: FontWeight.w800));

    // Fakta paling mendesak dulu: jumlah tugas dan yang lewat tenggat, lalu
    // tahap terdekat di baris sendiri. Tanpa sapaan supaya cepat dibaca.
    final spans = <InlineSpan>[];
    if (open == 0 && next == null) {
      if (activeCount == 0) {
        spans.addAll([hi('Belum ada lomba berjalan.'), plain(' Tambah lomba lewat tombol +.')]);
      } else {
        spans.addAll([hi('Belum ada tugas untukmu.'), plain(' Tugas yang dibagi ke kamu muncul di sini.')]);
      }
    } else {
      if (open > 0) {
        spans.addAll([hi('$open tugas', Brand.lime), plain(' untukmu')]);
        if (overdue > 0) spans.addAll([plain(', '), hi('$overdue lewat tenggat', coral)]);
        spans.add(plain('.'));
      } else {
        spans.add(plain('Tugasmu sudah beres.'));
      }
      if (next != null && nextDue != null) {
        spans.addAll([
          plain('\n'),
          hi(next['title'] as String? ?? 'Tahap berikutnya'),
          plain(' · ${next['card_title'] as String? ?? 'lomba'}, '),
          hi(relativeDays(nextDue), nextDue.isBefore(now) ? coral : null),
          plain('.'),
        ]);
      }
    }

    final Pose pose;
    if (open == 0 && next == null) {
      pose = Pose.tidur;
    } else {
      pose = poseFor(overdue: overdue, due: nextDue, done: 0, total: open == 0 ? 0 : open);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(hRadius),
      child: Container(
        color: hc.anchor,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 26),
            child: Padding(
              padding: const EdgeInsets.only(right: 84),
              child: Text.rich(
                TextSpan(children: spans),
                style: context.tt.headlineSmall?.copyWith(color: hc.onAnchorMuted, height: 1.35),
              ),
            ),
          ),
          Positioned(
            right: -14,
            bottom: -22,
            child: Mascot(pose == Pose.normal ? Pose.halo : pose, who: Cast.heksa, size: 112, onDark: true),
          ),
        ]),
      ),
    );
  }
}

class _Deadlines extends StatelessWidget {
  const _Deadlines({required this.stages});

  final Rows stages;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    if (stages.isEmpty) return const SizedBox.shrink();
    final scale = (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 1.6).toDouble();
    final items = stages.take(8).toList();
    return SizedBox(
      height: 168 * scale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final s = items[i];
          final due = parseTime(s['due_at'])!;
          final tone = dueTone(due);
          final bg = tone == Tone.neutral ? hc.card : hc.tone(tone).strong;
          final (big, small) = countdownParts(due);
          return SizedBox(
            width: 176,
            child: FlatCard(
              color: bg,
              padding: const EdgeInsets.all(16),
              onTap: () => openCard(context, s['card_id'] as String),
              semanticLabel: '${s['title']}, ${relativeDays(due)}',
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(big, style: context.tt.displayMedium?.copyWith(color: onColor(bg), height: 1)),
                if (small.isNotEmpty) Text(small, style: context.tt.labelMedium?.copyWith(color: onColor(bg).withValues(alpha: 0.7))),
                const Spacer(),
                Text(s['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall?.copyWith(color: onColor(bg))),
                Text(
                  s['card_title'] as String? ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodySmall?.copyWith(color: onColor(bg).withValues(alpha: 0.7)),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}

/// Lomba yang sedang berjalan, digeser ke samping: beranda tidak kosong
/// walau belum ada tugas yang ditugaskan ke kamu.
/// Kartu "Tahap sekarang": satu baris per lomba berjalan berisi tahap aktif,
/// goal-nya, sisa hari, dan progres tugas tahap itu. Menggantikan carousel
/// lomba yang tinggi supaya Tugasku tetap di atas.
class _StageNow extends StatelessWidget {
  const _StageNow();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: todayRepo.watchStageNow,
      builder: (context, rows) {
        final byCard = <String, List<Map<String, dynamic>>>{};
        for (final r in rows) {
          byCard.putIfAbsent(r['card_id'] as String, () => []).add(r);
        }
        final items = <CurrentStage>[];
        for (final stages in byCard.values) {
          final pick = pickCurrentStage(stages, manualId: stages.first['current_stage_id'] as String?);
          if (pick.stage != null) items.add(pick);
        }
        if (items.isEmpty) return const SizedBox.shrink();
        DateTime keyOf(CurrentStage c) => parseTime(c.stage!['due_at']) ?? DateTime(9999);
        items.sort((a, b) => keyOf(a).compareTo(keyOf(b)));
        final shown = items.take(4).toList();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(
            'Tahap sekarang',
            count: items.length,
            action: 'Jadwal',
            onAction: () => openTimeline(context, title: 'Jadwalku'),
          ),
          FlatCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < shown.length; i++) ...[
                if (i > 0) Divider(height: 1, color: hc.line),
                _stageRow(context, shown[i]),
              ],
            ]),
          ),
        ]);
      },
    );
  }

  Widget _stageRow(BuildContext context, CurrentStage pick) {
    final hc = context.hc;
    final s = pick.stage!;
    final kind = kindVisual(s['kind'] as String?);
    final done = asInt(s['done']);
    final total = asInt(s['total']);
    final goal = (s['goal'] as String? ?? '').trim();
    final due = parseTime(s['due_at']);
    return Pressable(
      onTap: () => openCard(context, s['card_id'] as String),
      semanticLabel: '${s['card_title'] ?? 'Lomba'}, tahap ${s['title'] ?? ''}',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          IconTile(kind.icon, tone: kind.tone, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s['card_title'] as String? ?? 'Lomba',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
              const SizedBox(height: 2),
              Text(
                pick.waiting ? '${s['title'] ?? 'Tahap'} · menunggu hasil' : '${s['title'] ?? 'Tahap'}${total > 0 ? ' · $done/$total tugas' : ''}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.bodySmall?.copyWith(color: hc.ink2),
              ),
              if (goal.isNotEmpty)
                Text('Goal: $goal', maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              if (total > 0) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: done / total,
                    minHeight: 5,
                    backgroundColor: hc.muted,
                    color: hc.tone(kind.tone).strong,
                  ),
                ),
              ],
            ]),
          ),
          const SizedBox(width: 8),
          if (!pick.waiting && due != null) dueTag(due),
        ]),
      ),
    );
  }
}

/// Tugas yang belum punya penanggung jawab: ajakan membagi tugas.
class _Unassigned extends StatelessWidget {
  const _Unassigned();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<String?>(
      stream: () => accountRepo.watchSetting(_dismissKey),
      builder: (context, dismissedRaw) => Live<Rows>(
      stream: activityRepo.watchUnassigned,
      builder: (context, all) {
        // Ditutup per lomba; muncul lagi kalau jumlah tugas tanpa PJ bertambah.
        final dismissed = _decodeDismissed(dismissedRaw);
        final rows = all.where((r) => asInt(r['n']) > (dismissed[r['id']] ?? 0)).toList();
        if (rows.isEmpty) return const SizedBox.shrink();
        final total = rows.fold<int>(0, (s, r) => s + asInt(r['n']));
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FlatCard(
            color: hc.tone(Tone.coral).soft,
            padding: const EdgeInsets.all(14),
            onTap: () async {
              final cardId = rows.length == 1
                  ? rows.first['id'] as String
                  : await showOptionsSheet<String>(
                      context,
                      title: 'Bagi tugas di lomba mana?',
                      options: [
                        for (final r in rows)
                          SheetOption(r['id'] as String, r['title'] as String? ?? 'Lomba', Icons.emoji_events_rounded,
                              subtitle: '${asInt(r['n'])} tugas belum ada PJ', tone: Tone.coral),
                      ],
                    );
              if (cardId != null && context.mounted) await openCard(context, cardId);
            },
            child: Row(children: [
              const IconTile(Icons.person_search_rounded, tone: Tone.coral, size: 40, strong: true),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  '$total tugas belum ada penanggung jawab${rows.length > 1 ? ' di ${rows.length} lomba' : ''}. Bagi sekarang?',
                  style: context.tt.titleSmall?.copyWith(color: hc.tone(Tone.coral).ink),
                ),
              ),
              IconButton(
                tooltip: 'Tutup',
                icon: Icon(Icons.close_rounded, color: hc.tone(Tone.coral).ink),
                onPressed: () {
                  final next = {...dismissed, for (final r in rows) r['id'] as String: asInt(r['n'])};
                  accountRepo.setSetting(_dismissKey, jsonEncode(next));
                },
              ),
            ]),
          ),
        );
      },
      ),
    );
  }

  static const _dismissKey = 'tutup_tanpa_pj';

  static Map<String, int> _decodeDismissed(String? raw) {
    if (raw == null) return const {};
    try {
      final m = jsonDecode(raw);
      if (m is Map) return {for (final e in m.entries) '${e.key}': e.value is int ? e.value as int : 0};
    } catch (_) {}
    return const {};
  }
}

/// Apa yang baru di tim: catatan, tugas selesai, dan berkas dari beberapa hari terakhir.
class _Activity extends StatelessWidget {
  const _Activity();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: activityRepo.watchRecent,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle(
            'Aktivitas terbaru',
            action: 'Semua',
            onAction: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ActivityScreen())),
          ),
          FlatCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Column(children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 58, color: hc.line),
                InkWell(
                  onTap: () => openCard(context, rows[i]['card_id'] as String),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Avatar(rows[i]['who'] as String?, userId: rows[i]['who_id'] as String?, size: 36),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_activityLine(rows[i]), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodyMedium),
                          Text(
                            '${rows[i]['card_title'] ?? ''} · ${relativeTime(parseTime(rows[i]['at']))}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}

String _activityLine(Map<String, dynamic> r) {
  final who = r['who_id'] == currentUserId ? 'Kamu' : (r['who'] as String? ?? 'Seseorang');
  final text = (r['text'] as String? ?? '').replaceAll('\n', ' ');
  return switch (r['type']) {
    'catatan' => switch (r['sub']) {
        'keputusan' => '$who memutuskan: $text',
        'masukan' => '$who memberi masukan: $text',
        _ => '$who menulis: $text',
      },
    'selesai' => '$who menyelesaikan "$text"',
    'berkas' => '$who menambah berkas "$text"',
    _ => text,
  };
}

/// "3 jam lalu", "kemarin", atau tanggal.
String relativeTime(DateTime? t) {
  if (t == null) return '';
  final diff = DateTime.now().difference(t);
  if (diff.inMinutes < 1) return 'baru saja';
  if (diff.inMinutes < 60) return '${diff.inMinutes} menit lalu';
  if (diff.inHours < 24) return '${diff.inHours} jam lalu';
  if (diff.inDays == 1) return 'kemarin';
  return '${diff.inDays} hari lalu';
}

/// Untuk pembimbing: tugas yang minta direview dan belum diberi masukan.
class _ReviewQueue extends StatelessWidget {
  const _ReviewQueue();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: todayRepo.watchReviewQueue,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Minta review', count: rows.length),
          FlatCard(
            padding: EdgeInsets.zero,
            child: Column(children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 66, color: context.hc.line),
                Pressable(
                  onTap: () => openCard(context, rows[i]['card_id'] as String),
                  semanticLabel: 'Review ${rows[i]['title']}',
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Row(children: [
                      const IconTile(Icons.rate_review_rounded, tone: Tone.lavender, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(rows[i]['title'] as String? ?? 'Tugas', style: context.tt.titleSmall),
                          Text(
                            '${rows[i]['card_title'] ?? 'Lomba'} · diminta ${rows[i]['requester_name'] ?? 'anggota'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: context.tt.bodySmall?.copyWith(color: context.hc.ink3),
                          ),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: context.hc.ink3),
                    ]),
                  ),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}

class _Pinned extends StatelessWidget {
  const _Pinned();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: todayRepo.watchPinnedCards,
      builder: (context, cards) {
        // Kosong = tidak ditampilkan sama sekali; pin dikenalkan lewat ikonnya
        // di halaman lomba.
        if (cards.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Di-pin', count: cards.length),
          TwoColumnGrid(children: [
            for (final c in cards) _PinnedFolder(card: c),
          ]),
        ]);
      },
    );
  }
}

/// Sambutan saat belum punya tim: satu ajakan dengan dua jalan.
class _Welcome extends StatelessWidget {
  const _Welcome();

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Center(
          child: MascotGroup([(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)], size: 130),
        ),
        const SizedBox(height: 16),
        Text('Mulai dari tim', textAlign: TextAlign.center, style: context.tt.titleLarge),
        const SizedBox(height: 6),
        Text(
          'Buat tim lalu bagikan kodenya, atau masukkan kode dari ketuamu. Lomba, tugas, dan deadline tim muncul di sini.',
          textAlign: TextAlign.center,
          style: context.tt.bodyLarge?.copyWith(color: context.hc.ink3),
        ),
        const SizedBox(height: 18),
        PillButton(
          label: 'Buat tim',
          icon: Icons.group_add_rounded,
          kind: PillKind.accent,
          large: true,
          expand: true,
          onPressed: () => createTeamFlow(context),
        ),
        const SizedBox(height: 10),
        PillButton(
          label: 'Gabung dengan kode',
          icon: Icons.key_rounded,
          kind: PillKind.soft,
          expand: true,
          onPressed: () => joinFlow(context),
        ),
      ]),
    );
  }
}

/// Sudah punya tim tapi belum ada lomba berjalan: satu tombol.
class _StartLomba extends StatelessWidget {
  const _StartLomba();

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
      child: Row(children: [
        const IconTile(Icons.emoji_events_rounded, tone: Tone.lime, size: 40),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Tahap, tugas, dan persyaratannya dibuat otomatis dari jenis lomba.',
            style: context.tt.bodyMedium?.copyWith(color: context.hc.ink2),
          ),
        ),
        const SizedBox(width: 10),
        PillButton(label: 'Tambah lomba', kind: PillKind.accent, onPressed: () => startNewCard(context)),
      ]),
    );
  }
}

class _PinnedFolder extends StatelessWidget {
  const _PinnedFolder({required this.card});

  final Map<String, dynamic> card;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = kindVisual(card['kind'] as String?);
    final bg = hc.tone(kind.tone).strong;
    final fg = onColor(bg);
    final done = asInt(card['task_done']);
    final total = asInt(card['task_total']);
    final nextDue = parseTime(card['next_due']);
    return FolderCard(
      color: bg,
      onTap: () => openCard(context, card['id'] as String),
      semanticLabel: 'Buka ${card['title']}',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(color: fg.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
          child: Icon(kind.icon, size: 20, color: fg),
        ),
        const SizedBox(height: 12),
        Text(card['title'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleMedium?.copyWith(color: fg)),
        const SizedBox(height: 2),
        Text(
          card['next_stage'] == null
              ? (cardStatusLabels[card['status']] ?? '')
              : '${card['next_stage']}${nextDue == null ? '' : ' · ${relativeDays(nextDue)}'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.75)),
        ),
        const Spacer(),
        const SizedBox(height: 12),
        ProgressSegments(done: done, total: total, fill: fg, track: fg.withValues(alpha: 0.18), height: 6),
      ]),
    );
  }
}

class _UpdateCard extends StatelessWidget {
  const _UpdateCard({required this.update, required this.onUpdate, required this.onDismiss});

  final AvailableUpdate update;
  final VoidCallback onUpdate;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    return FlatCard(
      color: Brand.blue,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const IconTile(Icons.system_update_rounded, tone: Tone.lime, size: 40, strong: true),
          const SizedBox(width: 12),
          Expanded(
            child: Text('Versi baru siap dipasang (${update.tag})', style: context.tt.titleSmall?.copyWith(color: Brand.white)),
          ),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          PillButton(label: 'Unduh', icon: Icons.download_rounded, kind: PillKind.accent, onPressed: onUpdate),
          const SizedBox(width: 8),
          PillButton(label: 'Nanti', kind: PillKind.onAnchor, onPressed: onDismiss),
        ]),
      ]),
    );
  }
}

/// Perubahan yang ditolak server (mis. dikeluarkan dari tim saat offline).
class _RejectedCard extends StatelessWidget {
  const _RejectedCard();

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: rejectedRepo.watch,
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: FlatCard(
            color: hc.tone(Tone.coral).soft,
            padding: const EdgeInsets.fromLTRB(10, 12, 16, 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Mascot(Pose.panik, who: Cast.koko, size: 60),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${rows.length} perubahan ditolak server dan tidak tersimpan.',
                    style: context.tt.titleSmall?.copyWith(color: hc.tone(Tone.coral).ink),
                  ),
                ),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                PillButton(label: 'Lihat', kind: PillKind.soft, onPressed: () => _showDetails(context, rows)),
                const SizedBox(width: 8),
                PillButton(label: 'Mengerti', onPressed: rejectedRepo.clear),
              ]),
            ]),
          ),
        );
      },
    );
  }

  void _showDetails(BuildContext context, Rows rows) {
    showHihuSheet<void>(
      context,
      builder: (sheetContext) => SheetBody(
        title: 'Perubahan yang ditolak',
        message: 'Biasanya karena aksesmu berubah saat HP offline, atau lombanya sudah diarsipkan orang lain.',
        children: [
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FlatCard(
                padding: const EdgeInsets.all(14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${r['message'] ?? 'Ditolak'}', style: sheetContext.tt.bodyMedium),
                  const SizedBox(height: 4),
                  Text(
                    '${r['table_name']} · ${r['operation']}',
                    style: sheetContext.tt.bodySmall?.copyWith(color: sheetContext.hc.ink3),
                  ),
                ]),
              ),
            ),
        ],
      ),
    );
  }
}

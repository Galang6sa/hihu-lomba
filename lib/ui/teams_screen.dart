import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../services/links.dart';
import 'bulk_actions.dart';
import 'flows.dart';
import 'kit.dart';
import 'decisions_screen.dart';
import 'gallery.dart';
import 'lomba_extras.dart';
import 'manage.dart';
import 'member_card.dart';
import 'mascot.dart';
import 'parts.dart';
import 'selection.dart';
import 'sync_sheet.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Tab "Tim": tim milikku sebagai map berwarna (model mental: tim = map berisi
/// lomba), plus lomba dari tim lain tempat aku tamu atau pembimbing.
class TeamsScreen extends StatefulWidget {
  const TeamsScreen({super.key});

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  final _selection = SelectionController<Rec>();
  final _actions = teamActions();
  Rows _teams = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SelectionScope<Rec>(
      controller: _selection,
      actions: _actions,
      noun: 'tim',
      all: () => {for (final t in _teams) t['id'] as String: t},
      child: SafeArea(
      bottom: false,
      child: AppearScope(
        child: Live<Rows>(
          stream: teamRepo.watchMyTeamsSummary,
          builder: (context, teams) {
            _teams = teams;
            _selection.sync({for (final t in teams) t['id'] as String: t});
            return ListView(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, hNavClearance),
            children: [
              Appear(
                index: 0,
                child: ScreenTitle('Tim', subtitle: teams.isEmpty ? null : '${teams.length} tim', trailing: [if (teams.isNotEmpty) PickButton<Rec>(controller: _selection), const ProfileButton()]),
              ),
              const SizedBox(height: 14),
              // Aksi langsung terlihat, bukan tersembunyi di menu.
              Appear(
                index: 1,
                child: Row(children: [
                  Expanded(
                    child: PillButton(
                      label: 'Buat tim',
                      icon: Icons.group_add_rounded,
                      expand: true,
                      onPressed: () => createTeamFlow(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PillButton(
                      label: 'Gabung',
                      icon: Icons.key_rounded,
                      kind: PillKind.soft,
                      expand: true,
                      onPressed: () => joinFlow(context),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 18),
              if (teams.isEmpty)
                const EmptyState(
                  pose: Pose.halo,
                  group: [(Cast.heksa, Pose.normal), (Cast.semi, Pose.halo), (Cast.koko, Pose.normal)],
                  title: 'Mulai dari tim',
                  message: 'Buat tim lalu bagikan kodenya ke anggota, atau minta kode tim ke ketuamu.',
                )
              else
                Appear(
                  index: 2,
                  child: TwoColumnGrid(children: [
                    for (final t in teams)
                      BulkItem<Rec>(
                        controller: _selection,
                        id: t['id'] as String,
                        item: t,
                        radius: 26,
                        child: _TeamFolder(team: t),
                      ),
                  ]),
                ),
              if (teams.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('Tahan lama sebuah tim untuk ganti nama, logo, keluar, atau bubarkan.',
                      style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
                ),
              const _SharedCards(),
            ],
          );
          },
        ),
      ),
      ),
    );
  }
}

class _TeamFolder extends StatelessWidget {
  const _TeamFolder({required this.team});

  final Map<String, dynamic> team;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final name = team['name'] as String? ?? 'Tim';
    final bg = hc.tone(toneFor(name)).strong;
    final fg = onColor(bg);
    final members = (team['member_names'] as String? ?? '').split('|').where((s) => s.isNotEmpty).toList();
    final active = asInt(team['active_cards']);
    final wins = asInt(team['achievements']);
    return FolderCard(
      color: bg,
      onTap: () => openTeam(context, team['id'] as String),
      semanticLabel: 'Buka tim $name',
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Foto/logo tim tampil di daftar, bukan hanya di halaman tim.
        if (team['logo_data'] != null) ...[
          LogoBadge(data: team['logo_data'] as String?, size: 40, radius: 12, fallback: const SizedBox.shrink()),
          const SizedBox(height: 10),
        ],
        Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.titleLarge?.copyWith(color: fg)),
        const SizedBox(height: 4),
        Text(
          [
            '$active lomba aktif',
            if (wins > 0) '$wins prestasi',
          ].join(' · '),
          style: context.tt.bodySmall?.copyWith(color: fg.withValues(alpha: 0.75)),
        ),
        const Spacer(),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: Align(alignment: Alignment.centerLeft, child: AvatarStack(members, size: 28, ring: bg))),
          if (team['role'] == 'ketua') Icon(Icons.star_rounded, size: 18, color: fg),
        ]),
      ]),
    );
  }
}

class _SharedCards extends StatelessWidget {
  const _SharedCards();

  @override
  Widget build(BuildContext context) {
    return Live<Rows>(
      stream: cardRepo.watchAllCards,
      builder: (context, cards) {
        final shared = cards.where((c) => c['my_role'] == 'tamu' || c['my_role'] == 'pembimbing').toList();
        if (shared.isEmpty) return const SizedBox.shrink();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Lomba dari tim lain', count: shared.length),
          for (final c in shared)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: CompetitionCard(card: c, onTap: () => openCard(context, c['id'] as String)),
            ),
        ]);
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Satu tim
// ---------------------------------------------------------------------------

enum _TeamFilter { aktif, selesai, arsip }

/// Satu tim: prestasi (cap), daftar card, dan tombol card baru di bawah.
class TeamScreen extends StatefulWidget {
  const TeamScreen({super.key, required this.teamId});

  final String teamId;

  @override
  State<TeamScreen> createState() => _TeamScreenState();
}

class _TeamScreenState extends State<TeamScreen> {
  _TeamFilter _filter = _TeamFilter.aktif;
  final _selection = SelectionController<Rec>();
  final _actions = lombaActions();
  Rows _list = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  bool _matches(Map<String, dynamic> c) {
    final archived = c['archived_at'] != null;
    final done = c['status'] == 'selesai';
    return switch (_filter) {
      _TeamFilter.aktif => !archived && !done,
      _TeamFilter.selesai => !archived && done,
      _TeamFilter.arsip => archived,
    };
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: AppearScope(
          child: Live<Rows>(
            stream: () => teamRepo.watchTeam(widget.teamId),
            builder: (context, rows) {
              final team = rows.isEmpty ? null : rows.first;
              if (team == null) return const _TeamWaiting();
              return Live<Rows>(
                stream: () => cardRepo.watchTeamCards(widget.teamId),
                builder: (context, cards) {
                  final list = cards.where(_matches).toList();
                  _list = list;
                  _selection.sync({for (final c in cards) c['id'] as String: c});
                  final wins = cards.where((c) => c['result'] == 'juara' || c['result'] == 'finalis').toList();
                  return SelectionScope<Rec>(
                    controller: _selection,
                    actions: _actions,
                    noun: 'lomba',
                    all: () => {for (final c in _list) c['id'] as String: c},
                    child: Stack(children: [
                    ListView(
                      padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 110),
                      children: [
                        Row(children: [
                          CircleIconButton(
                            icon: Icons.arrow_back_rounded,
                            tooltip: 'Kembali',
                            onPressed: () => Navigator.maybePop(context),
                          ),
                          const Spacer(),
                          CircleIconButton(
                            icon: Icons.gavel_rounded,
                            tooltip: 'Keputusan tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => TeamDecisionsScreen(teamId: widget.teamId)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleIconButton(
                            icon: Icons.photo_library_rounded,
                            tooltip: 'Galeri tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(
                                builder: (_) => GalleryScreen(teamId: widget.teamId, title: 'Galeri ${team['name'] ?? 'tim'}'),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleIconButton(
                            icon: Icons.delete_outline_rounded,
                            tooltip: 'Tempat sampah',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => TrashScreen(teamId: widget.teamId)),
                            ),
                          ),
                          const SizedBox(width: 8),
                          CircleIconButton(
                            icon: Icons.group_rounded,
                            tooltip: 'Anggota dan kode tim',
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute<void>(builder: (_) => MembersScreen(teamId: widget.teamId)),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 14),
                        Appear(
                          index: 0,
                          child: Live<String?>(
                            stream: () => teamRepo.watchMyRole(widget.teamId),
                            builder: (context, role) {
                              final leader = role == 'ketua';
                              final logo = team['logo_data'] as String?;
                              return Row(children: [
                                if (logo != null || leader) ...[
                                  Pressable(
                                    onTap: leader
                                        ? () => logoFlow(context,
                                            hasLogo: logo != null, save: (data) => lombaExtras.setTeamLogo(widget.teamId, data))
                                        : null,
                                    semanticLabel: leader ? 'Atur logo tim' : 'Logo tim',
                                    child: LogoBadge(
                                      data: logo,
                                      size: 56,
                                      radius: 18,
                                      fallback: Container(
                                        decoration: BoxDecoration(
                                          color: hc.card,
                                          borderRadius: BorderRadius.circular(18),
                                          border: Border.all(color: hc.line),
                                        ),
                                        child: Icon(Icons.add_photo_alternate_rounded, color: hc.ink3),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Text(team['name'] as String? ?? 'Tim', style: context.tt.displayLarge, maxLines: 3),
                                ),
                              ]);
                            },
                          ),
                        ),
                        if (team != null) ...[
                          const SizedBox(height: 8),
                          Appear(index: 1, child: _JoinCodeChip(code: team['join_code'] as String? ?? '')),
                        ],
                        if (wins.isNotEmpty) ...[
                          SectionTitle('Prestasi', count: wins.length),
                          SizedBox(
                            height: 168,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              clipBehavior: Clip.none,
                              itemCount: wins.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 10),
                              itemBuilder: (context, i) {
                                final c = wins[i];
                                final v = resultVisual(c['result'] as String?);
                                return Pressable(
                                  onTap: () => openCard(context, c['id'] as String),
                                  child: Stamp(
                                    label: resultText(c['result'] as String?, c['result_rank']),
                                    caption: c['title'] as String? ?? '',
                                    icon: v.icon,
                                    tone: v.tone,
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        _Workload(teamId: widget.teamId),
                        const SizedBox(height: 18),
                        PillRow(padding: EdgeInsets.zero, children: [
                          for (final f in _TeamFilter.values)
                            ChoicePill(
                              label: switch (f) {
                                _TeamFilter.aktif => 'Aktif',
                                _TeamFilter.selesai => 'Selesai',
                                _TeamFilter.arsip => 'Arsip',
                              },
                              count: cards.where((c) {
                                final archived = c['archived_at'] != null;
                                final done = c['status'] == 'selesai';
                                return switch (f) {
                                  _TeamFilter.aktif => !archived && !done,
                                  _TeamFilter.selesai => !archived && done,
                                  _TeamFilter.arsip => archived,
                                };
                              }).length,
                              selected: _filter == f,
                              onTap: () {
                                _selection.clear();
                                setState(() => _filter = f);
                              },
                            ),
                        ]),
                        const SizedBox(height: 14),
                        if (cards.isEmpty)
                          const EmptyState(
                            pose: Pose.mikir,
                            who: Cast.semi,
                            title: 'Belum ada lomba',
                            message: 'Tambahkan lomba yang sedang diincar tim ini lewat tombol di bawah.',
                          )
                        else if (list.isEmpty)
                          EmptyState(
                            compact: true,
                            pose: Pose.tidur,
                            who: Cast.semi,
                            title: 'Kosong',
                            message: _filter == _TeamFilter.arsip ? 'Belum ada lomba yang diarsipkan.' : 'Belum ada lomba di sini.',
                          )
                        else
                          for (var i = 0; i < list.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Appear(
                                index: i + 2,
                                child: BulkItem<Rec>(
                                  controller: _selection,
                                  id: list[i]['id'] as String,
                                  item: list[i],
                                  radius: 28,
                                  child: CompetitionCard(
                                    card: list[i],
                                    showTeam: false,
                                    onTap: () => openCard(context, list[i]['id'] as String),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
                    // Aksi utama di zona jempol, satu-satunya elemen lime (Von Restorff).
                    Positioned(
                      left: hPage,
                      right: hPage,
                      bottom: 16,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          border: Border.all(color: hc.paper, width: 4),
                        ),
                        child: PillButton(
                          label: 'Lomba baru',
                          icon: Icons.add_rounded,
                          kind: PillKind.accent,
                          large: true,
                          expand: true,
                          onPressed: () => startNewCard(context, teamId: widget.teamId),
                        ),
                      ),
                    ),
                  ]),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

/// Tim sudah dibuat di server, tapi datanya belum sampai di HP (sinkron
/// belum berhasil). Lebih jujur daripada halaman tim kosong tanpa nama.
class _TeamWaiting extends StatelessWidget {
  const _TeamWaiting();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: 'Kembali',
            onPressed: () => Navigator.maybePop(context),
          ),
        ),
        const SizedBox(height: 24),
        EmptyState(
          pose: Pose.mikir,
          who: Cast.semi,
          title: 'Data tim belum sampai',
          message: 'Timnya sudah tersimpan di server. Isinya muncul di sini setelah sinkron berhasil.',
          action: PillButton(
            label: 'Lihat status sinkron',
            icon: Icons.sync_problem_rounded,
            kind: PillKind.soft,
            onPressed: () => showSyncSheet(context),
          ),
        ),
      ],
    );
  }
}

/// Kode tim yang bisa diketuk untuk disalin. Ditulis berkelompok "K7P Q2M"
/// supaya mudah dibacakan (Chunking).
class _JoinCodeChip extends StatelessWidget {
  const _JoinCodeChip({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pretty = code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
    return Align(
      alignment: Alignment.centerLeft,
      child: Pressable(
        onTap: () async {
          await Clipboard.setData(ClipboardData(text: code));
          if (context.mounted) showMessage(context, 'Kode tim disalin. Kirim ke anggota baru lewat WA.');
        },
        semanticLabel: 'Salin kode tim $code',
        child: Container(
          constraints: const BoxConstraints(minHeight: 40),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Kode tim  ', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            Text(pretty, style: context.tt.labelLarge?.copyWith(letterSpacing: 1.5)),
            const SizedBox(width: 8),
            Icon(Icons.content_copy_rounded, size: 16, color: hc.ink3),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Anggota
// ---------------------------------------------------------------------------

/// Anggota tim, kode tim, dan keluar dari tim.
class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key, required this.teamId});

  final String teamId;

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String get teamId => widget.teamId;
  final _selection = SelectionController<Rec>();
  late final _actions = memberActions(widget.teamId);
  Rows _manageable = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  Future<void> _memberActions(BuildContext context, Map<String, dynamic> m) async {
    final userId = m['user_id'] as String;
    final name = m['display_name'] as String? ?? 'anggota';
    final isLeader = m['role'] == 'ketua';
    final action = await showOptionsSheet<String>(
      context,
      title: name,
      options: [
        SheetOption('role', isLeader ? 'Jadikan anggota biasa' : 'Jadikan ketua', Icons.star_rounded, tone: Tone.lime),
        const SheetOption('remove', 'Keluarkan dari tim', Icons.person_remove_rounded, danger: true),
      ],
    );
    if (!context.mounted || action == null) return;
    if (action == 'role') {
      await runAction(context, () => teamRepo.setMemberRole(teamId, userId, isLeader ? 'anggota' : 'ketua'));
    } else if (action == 'remove') {
      final ok = await confirmDialog(
        context,
        title: 'Keluarkan $name?',
        message: 'Tugasnya yang belum selesai menjadi belum ditugaskan. Catatannya tetap tersimpan.',
        confirm: 'Keluarkan',
      );
      if (ok && context.mounted) await runAction(context, () => teamRepo.removeMember(teamId, userId));
    }
  }

  Future<void> _leave(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari tim?',
      message: 'Kamu tidak bisa melihat lomba tim ini lagi sampai bergabung kembali.',
      confirm: 'Keluar dari tim',
      pose: Pose.panik,
      who: Cast.semi,
    );
    if (!ok || !context.mounted) return;
    final done = await runAction(context, () => teamRepo.leaveTeam(teamId));
    if (done && context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SelectionScope<Rec>(
        controller: _selection,
        actions: _actions,
        noun: 'anggota',
        all: () => {for (final m in _manageable) m['user_id'] as String: m},
        child: SafeArea(
        child: Live<String?>(
          stream: () => teamRepo.watchMyRole(teamId),
          builder: (context, myRole) => ListView(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 32),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                ),
              ),
              const SizedBox(height: 14),
              Text('Anggota', style: context.tt.displayLarge),
              const SizedBox(height: 16),
              Live<Rows>(
                stream: () => teamRepo.watchTeam(teamId),
                builder: (context, rows) {
                  if (rows.isEmpty) return const SizedBox.shrink();
                  final code = rows.first['join_code'] as String? ?? '';
                  final pretty = code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code;
                  return FlatCard(
                    color: hc.anchor,
                    padding: const EdgeInsets.all(20),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Kode tim', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
                      const SizedBox(height: 4),
                      Text(pretty, style: context.tt.displayMedium?.copyWith(color: Brand.lime, letterSpacing: 4)),
                      const SizedBox(height: 4),
                      Text(
                        'Kirim link undangan ke anggota baru, atau minta mereka mengetik kode ini di tombol + > Gabung.',
                        style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
                      ),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: [
                        PillButton(
                          label: 'Kirim lewat WA',
                          icon: Icons.send_rounded,
                          kind: PillKind.accent,
                          onPressed: () async {
                            final name = rows.first['name'] as String? ?? 'tim';
                            final ok = await shareToWhatsApp(inviteMessage(what: 'tim $name', codeOrToken: code));
                            if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                          },
                        ),
                        PillButton(
                          label: 'Salin',
                          icon: Icons.content_copy_rounded,
                          kind: PillKind.onAnchor,
                          onPressed: () async {
                            final name = rows.first['name'] as String? ?? 'tim';
                            await Clipboard.setData(ClipboardData(text: inviteMessage(what: 'tim $name', codeOrToken: code)));
                            if (context.mounted) showMessage(context, 'Undangan disalin');
                          },
                        ),
                        if (myRole == 'ketua')
                          PillButton(
                            label: 'Ganti kode',
                            icon: Icons.refresh_rounded,
                            kind: PillKind.onAnchor,
                            onPressed: () async {
                              final ok = await confirmDialog(
                                context,
                                title: 'Ganti kode tim?',
                                message: 'Kode lama langsung tidak berlaku. Anggota yang sudah bergabung tidak terpengaruh.',
                                confirm: 'Ganti kode',
                                danger: false,
                              );
                              if (ok && context.mounted) {
                                await runAction(context, () => teamRepo.regenerateJoinCode(teamId), success: 'Kode baru dibuat');
                              }
                            },
                          ),
                      ]),
                    ]),
                  );
                },
              ),
              const SizedBox(height: 8),
              Live<Rows>(
                stream: () => teamRepo.watchMembers(teamId),
                builder: (context, members) {
                  final activeMembers = members.where((m) => m['status'] == 'aktif').toList();
                  final former = members.where((m) => m['status'] != 'aktif').toList();
                  _manageable = myRole == 'ketua' ? activeMembers.where((m) => m['user_id'] != currentUserId).toList() : const [];
                  _selection.sync({for (final m in _manageable) m['user_id'] as String: m});
                  Widget row(Map<String, dynamic> m) {
                    final me = m['user_id'] == currentUserId;
                    final canManage = myRole == 'ketua' && m['status'] == 'aktif' && !me;
                    return BulkItem<Rec>(
                      controller: _selection,
                      id: m['user_id'] as String,
                      item: m,
                      enabled: canManage,
                      row: true,
                      radius: 16,
                      child: Pressable(
                      onTap: () => showMemberCard(context, userId: m['user_id'] as String, teamId: teamId),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [
                          Avatar(m['display_name'] as String?, userId: m['user_id'] as String?, size: 44),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              m['display_name'] as String? ?? 'Pengguna',
                              style: context.tt.titleMedium,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (me) ...[const Tag('Kamu', tone: Tone.blue), const SizedBox(width: 6)],
                          if (m['role'] == 'ketua') const Tag('Ketua', tone: Tone.lime, icon: Icons.star_rounded, strong: true),
                          if (canManage)
                            CircleIconButton(
                              icon: Icons.more_horiz_rounded,
                              tooltip: 'Kelola anggota',
                              size: 40,
                              onPressed: () => _memberActions(context, m),
                            ),
                        ]),
                      ),
                    ),
                    );
                  }

                  return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    SectionTitle('Aktif', count: activeMembers.length),
                    FlatCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      child: Column(children: [for (final m in activeMembers) row(m)]),
                    ),
                    if (former.isNotEmpty) ...[
                      SectionTitle('Sudah keluar', count: former.length),
                      Opacity(
                        opacity: 0.6,
                        child: FlatCard(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Column(children: [for (final m in former) row(m)]),
                        ),
                      ),
                    ],
                  ]);
                },
              ),
              const SizedBox(height: 28),
              PillButton(
                label: 'Keluar dari tim',
                icon: Icons.logout_rounded,
                kind: PillKind.danger,
                expand: true,
                onPressed: () => _leave(context),
              ),
              if (myRole == 'ketua') ...[
                const SizedBox(height: 10),
                PillButton(
                  label: 'Bubarkan tim',
                  icon: Icons.delete_forever_rounded,
                  kind: PillKind.soft,
                  expand: true,
                  onPressed: () async {
                    final rows = await teamRepo.watchTeam(teamId).first;
                    if (rows.isEmpty || !context.mounted) return;
                    final done = await disbandTeamFlow(context, teamId: teamId, name: rows.first['name'] as String? ?? '');
                    if (done && context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
                  },
                ),
              ],
            ],
          ),
        ),
        ),
      ),
    );
  }
}

/// Beban kerja anggota: tugas aktif, lewat tenggat, dan tenggat minggu ini.
/// Membantu ketua membagi tugas dengan adil.
class _Workload extends StatelessWidget {
  const _Workload({required this.teamId});

  final String teamId;

  @override
  Widget build(BuildContext context) {
    return Live<List<Workload>>(
      stream: () => peopleRepo.watchWorkload(teamId),
      builder: (context, rows) {
        if (rows.length < 2 && (rows.isEmpty || rows.first.open == 0)) return const SizedBox.shrink();
        final hc = context.hc;
        final most = rows.map((r) => r.open).fold<int>(0, (a, b) => a > b ? a : b);
        final idle = rows.where((r) => r.open == 0).map((r) => r.name ?? 'Anggota').toList();
        final uneven = most >= 3 && idle.isNotEmpty;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SectionTitle('Beban kerja'),
          FlatCard(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (final r in rows)
                Pressable(
                  onTap: () => showMemberCard(context, userId: r.userId, teamId: teamId),
                  semanticLabel: '${r.name ?? 'Anggota'}, ${r.open} tugas aktif',
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(children: [
                      Avatar(r.name, userId: r.userId, size: 32),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Expanded(
                              child: Text(r.userId == currentUserId ? 'Kamu' : (r.name ?? 'Anggota'),
                                  maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                            ),
                            Text('${r.open} aktif', style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
                          ]),
                          const SizedBox(height: 5),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: Stack(children: [
                              Container(height: 8, color: hc.muted),
                              FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: most == 0 ? 0 : r.open / most,
                                child: Container(
                                  height: 8,
                                  color: r.overdue > 0 ? hc.tone(Tone.coral).strong : hc.tone(Tone.blue).strong,
                                ),
                              ),
                            ]),
                          ),
                          if (r.overdue > 0 || r.thisWeek > 0 || r.done > 0) ...[
                            const SizedBox(height: 4),
                            Text(
                              [
                                if (r.overdue > 0) '${r.overdue} lewat tenggat',
                                if (r.thisWeek > 0) '${r.thisWeek} tenggat minggu ini',
                                if (r.done > 0) '${r.done} selesai',
                              ].join(' · '),
                              style: context.tt.bodySmall?.copyWith(color: r.overdue > 0 ? hc.tone(Tone.coral).ink : hc.ink3),
                            ),
                          ],
                        ]),
                      ),
                    ]),
                  ),
                ),
              if (uneven) ...[
                const SizedBox(height: 6),
                Text(
                  'Belum rata: ${idle.take(2).join(', ')}${idle.length > 2 ? ' dan lainnya' : ''} belum pegang tugas aktif.',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink2),
                ),
              ],
            ]),
          ),
        ]);
      },
    );
  }
}

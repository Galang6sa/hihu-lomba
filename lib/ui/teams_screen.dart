import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'card_screen.dart';
import 'widgets.dart';

/// Daftar tim milikku + aksi buat tim / gabung (keduanya wajib online).
class TeamsScreen extends StatelessWidget {
  const TeamsScreen({super.key});

  Future<void> _openTeam(BuildContext context, String teamId) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TeamScreen(teamId: teamId)),
      );

  Future<void> _createTeam(BuildContext context) async {
    final name = await askText(context, title: 'Buat tim baru', label: 'Nama tim', confirm: 'Buat');
    if (name == null || !context.mounted) return;
    String? teamId;
    final ok = await runAction(context, () async => teamId = await teamRepo.createTeam(name));
    if (ok && teamId != null && context.mounted) await _openTeam(context, teamId!);
  }

  Future<void> _joinByCode(BuildContext context) async {
    final code = await askText(
      context,
      title: 'Gabung dengan kode tim',
      label: 'Kode 6 karakter',
      confirm: 'Gabung',
      capitalization: TextCapitalization.characters,
    );
    if (code == null || !context.mounted) return;
    String? teamId;
    final ok = await runAction(context, () async => teamId = await teamRepo.joinByCode(code));
    if (ok && teamId != null && context.mounted) await _openTeam(context, teamId!);
  }

  Future<void> _acceptInvite(BuildContext context) async {
    final token = await askText(context, title: 'Pakai token undangan', label: 'Token', confirm: 'Pakai');
    if (token == null || !context.mounted) return;
    await runAction(
      context,
      () => teamRepo.acceptInvite(token),
      success: 'Undangan diterima. Data akan muncul setelah sinkron.',
    );
  }

  void _showAddMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.group_add_outlined),
              title: const Text('Buat tim baru'),
              onTap: () {
                Navigator.pop(sheetContext);
                _createTeam(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.vpn_key_outlined),
              title: const Text('Gabung dengan kode tim'),
              onTap: () {
                Navigator.pop(sheetContext);
                _joinByCode(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.mark_email_read_outlined),
              title: const Text('Pakai token undangan'),
              subtitle: const Text('Untuk pembimbing atau tamu satu lomba'),
              onTap: () {
                Navigator.pop(sheetContext);
                _acceptInvite(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          const SectionHeader('Tim saya'),
          Live<Rows>(
            stream: teamRepo.watchMyTeams,
            builder: (context, rows) {
              if (rows.isEmpty) {
                return const EmptyHint('Belum ada tim. Buat tim baru, atau minta kode tim ke ketuamu.');
              }
              return Column(
                children: [
                  for (final t in rows)
                    ListTile(
                      leading: const Icon(Icons.groups_2_outlined),
                      title: Text(t['name'] as String),
                      subtitle: Text(t['role'] == 'ketua' ? 'Ketua' : 'Anggota'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => _openTeam(context, t['id'] as String),
                    ),
                ],
              );
            },
          ),
          // Card dari tim lain: aku pembimbing atau tamu (anggota khusus lomba itu).
          Live<Rows>(
            stream: cardRepo.watchSharedCards,
            builder: (context, rows) {
              if (rows.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SectionHeader('Lomba dari tim lain'),
                  for (final c in rows)
                    ListTile(
                      leading: Icon(c['role'] == 'pembimbing' ? Icons.school_outlined : Icons.person_add_alt),
                      title: Text(c['title'] as String),
                      subtitle: Text([
                        c['role'] == 'pembimbing' ? 'Pembimbing' : 'Tamu',
                        c['team_name'] as String? ?? '',
                        cardStatusLabels[c['status']] ?? '',
                      ].where((x) => x.isNotEmpty).join(' · ')),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CardScreen(cardId: c['id'] as String)),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'teams-fab',
        tooltip: 'Tambah tim',
        onPressed: () => _showAddMenu(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}

/// Satu tim: daftar card lomba.
class TeamScreen extends StatelessWidget {
  const TeamScreen({super.key, required this.teamId});

  final String teamId;

  Future<void> _newCard(BuildContext context) async {
    final result = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _NewCardDialog(),
    );
    if (result == null || !context.mounted) return;
    final (title, kind) = result;
    String? cardId;
    final ok = await runAction(
      context,
      () async => cardId = await cardRepo.createCard(teamId: teamId, title: title, kind: kind),
    );
    if (ok && cardId != null && context.mounted) {
      await Navigator.push(context, MaterialPageRoute(builder: (_) => CardScreen(cardId: cardId!)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Live<Rows>(
          stream: () => teamRepo.watchTeam(teamId),
          builder: (context, rows) => Text(rows.isEmpty ? 'Tim' : rows.first['name'] as String),
        ),
        actions: [
          IconButton(
            tooltip: 'Anggota dan kode tim',
            icon: const Icon(Icons.people_outline),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => MembersScreen(teamId: teamId)),
            ),
          ),
        ],
      ),
      body: Live<Rows>(
        stream: () => cardRepo.watchCards(teamId),
        builder: (context, rows) {
          if (rows.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Belum ada card lomba.\nTambahkan lomba yang sedang diincar.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final c in rows)
                ListTile(
                  leading: Icon(c['archived_at'] != null ? Icons.inventory_2_outlined : Icons.emoji_events_outlined),
                  title: Text(c['title'] as String),
                  subtitle: Text([
                    cardKindLabels[c['kind']] ?? '',
                    cardStatusLabels[c['status']] ?? '',
                    if (c['result'] != null) cardResultLabels[c['result']] ?? '',
                    if (c['archived_at'] != null) 'Diarsipkan',
                  ].where((s) => s.isNotEmpty).join(' · ')),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CardScreen(cardId: c['id'] as String)),
                  ),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'team-fab',
        onPressed: () => _newCard(context),
        icon: const Icon(Icons.add),
        label: const Text('Card lomba baru'),
      ),
    );
  }
}

class _NewCardDialog extends StatefulWidget {
  const _NewCardDialog();

  @override
  State<_NewCardDialog> createState() => _NewCardDialogState();
}

class _NewCardDialogState extends State<_NewCardDialog> {
  final _title = TextEditingController();
  String _kind = 'karya_tulis';

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Card lomba baru'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nama lomba'),
          ),
          const SizedBox(height: 16),
          const Text('Jenis lomba'),
          DropdownButton<String>(
            value: _kind,
            isExpanded: true,
            items: [
              for (final e in cardKindLabels.entries)
                DropdownMenuItem(value: e.key, child: Text(e.value)),
            ],
            onChanged: (v) => setState(() => _kind = v ?? _kind),
          ),
          const SizedBox(height: 8),
          Text(
            'Kategori: ${categoriesFor(_kind).join(', ')}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
        FilledButton(
          onPressed: () {
            final title = _title.text.trim();
            if (title.isEmpty) return;
            Navigator.pop(context, (title, _kind));
          },
          child: const Text('Buat'),
        ),
      ],
    );
  }
}

/// Anggota tim, kode tim, dan keluar dari tim.
class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.teamId});

  final String teamId;

  Future<void> _memberActions(BuildContext context, Map<String, dynamic> m) async {
    final userId = m['user_id'] as String;
    final isLeader = m['role'] == 'ketua';
    final action = await showModalBottomSheet<String>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(isLeader ? 'Jadikan anggota biasa' : 'Jadikan ketua'),
              onTap: () => Navigator.pop(sheetContext, 'role'),
            ),
            ListTile(
              title: const Text('Keluarkan dari tim'),
              onTap: () => Navigator.pop(sheetContext, 'remove'),
            ),
          ],
        ),
      ),
    );
    if (!context.mounted || action == null) return;
    if (action == 'role') {
      await runAction(context, () => teamRepo.setMemberRole(teamId, userId, isLeader ? 'anggota' : 'ketua'));
    } else if (action == 'remove') {
      final ok = await confirmDialog(
        context,
        title: 'Keluarkan ${m['display_name'] ?? 'anggota'}?',
        message: 'Tugas yang belum selesai akan menjadi belum ditugaskan. Catatannya tetap tersimpan.',
        confirm: 'Keluarkan',
      );
      if (ok && context.mounted) await runAction(context, () => teamRepo.removeMember(teamId, userId));
    }
  }

  Future<void> _leave(BuildContext context) async {
    final ok = await confirmDialog(
      context,
      title: 'Keluar dari tim?',
      message: 'Kamu tidak akan bisa melihat card tim ini lagi sampai bergabung kembali.',
      confirm: 'Keluar',
    );
    if (!ok || !context.mounted) return;
    final done = await runAction(context, () => teamRepo.leaveTeam(teamId));
    if (done && context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Anggota tim')),
      body: Live<String?>(
        stream: () => teamRepo.watchMyRole(teamId),
        builder: (context, myRole) => ListView(
          children: [
            Live<Rows>(
              stream: () => teamRepo.watchTeam(teamId),
              builder: (context, rows) {
                if (rows.isEmpty) return const SizedBox.shrink();
                final code = rows.first['join_code'] as String? ?? '';
                return ListTile(
                  leading: const Icon(Icons.vpn_key_outlined),
                  title: Text(code, style: const TextStyle(fontSize: 22, letterSpacing: 4)),
                  subtitle: const Text('Kode tim. Bagikan ke anggota baru.'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Salin',
                        icon: const Icon(Icons.copy),
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: code));
                          if (context.mounted) showMessage(context, 'Kode tim disalin');
                        },
                      ),
                      if (myRole == 'ketua')
                        IconButton(
                          tooltip: 'Ganti kode (kode lama tidak berlaku)',
                          icon: const Icon(Icons.refresh),
                          onPressed: () => runAction(
                            context,
                            () => teamRepo.regenerateJoinCode(teamId),
                            success: 'Kode baru dibuat',
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SectionHeader('Anggota'),
            Live<Rows>(
              stream: () => teamRepo.watchMembers(teamId),
              builder: (context, members) => Column(
                children: [
                  for (final m in members)
                    ListTile(
                      leading: Icon(m['role'] == 'ketua' ? Icons.star_outline : Icons.person_outline),
                      title: Text(m['display_name'] as String? ?? 'Pengguna'),
                      subtitle: Text([
                        m['role'] == 'ketua' ? 'Ketua' : 'Anggota',
                        if (m['status'] == 'keluar') 'sudah keluar',
                        if (m['user_id'] == currentUserId) 'kamu',
                      ].join(' · ')),
                      onTap: myRole == 'ketua' && m['status'] == 'aktif' && m['user_id'] != currentUserId
                          ? () => _memberActions(context, m)
                          : null,
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                onPressed: () => _leave(context),
                icon: const Icon(Icons.logout),
                label: const Text('Keluar dari tim'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

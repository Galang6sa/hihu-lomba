import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/progress.dart';
import '../domain/schedule.dart';
import '../domain/stages.dart';
import '../domain/templates.dart';
import '../domain/text_clean.dart';
import '../services/device_actions.dart';
import '../services/links.dart';
import 'calendar_picker.dart';
import 'budget_screen.dart';
import 'export_pdf.dart';
import 'flows.dart';
import 'import_ai.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'lomba_files.dart';
import 'todo_ai.dart';
import 'manage.dart';
import 'mascot.dart';
import 'parts.dart';
import 'polls.dart';
import 'recap.dart';
import 'timeline_screen.dart';
import 'reminder_prompt.dart';
import 'sync_sheet.dart';
import 'task_sheet.dart';
import 'selection.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Card lomba: Ringkasan, To-do, dan Catatan dalam tab berbentuk pil.
///
/// Peran menentukan apa yang bisa dilakukan:
///  * anggota tim  : semuanya, termasuk mengundang pembimbing/tamu
///  * tamu         : menulis di card ini (to-do, catatan, tahap), tanpa mengundang
///  * pembimbing   : membaca + komentar/masukan
/// Urutan tab halaman lomba.
const cardTabSummary = 0, cardTabTodo = 1, cardTabFiles = 2, cardTabNotes = 3;

class CardScreen extends StatelessWidget {
  const CardScreen({super.key, required this.cardId, this.initialTab = cardTabSummary, this.focusTaskId});

  final String cardId;
  final int initialTab;

  /// Tugas yang langsung ditampilkan (dari notifikasi).
  final String? focusTaskId;

  @override
  Widget build(BuildContext context) {
    return Live<Map<String, dynamic>?>(
      stream: () => cardRepo.watchCard(cardId),
      builder: (context, card) {
        if (card == null) {
          return Scaffold(
            body: SafeArea(
              child: Column(children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.all(hPage),
                    child: CircleIconButton(
                      icon: Icons.arrow_back_rounded,
                      tooltip: 'Kembali',
                      onPressed: () => Navigator.maybePop(context),
                    ),
                  ),
                ),
                const Expanded(
                  child: Center(
                    child: EmptyState(
                      pose: Pose.mikir,
                      who: Cast.koko,
                      title: 'Lomba ini belum ada di HP',
                      message: 'Tunggu sinkron sebentar, atau lombanya sudah dihapus.',
                    ),
                  ),
                ),
              ]),
            ),
          );
        }
        final teamId = card['team_id'] as String;
        return Live<String?>(
          stream: () => cardRepo.watchMyRole(cardId, teamId),
          builder: (context, role) {
            // Data tim belum sampai di HP (sinkron belum berhasil). Lomba yang
            // dibuat sendiri tetap bisa diisi; server memeriksa izinnya saat
            // perubahan dikirim.
            final waitingSync = role == null && card['team_name'] == null;
            final mine = card['created_by'] == currentUserId;
            return Live<String?>(
              stream: () => teamRepo.watchMyRole(teamId),
              builder: (context, teamRole) => _CardView(
                card: card,
                initialTab: initialTab,
                focusTaskId: focusTaskId,
                role: role ?? (waitingSync && mine ? 'anggota' : null),
                waitingSync: waitingSync,
                isLeader: teamRole == 'ketua',
              ),
            );
          },
        );
      },
    );
  }
}

class _CardView extends StatelessWidget {
  const _CardView({
    required this.card,
    required this.role,
    this.waitingSync = false,
    this.isLeader = false,
    this.initialTab = cardTabSummary,
    this.focusTaskId,
  });

  final Map<String, dynamic> card;
  final int initialTab;
  final String? focusTaskId;

  /// Ketua tim: boleh memindahkan lomba ke tempat sampah.
  final bool isLeader;

  /// Data tim lomba ini belum tersinkron ke HP.
  final bool waitingSync;

  /// 'anggota', 'tamu', 'pembimbing', atau null (akses sudah dicabut).
  final String? role;

  String get _cardId => card['id'] as String;
  String get _teamId => card['team_id'] as String;
  bool get _archived => card['archived_at'] != null;
  bool get _isMember => role == 'anggota';
  bool get _canWrite => (_isMember || role == 'tamu') && !_archived;

  Future<void> _more(BuildContext context) async {
    final guidebook = card['guidebook_url'] as String?;
    final choice = await showOptionsSheet<String>(
      context,
      title: card['title'] as String? ?? 'Lomba',
      message: 'Berkas, jadwal, dana, ekspor, dan undangan ada di baris pintasan di bawah judul.',
      options: [
        const SheetOption('recap', 'Putar recap', Icons.auto_awesome_rounded, subtitle: 'Animasi perjalanan lomba ini', tone: Tone.lavender),
        if (guidebook != null && guidebook.isNotEmpty)
          const SheetOption('guidebook', 'Buka guidebook', Icons.open_in_new_rounded, tone: Tone.blue),
        if (_canWrite)
          const SheetOption('import', 'Isi dari guidebook (AI)', Icons.auto_fix_high_rounded,
              subtitle: 'Tahapan, persyaratan, kriteria, hadiah', tone: Tone.lime),
        if (_canWrite)
          const SheetOption('rename', 'Ganti nama lomba', Icons.edit_rounded, tone: Tone.blue),
        if (_canWrite) const SheetOption('logo', 'Logo lomba', Icons.image_rounded),
        if (_isMember) const SheetOption('duplicate', 'Duplikat lomba', Icons.copy_all_rounded, subtitle: 'Untuk lomba yang diikuti lagi'),
        if (_isMember)
          const SheetOption('template', 'Simpan sebagai template tim', Icons.bookmark_add_rounded,
              subtitle: 'Struktur lomba ini bisa dipakai saat membuat lomba baru'),
        if (_isMember || role == 'tamu')
          SheetOption(
            'archive',
            _archived ? 'Pulihkan dari arsip' : 'Arsipkan lomba',
            _archived ? Icons.unarchive_rounded : Icons.inventory_2_rounded,
            subtitle: _archived ? null : 'Jadi baca-saja, bisa dipulihkan kapan saja',
          ),
        if (isLeader && !waitingSync)
          const SheetOption('trash', 'Hapus lomba', Icons.delete_outline_rounded,
              subtitle: 'Ke tempat sampah, terhapus permanen setelah 30 hari', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'summary':
        await shareLombaSummary(context, _cardId);
      case 'timeline':
        await openTimeline(context, cardId: _cardId, title: card['title'] as String?);
      case 'recap':
        await openLombaRecap(context, _cardId);
      case 'import':
        await Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => ImportGuidebookScreen(cardId: _cardId, teamId: _teamId)),
        );
      case 'logo':
        await logoFlow(context, hasLogo: card['logo_data'] != null, save: (data) => lombaExtras.setCardLogo(_cardId, data));
      case 'duplicate':
        final id = await duplicateLombaFlow(context, cardId: _cardId, title: card['title'] as String? ?? 'Lomba');
        if (id != null && context.mounted) await openCard(context, id);
      case 'template':
        final suggested = (card['title'] as String? ?? 'Template').replaceAll(RegExp(r'\s*\b(19|20)\d{2}\b'), '').trim();
        final name = await askText(
          context,
          title: 'Nama template',
          message: 'Tahapan, kategori, tugas, persyaratan, folder, dan tabel kriteria ikut tersimpan. '
              'Tanggal, orang, catatan, dan berkas tidak.',
          initial: suggested.isEmpty ? card['title'] as String? : suggested,
          confirm: 'Simpan template',
        );
        if (name != null && context.mounted) {
          await runAction(context, () => templateRepo.saveFromCard(_cardId, name),
              success: 'Template "$name" tersimpan. Pakai lewat + > Lomba baru.');
        }
      case 'calendar':
        await addToPhoneCalendarFlow(context, cardId: _cardId);
      case 'pdf':
        await openExportPdf(context, cardId: _cardId, canSave: _canWrite);
      case 'guidebook':
        await _openUrl(context, guidebook!);
      case 'invite_pembimbing':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'pembimbing');
      case 'invite_tamu':
        await inviteToCard(context, teamId: _teamId, cardId: _cardId, kind: 'tamu');
      case 'rename':
        final title = await askText(context, title: 'Ganti nama lomba', initial: card['title'] as String?, confirm: 'Simpan');
        if (title != null && context.mounted) await runAction(context, () => cardRepo.rename(_cardId, title));
      case 'archive':
        final ok = await runAction(
          context,
          () => cardRepo.setArchived(_cardId, !_archived),
          success: _archived ? 'Lomba dipulihkan' : 'Lomba diarsipkan',
        );
        // Salinan berkas offline lomba yang diarsipkan dibersihkan.
        if (ok && !_archived) await offlineFiles.cleanUp();
      case 'trash':
        final moved = await moveToTrashFlow(context, cardId: _cardId, title: card['title'] as String? ?? 'lomba ini');
        if (moved && context.mounted) Navigator.maybePop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pinned = asInt(card['pinned']) == 1;
    return DefaultTabController(
      length: 4,
      initialIndex: initialTab.clamp(0, 3),
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
              child: Row(children: [
                CircleIconButton(
                  icon: Icons.arrow_back_rounded,
                  tooltip: 'Kembali',
                  onPressed: () => Navigator.maybePop(context),
                ),
                const Spacer(),
                CircleIconButton(
                  icon: pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                  tooltip: pinned ? 'Lepas pin dari Hari ini' : 'Pin ke Hari ini',
                  background: pinned ? Brand.lime : null,
                  foreground: pinned ? Brand.ink : null,
                  onPressed: () async {
                    final ok = await runAction(context, () => cardRepo.setPinned(_cardId, _teamId, !pinned));
                    if (ok && context.mounted) {
                      showMessage(context, pinned ? 'Dilepas dari Hari ini' : 'Di-pin ke Hari ini');
                    }
                  },
                ),
                const SizedBox(width: 8),
                CircleIconButton(icon: Icons.more_horiz_rounded, tooltip: 'Lainnya', onPressed: () => _more(context)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 0),
              child: Row(children: [
                if (card['logo_data'] != null) ...[
                  Pressable(
                    onTap: _canWrite
                        ? () => logoFlow(context, hasLogo: true, save: (data) => lombaExtras.setCardLogo(_cardId, data))
                        : null,
                    semanticLabel: 'Logo lomba',
                    child: LogoBadge(data: card['logo_data'] as String?, size: 48, fallback: const SizedBox.shrink()),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(card['title'] as String? ?? '', style: context.tt.displaySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                ),
              ]),
            ),
            const SizedBox(height: 10),
            // Pintasan: aksi yang sering dipakai, selalu terlihat di semua tab.
            Builder(builder: (context) => _Shortcuts(
                  card: card,
                  role: role,
                  canWrite: _canWrite,
                  isMember: _isMember && !_archived,
                  onFiles: () => DefaultTabController.of(context).animateTo(cardTabFiles),
                )),
            if (_archived || role == 'pembimbing' || role == null || role == 'tamu' || waitingSync)
              Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 12, hPage, 0),
                child: _RoleNote(
                  archived: _archived,
                  role: role,
                  waitingSync: waitingSync,
                  onRestore: _archived && (_isMember || role == 'tamu')
                      ? () => runAction(context, () => cardRepo.setArchived(_cardId, false), success: 'Lomba dipulihkan')
                      : null,
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(hPage, 14, hPage, 6),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(99)),
                child: TabBar(
                  dividerColor: Colors.transparent,
                  indicatorSize: TabBarIndicatorSize.tab,
                  indicator: BoxDecoration(color: hc.ink, borderRadius: BorderRadius.circular(99)),
                  labelColor: hc.paper,
                  unselectedLabelColor: hc.ink2,
                  labelStyle: context.tt.labelLarge,
                  unselectedLabelStyle: context.tt.labelLarge,
                  splashFactory: NoSplash.splashFactory,
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  tabs: [
                    const Tab(height: 42, text: 'Ringkasan'),
                    Tab(
                      height: 42,
                      child: Live<Rows>(
                        stream: () => taskRepo.watchTasks(_cardId),
                        builder: (context, tasks) {
                          final open = tasks.where((t) => t['done_at'] == null).length;
                          return Text(open == 0 ? 'Tugas' : 'Tugas · $open');
                        },
                      ),
                    ),
                    const Tab(height: 42, text: 'Berkas'),
                    const Tab(height: 42, text: 'Catatan'),
                  ],
                ),
              ),
            ),
            Expanded(
              child: TabBarView(children: [
                _SummaryTab(
                  card: card,
                  readOnly: !_canWrite,
                  canManagePeople: _isMember && !_archived,
                  isMember: _isMember && !_archived,
                  isAdvisor: role == 'pembimbing' && !_archived,
                ),
                _TasksTab(
                  cardId: _cardId,
                  teamId: _teamId,
                  readOnly: !_canWrite,
                  currentStageId: card['current_stage_id'] as String?,
                  focusTaskId: focusTaskId,
                ),
                FilesBrowser(cardId: _cardId, teamId: _teamId, readOnly: !_canWrite, embedded: true),
                _NotesTab(
                  cardId: _cardId,
                  teamId: _teamId,
                  readOnly: _archived || role == null,
                  advisorMode: role == 'pembimbing',
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

/// Baris pintasan di bawah judul lomba (terlihat di semua tab).
class _Shortcuts extends StatelessWidget {
  const _Shortcuts({
    required this.card,
    required this.role,
    required this.canWrite,
    required this.isMember,
    required this.onFiles,
  });

  final Map<String, dynamic> card;
  final String? role;
  final bool canWrite;
  final bool isMember;
  final VoidCallback onFiles;

  String get _id => card['id'] as String;
  String get _teamId => card['team_id'] as String;

  Future<void> _invite(BuildContext context) async {
    final kind = await showOptionsSheet<String>(
      context,
      title: 'Undang ke lomba ini',
      options: const [
        SheetOption('pembimbing', 'Pembimbing', Icons.school_rounded,
            subtitle: 'Bisa membaca dan memberi masukan', tone: Tone.lavender),
        SheetOption('tamu', 'Tamu', Icons.person_add_alt_1_rounded,
            subtitle: 'Orang luar tim yang ikut lomba ini saja', tone: Tone.lavender),
      ],
    );
    if (kind != null && context.mounted) await inviteToCard(context, teamId: _teamId, cardId: _id, kind: kind);
  }

  @override
  Widget build(BuildContext context) {
    Widget chip(IconData icon, String label, VoidCallback onTap) =>
        PillButton(label: label, icon: icon, kind: PillKind.soft, onPressed: onTap);
    return PillRow(children: [
      chip(Icons.folder_rounded, 'Berkas', onFiles),
      if (canWrite) chip(Icons.auto_awesome_rounded, 'To-do AI', () => openTodoAi(context, _id)),
      chip(Icons.view_timeline_rounded, 'Jadwal', () => openTimeline(context, cardId: _id, title: card['title'] as String?)),
      if (role != null) chip(Icons.payments_rounded, 'Dana', () => openBudget(context, cardId: _id, canEdit: canWrite)),
      if (role != null)
        chip(Icons.picture_as_pdf_rounded, 'Ekspor PDF', () => openExportPdf(context, cardId: _id, canSave: canWrite)),
      if (isMember) chip(Icons.person_add_alt_1_rounded, 'Undang', () => _invite(context)),
      chip(Icons.event_available_rounded, 'Kalender HP', () => addToPhoneCalendarFlow(context, cardId: _id)),
      chip(Icons.send_rounded, 'Bagikan', () => shareLombaSummary(context, _id)),
    ]);
  }
}

class _RoleNote extends StatelessWidget {
  const _RoleNote({required this.archived, required this.role, this.waitingSync = false, this.onRestore});

  final bool archived;
  final String? role;
  final bool waitingSync;
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final (IconData icon, Tone tone, String text) = archived
        ? (Icons.inventory_2_rounded, Tone.neutral, 'Lomba ini diarsipkan dan hanya bisa dibaca.')
        : waitingSync
            ? (
                Icons.sync_problem_rounded,
                Tone.blue,
                role == null
                    ? 'Data tim lomba ini belum sampai di HP. Tunggu sinkron berhasil.'
                    : 'Data tim belum sampai di HP. Isian lomba ini tersimpan di HP dan terkirim setelah sinkron berhasil.',
              )
            : role == 'pembimbing'
                ? (Icons.school_rounded, Tone.lavender, 'Kamu pembimbing lomba ini: bisa membaca dan memberi masukan di Catatan.')
                : role == 'tamu'
                    ? (Icons.person_add_alt_1_rounded, Tone.lavender, 'Kamu tamu di lomba ini: bisa mengisi lomba ini saja.')
                    : (Icons.lock_clock_rounded, Tone.coral, 'Aksesmu ke lomba ini sudah tidak aktif.');
    final t = context.hc.tone(tone);
    return FlatCard(
      color: t.soft,
      radius: 20,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      onTap: waitingSync ? () => showSyncSheet(context) : null,
      child: Row(children: [
        Icon(icon, size: 20, color: t.ink),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: context.tt.bodyMedium?.copyWith(color: t.ink))),
        if (onRestore != null) PillButton(label: 'Pulihkan', kind: PillKind.primary, onPressed: onRestore),
      ]),
    );
  }
}

Future<void> _openUrl(BuildContext context, String url) async {
  final ok = await launchUrl(Uri.parse(normalizeUrl(url)), mode: LaunchMode.externalApplication);
  if (!ok && context.mounted) showMessage(context, 'Link tidak bisa dibuka');
}

/// Membuat undangan sekali pakai untuk satu card lalu menampilkan tokennya.
Future<void> inviteToCard(BuildContext context, {required String teamId, required String cardId, required String kind}) async {
  String? token;
  final ok = await runAction(
    context,
    () async => token = await cardRepo.createCardInvite(teamId: teamId, cardId: cardId, kind: kind),
  );
  if (!ok || token == null || !context.mounted) return;
  final who = kind == 'pembimbing' ? 'pembimbing' : 'tamu';
  await showHihuSheet<void>(
    context,
    builder: (sheetContext) {
      final hc = sheetContext.hc;
      Widget step(int n, String text) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hc.ink, shape: BoxShape.circle),
                child: Text('$n', style: sheetContext.tt.labelMedium?.copyWith(color: hc.paper)),
              ),
              const SizedBox(width: 12),
              Expanded(child: Padding(padding: const EdgeInsets.only(top: 3), child: Text(text, style: sheetContext.tt.bodyMedium))),
            ]),
          );
      return SheetBody(
        title: 'Undangan $who siap',
        children: [
          FlatCard(
            color: hc.anchor,
            padding: const EdgeInsets.all(16),
            child: SelectableText(
              token!,
              style: sheetContext.tt.bodyMedium?.copyWith(color: Brand.lime, letterSpacing: 0.5, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: 16),
          step(1, 'Kirim undangan ini ke $who lewat WA.'),
          step(2, 'Dia memasang Hihu Lomba dan masuk dengan Gmail-nya.'),
          step(3, 'Dia membuka link-nya, atau menempel token di tombol + > Gabung. Berlaku 7 hari, untuk satu orang.'),
        ],
        actions: [
          PillButton(
            label: 'Kirim lewat WA',
            icon: Icons.send_rounded,
            kind: PillKind.accent,
            large: true,
            expand: true,
            onPressed: () async {
              final ok = await shareToWhatsApp(inviteMessage(what: 'sebagai $who lomba', codeOrToken: token!));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
            },
          ),
          PillButton(
            label: 'Salin undangan',
            icon: Icons.content_copy_rounded,
            kind: PillKind.soft,
            expand: true,
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: inviteMessage(what: 'sebagai $who lomba', codeOrToken: token!)));
              if (sheetContext.mounted) Navigator.pop(sheetContext);
              if (context.mounted) showMessage(context, 'Undangan disalin');
            },
          ),
        ],
      );
    },
  );
}

// ---------------------------------------------------------------------------
// Ringkasan
// ---------------------------------------------------------------------------

class _SummaryTab extends StatelessWidget {
  const _SummaryTab({
    required this.card,
    required this.readOnly,
    required this.canManagePeople,
    required this.isMember,
    required this.isAdvisor,
  });

  final Map<String, dynamic> card;
  final bool readOnly;
  final bool canManagePeople;

  /// Anggota tim (ajakan ketemu khusus anggota).
  final bool isMember;

  /// Pembimbing lomba ini (bisa menjawab permintaan review).
  final bool isAdvisor;

  String get _cardId => card['id'] as String;

  Future<void> _editField(BuildContext context, String column, String title, String hint) async {
    final value = await askText(
      context,
      title: title,
      hint: hint,
      initial: card[column] as String?,
      maxLines: column == 'guidebook_url' ? 1 : 5,
      capitalization: column == 'guidebook_url' ? TextCapitalization.none : TextCapitalization.sentences,
      keyboardType: column == 'guidebook_url' ? TextInputType.url : null,
    );
    if (value == null || !context.mounted) return;
    final clean = column == 'guidebook_url' ? normalizeUrl(value) : value;
    await runAction(context, () => cardRepo.updateFields(_cardId, {column: clean}));
  }

  Future<void> _changeStatus(BuildContext context, String status) async {
    if (status != 'selesai') {
      await runAction(context, () => cardRepo.setStatus(_cardId, status));
      return;
    }
    final result = await showOptionsSheet<String>(
      context,
      title: 'Bagaimana hasilnya?',
      message: 'Hasil ini masuk ke riwayat prestasi tim.',
      options: [
        for (final e in cardResultLabels.entries)
          SheetOption(e.key, e.value, resultVisual(e.key).icon, tone: resultVisual(e.key).tone),
      ],
    );
    if (result == null || !context.mounted) return;
    int? rank;
    if (result == 'juara') {
      final pick = await showOptionsSheet<String>(
        context,
        title: 'Juara berapa?',
        options: const [
          SheetOption('1', 'Juara 1', Icons.emoji_events_rounded, tone: Tone.lime),
          SheetOption('2', 'Juara 2', Icons.emoji_events_rounded, tone: Tone.blue),
          SheetOption('3', 'Juara 3', Icons.emoji_events_rounded, tone: Tone.lavender),
          SheetOption('lain', 'Peringkat lain', Icons.military_tech_rounded),
        ],
      );
      if (pick == null || !context.mounted) return;
      if (pick == 'lain') {
        final text = await askText(context, title: 'Peringkat berapa?', hint: 'Angka, mis. 4', keyboardType: TextInputType.number);
        if (!context.mounted) return;
        rank = int.tryParse((text ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
      } else {
        rank = int.tryParse(pick);
      }
    }
    final ok = await runAction(context, () => cardRepo.setStatus(_cardId, 'selesai', result: result, rank: rank));
    if (!ok || !context.mounted) return;
    // Akhir yang berkesan (Peak-End Rule), juga saat tidak lolos.
    switch (result) {
      case 'juara':
        await showCelebration(context,
            title: rank == null ? 'Juara!' : 'Juara $rank!',
            message: 'Tercatat di prestasi tim. Bangga!',
            group: [(Cast.heksa, Pose.senang), (Cast.koko, Pose.juara), (Cast.semi, Pose.senang)]);
      case 'finalis':
        await showCelebration(context,
            title: 'Finalis!',
            message: 'Langkah besar. Tercatat di prestasi tim.',
            group: [(Cast.semi, Pose.senang), (Cast.koko, Pose.senang)]);
      case 'tidak_lolos':
        showMessage(context, 'Tercatat. Tulis pelajarannya di Catatan supaya lomba berikutnya lebih kuat.');
      default:
        showMessage(context, 'Lomba ditandai selesai.');
    }
  }

  Future<void> _addStage(BuildContext context) async {
    final title = await askText(context, title: 'Tahap baru', hint: 'Mis. Pengumpulan abstrak', confirm: 'Lanjut');
    if (title == null || !context.mounted) return;
    final when = await pickStageSchedule(context, title: title);
    if (!context.mounted) return;
    await runAction(
      context,
      () => taskRepo.addStage(
        cardId: _cardId,
        teamId: card['team_id'] as String,
        title: title,
        dueAt: when?.$2,
        startsAt: when?.$1,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = card['status'] as String? ?? 'diincar';
    return AppearScope(
      child: Live<Rows>(
        stream: () => taskRepo.watchStages(_cardId),
        builder: (context, stages) => Live<Rows>(
          stream: () => taskRepo.watchTasks(_cardId),
          builder: (context, tasks) {
            final progress = computeProgress(
              stages: stages,
              tasks: tasks,
              currentStageId: card['current_stage_id'] as String?,
            );
            final kind = kindVisual(card['kind'] as String?);
            return ListView(
              padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 40),
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Wrap(spacing: 6, runSpacing: 6, children: [
                    Tag(cardKindLabels[card['kind']] ?? 'Lomba', tone: kind.tone, icon: kind.icon),
                    Tag(cardStatusLabels[status] ?? '', tone: statusVisual(status).tone, icon: statusVisual(status).icon),
                    if (card['team_name'] != null)
                      Tag(card['team_name'] as String,
                          leading: TeamAvatar(name: card['team_name'] as String?, logo: card['team_logo'] as String?, size: 18, radius: 9)),
                  ]),
                ),
                Appear(
                  index: 0,
                  child: _ProgressHero(card: card, progress: progress, tasks: tasks, readOnly: readOnly),
                ),
                _CurrentStageCard(card: card, stages: stages, tasks: tasks, readOnly: readOnly),
                _ReadinessCard(
                  cardId: _cardId,
                  teamId: card['team_id'] as String,
                  lomba: card['title'] as String? ?? 'Lomba',
                  readOnly: readOnly,
                ),
                if (status == 'selesai') ...[
                  const SizedBox(height: 12),
                  FlatCard(
                    color: context.hc.anchor,
                    padding: const EdgeInsets.all(16),
                    onTap: () => openLombaRecap(context, _cardId),
                    child: Row(children: [
                      const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Recap lomba ini', style: context.tt.titleMedium?.copyWith(color: context.hc.onAnchor)),
                          Text('Putar animasi perjalanan tim, lalu bagikan.',
                              style: context.tt.bodySmall?.copyWith(color: context.hc.onAnchorMuted)),
                        ]),
                      ),
                      Icon(Icons.play_circle_fill_rounded, color: Brand.lime, size: 36),
                    ]),
                  ),
                ],
                SectionTitle(
                  'Timeline',
                  count: stages.isEmpty ? null : stages.length,
                  action: readOnly ? 'Gantt' : '+ Tahap',
                  onAction: readOnly
                      ? () => openTimeline(context, cardId: _cardId, title: card['title'] as String?)
                      : () => _addStage(context),
                ),
                if (stages.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: PillButton(
                        label: 'Lihat Gantt dan kalender',
                        icon: Icons.view_timeline_rounded,
                        kind: PillKind.soft,
                        onPressed: () => openTimeline(context, cardId: _cardId, title: card['title'] as String?),
                      ),
                    ),
                  ),
                Appear(
                  index: 3,
                  child: stages.isEmpty
                      ? const EmptyState(
                          compact: true,
                          pose: Pose.mikir,
                          who: Cast.koko,
                          title: 'Belum ada tahap',
                          message: 'Tambahkan tahap dari guidebook lomba, lengkap dengan deadline-nya.',
                        )
                      : FlatCard(
                          padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
                          child: Column(children: [
                            for (var i = 0; i < stages.length; i++)
                              _StageRow(
                                stage: stages[i],
                                cardTitle: card['title'] as String? ?? 'Lomba',
                                first: i == 0,
                                last: i == stages.length - 1,
                                current: stages[i]['id'] == progress.stageId,
                                readOnly: readOnly,
                              ),
                          ]),
                        ),
                ),
                const SectionTitle('Status'),
                Appear(
                  index: 1,
                  child: _StatusStepper(
                    status: status,
                    onChange: readOnly ? null : (s) => _changeStatus(context, s),
                  ),
                ),
                const SectionTitle('Detail lomba'),
                Appear(
                  index: 2,
                  child: FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: Column(children: [
                      _FieldRow(card: card, column: 'target', label: 'Target', hint: 'Mis. lolos final, juara 1',
                          icon: Icons.flag_rounded, tone: Tone.lime, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'main_idea', label: 'Ide atau judul utama', hint: 'Satu kalimat',
                          icon: Icons.lightbulb_rounded, tone: Tone.lavender, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'criteria', label: 'Catatan kriteria', hint: 'Hal penting dari juri',
                          icon: Icons.checklist_rounded, tone: Tone.blue, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'organizer', label: 'Penyelenggara', hint: 'Mis. BEM Universitas X',
                          icon: Icons.apartment_rounded, tone: Tone.neutral, onEdit: readOnly ? null : _editField),
                      _FieldRow(card: card, column: 'guidebook_url', label: 'Link guidebook', hint: 'Tempel link PDF/Drive',
                          icon: Icons.link_rounded, tone: Tone.coral, onEdit: readOnly ? null : _editField, last: true),
                    ]),
                  ),
                ),
                ObjectiveTables(card: card, canEdit: !readOnly),
                _ReviewSection(cardId: _cardId, teamId: card['team_id'] as String, isAdvisor: isAdvisor),
                if (isMember) PollsSection(cardId: _cardId, teamId: card['team_id'] as String, canEdit: true),
                _PeopleSection(cardId: _cardId, teamId: card['team_id'] as String, canManage: canManagePeople),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Fokus tahap aktif: goal, kriteria penilaian khusus tahap, dan berkas
/// wajibnya. Tahap aktif dipilih otomatis dari tanggal, bisa diganti manual.
class _CurrentStageCard extends StatelessWidget {
  const _CurrentStageCard({required this.card, required this.stages, required this.tasks, required this.readOnly});

  final Map<String, dynamic> card;
  final Rows stages;
  final Rows tasks;
  final bool readOnly;

  String get _cardId => card['id'] as String;

  Future<void> _choose(BuildContext context, CurrentStage pick) async {
    final choice = await showOptionsSheet<String>(
      context,
      title: 'Tahap aktif',
      message: 'Tahap aktif menentukan fokus To-do, kartu Tahap sekarang di Hari ini, dan cek kesiapan.',
      options: [
        SheetOption('', 'Otomatis dari tanggal', Icons.auto_mode_rounded,
            subtitle: pick.manual ? null : 'Sedang dipakai', tone: Tone.blue),
        for (final s in orderStages(stages))
          SheetOption(
            s['id'] as String,
            s['title'] as String? ?? 'Tahap',
            Icons.flag_rounded,
            subtitle: stageStateLabels[stageState(s)],
            tone: s['id'] == pick.id ? Tone.lime : Tone.neutral,
          ),
      ],
    );
    if (choice == null || !context.mounted) return;
    await runAction(context, () => taskRepo.setCurrentStage(_cardId, choice.isEmpty ? null : choice));
  }

  Future<void> _editGoal(BuildContext context, Map<String, dynamic> stage) async {
    final value = await askText(
      context,
      title: 'Goal tahap ${stage['title'] ?? ''}',
      message: 'Target tim untuk tahap ini, mis. "Abstrak lolos 50 besar" atau "Slide final siap H-2".',
      initial: stage['goal'] as String?,
      maxLines: 3,
    );
    if (value != null && context.mounted) {
      await runAction(context, () => taskRepo.setStageGoal(stage['id'] as String, value));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final pick = pickCurrentStage(stages, manualId: card['current_stage_id'] as String?);
    final stage = pick.stage;
    if (stage == null) return const SizedBox.shrink();
    final id = stage['id'] as String;
    final goal = (stage['goal'] as String? ?? '').trim();
    final due = parseTime(stage['due_at']);
    final reqs = tasks.where((t) => t['stage_id'] == id && asInt(t['requires_attachment']) == 1).toList();
    final attached = reqs.where((t) => t['done_at'] != null).length;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SectionTitle(
        'Tahap sekarang',
        action: readOnly || stages.length < 2 ? null : 'Ganti',
        onAction: readOnly || stages.length < 2 ? null : () => _choose(context, pick),
      ),
      FlatCard(
        padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(pick.manual ? 'Dipilih manual' : 'Otomatis dari tanggal', icon: pick.manual ? Icons.push_pin_rounded : Icons.auto_mode_rounded),
            if (pick.waiting) const Tag('Menunggu hasil', tone: Tone.coral, strong: true),
            if (due != null && !pick.waiting) Tag('${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}', tone: dueTone(due)),
          ]),
          const SizedBox(height: 10),
          Text(stage['title'] as String? ?? 'Tahap', style: context.tt.titleLarge),
          if (pick.waiting)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text('Deadline sudah lewat. Tandai lolos atau gugur di Timeline begitu hasilnya diumumkan.',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
            ),
          const SizedBox(height: 12),
          Pressable(
            onTap: readOnly ? null : () => _editGoal(context, stage),
            semanticLabel: 'Goal tahap',
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: hc.tone(Tone.lime).soft, borderRadius: BorderRadius.circular(16)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.flag_rounded, size: 20, color: hc.tone(Tone.lime).ink),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Goal tahap ini', style: context.tt.labelMedium?.copyWith(color: hc.tone(Tone.lime).ink)),
                    const SizedBox(height: 2),
                    Text(
                      goal.isNotEmpty ? goal : (readOnly ? 'Belum diisi' : 'Ketuk untuk menulis target tim di tahap ini'),
                      style: context.tt.bodyMedium?.copyWith(color: goal.isNotEmpty ? hc.ink : hc.ink3),
                    ),
                  ]),
                ),
                if (!readOnly) Icon(Icons.edit_rounded, size: 18, color: hc.tone(Tone.lime).ink),
              ]),
            ),
          ),
          const SizedBox(height: 14),
          Text('Kriteria penilaian tahap ini', style: context.tt.titleSmall),
          const SizedBox(height: 6),
          CriteriaTable(
            title: 'Kriteria penilaian tahap ini',
            raw: stage['criteria_table'] as String?,
            canEdit: !readOnly,
            withTitle: false,
            emptyText: 'Tahap ini dinilai dengan kriteria berbeda? Tambahkan di sini supaya tidak tercampur dengan tahap lain.',
            onSave: (rows) => taskRepo.setStageCriteria(id, rows),
          ),
          if (reqs.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Berkas wajib tahap ini · $attached/${reqs.length} terlampir', style: context.tt.titleSmall),
            const SizedBox(height: 6),
            for (final t in reqs)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [
                  Icon(
                    t['done_at'] != null ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    size: 18,
                    color: t['done_at'] != null ? hc.tone(Tone.lime).strong : hc.ink3,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(t['title'] as String? ?? '', style: context.tt.bodyMedium)),
                  if (t['done_at'] == null && !readOnly)
                    TextButton(
                      onPressed: () => attachFlow(
                        context,
                        cardId: _cardId,
                        teamId: card['team_id'] as String,
                        taskId: t['id'] as String,
                        title: t['title'] as String? ?? '',
                      ),
                      child: const Text('Lampirkan'),
                    ),
                ]),
              ),
          ],
        ]),
      ),
    ]);
  }
}

/// Pilih deadline (dianggap akhir hari, 23.59 waktu HP).
Future<DateTime?> pickDeadline(BuildContext context, {String? help, DateTime? initial}) async {
  final now = DateTime.now();
  final first = now.subtract(const Duration(days: 365));
  final last = now.add(const Duration(days: 730));
  var start = initial ?? now;
  if (start.isBefore(first)) start = first;
  if (start.isAfter(last)) start = last;
  final date = await showDatePicker(
    context: context,
    helpText: help ?? 'Pilih deadline',
    initialDate: start,
    firstDate: first,
    lastDate: last,
  );
  return date == null ? null : DateTime(date.year, date.month, date.day, 23, 59);
}

/// Jadwal tahap: satu tanggal (deadline) atau periode beberapa hari
/// (mis. pendaftaran 7–14 Sep). Hasil (mulai, deadline); mulai null = satu tanggal.
/// Null jika dibatalkan.
Future<(DateTime?, DateTime)?> pickStageSchedule(
  BuildContext context, {
  required String title,
  DateTime? start,
  DateTime? due,
}) async {
  final mode = await showOptionsSheet<String>(
    context,
    title: title,
    message: 'Tahap ini satu tanggal atau berlangsung beberapa hari?',
    options: const [
      SheetOption('range', 'Periode beberapa hari', Icons.date_range_rounded,
          subtitle: 'Mis. pendaftaran 7–14 Sep. Tampil sebagai batang panjang.', tone: Tone.lime),
      SheetOption('due', 'Satu tanggal', Icons.event_rounded, subtitle: 'Mis. deadline pengumpulan abstrak', tone: Tone.blue),
    ],
  );
  if (mode == null || !context.mounted) return null;
  if (mode == 'due') {
    final picked = await pickDeadline(context, help: 'Deadline "$title"', initial: due);
    return picked == null ? null : (null, picked);
  }
  final now = DateTime.now();
  final first = DateTime(now.year - 1, now.month, now.day);
  final last = DateTime(now.year + 2, now.month, now.day);
  DateTimeRange? initial;
  if (due != null && !due.isBefore(first) && !due.isAfter(last)) {
    final s = start != null && !start.isBefore(first) && !start.isAfter(due) ? start : due;
    initial = DateTimeRange(start: DateTime(s.year, s.month, s.day), end: DateTime(due.year, due.month, due.day));
  }
  final range = await showDateRangePicker(
    context: context,
    firstDate: first,
    lastDate: last,
    initialDateRange: initial,
    helpText: 'Periode "$title"',
    saveText: 'Simpan',
    fieldStartLabelText: 'Mulai',
    fieldEndLabelText: 'Selesai',
  );
  if (range == null) return null;
  final s = DateTime(range.start.year, range.start.month, range.start.day);
  final keepTime = due != null && due.year == range.end.year && due.month == range.end.month && due.day == range.end.day;
  final e = keepTime ? due : DateTime(range.end.year, range.end.month, range.end.day, 23, 59);
  final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;
  return (sameDay ? null : s, e);
}

/// Kartu jangkar: tahap sekarang, hitung mundur besar, progres bersegmen,
/// dan tanda bahaya hanya jika ada (Selective Attention).
class _ProgressHero extends StatelessWidget {
  const _ProgressHero({required this.card, required this.progress, required this.tasks, required this.readOnly});

  final Map<String, dynamic> card;
  final CardProgress progress;
  final Rows tasks;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final total = tasks.length;
    final done = tasks.where((t) => t['done_at'] != null).length;
    final finished = card['status'] == 'selesai' && card['result'] != null;
    final due = progress.stageDue;

    if (finished) {
      final result = card['result'] as String?;
      final pose = result == 'juara' ? Pose.juara : (result == 'finalis' ? Pose.senang : Pose.baca);
      return _AnchorBox(
        pose: pose,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Hasil lomba', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
          const SizedBox(height: 4),
          Text(resultText(result, card['result_rank']), style: context.tt.displayMedium?.copyWith(color: Brand.lime)),
          const SizedBox(height: 6),
          Text(
            result == 'juara' || result == 'finalis'
                ? 'Tercatat di prestasi tim.'
                : 'Pelajarannya bisa dicatat di tab Catatan.',
            style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
          ),
        ]),
      );
    }

    final pose = poseFor(
      overdue: progress.overdueCount,
      due: due,
      done: done,
      total: total,
      hasStage: progress.stageTitle != null,
    );
    return _AnchorBox(
      pose: pose,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Tahap sekarang', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
        const SizedBox(height: 4),
        Text(
          progress.stageTitle ?? 'Belum ada tahap aktif',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: context.tt.titleLarge?.copyWith(color: hc.onAnchor),
        ),
        const SizedBox(height: 10),
        if (due != null)
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(countdownParts(due).$1, style: context.tt.displayMedium?.copyWith(color: due.isBefore(DateTime.now()) ? hc.tone(Tone.coral).strong : Brand.lime, height: 1)),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(bottom: 3),
              child: Text(
                '${countdownParts(due).$2}  ·  ${formatDate(due)}',
                style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted),
              ),
            ),
          ])
        else if (progress.stageId != null && !readOnly)
          PillButton(
            label: 'Atur deadline tahap ini',
            icon: Icons.event_rounded,
            kind: PillKind.onAnchor,
            onPressed: () async {
              final picked = await pickDeadline(context, help: 'Deadline "${progress.stageTitle}"');
              if (picked != null && context.mounted) {
                await runAction(context, () => taskRepo.setStageDue(progress.stageId!, picked));
              }
            },
          ),
        const SizedBox(height: 16),
        ProgressSegments(done: done, total: total, fill: Brand.lime, track: hc.onAnchor.withValues(alpha: 0.16)),
        const SizedBox(height: 8),
        Text(progressLine(done, total), style: context.tt.labelMedium?.copyWith(color: hc.onAnchorMuted)),
        if (progress.hasWarnings) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 6, runSpacing: 6, children: [
            if (progress.overdueCount > 0)
              Tag('${progress.overdueCount} lewat tenggat', tone: Tone.coral, icon: Icons.warning_rounded, strong: true),
            if (progress.missingRequirements > 0)
              Tag('${progress.missingRequirements} persyaratan belum dilampiri', tone: Tone.lavender, icon: Icons.attach_file_rounded, strong: true),
          ]),
        ],
      ]),
    );
  }
}

class _AnchorBox extends StatelessWidget {
  const _AnchorBox({required this.child, required this.pose});

  final Widget child;
  final Pose pose;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(hRadius),
      child: Container(
        color: context.hc.anchor,
        child: Stack(children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 20, 20, 20), child: child),
          Positioned(right: -18, top: -6, child: Mascot(pose, who: Cast.koko, size: 104, onDark: true)),
        ]),
      ),
    );
  }
}

/// Status sebagai langkah yang tersambung garis (Law of Uniform Connectedness):
/// posisi sekarang dan arah selanjutnya terlihat sekaligus.
class _StatusStepper extends StatelessWidget {
  const _StatusStepper({required this.status, required this.onChange});

  final String status;
  final ValueChanged<String>? onChange;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final keys = cardStatusLabels.keys.toList();
    final found = keys.indexOf(status);
    final current = found < 0 ? 0 : found;
    return FlatCard(
      padding: const EdgeInsets.fromLTRB(6, 16, 6, 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        for (var i = 0; i < keys.length; i++)
          Expanded(
            child: Pressable(
              onTap: onChange == null || i == current ? null : () => onChange!(keys[i]),
              semanticLabel: 'Ubah status ke ${cardStatusLabels[keys[i]]}',
              child: Column(children: [
                Row(children: [
                  Expanded(child: Container(height: 3, color: i == 0 ? Colors.transparent : (i <= current ? Brand.lime : hc.line))),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: i < current ? Brand.lime : (i == current ? hc.ink : hc.card),
                      shape: BoxShape.circle,
                      border: Border.all(color: i <= current ? Colors.transparent : hc.line, width: 2),
                    ),
                    child: i < current
                        ? const Icon(Icons.check_rounded, size: 18, color: Brand.ink)
                        : i == current
                            ? Icon(statusVisual(keys[i]).icon, size: 16, color: hc.paper)
                            : null,
                  ),
                  Expanded(
                    child: Container(
                      height: 3,
                      color: i == keys.length - 1 ? Colors.transparent : (i < current ? Brand.lime : hc.line),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(
                  cardStatusLabels[keys[i]] ?? '',
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: context.tt.labelMedium?.copyWith(
                    color: i == current ? hc.ink : hc.ink3,
                    fontWeight: i == current ? FontWeight.w800 : FontWeight.w600,
                  ),
                ),
              ]),
            ),
          ),
      ]),
    );
  }
}

typedef _EditField = Future<void> Function(BuildContext context, String column, String title, String hint);

class _FieldRow extends StatelessWidget {
  const _FieldRow({
    required this.card,
    required this.column,
    required this.label,
    required this.hint,
    required this.icon,
    required this.tone,
    required this.onEdit,
    this.last = false,
  });

  final Map<String, dynamic> card;
  final String column;
  final String label;
  final String hint;
  final IconData icon;
  final Tone tone;
  final _EditField? onEdit;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final value = (card[column] as String?)?.trim() ?? '';
    final empty = value.isEmpty;
    final isLink = column == 'guidebook_url' && !empty;
    return Column(children: [
      Pressable(
        onTap: onEdit == null ? (isLink ? () => _openUrl(context, value) : null) : () => onEdit!(context, column, label, hint),
        scale: 0.985,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            IconTile(icon, tone: tone, size: 36),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
                const SizedBox(height: 2),
                Text(
                  empty ? (onEdit == null ? '-' : hint) : value,
                  maxLines: column == 'guidebook_url' ? 1 : 4,
                  overflow: TextOverflow.ellipsis,
                  style: context.tt.bodyLarge?.copyWith(
                    color: empty ? hc.ink3 : (isLink ? hc.tone(Tone.blue).ink : hc.ink),
                    fontStyle: empty ? FontStyle.italic : null,
                  ),
                ),
              ]),
            ),
            if (isLink)
              CircleIconButton(
                icon: Icons.open_in_new_rounded,
                tooltip: 'Buka guidebook',
                size: 40,
                background: hc.muted,
                onPressed: () => _openUrl(context, value),
              )
            else if (onEdit != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Icon(empty ? Icons.add_rounded : Icons.edit_rounded, size: 18, color: hc.ink3),
              ),
          ]),
        ),
      ),
      if (!last) Divider(height: 1, indent: 48, color: hc.line),
    ]);
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.stage,
    required this.cardTitle,
    required this.first,
    required this.last,
    required this.current,
    required this.readOnly,
  });

  final Map<String, dynamic> stage;
  final String cardTitle;
  final bool first;
  final bool last;
  final bool current;
  final bool readOnly;

  Future<void> _actions(BuildContext context) async {
    final id = stage['id'] as String;
    final cardId = stage['card_id'] as String;
    final title = stage['title'] as String? ?? 'Tahap';
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      message: due == null ? 'Belum bertanggal' : '${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}',
      options: [
        SheetOption('date', due == null ? 'Atur tanggal' : 'Ubah tanggal', Icons.date_range_rounded,
            subtitle: 'Satu tanggal atau periode (mis. 7–14 Sep)', tone: Tone.blue),
        if (!current) const SheetOption('active', 'Jadikan tahap aktif', Icons.my_location_rounded,
            subtitle: 'Fokus To-do dan kartu Hari ini pindah ke tahap ini', tone: Tone.lime),
        const SheetOption('goal', 'Atur goal tahap', Icons.flag_rounded, subtitle: 'Target tim untuk tahap ini'),
        if (outcome != 'lolos') const SheetOption('lolos', 'Tandai lolos', Icons.check_circle_rounded, tone: Tone.lime),
        if (outcome != 'gugur') const SheetOption('gugur', 'Tandai gugur', Icons.cancel_rounded, tone: Tone.coral),
        if (outcome != null) const SheetOption('reset', 'Belum ada hasil', Icons.radio_button_unchecked_rounded),
        if (due != null && due.isAfter(DateTime.now()))
          const SheetOption('calendar', 'Tambah ke kalender', Icons.event_available_rounded, tone: Tone.lavender),
        if (due != null && canSetAlarmFor(due))
          const SheetOption('alarm', 'Pasang alarm', Icons.alarm_rounded,
              subtitle: 'Satu jam sebelum deadline', tone: Tone.lavender),
        const SheetOption('rename', 'Ganti nama tahap', Icons.edit_rounded),
        if (!first) const SheetOption('up', 'Naikkan', Icons.arrow_upward_rounded),
        if (!last) const SheetOption('down', 'Turunkan', Icons.arrow_downward_rounded),
        const SheetOption('delete', 'Hapus tahap', Icons.delete_outline_rounded,
            subtitle: 'Tugasnya tetap ada', danger: true),
      ],
    );
    if (choice == null || !context.mounted) return;
    switch (choice) {
      case 'date':
        final picked = await pickStageSchedule(context, title: title, start: parseTime(stage['starts_at']), due: due);
        if (picked != null && context.mounted) {
          final ok = await runAction(context, () => taskRepo.setStageSchedule(id, picked.$1, picked.$2));
          if (ok && context.mounted) await askReminderPermissionOnce(context);
        }
      case 'active':
        await runAction(context, () => taskRepo.setCurrentStage(cardId, id), success: '"$title" jadi tahap aktif');
      case 'goal':
        final goal = await askText(context, title: 'Goal tahap $title', initial: stage['goal'] as String?, maxLines: 3);
        if (goal != null && context.mounted) await runAction(context, () => taskRepo.setStageGoal(id, goal));
      case 'calendar':
        await runAction(context, () => addToCalendar(title: '$title · $cardTitle', start: due!, details: 'Deadline tahap lomba'));
      case 'alarm':
        await runAction(context, () => setAlarmBefore(due!, 'Deadline: $title'));
      case 'rename':
        final name = await askText(context, title: 'Ganti nama tahap', initial: title, confirm: 'Simpan');
        if (name != null && context.mounted) await runAction(context, () => taskRepo.renameStage(id, name));
      case 'up':
        await runAction(context, () => taskRepo.moveStage(cardId, id, -1));
      case 'down':
        await runAction(context, () => taskRepo.moveStage(cardId, id, 1));
      case 'delete':
        final ok = await confirmDialog(context,
            title: 'Hapus tahap "$title"?', message: 'Tugas yang terhubung tetap ada.', confirm: 'Hapus tahap');
        if (ok && context.mounted) await runAction(context, () => taskRepo.deleteStage(id), success: 'Tahap dihapus');
      case 'lolos':
        final ok = await runAction(context, () => taskRepo.setStageOutcome(id, 'lolos'));
        if (ok && context.mounted) {
          HapticFeedback.mediumImpact();
          showMessage(context, 'Lolos! Lanjut ke tahap berikutnya.');
        }
      case 'gugur':
        await runAction(context, () => taskRepo.setStageOutcome(id, 'gugur'),
            success: 'Tercatat. Jangan lupa tandai hasil akhir lomba ini.');
      case 'reset':
        await runAction(context, () => taskRepo.setStageOutcome(id, null));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final due = parseTime(stage['due_at']);
    final outcome = stage['outcome'] as String?;
    final Color dotColor;
    final Widget? dotIcon;
    if (outcome == 'lolos') {
      dotColor = Brand.lime;
      dotIcon = const Icon(Icons.check_rounded, size: 14, color: Brand.ink);
    } else if (outcome == 'gugur') {
      dotColor = hc.tone(Tone.coral).strong;
      dotIcon = const Icon(Icons.close_rounded, size: 14, color: Brand.ink);
    } else if (current) {
      dotColor = Brand.blue;
      dotIcon = null;
    } else {
      dotColor = hc.muted;
      dotIcon = null;
    }
    return Pressable(
      onTap: readOnly ? null : () => _actions(context),
      scale: 0.985,
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(
            width: 24,
            child: Column(children: [
              Container(width: 2, height: 4, color: first ? Colors.transparent : hc.line),
              Container(
                width: 22,
                height: 22,
                decoration: BoxDecoration(
                  color: dotColor,
                  shape: BoxShape.circle,
                  border: current ? Border.all(color: hc.tone(Tone.blue).soft, width: 4) : null,
                ),
                child: dotIcon,
              ),
              Expanded(child: Container(width: 2, color: last ? Colors.transparent : hc.line)),
            ]),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 3, bottom: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  stage['title'] as String? ?? '',
                  style: context.tt.titleSmall?.copyWith(color: outcome == null || current ? hc.ink : hc.ink2),
                ),
                if ((stage['goal'] as String? ?? '').trim().isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text('Goal: ${(stage['goal'] as String).trim()}',
                        maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
                  ),
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: [
                  if (due != null)
                    Tag('${formatPeriod(parseTime(stage['starts_at']), due)} · ${relativeDays(due)}',
                        tone: outcome == null ? dueTone(due) : Tone.neutral)
                  else if (!readOnly)
                    const Tag('Atur tanggal', tone: Tone.blue, icon: Icons.event_rounded)
                  else
                    const Tag('Belum bertanggal'),
                  if (outcome != null)
                    Tag(stageOutcomeLabels[outcome] ?? outcome, tone: outcome == 'lolos' ? Tone.lime : Tone.coral, strong: true),
                  if (current && outcome == null) const Tag('Sekarang', tone: Tone.blue, strong: true),
                  if (stageState(stage) == StageState.menungguHasil) const Tag('Menunggu hasil', tone: Tone.coral),
                ]),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Permintaan review pembimbing. Pembimbing menjawab dengan masukan yang
/// ditautkan ke tugasnya; anggota melihat jawabannya di sini.
class _ReviewSection extends StatelessWidget {
  const _ReviewSection({required this.cardId, required this.teamId, required this.isAdvisor});

  final String cardId;
  final String teamId;
  final bool isAdvisor;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => taskRepo.watchReviews(cardId),
      builder: (context, rows) {
        if (rows.isEmpty) return const SizedBox.shrink();
        final waiting = rows.where((r) => r['feedback'] == null).length;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SectionTitle('Minta review', count: waiting == 0 ? null : waiting),
          for (final r in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: FlatCard(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(child: Text(r['title'] as String? ?? 'Tugas', style: context.tt.titleSmall)),
                    r['feedback'] == null
                        ? const Tag('Menunggu', tone: Tone.lavender, icon: Icons.hourglass_top_rounded)
                        : const Tag('Sudah direview', tone: Tone.lime, icon: Icons.check_rounded, strong: true),
                  ]),
                  Text(
                    'Diminta ${r['requester_name'] ?? 'anggota'} · ${formatDate(parseTime(r['review_requested_at']))}',
                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                  ),
                  if (r['feedback'] != null) ...[
                    const SizedBox(height: 8),
                    Text('"${r['feedback']}"', style: context.tt.bodyMedium),
                    if (r['reviewer_name'] != null)
                      Text('— ${r['reviewer_name']}', style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
                  ],
                  if (isAdvisor) ...[
                    const SizedBox(height: 10),
                    PillButton(
                      label: r['feedback'] == null ? 'Beri masukan' : 'Tambah masukan',
                      icon: Icons.rate_review_rounded,
                      kind: r['feedback'] == null ? PillKind.accent : PillKind.soft,
                      onPressed: () async {
                        final body = await askText(
                          context,
                          title: 'Masukan untuk "${r['title']}"',
                          hint: 'Tulis masukanmu',
                          confirm: 'Kirim',
                          maxLines: 5,
                        );
                        if (body == null || !context.mounted) return;
                        await runAction(
                          context,
                          () => noteRepo.addNote(
                            cardId: cardId,
                            teamId: teamId,
                            kind: 'masukan',
                            body: body,
                            taskId: r['id'] as String,
                          ),
                          success: 'Masukan terkirim',
                        );
                      },
                    ),
                  ],
                ]),
              ),
            ),
        ]);
      },
    );
  }
}

/// Pembimbing dan tamu, dengan tombol undang yang langsung terlihat.
class _PeopleSection extends StatelessWidget {
  const _PeopleSection({required this.cardId, required this.teamId, required this.canManage});

  final String cardId;
  final String teamId;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => cardRepo.watchCardPeople(cardId),
      builder: (context, people) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle('Pembimbing & tamu', count: people.isEmpty ? null : people.length),
          if (people.isEmpty)
            Text(
              canManage
                  ? 'Pembimbing bisa membaca dan memberi masukan. Tamu adalah orang luar tim yang ikut lomba ini saja.'
                  : 'Belum ada pembimbing atau tamu.',
              style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
            )
          else
            FlatCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(children: [
                for (final p in people)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Avatar(p['display_name'] as String?, userId: p['user_id'] as String?, size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(p['display_name'] as String? ?? 'Pengguna',
                            style: context.tt.titleSmall, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Tag(p['role'] == 'pembimbing' ? 'Pembimbing' : 'Tamu', tone: Tone.lavender),
                      if (canManage)
                        CircleIconButton(
                          icon: Icons.person_remove_rounded,
                          tooltip: 'Cabut akses',
                          size: 40,
                          background: Colors.transparent,
                          onPressed: () async {
                            final ok = await confirmDialog(
                              context,
                              title: 'Cabut akses ${p['display_name'] ?? ''}?',
                              message: 'Dia tidak bisa membuka lomba ini lagi. Tugas tamu yang belum selesai menjadi belum ditugaskan.',
                              confirm: 'Cabut akses',
                            );
                            if (ok && context.mounted) {
                              await runAction(context, () => cardRepo.removeCardAccess(p['id'] as String));
                            }
                          },
                        ),
                    ]),
                  ),
              ]),
            ),
          if (canManage) ...[
            const SizedBox(height: 12),
            Wrap(spacing: 8, runSpacing: 8, children: [
              PillButton(
                label: 'Undang pembimbing',
                icon: Icons.school_rounded,
                kind: PillKind.soft,
                onPressed: () => inviteToCard(context, teamId: teamId, cardId: cardId, kind: 'pembimbing'),
              ),
              PillButton(
                label: 'Undang tamu',
                icon: Icons.person_add_alt_1_rounded,
                kind: PillKind.soft,
                onPressed: () => inviteToCard(context, teamId: teamId, cardId: cardId, kind: 'tamu'),
              ),
            ]),
          ],
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// To-do per kategori
// ---------------------------------------------------------------------------

enum _TaskFilter { semua, punyaku, tanpaPj }

class _TasksTab extends StatefulWidget {
  const _TasksTab({required this.cardId, required this.teamId, required this.readOnly, this.currentStageId, this.focusTaskId});

  final String cardId;
  final String teamId;
  final bool readOnly;

  /// Tahap aktif pilihan manual (cards.current_stage_id).
  final String? currentStageId;

  /// Tugas dari notifikasi: semua tahap ditampilkan dan pilihannya langsung dibuka.
  final String? focusTaskId;

  @override
  State<_TasksTab> createState() => _TasksTabState();
}

class _TasksTabState extends State<_TasksTab> {
  _TaskFilter _filter = _TaskFilter.semua;

  /// Saringan tahap: 'aktif' (bawaan, tahap aktif lomba), 'semua', atau id tahap.
  late String _stageFilter = widget.focusTaskId == null ? 'aktif' : 'semua';
  String? _stageId;
  bool _focused = false;
  final _selection = SelectionController<Map<String, dynamic>>();
  Rows _tasks = const [];

  @override
  void dispose() {
    _selection.dispose();
    super.dispose();
  }

  /// Aksi untuk tugas terpilih (tahan lama sebuah tugas).
  List<BulkAction<Map<String, dynamic>>> _bulkActions(Rows categories, Rows members) {
    Future<bool> each(List<Map<String, dynamic>> items, Future<void> Function(String id) action, {String? success}) =>
        runAction(context, () async {
          for (final t in items) {
            await action(t['id'] as String);
          }
        }, success: success);
    String what(List<Map<String, dynamic>> items) => items.length == 1 ? '"${items.first['title']}"' : '${items.length} tugas';
    return [
      BulkAction(
        label: 'Tandai selesai',
        icon: Icons.check_circle_rounded,
        tone: Tone.lime,
        when: (items) => items.any((t) => t['done_at'] == null),
        run: (context, items) async {
          final open = items.where((t) => t['done_at'] == null).toList();
          final ok = await each(open, (id) => taskRepo.setDone(id, true));
          if (ok && context.mounted) {
            showMessage(context, '${what(open)} selesai', actionLabel: 'Batal', onAction: () async {
              for (final t in open) {
                await taskRepo.setDone(t['id'] as String, false);
              }
            });
          }
          return ok;
        },
      ),
      BulkAction(
        label: 'Tandai belum selesai',
        icon: Icons.radio_button_unchecked_rounded,
        when: (items) => items.every((t) => t['done_at'] != null),
        run: (context, items) => each(items, (id) => taskRepo.setDone(id, false)),
      ),
      BulkAction(
        label: 'Hapus',
        icon: Icons.delete_outline_rounded,
        danger: true,
        run: (context, items) async {
          final ok = await each(items, taskRepo.softDelete);
          if (ok && context.mounted) {
            showMessage(context, '${what(items)} dihapus', actionLabel: 'Batal', onAction: () async {
              for (final t in items) {
                await taskRepo.restore(t['id'] as String);
              }
            });
          }
          return ok;
        },
      ),
      BulkAction(
        label: 'Atur penanggung jawab',
        icon: Icons.person_rounded,
        tone: Tone.blue,
        run: (context, items) async {
          final picked = await showOptionsSheet<String>(
            context,
            title: 'Siapa yang pegang ${what(items)}?',
            options: [
              for (final m in members)
                SheetOption(m['user_id'] as String, personLabel(m), Icons.person_rounded,
                    subtitle: loadLabel(m), tone: toneFor(m['display_name'] as String?)),
              const SheetOption('', 'Belum ada penanggung jawab', Icons.person_off_rounded),
            ],
          );
          if (picked == null || !context.mounted) return false;
          return each(items, (id) => taskRepo.assign(id, picked.isEmpty ? null : picked));
        },
      ),
      BulkAction(
        label: 'Atur tenggat',
        icon: Icons.schedule_rounded,
        tone: Tone.lime,
        run: (context, items) async {
          final due = await pickDeadline(context, help: 'Tenggat ${what(items)}', initial: parseTime(items.first['due_at']));
          if (due == null || !context.mounted) return false;
          return each(items, (id) => taskRepo.setDue(id, due), success: 'Tenggat diatur ke ${formatDate(due)}');
        },
      ),
      if (categories.isNotEmpty)
        BulkAction(
          label: 'Pindah kategori',
          icon: Icons.folder_rounded,
          run: (context, items) async {
            final picked = await showOptionsSheet<String>(
              context,
              title: 'Pindahkan ${what(items)} ke',
              options: [
                for (final c in categories) SheetOption(c['id'] as String, c['name'] as String? ?? 'Kategori', Icons.folder_rounded),
                const SheetOption('', 'Tanpa kategori', Icons.folder_off_rounded),
              ],
            );
            if (picked == null || !context.mounted) return false;
            return each(items, (id) => taskRepo.setCategory(id, picked.isEmpty ? null : picked));
          },
        ),
      BulkAction(
        label: 'Ganti judul',
        icon: Icons.edit_rounded,
        single: true,
        run: (context, items) async {
          final t = items.first;
          final name = await askText(context, title: 'Ganti judul tugas', initial: t['title'] as String?, confirm: 'Simpan');
          if (name == null || !context.mounted) return false;
          return runAction(context, () => taskRepo.renameTask(t['id'] as String, name));
        },
      ),
    ];
  }

  /// Kategori yang tugas selesainya sedang dibuka (bawaannya tersembunyi:
  /// yang belum selesai lebih diingat dan diperhatikan, Zeigarnik Effect).
  final Set<String> _showDone = {};

  bool _passes(Map<String, dynamic> t) =>
      taskInStage(t, _stageId) &&
      switch (_filter) {
        _TaskFilter.semua => true,
        _TaskFilter.punyaku => t['assignee_id'] == currentUserId,
        _TaskFilter.tanpaPj => t['assignee_id'] == null,
      };

  Future<void> _toggle(Map<String, dynamic> t, bool done, int openInCard) async {
    final id = t['id'] as String;
    final ok = await runAction(context, () => taskRepo.setDone(id, done));
    if (!ok || !mounted || !done) return;
    if (openInCard == 1) {
      await showCelebration(context,
          title: 'Semua tugas beres!', message: 'Lomba ini tidak punya tugas terbuka lagi.', who: Cast.koko);
    } else {
      showMessage(context, 'Tugas selesai', actionLabel: 'Batal', onAction: () => taskRepo.setDone(id, false));
    }
  }

  Future<void> _actions(Map<String, dynamic> t, Rows members) async {
    final categories = await taskRepo.watchCategories(widget.cardId).first;
    if (!mounted) return;
    final id = t['id'] as String;
    final title = t['title'] as String? ?? 'Tugas';
    final needs = asInt(t['requires_attachment']) == 1 && t['done_at'] == null;
    final due = parseTime(t['due_at']);
    final reviewRequested = t['review_requested_at'] != null;
    final hasAdvisor = await cardRepo.hasAdvisor(widget.cardId);
    if (!mounted) return;
    final choice = await showOptionsSheet<String>(
      context,
      title: title,
      options: [
        if (needs) const SheetOption('attach', 'Lampirkan berkas', Icons.attach_file_rounded, subtitle: 'Unggah file atau tempel link; persyaratan langsung selesai', tone: Tone.lavender),
        SheetOption('assign', 'Penanggung jawab', Icons.person_rounded, subtitle: t['assignee_name'] as String? ?? 'Belum ada', tone: Tone.blue),
        SheetOption('due', 'Tenggat', Icons.schedule_rounded, subtitle: due == null ? 'Belum ada' : '${formatDate(due)} · ${relativeDays(due)}', tone: Tone.lime),
        if (due != null && due.isAfter(DateTime.now()) && t['done_at'] == null)
          const SheetOption('calendar', 'Tambah ke kalender', Icons.event_available_rounded, tone: Tone.lavender),
        if (due != null && t['done_at'] == null && canSetAlarmFor(due))
          const SheetOption('alarm', 'Pasang alarm', Icons.alarm_rounded, subtitle: 'Satu jam sebelum tenggat', tone: Tone.lavender),
        if (hasAdvisor)
          SheetOption('review', reviewRequested ? 'Batalkan permintaan review' : 'Minta review pembimbing', Icons.rate_review_rounded,
              subtitle: reviewRequested ? null : 'Pembimbing menjawab lewat masukan', tone: Tone.lavender),
        const SheetOption('rename', 'Ganti judul', Icons.edit_rounded),
        if (categories.isNotEmpty) const SheetOption('category', 'Pindah kategori', Icons.folder_rounded),
        const SheetOption('delete', 'Hapus tugas', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'attach':
        await attachFlow(context, cardId: widget.cardId, teamId: widget.teamId, taskId: id, title: title);
      case 'calendar':
        await runAction(context, () => addToCalendar(title: title, start: due!, details: 'Tenggat tugas lomba'));
      case 'alarm':
        await runAction(context, () => setAlarmBefore(due!, 'Tenggat: $title'));
      case 'review':
        await runAction(
          context,
          () => taskRepo.setReviewRequested(id, !reviewRequested),
          success: reviewRequested ? 'Permintaan review dibatalkan' : 'Review diminta. Pembimbing akan melihatnya di Ringkasan.',
        );
      case 'rename':
        final name = await askText(context, title: 'Ganti judul tugas', initial: title, confirm: 'Simpan');
        if (name != null && mounted) await runAction(context, () => taskRepo.renameTask(id, name));
      case 'category':
        final picked = await showOptionsSheet<String>(
          context,
          title: 'Pindah ke kategori',
          options: [
            for (final c in categories)
              SheetOption(c['id'] as String, c['name'] as String? ?? 'Kategori', Icons.folder_rounded,
                  tone: c['id'] == t['category_id'] ? Tone.lime : Tone.neutral),
            const SheetOption('', 'Tanpa kategori', Icons.folder_off_rounded),
          ],
        );
        if (picked != null && mounted) await runAction(context, () => taskRepo.setCategory(id, picked.isEmpty ? null : picked));
      case 'assign':
        final pickedUser = await showOptionsSheet<String>(
          context,
          title: 'Siapa yang pegang?',
          options: [
            for (final m in members)
              SheetOption(
                m['user_id'] as String,
                personLabel(m),
                Icons.person_rounded,
                subtitle: loadLabel(m),
                tone: toneFor(m['display_name'] as String?),
              ),
            const SheetOption('', 'Belum ada penanggung jawab', Icons.person_off_rounded),
          ],
        );
        if (pickedUser == null || !mounted) return;
        await runAction(context, () => taskRepo.assign(id, pickedUser.isEmpty ? null : pickedUser));
      case 'due':
        final pickedDue = await pickDeadline(context, help: 'Tenggat "$title"', initial: due);
        if (pickedDue != null && mounted) {
          final ok = await runAction(context, () => taskRepo.setDue(id, pickedDue));
          if (ok && mounted) await askReminderPermissionOnce(context);
        }
      case 'delete':
        // Hapus langsung dengan opsi batal: lebih cepat dan tetap aman (Postel's Law).
        final deleted = await runAction(context, () => taskRepo.softDelete(id));
        if (deleted && mounted) {
          showMessage(context, 'Tugas dihapus', actionLabel: 'Batal', onAction: () => taskRepo.restore(id));
        }
    }
  }

  Future<void> _add(Rows categories, Rows members, Rows stages, {String? categoryId}) async {
    await showHihuSheet<void>(
      context,
      builder: (_) => NewTaskSheet(
        cardId: widget.cardId,
        teamId: widget.teamId,
        categories: categories,
        members: members,
        stages: stages,
        categoryId: categoryId,
        stageId: _stageId,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Live<Rows>(
      stream: () => taskRepo.watchCategories(widget.cardId),
      builder: (context, categories) => Live<Rows>(
        stream: () => taskRepo.watchAssignable(widget.cardId, widget.teamId),
        builder: (context, members) => Live<Rows>(
          stream: () => taskRepo.watchStages(widget.cardId),
          builder: (context, stages) => Live<Rows>(
            stream: () => taskRepo.watchTasks(widget.cardId),
            builder: (context, tasks) {
              _tasks = tasks;
              _selection.sync({for (final t in tasks) t['id'] as String: t});
              // To-do fokus ke tahap aktif; tugas tanpa tahap tetap terlihat.
              final active = pickCurrentStage(stages, manualId: widget.currentStageId);
              final focus = widget.focusTaskId;
              if (focus != null && !_focused) {
                for (final t in tasks) {
                  if (t['id'] == focus) {
                    _focused = true;
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) _actions(t, members);
                    });
                  }
                }
              }
              _stageId = switch (_stageFilter) {
                'aktif' => active.id,
                'semua' => null,
                final id => stages.any((s) => s['id'] == id) ? id : active.id,
              };
              final done = tasks.where((t) => t['done_at'] != null).length;
              final openInCard = tasks.length - done;
              final groups = <String?, List<Map<String, dynamic>>>{};
              for (final t in tasks) {
                groups.putIfAbsent(t['category_id'] as String?, () => []).add(t);
              }
              int openCount(_TaskFilter f) => tasks.where((t) {
                    if (t['done_at'] != null || !taskInStage(t, _stageId)) return false;
                    return switch (f) {
                      _TaskFilter.semua => true,
                      _TaskFilter.punyaku => t['assignee_id'] == currentUserId,
                      _TaskFilter.tanpaPj => t['assignee_id'] == null,
                    };
                  }).length;

              final sections = <Widget>[];
              for (var i = 0; i < categories.length; i++) {
                final c = categories[i];
                sections.add(_category(
                  context,
                  key: c['id'] as String,
                  name: c['name'] as String? ?? 'Kategori',
                  visual: categoryVisual(c['name'] as String? ?? '', i),
                  tasks: groups[c['id']] ?? const [],
                  members: members,
                  openInCard: openInCard,
                  onAdd: widget.readOnly ? null : () => _add(categories, members, stages, categoryId: c['id'] as String),
                ));
              }
              final loose = groups[null] ?? const <Map<String, dynamic>>[];
              if (loose.isNotEmpty) {
                sections.add(_category(
                  context,
                  key: '_',
                  name: 'Tanpa kategori',
                  visual: const Visual(Icons.category_rounded, Tone.neutral),
                  tasks: loose,
                  members: members,
                  openInCard: openInCard,
                  onAdd: null,
                ));
              }

              return SelectionScope<Map<String, dynamic>>(
                controller: _selection,
                actions: _bulkActions(categories, members),
                noun: 'tugas',
                all: () => {for (final t in _tasks.where(_passes)) t['id'] as String: t},
                child: Stack(children: [
                ListView(
                  padding: const EdgeInsets.fromLTRB(0, 10, 0, 110),
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Row(children: [
                        Expanded(child: ProgressSegments(done: done, total: tasks.length)),
                        const SizedBox(width: 12),
                        Text(progressLine(done, tasks.length), style: context.tt.labelMedium?.copyWith(color: hc.ink2)),
                        const SizedBox(width: 6),
                        PickButton<Map<String, dynamic>>(controller: _selection),
                        if (!widget.readOnly) ...[
                          const SizedBox(width: 6),
                          CircleIconButton(
                            icon: Icons.tune_rounded,
                            tooltip: 'Atur kategori',
                            size: 40,
                            onPressed: () => showCategoryManager(context, cardId: widget.cardId, teamId: widget.teamId),
                          ),
                        ],
                      ]),
                    ),
                    if (stages.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      PillRow(children: [
                        for (final st in orderStages(stages))
                          ChoicePill(
                            label: st['id'] == active.id ? '${st['title'] ?? 'Tahap'} (aktif)' : st['title'] as String? ?? 'Tahap',
                            icon: st['id'] == active.id ? Icons.my_location_rounded : null,
                            selected: _stageId == st['id'],
                            onTap: () => setState(() {
                              _selection.clear();
                              _stageFilter = st['id'] == active.id ? 'aktif' : st['id'] as String;
                            }),
                          ),
                        ChoicePill(
                          label: 'Semua tahap',
                          selected: _stageId == null,
                          onTap: () => setState(() {
                            _selection.clear();
                            _stageFilter = 'semua';
                          }),
                        ),
                      ]),
                    ],
                    const SizedBox(height: 8),
                    PillRow(children: [
                      for (final f in _TaskFilter.values)
                        ChoicePill(
                          label: switch (f) {
                            _TaskFilter.semua => 'Semua',
                            _TaskFilter.punyaku => 'Tugasku',
                            _TaskFilter.tanpaPj => 'Belum ada PJ',
                          },
                          count: openCount(f),
                          selected: _filter == f,
                          onTap: () => setState(() => _filter = f),
                        ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: hPage),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        if (!widget.readOnly && tasks.isNotEmpty) ...[const SizedBox(height: 12), const SwipeTip()],
                        ...sections,
                      ]),
                    ),
                  ],
                ),
                if (!widget.readOnly)
                  Positioned(
                    right: hPage,
                    bottom: 16,
                    child: SafeArea(
                      top: false,
                      child: PillButton(
                        label: 'Tugas baru',
                        icon: Icons.add_rounded,
                        kind: PillKind.accent,
                        large: true,
                        onPressed: () => _add(categories, members, stages),
                      ),
                    ),
                  ),
              ]),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _category(
    BuildContext context, {
    required String key,
    required String name,
    required Visual visual,
    required List<Map<String, dynamic>> tasks,
    required Rows members,
    required int openInCard,
    required VoidCallback? onAdd,
  }) {
    final hc = context.hc;
    final visible = tasks.where(_passes).toList();
    final open = visible.where((t) => t['done_at'] == null).toList();
    final closed = visible.where((t) => t['done_at'] != null).toList();
    final showDone = _showDone.contains(key);
    if (_filter != _TaskFilter.semua && open.isEmpty && closed.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 36),
          const SizedBox(width: 10),
          Expanded(child: Text(name, style: context.tt.titleMedium)),
          Text('${closed.length}/${visible.length}', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
        ]),
        const SizedBox(height: 10),
        FlatCard(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (open.isEmpty && closed.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 0, 12),
                child: Text('Belum ada tugas.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
              ),
            for (var i = 0; i < open.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 52, color: hc.line),
              _row(open[i], members, openInCard),
            ],
            if (closed.isNotEmpty) ...[
              if (open.isNotEmpty) Divider(height: 1, indent: 52, color: hc.line),
              Pressable(
                onTap: () => setState(() => showDone ? _showDone.remove(key) : _showDone.add(key)),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                  child: Row(children: [
                    Icon(showDone ? Icons.expand_less_rounded : Icons.expand_more_rounded, size: 20, color: hc.ink3),
                    const SizedBox(width: 10),
                    Text('${closed.length} selesai', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
                  ]),
                ),
              ),
              if (showDone)
                for (final t in closed) _row(t, members, openInCard),
            ],
            if (onAdd != null) ...[
              Divider(height: 1, indent: 12, color: hc.line),
              Pressable(
                onTap: onAdd,
                semanticLabel: 'Tambah tugas di $name',
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                  child: Row(children: [
                    Icon(Icons.add_rounded, size: 20, color: hc.tone(Tone.blue).ink),
                    const SizedBox(width: 10),
                    Text('Tambah di $name', style: context.tt.labelLarge?.copyWith(color: hc.tone(Tone.blue).ink)),
                  ]),
                ),
              ),
            ],
          ]),
        ),
      ]),
    );
  }

  Widget _row(Map<String, dynamic> t, Rows members, int openInCard) {
    final hc = context.hc;
    final done = t['done_at'] != null;
    final needs = asInt(t['requires_attachment']) == 1;
    final due = parseTime(t['due_at']);
    final assignee = t['assignee_name'] as String?;
    return BulkItem<Map<String, dynamic>>(
      controller: _selection,
      id: t['id'] as String,
      item: t,
      enabled: !widget.readOnly,
      row: true,
      radius: 18,
      child: SwipeTask(
      id: t['id'] as String,
      onRight: widget.readOnly
          ? null
          : (needs && !done
              ? () => attachFlow(
                    context,
                    cardId: widget.cardId,
                    teamId: widget.teamId,
                    taskId: t['id'] as String,
                    title: t['title'] as String? ?? '',
                  )
              : () => _toggle(t, !done, openInCard)),
      rightLabel: needs && !done ? 'Lampirkan' : (done ? 'Belum selesai' : 'Selesai'),
      rightIcon: needs && !done ? Icons.attach_file_rounded : (done ? Icons.undo_rounded : Icons.check_rounded),
      onLeft: widget.readOnly || done ? null : () => postponeTaskFlow(context, t),
      leftLabel: postponeLabel(due),
      child: TaskRow(
      title: t['title'] as String? ?? '',
      done: done,
      needsAttachment: needs,
      onToggle: widget.readOnly ? null : (v) => _toggle(t, v, openInCard),
      onAttach: widget.readOnly
          ? null
          : () => attachFlow(
                context,
                cardId: widget.cardId,
                teamId: widget.teamId,
                taskId: t['id'] as String,
                title: t['title'] as String? ?? '',
              ),
      onTap: widget.readOnly ? null : () => _actions(t, members),
      meta: [
        if (t['assignee_id'] != null)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Avatar(assignee, userId: t['assignee_id'] as String?, size: 20),
            const SizedBox(width: 6),
            Text(
              t['assignee_id'] == currentUserId ? 'Kamu' : (assignee ?? 'Pengguna'),
              style: context.tt.labelMedium?.copyWith(color: hc.ink2),
            ),
          ])
        else
          const Tag('Belum ada PJ'),
        if (due != null) dueTag(due, done: done),
        if (needs && !done) const Tag('Perlu lampiran', tone: Tone.lavender, icon: Icons.attach_file_rounded),
        if (needs && done) const Tag('Terlampir', tone: Tone.lime, icon: Icons.check_rounded),
        if (t['review_requested_at'] != null) const Tag('Minta review', tone: Tone.lavender, icon: Icons.rate_review_rounded),
      ],
      ),
      ),
    );
  }

}

// ---------------------------------------------------------------------------
// Catatan dan keputusan
// ---------------------------------------------------------------------------

/// Catatan seperti percakapan (pola yang sudah akrab, Jakob's Law), dengan
/// warna per jenis: keputusan selalu lime (Law of Similarity).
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
  final _selection = SelectionController<Map<String, dynamic>>();
  late final _bulk = <BulkAction<Map<String, dynamic>>>[
    BulkAction(
      label: 'Salin teks',
      icon: Icons.content_copy_rounded,
      run: (context, items) async {
        await Clipboard.setData(ClipboardData(text: items.map((n) => n['body'] as String? ?? '').join('\n\n')));
        if (context.mounted) showMessage(context, items.length == 1 ? 'Teks disalin' : '${items.length} catatan disalin');
        return true;
      },
    ),
    if (!widget.advisorMode && !widget.readOnly)
      BulkAction(
        label: 'Sematkan / lepas',
        icon: Icons.push_pin_rounded,
        tone: Tone.lime,
        run: (context, items) => runAction(context, () async {
          final pin = items.any((n) => n['pinned_at'] == null);
          for (final n in items) {
            await noteRepo.setPinned(n['id'] as String, pin);
          }
        }),
      ),
    if (!widget.readOnly)
      BulkAction(
        label: 'Hapus catatanku',
        icon: Icons.delete_outline_rounded,
        danger: true,
        when: (items) => items.every((n) => n['author_id'] == currentUserId),
        run: (context, items) async {
          final ok = await runAction(context, () async {
            for (final n in items) {
              await noteRepo.softDelete(n['id'] as String);
            }
          });
          if (ok && context.mounted) {
            showMessage(context, '${items.length} catatan dihapus', actionLabel: 'Batal', onAction: () async {
              for (final n in items) {
                await noteRepo.restore(n['id'] as String);
              }
            });
          }
          return ok;
        },
      ),
  ];
  late String _kind = _kinds.first;
  String _filter = 'semua';

  /// Orang yang bisa disebut (@nama): anggota tim dan tamu lomba ini.
  Map<String, String> _people = const {};

  /// Kata setelah "@" yang sedang diketik, atau null.
  String? get _mentionQuery {
    final text = _body.text;
    final sel = _body.selection;
    final end = sel.isValid && sel.baseOffset <= text.length ? sel.baseOffset : text.length;
    final before = text.substring(0, end);
    final at = before.lastIndexOf('@');
    if (at < 0) return null;
    if (at > 0 && before[at - 1].trim().isNotEmpty) return null;
    final query = before.substring(at + 1);
    if (query.contains('\n') || query.length > 30) return null;
    return query;
  }

  void _insertMention(String name) {
    final text = _body.text;
    final sel = _body.selection;
    final end = sel.isValid && sel.baseOffset <= text.length ? sel.baseOffset : text.length;
    final at = text.substring(0, end).lastIndexOf('@');
    if (at < 0) return;
    final next = '${text.substring(0, at)}@$name ${text.substring(end)}';
    _body.value = TextEditingValue(text: next, selection: TextSelection.collapsed(offset: at + name.length + 2));
  }

  List<String> get _kinds => widget.advisorMode ? const ['masukan', 'komentar'] : const ['catatan', 'keputusan'];

  @override
  void initState() {
    super.initState();
    _body.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _body.dispose();
    _selection.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _body.text.trim();
    if (body.isEmpty) return;
    final mentions = mentionedIds(body, _people).where((id) => id != currentUserId).toList();
    final ok = await runAction(
      context,
      () => noteRepo.addNote(cardId: widget.cardId, teamId: widget.teamId, kind: _kind, body: body, mentions: mentions),
    );
    if (ok && mounted) {
      _body.clear();
      if (_kind == 'keputusan') showMessage(context, 'Keputusan tercatat. Sematkan jika penting untuk semua.');
      setState(() => _kind = _kinds.first);
    }
  }

  /// Tahan lama = pilih (sama seperti daftar lain); menu satu catatan lewat ⋯.
  Widget _bubble(Map<String, dynamic> n) => BulkItem<Map<String, dynamic>>(
        controller: _selection,
        id: n['id'] as String,
        item: n,
        row: true,
        radius: 20,
        child: _NoteBubble(note: n, onMore: () => _noteActions(n)),
      );

  Future<void> _noteActions(Map<String, dynamic> note) async {
    final pinned = note['pinned_at'] != null;
    final mine = note['author_id'] == currentUserId;
    final id = note['id'] as String;
    final choice = await showOptionsSheet<String>(
      context,
      title: noteKindLabels[note['kind']] ?? 'Catatan',
      options: [
        const SheetOption('copy', 'Salin teks', Icons.content_copy_rounded),
        if (!widget.advisorMode && !widget.readOnly)
          SheetOption('pin', pinned ? 'Lepas sematan' : 'Sematkan di atas', Icons.push_pin_rounded, tone: Tone.lime),
        if (mine && !widget.readOnly) const SheetOption('delete', 'Hapus catatanku', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case 'copy':
        await Clipboard.setData(ClipboardData(text: note['body'] as String? ?? ''));
        if (mounted) showMessage(context, 'Teks disalin');
      case 'pin':
        await runAction(context, () => noteRepo.setPinned(id, !pinned));
      case 'delete':
        final ok = await runAction(context, () => noteRepo.softDelete(id));
        if (ok && mounted) showMessage(context, 'Catatan dihapus', actionLabel: 'Batal', onAction: () => noteRepo.restore(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Column(
      children: [
        Expanded(
          child: Live<Rows>(
            stream: () => noteRepo.watchNotes(widget.cardId),
            builder: (context, notes) {
              _selection.sync({for (final n in notes) n['id'] as String: n});
              if (notes.isEmpty) {
                return ListView(children: const [
                  EmptyState(
                    pose: Pose.baca,
                    who: Cast.heksa,
                    title: 'Belum ada catatan',
                    message: 'Hasil rapat dan keputusan tim tinggal di sini, tidak tenggelam di grup chat. '
                        'Pesan WA juga bisa disimpan lewat menu Bagikan.',
                  ),
                ]);
              }
              final shown = notes.where((n) => switch (_filter) {
                    'keputusan' => n['kind'] == 'keputusan',
                    'catatan' => n['kind'] == 'catatan',
                    'masukan' => n['kind'] == 'masukan' || n['kind'] == 'komentar',
                    _ => true,
                  }).toList();
              final pinned = shown.where((n) => n['pinned_at'] != null).toList();
              final rest = shown.where((n) => n['pinned_at'] == null).toList();
              int count(String f) => notes.where((n) => switch (f) {
                    'keputusan' => n['kind'] == 'keputusan',
                    'catatan' => n['kind'] == 'catatan',
                    'masukan' => n['kind'] == 'masukan' || n['kind'] == 'komentar',
                    _ => true,
                  }).length;
              return SelectionScope<Map<String, dynamic>>(
                controller: _selection,
                actions: _bulk,
                noun: 'catatan',
                all: () => {for (final n in shown) n['id'] as String: n},
                child: ListView(
                padding: const EdgeInsets.fromLTRB(hPage, 10, hPage, 16),
                children: [
                  PillRow(padding: EdgeInsets.zero, children: [
                    for (final (key, label) in const [('semua', 'Semua'), ('keputusan', 'Keputusan'), ('catatan', 'Catatan'), ('masukan', 'Masukan')])
                      if (key == 'semua' || count(key) > 0)
                        ChoicePill(label: label, count: count(key), selected: _filter == key, onTap: () => setState(() => _filter = key)),
                  ]),
                  const SizedBox(height: 12),
                  if (shown.isEmpty)
                    Text('Belum ada di kategori ini.', style: context.tt.bodyMedium?.copyWith(color: hc.ink3)),
                  if (pinned.isNotEmpty) ...[
                    Row(children: [
                      Icon(Icons.push_pin_rounded, size: 16, color: hc.ink3),
                      const SizedBox(width: 6),
                      Text('Disematkan', style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
                    ]),
                    const SizedBox(height: 8),
                    for (final n in pinned) _bubble(n),
                    const SizedBox(height: 14),
                  ],
                  for (final n in rest) _bubble(n),
                ],
                ),
              );
            },
          ),
        ),
        if (!widget.readOnly)
          Container(
            decoration: BoxDecoration(color: hc.paper, border: Border(top: BorderSide(color: hc.line))),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(hPage, 10, 12, 10),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Live<Rows>(
                    stream: () => taskRepo.watchAssignable(widget.cardId, widget.teamId),
                    builder: (context, people) {
                      _people = {
                        for (final m in people)
                          if ((m['display_name'] as String? ?? '').isNotEmpty) m['user_id'] as String: m['display_name'] as String,
                      };
                      final query = _mentionQuery;
                      if (query == null) return const SizedBox.shrink();
                      final matches = _people.entries
                          .where((e) => e.key != currentUserId && e.value.toLowerCase().contains(query.toLowerCase()))
                          .take(6)
                          .toList();
                      if (matches.isEmpty) return const SizedBox.shrink();
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: PillRow(padding: EdgeInsets.zero, children: [
                          for (final m in matches)
                            ChoicePill(label: '@${m.value}', icon: Icons.alternate_email_rounded, selected: false, onTap: () => _insertMention(m.value)),
                        ]),
                      );
                    },
                  ),
                  Wrap(spacing: 8, children: [
                    for (final kind in _kinds)
                      ChoicePill(
                        label: noteKindLabels[kind] ?? kind,
                        icon: noteVisual(kind).icon,
                        selected: _kind == kind,
                        onTap: () => setState(() => _kind = kind),
                      ),
                  ]),
                  const SizedBox(height: 8),
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(
                      child: TextField(
                        controller: _body,
                        minLines: 1,
                        maxLines: 5,
                        textCapitalization: TextCapitalization.sentences,
                        style: context.tt.bodyLarge,
                        decoration: fieldDecoration(
                          context,
                          hint: switch (_kind) {
                            'keputusan' => 'Apa yang diputuskan?',
                            'masukan' => 'Masukan untuk tim...',
                            'komentar' => 'Tulis komentar...',
                            _ => 'Tulis catatan...',
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleIconButton(
                      icon: Icons.send_rounded,
                      tooltip: 'Kirim',
                      size: 52,
                      background: _body.text.trim().isEmpty ? hc.muted : hc.ink,
                      foreground: _body.text.trim().isEmpty ? hc.ink3 : hc.paper,
                      onPressed: _body.text.trim().isEmpty ? null : _send,
                    ),
                  ]),
                ]),
              ),
            ),
          ),
      ],
    );
  }
}

class _NoteBubble extends StatelessWidget {
  const _NoteBubble({required this.note, required this.onMore});

  final Map<String, dynamic> note;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final kind = note['kind'] as String?;
    final visual = noteVisual(kind);
    final mine = note['author_id'] == currentUserId;
    final bg = kind == 'catatan' || kind == null ? hc.card : hc.tone(visual.tone).soft;
    final author = mine ? 'Kamu' : (note['author_name'] as String? ?? 'Pengguna terhapus');
    return Padding(
      padding: EdgeInsets.only(bottom: 10, left: mine ? 36 : 0, right: mine ? 0 : 36),
      child: FlatCard(
        color: bg,
        radius: 22,
        padding: const EdgeInsets.fromLTRB(14, 10, 6, 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(note['author_name'] as String?, userId: note['author_id'] as String?, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '$author · ${formatDate(parseTime(note['created_at']), withTime: true)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.tt.labelMedium?.copyWith(color: hc.ink3),
              ),
            ),
            CircleIconButton(
              icon: Icons.more_horiz_rounded,
              tooltip: 'Aksi catatan',
              size: 36,
              background: Colors.transparent,
              foreground: hc.ink3,
              onPressed: onMore,
            ),
          ]),
          if (kind != 'catatan' && kind != null) ...[
            const SizedBox(height: 6),
            Tag(noteKindLabels[kind] ?? kind, tone: visual.tone, icon: visual.icon, strong: kind == 'keputusan'),
          ],
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(note['body'] as String? ?? '', style: context.tt.bodyLarge?.copyWith(color: hc.ink)),
          ),
        ]),
      ),
    );
  }
}

/// Cek kesiapan: persyaratan tanpa berkas yang deadline-nya tinggal 3 hari
/// atau kurang. Tampil hanya jika ada.
class _ReadinessCard extends StatelessWidget {
  const _ReadinessCard({required this.cardId, required this.teamId, required this.lomba, required this.readOnly});

  final String cardId;
  final String teamId;
  final String lomba;
  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    return Live<List<ReadinessItem>>(
      stream: () => readinessRepo.watchCard(cardId),
      builder: (context, items) {
        final soon = items.where((i) => i.deadline != null && daysUntil(i.deadline!) <= 3).toList();
        if (soon.isEmpty) return const SizedBox.shrink();
        final hc = context.hc;
        final tone = hc.tone(Tone.coral);
        final d = daysUntil(soon.first.deadline!);
        final rel = d < 0 ? 'deadline sudah lewat' : (d == 0 ? 'deadline hari ini' : 'deadline $d hari lagi');
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: FlatCard(
            color: tone.soft,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const IconTile(Icons.fact_check_rounded, tone: Tone.coral, size: 40, strong: true),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Cek kesiapan', style: context.tt.titleMedium?.copyWith(color: tone.ink)),
                    Text('${soon.length} persyaratan belum ada berkas · $rel',
                        style: context.tt.bodySmall?.copyWith(color: tone.ink)),
                  ]),
                ),
              ]),
              const SizedBox(height: 8),
              for (final i in soon.take(5))
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(i.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tt.titleSmall),
                        Text(
                          '${i.assigneeId == currentUserId ? 'Kamu' : (i.assigneeName ?? 'Belum ada PJ')}'
                          '${i.deadline == null ? '' : ' · ${formatDate(i.deadline)}'}',
                          style: context.tt.bodySmall?.copyWith(color: hc.ink2),
                        ),
                      ]),
                    ),
                    if (!readOnly)
                      TextButton.icon(
                        onPressed: () => attachFlow(context, cardId: cardId, teamId: teamId, taskId: i.taskId, title: i.title),
                        icon: const Icon(Icons.attach_file_rounded, size: 18),
                        label: const Text('Lampirkan'),
                      ),
                  ]),
                ),
              if (soon.length > 5)
                Text('+${soon.length - 5} lainnya di tab Tugas', style: context.tt.bodySmall?.copyWith(color: hc.ink2)),
              const SizedBox(height: 6),
              Align(
                alignment: Alignment.centerLeft,
                child: PillButton(
                  label: 'Ingatkan lewat WA',
                  icon: Icons.send_rounded,
                  kind: PillKind.soft,
                  onPressed: () async {
                    final ok = await shareToWhatsApp(readinessMessage(lomba, soon));
                    if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                  },
                ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

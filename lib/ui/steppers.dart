import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/backend.dart';
import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import '../services/links.dart';
import 'card_screen.dart';
import 'import_ai.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'mascot.dart';
import 'teams_screen.dart';
import 'theme.dart';
import 'visuals.dart';
import 'widgets.dart';

/// Kerangka stepper layar penuh: progres di atas, satu pertanyaan per langkah,
/// tombol utama di jangkauan jempol (Hick's Law, Goal-Gradient Effect).
class _StepFrame extends StatelessWidget {
  const _StepFrame({
    required this.step,
    required this.total,
    required this.title,
    required this.subtitle,
    required this.mascot,
    required this.child,
    required this.nextLabel,
    required this.onNext,
    this.onBack,
    this.busy = false,
    this.secondary,
  });

  final int step;
  final int total;
  final String title;
  final String subtitle;
  final Widget mascot;
  final Widget child;
  final String nextLabel;
  final VoidCallback? onNext;
  final VoidCallback? onBack;
  final bool busy;
  final Widget? secondary;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 0),
            child: Row(children: [
              CircleIconButton(
                icon: onBack == null ? Icons.close_rounded : Icons.arrow_back_rounded,
                tooltip: onBack == null ? 'Tutup' : 'Kembali',
                onPressed: onBack ?? () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 14),
              Expanded(child: ProgressSegments(done: step + 1, total: total)),
              const SizedBox(width: 12),
              Text('${step + 1}/$total', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
            ]),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0.06, 0), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: ListView(
                key: ValueKey(step),
                padding: const EdgeInsets.fromLTRB(hPage, 18, hPage, 24),
                children: [
                  Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Expanded(child: Text(title, style: context.tt.displayLarge)),
                    mascot,
                  ]),
                  const SizedBox(height: 6),
                  Text(subtitle, style: context.tt.bodyLarge?.copyWith(color: hc.ink3)),
                  const SizedBox(height: 20),
                  child,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(hPage, 8, hPage, 16),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (secondary != null) ...[secondary!, const SizedBox(height: 8)],
              PillButton(
                label: nextLabel,
                icon: Icons.arrow_forward_rounded,
                kind: PillKind.accent,
                large: true,
                expand: true,
                busy: busy,
                onPressed: onNext,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buat tim: nama → logo → undang
// ---------------------------------------------------------------------------

class CreateTeamStepper extends StatefulWidget {
  const CreateTeamStepper({super.key});

  @override
  State<CreateTeamStepper> createState() => _CreateTeamStepperState();
}

class _CreateTeamStepperState extends State<CreateTeamStepper> {
  final _name = TextEditingController();
  int _step = 0;
  String? _logo;
  String? _teamId;
  String? _code;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _busy = true);
    String? id;
    final ok = await runAction(context, () async => id = await teamRepo.createTeam(_name.text.trim()));
    if (!mounted) return;
    if (!ok || id == null) {
      setState(() => _busy = false);
      return;
    }
    final teamId = id!;
    if (_logo != null) {
      try {
        await lombaExtras.setTeamLogo(teamId, _logo);
      } catch (_) {
        // Logo bisa dipasang lagi dari halaman tim.
      }
    }
    String? code;
    try {
      code = await lombaExtras.joinCode(teamId);
    } catch (_) {}
    if (!mounted) return;
    HapticFeedback.mediumImpact();
    setState(() {
      _busy = false;
      _teamId = teamId;
      _code = code;
      _step = 2;
    });
  }

  void _finish() {
    final teamId = _teamId;
    if (teamId == null) return;
    Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => TeamScreen(teamId: teamId)));
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final name = _name.text.trim();
    switch (_step) {
      case 0:
        return _StepFrame(
          step: 0,
          total: 3,
          title: 'Nama tim',
          subtitle: 'Nama yang dikenal anggota. Satu tim bisa ikut banyak lomba.',
          mascot: const Mascot(Pose.halo, who: Cast.semi, size: 76),
          nextLabel: 'Lanjut',
          onNext: name.isEmpty ? null : () => setState(() => _step = 1),
          child: TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            style: context.tt.titleLarge,
            decoration: fieldDecoration(context, hint: 'Mis. Tim Riset Kampus'),
            onSubmitted: (_) {
              if (_name.text.trim().isNotEmpty) setState(() => _step = 1);
            },
          ),
        );
      case 1:
        return _StepFrame(
          step: 1,
          total: 3,
          title: 'Logo tim',
          subtitle: 'Opsional. Muncul di halaman tim dan recap. Bisa diganti kapan saja.',
          mascot: const Mascot(Pose.senang, who: Cast.semi, size: 76),
          nextLabel: _logo == null ? 'Lewati dan buat tim' : 'Buat tim',
          busy: _busy,
          onBack: _busy ? null : () => setState(() => _step = 0),
          onNext: _busy ? null : _create,
          child: Center(
            child: Column(children: [
              Pressable(
                onTap: () async {
                  final logo = await pickLogo(context);
                  if (logo != null && mounted) setState(() => _logo = logo);
                },
                semanticLabel: 'Pilih logo tim',
                child: LogoBadge(
                  data: _logo,
                  size: 140,
                  radius: 36,
                  fallback: Container(
                    decoration: BoxDecoration(color: hc.card, borderRadius: BorderRadius.circular(36), border: Border.all(color: hc.line)),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.add_photo_alternate_rounded, size: 36, color: hc.ink3),
                      const SizedBox(height: 6),
                      Text('Pilih gambar', style: context.tt.labelMedium?.copyWith(color: hc.ink3)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(name, style: context.tt.titleLarge),
              if (_logo != null)
                TextButton(onPressed: () => setState(() => _logo = null), child: const Text('Hapus logo')),
            ]),
          ),
        );
      default:
        final code = _code;
        final message = code == null ? null : inviteMessage(what: 'tim $name', codeOrToken: code);
        return _StepFrame(
          step: 2,
          total: 3,
          title: 'Ajak anggota',
          subtitle: 'Kirim undangan ke grup WA tim. Anggota memasang app, masuk, lalu membuka link-nya.',
          mascot: const MascotGroup([(Cast.heksa, Pose.senang), (Cast.semi, Pose.juara), (Cast.koko, Pose.senang)], size: 96),
          nextLabel: 'Selesai, buka tim',
          onNext: _finish,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            FlatCard(
              color: hc.anchor,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Kode tim', style: context.tt.labelLarge?.copyWith(color: hc.onAnchorMuted)),
                const SizedBox(height: 4),
                Text(
                  code == null ? 'Menunggu…' : (code.length == 6 ? '${code.substring(0, 3)} ${code.substring(3)}' : code),
                  style: context.tt.displayMedium?.copyWith(color: Brand.lime, letterSpacing: 4),
                ),
                const SizedBox(height: 4),
                Text(
                  code == null ? 'Kode tampil di halaman tim setelah tersinkron.' : 'Berlaku sampai ketua menggantinya.',
                  style: context.tt.bodyMedium?.copyWith(color: hc.onAnchorMuted),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            if (message != null)
              Wrap(spacing: 8, runSpacing: 8, children: [
                PillButton(
                  label: 'Kirim lewat WA',
                  icon: Icons.send_rounded,
                  kind: PillKind.primary,
                  onPressed: () async {
                    final ok = await shareToWhatsApp(message);
                    if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
                  },
                ),
                PillButton(
                  label: 'Salin undangan',
                  icon: Icons.content_copy_rounded,
                  kind: PillKind.soft,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: message));
                    if (context.mounted) showMessage(context, 'Undangan disalin');
                  },
                ),
              ]),
          ]),
        );
    }
  }
}

// ---------------------------------------------------------------------------
// Lomba baru: jenis → detail → tahapan → bagi tugas → cek
// ---------------------------------------------------------------------------

class NewLombaStepper extends StatefulWidget {
  const NewLombaStepper({super.key, required this.teams, this.teamId, this.withImport = false});

  /// Tim yang bisa dipilih (anggota aktif).
  final Rows teams;
  final String? teamId;

  /// Langsung membuka bedah guidebook dengan AI.
  final bool withImport;

  @override
  State<NewLombaStepper> createState() => _NewLombaStepperState();
}

class _NewLombaStepperState extends State<NewLombaStepper> {
  static const _total = 5;
  final _title = TextEditingController();
  final _organizer = TextEditingController();
  final _link = TextEditingController();
  final _target = TextEditingController();
  int _step = 0;
  late String? _teamId = widget.teamId ?? (widget.teams.length == 1 ? widget.teams.first['id'] as String : null);
  String _kind = 'karya_tulis';
  GuidebookImport? _imported;
  List<ImportedStage> _stages = templateFor('karya_tulis').stages.map((s) => ImportedStage(s, null)).toList();
  final Map<String, String> _assign = {};
  bool _busy = false;

  /// Template tim yang dipakai (null = template bawaan jenis lomba).
  String? _templateId;
  TeamTemplateData? _template;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
    if (widget.withImport) WidgetsBinding.instance.addPostFrameCallback((_) => _importGuidebook());
  }

  @override
  void dispose() {
    _title.dispose();
    _organizer.dispose();
    _link.dispose();
    _target.dispose();
    super.dispose();
  }

  void _setKind(String kind) {
    setState(() {
      _kind = kind;
      _templateId = null;
      _template = null;
      if (_imported == null || _imported!.stages.isEmpty) {
        _stages = templateFor(kind).stages.map((s) => ImportedStage(s, null)).toList();
      }
    });
  }

  void _useTemplate(Map<String, dynamic> row) {
    final data = TemplateRepository.parse(row);
    if (data == null) {
      showMessage(context, 'Template ini rusak. Hapus lalu simpan ulang dari lombanya.');
      return;
    }
    setState(() {
      _templateId = row['id'] as String;
      _template = data;
      _kind = data.kind;
      if (_imported == null || _imported!.stages.isEmpty) {
        _stages = data.structure.stages.map((s) => ImportedStage(s, null)).toList();
      }
      if (_organizer.text.trim().isEmpty) _organizer.text = data.fields['organizer'] ?? '';
      if (_link.text.trim().isEmpty) _link.text = data.fields['guidebook_url'] ?? '';
    });
  }

  Future<void> _templateOptions(Map<String, dynamic> row) async {
    final id = row['id'] as String;
    final choice = await showOptionsSheet<String>(
      context,
      title: row['name'] as String? ?? 'Template',
      options: const [
        SheetOption('rename', 'Ganti nama', Icons.edit_rounded),
        SheetOption('delete', 'Hapus template', Icons.delete_outline_rounded, danger: true),
      ],
    );
    if (choice == null || !mounted) return;
    if (choice == 'rename') {
      final name = await askText(context, title: 'Nama template', initial: row['name'] as String?, confirm: 'Simpan');
      if (name != null && mounted) await runAction(context, () => templateRepo.rename(id, name));
    } else {
      final ok = await confirmDialog(context,
          title: 'Hapus template "${row['name']}"?', message: 'Lomba yang sudah dibuat dari template ini tidak berubah.', confirm: 'Hapus');
      if (!ok || !mounted) return;
      if (await runAction(context, () => templateRepo.delete(id), success: 'Template dihapus') && _templateId == id && mounted) {
        _setKind(_kind);
      }
    }
  }

  Future<void> _importGuidebook() async {
    final result = await Navigator.push<GuidebookImport>(
      context,
      MaterialPageRoute(builder: (_) => const ImportGuidebookScreen()),
    );
    if (result == null || !mounted) return;
    setState(() {
      _imported = result;
      if (result.kind != null) _kind = result.kind!;
      if ((result.title ?? '').isNotEmpty) _title.text = result.title!;
      if ((result.organizer ?? '').isNotEmpty) _organizer.text = result.organizer!;
      if ((result.guidebookUrl ?? '').isNotEmpty) _link.text = result.guidebookUrl!;
      _stages = result.stages.isNotEmpty
          ? List.of(result.stages)
          : templateFor(_kind).stages.map((s) => ImportedStage(s, null)).toList();
      _step = 1;
    });
    showMessage(context, 'Terisi dari guidebook. Cek lagi tiap langkah.');
  }

  Future<void> _create() async {
    final teamId = _teamId;
    if (teamId == null) return;
    setState(() => _busy = true);
    String? cardId;
    final ok = await runAction(context, () async {
      final id = await cardRepo.createCard(teamId: teamId, title: _title.text.trim(), kind: _kind, custom: _template);
      cardId = id;
      await lombaExtras.setupNewLomba(
        cardId: id,
        teamId: teamId,
        stages: _stages,
        fields: {
          if (_organizer.text.trim().isNotEmpty) 'organizer': _organizer.text.trim(),
          if (_link.text.trim().isNotEmpty) 'guidebook_url': _link.text.trim(),
          if (_target.text.trim().isNotEmpty) 'target': _target.text.trim(),
        },
        imported: _imported,
        assignments: _assign,
      );
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final id = cardId;
    if (ok && id != null) {
      HapticFeedback.mediumImpact();
      Navigator.pushReplacement(context, MaterialPageRoute<void>(builder: (_) => CardScreen(cardId: id)));
    }
  }

  void _back() => setState(() => _step--);

  @override
  Widget build(BuildContext context) {
    return switch (_step) {
      0 => _kindStep(context),
      1 => _detailStep(context),
      2 => _stageStep(context),
      3 => _assignStep(context),
      _ => _reviewStep(context),
    };
  }

  Widget _kindStep(BuildContext context) {
    final hc = context.hc;
    return _StepFrame(
      step: 0,
      total: _total,
      title: 'Lomba apa?',
      subtitle: 'Jenisnya menentukan tahapan, tugas, dan persyaratan awal.',
      mascot: const Mascot(Pose.mikir, who: Cast.koko, size: 76),
      nextLabel: 'Lanjut',
      onNext: _teamId == null ? null : () => setState(() => _step = 1),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Pressable(
          onTap: _importGuidebook,
          semanticLabel: 'Isi otomatis dari guidebook dengan AI',
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: hc.anchor, borderRadius: BorderRadius.circular(hRadius)),
            child: Row(children: [
              const IconTile(Icons.auto_awesome_rounded, tone: Tone.lime, size: 44, strong: true),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Punya guidebook?', style: context.tt.titleMedium?.copyWith(color: hc.onAnchor)),
                  Text('Isi otomatis pakai AI: tahapan, tanggal, persyaratan, kriteria.',
                      style: context.tt.bodySmall?.copyWith(color: hc.onAnchorMuted)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: hc.onAnchor),
            ]),
          ),
        ),
        if (_imported != null) ...[
          const SizedBox(height: 8),
          const Tag('Terisi dari guidebook', tone: Tone.lime, icon: Icons.check_rounded, strong: true),
        ],
        if (widget.teamId == null && widget.teams.length > 1) ...[
          const SizedBox(height: 20),
          Text('Untuk tim', style: context.tt.titleSmall),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final t in widget.teams)
              ChoicePill(
                label: t['name'] as String? ?? 'Tim',
                leading: TeamAvatar(name: t['name'] as String?, logo: t['logo_data'] as String?, size: 22, radius: 11),
                selected: _teamId == t['id'],
                onTap: () => setState(() => _teamId = t['id'] as String),
              ),
          ]),
        ],
        Live<Rows>(
          stream: templateRepo.watchMine,
          builder: (context, templates) {
            if (templates.isEmpty) return const SizedBox.shrink();
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SizedBox(height: 20),
              Text('Template tim', style: context.tt.titleSmall),
              Text('Ketuk ⋯ untuk ganti nama atau hapus.', style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
              const SizedBox(height: 8),
              for (final t in templates)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(children: [
                    Expanded(
                    child: _ChoiceCard(
                      title: t['name'] as String? ?? 'Template',
                      subtitle: [
                        if (widget.teams.length > 1) t['team_name'] as String? ?? '',
                        (TemplateRepository.parse(t)?.structure.stages ?? const <String>[]).join(' → '),
                      ].where((x) => x.isNotEmpty).join(' · '),
                      visual: kindVisual(t['kind'] as String?),
                      selected: _templateId == t['id'],
                      onTap: () => _useTemplate(t),
                    ),
                    ),
                    IconButton(
                      tooltip: 'Pilihan template',
                      icon: const Icon(Icons.more_horiz_rounded),
                      onPressed: () => _templateOptions(t),
                    ),
                  ]),
                ),
            ]);
          },
        ),
        const SizedBox(height: 20),
        Text(_templateId == null ? 'Jenis lomba' : 'Atau pakai template bawaan', style: context.tt.titleSmall),
        const SizedBox(height: 8),
        for (final e in cardKindLabels.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _ChoiceCard(
              title: e.value,
              subtitle: templateFor(e.key).stages.join(' → '),
              visual: kindVisual(e.key),
              selected: _templateId == null && _kind == e.key,
              onTap: () => _setKind(e.key),
            ),
          ),
      ]),
    );
  }

  Widget _detailStep(BuildContext context) {
    return _StepFrame(
      step: 1,
      total: _total,
      title: 'Detail lomba',
      subtitle: 'Cukup nama dulu; sisanya bisa dilengkapi nanti.',
      mascot: const Mascot(Pose.baca, who: Cast.koko, size: 76),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: _title.text.trim().isEmpty ? null : () => setState(() => _step = 2),
      busy: _busy,
      // Jalur cepat: tahapan bawaan tanpa tanggal, bisa dilengkapi di halaman lomba.
      secondary: TextButton.icon(
        onPressed: _title.text.trim().isEmpty || _busy ? null : _create,
        icon: const Icon(Icons.bolt_rounded),
        label: const Text('Buat sekarang, lengkapi nanti'),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextField(
          controller: _title,
          onChanged: (_) => setState(() {}),
          autofocus: _title.text.isEmpty,
          textCapitalization: TextCapitalization.sentences,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Nama lomba', hint: 'Mis. LKTI OLIVIA 2027'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _organizer,
          textCapitalization: TextCapitalization.words,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Penyelenggara', hint: 'Opsional'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Link guidebook', hint: 'Opsional'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _target,
          textCapitalization: TextCapitalization.sentences,
          style: context.tt.bodyLarge,
          decoration: fieldDecoration(context, label: 'Target tim', hint: 'Mis. Lolos final'),
        ),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final t in const ['Lolos final', 'Juara 1', 'Juara 1–3', 'Belajar dulu'])
            ChoicePill(label: t, selected: _target.text == t, onTap: () => setState(() => _target.text = t)),
        ]),
      ]),
    );
  }

  Widget _stageStep(BuildContext context) {
    final hc = context.hc;
    return _StepFrame(
      step: 2,
      total: _total,
      title: 'Tahapan',
      subtitle: 'Isi tanggal dari guidebook supaya pengingat dan timeline jalan. Tahap bisa satu tanggal atau periode (mis. 7–14 Sep). Yang belum tahu boleh dikosongkan.',
      mascot: const Mascot(Pose.mikir, who: Cast.heksa, size: 76),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: () => setState(() => _step = 3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < _stages.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: FlatCard(
              padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
              radius: 20,
              child: Row(children: [
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: hc.tone(Tone.blue).soft, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: context.tt.labelMedium?.copyWith(color: hc.tone(Tone.blue).ink)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_stages[i].title, style: context.tt.titleSmall),
                    Text(
                      _stages[i].due == null
                          ? 'Belum bertanggal'
                          : (_stages[i].start != null
                              ? formatPeriod(_stages[i].start, _stages[i].due)
                              : formatDate(_stages[i].due, withTime: _stages[i].due!.hour != 23)),
                      style: context.tt.bodySmall?.copyWith(color: _stages[i].due == null ? hc.ink3 : hc.tone(Tone.blue).ink),
                    ),
                  ]),
                ),
                CircleIconButton(
                  icon: Icons.date_range_rounded,
                  tooltip: 'Atur tanggal atau periode',
                  size: 40,
                  onPressed: () async {
                    final s = _stages[i];
                    final picked = await pickStageSchedule(context, title: s.title, start: s.start, due: s.due);
                    if (picked != null && mounted) {
                      setState(() => _stages[i] = ImportedStage(s.title, picked.$2, start: picked.$1, criteria: s.criteria, deliverables: s.deliverables));
                    }
                  },
                ),
                CircleIconButton(
                  icon: Icons.close_rounded,
                  tooltip: 'Hapus tahap',
                  size: 40,
                  onPressed: () => setState(() => _stages.removeAt(i)),
                ),
              ]),
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            label: 'Tambah tahap',
            icon: Icons.add_rounded,
            kind: PillKind.soft,
            onPressed: () async {
              final name = await askText(context, title: 'Tahap baru', hint: 'Mis. Technical meeting', confirm: 'Tambah');
              if (name != null && name.trim().isNotEmpty && mounted) setState(() => _stages.add(ImportedStage(name.trim(), null)));
            },
          ),
        ),
      ]),
    );
  }

  Widget _assignStep(BuildContext context) {
    final teamId = _teamId;
    final categories = [
      ...(_template?.structure ?? templateFor(_kind)).categories,
      if (_imported != null && _imported!.deliverables.isNotEmpty) 'Berkas wajib',
    ];
    return _StepFrame(
      step: 3,
      total: _total,
      title: 'Bagi tugas',
      subtitle: 'Pilih penanggung jawab tiap kategori. Semua tugas di kategori itu langsung jadi miliknya.',
      mascot: const MascotGroup([(Cast.semi, Pose.senang), (Cast.koko, Pose.halo)], size: 84),
      nextLabel: 'Lanjut',
      onBack: _back,
      onNext: () => setState(() => _step = 4),
      secondary: TextButton(
        onPressed: () => setState(() {
          _assign.clear();
          _step = 4;
        }),
        child: const Text('Nanti saja'),
      ),
      child: teamId == null
          ? const SizedBox.shrink()
          : Live<Rows>(
              stream: () => teamRepo.watchMembers(teamId),
              builder: (context, all) {
                final members = all.where((m) => m['status'] == 'aktif').toList();
                return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < categories.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          IconTile(categoryVisual(categories[i], i).icon, tone: categoryVisual(categories[i], i).tone, size: 30),
                          const SizedBox(width: 8),
                          Text(categories[i], style: context.tt.titleSmall),
                        ]),
                        const SizedBox(height: 8),
                        Wrap(spacing: 8, runSpacing: 8, children: [
                          for (final m in members)
                            ChoicePill(
                              label: m['user_id'] == currentUserId ? 'Aku' : (m['display_name'] as String? ?? 'Anggota'),
                              selected: _assign[categories[i]] == m['user_id'],
                              onTap: () => setState(() {
                                final id = m['user_id'] as String;
                                if (_assign[categories[i]] == id) {
                                  _assign.remove(categories[i]);
                                } else {
                                  _assign[categories[i]] = id;
                                }
                              }),
                            ),
                        ]),
                      ]),
                    ),
                  if (members.length <= 1)
                    Text('Anggota lain muncul di sini setelah bergabung ke tim.',
                        style: context.tt.bodySmall?.copyWith(color: context.hc.ink3)),
                ]);
              },
            ),
    );
  }

  Widget _reviewStep(BuildContext context) {
    final hc = context.hc;
    final template = _template?.structure ?? templateFor(_kind);
    final team = widget.teams.where((t) => t['id'] == _teamId).toList();
    final dated = _stages.where((s) => s.due != null).length;
    final imported = _imported;
    final extra = imported == null ? 0 : imported.requirements.length + imported.deliverables.length;
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(children: [
            Icon(icon, size: 20, color: hc.ink2),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: context.tt.bodyLarge)),
          ]),
        );
    return _StepFrame(
      step: 4,
      total: _total,
      title: 'Siap?',
      subtitle: 'Semua bisa diubah lagi di halaman lomba.',
      mascot: const MascotGroup([(Cast.heksa, Pose.juara), (Cast.semi, Pose.senang), (Cast.koko, Pose.juara)], size: 96),
      nextLabel: 'Buat lomba',
      busy: _busy,
      onBack: _busy ? null : _back,
      onNext: _busy ? null : _create,
      child: FlatCard(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(_title.text.trim(), style: context.tt.titleLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 6, runSpacing: 6, children: [
            Tag(cardKindLabels[_kind] ?? 'Lomba', tone: kindVisual(_kind).tone, icon: kindVisual(_kind).icon),
            if (team.isNotEmpty)
              Tag(team.first['name'] as String? ?? '',
                  leading: TeamAvatar(
                      name: team.first['name'] as String?, logo: team.first['logo_data'] as String?, size: 18, radius: 9)),
          ]),
          const SizedBox(height: 16),
          line(Icons.flag_rounded, '${_stages.length} tahap, $dated sudah bertanggal'),
          line(Icons.checklist_rounded, '${template.tasks.length + extra} tugas dan persyaratan dari template${imported == null ? '' : ' + guidebook'}'),
          line(Icons.person_rounded, _assign.isEmpty ? 'Penanggung jawab diatur nanti' : '${_assign.length} kategori sudah ada PJ'),
          if (imported != null && imported.criteria.isNotEmpty) line(Icons.table_chart_rounded, '${imported.criteria.length} kriteria penilaian'),
          if (_target.text.trim().isNotEmpty) line(Icons.emoji_events_rounded, 'Target: ${_target.text.trim()}'),
        ]),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({required this.title, required this.subtitle, required this.visual, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final Visual visual;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Pressable(
      onTap: onTap,
      haptic: true,
      semanticLabel: title,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: hc.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
        ),
        child: Row(children: [
          IconTile(visual.icon, tone: visual.tone, size: 42, strong: selected),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.titleSmall),
              Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ]),
          ),
          if (selected) Icon(Icons.check_circle_rounded, color: hc.ink),
        ]),
      ),
    );
  }
}

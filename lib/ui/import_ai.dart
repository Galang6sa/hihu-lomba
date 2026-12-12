import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Bedah guidebook dengan AI pilihan pengguna (ChatGPT, Gemini, dll.):
/// salin prompt, tempel hasilnya, cek pratinjau, lalu terapkan.
///
/// Dengan [cardId]: hasilnya langsung diterapkan ke lomba itu.
/// Tanpa [cardId]: layar ditutup dengan [GuidebookImport] (dipakai stepper lomba baru).
class ImportGuidebookScreen extends StatefulWidget {
  const ImportGuidebookScreen({super.key, this.cardId, this.teamId});

  final String? cardId;
  final String? teamId;

  @override
  State<ImportGuidebookScreen> createState() => _ImportGuidebookScreenState();
}

class _ImportGuidebookScreenState extends State<ImportGuidebookScreen> with WidgetsBindingObserver {
  final _answer = TextEditingController();
  GuidebookImport? _result;
  String? _error;
  bool _replaceStages = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _answer.dispose();
    super.dispose();
  }

  /// Kembali dari app AI dengan jawaban di clipboard: langsung dibaca, tidak
  /// perlu menekan tombol tempel.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || _answer.text.trim().isNotEmpty || _result != null) return;
    Clipboard.getData(Clipboard.kTextPlain).then((data) {
      final text = data?.text ?? '';
      if (!mounted || text == guidebookPrompt || !text.contains('{') || !text.contains('tahapan')) return;
      _answer.text = text;
      _read();
      if (_result != null) showMessage(context, 'Jawaban AI dari clipboard sudah dibaca. Cek pratinjaunya.');
    });
  }

  Future<void> _copyPrompt() async {
    await Clipboard.setData(const ClipboardData(text: guidebookPrompt));
    if (mounted) showMessage(context, 'Prompt disalin. Tempel di AI, lalu lampirkan guidebook-nya.');
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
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
        final result = parseGuidebookJson(_answer.text);
        if (result.isEmpty) {
          _error = 'Jawaban terbaca, tapi isinya kosong. Pastikan guidebook ikut dikirim ke AI.';
          _result = null;
        } else {
          _result = result;
          _error = null;
        }
      } on FormatException catch (e) {
        _result = null;
        _error = e.message;
      }
    });
  }

  Future<void> _apply() async {
    final result = _result;
    if (result == null) return;
    final cardId = widget.cardId;
    final teamId = widget.teamId;
    if (cardId == null || teamId == null) {
      Navigator.pop(context, result);
      return;
    }
    setState(() => _busy = true);
    final ok = await runAction(
      context,
      () => lombaExtras.applyImport(cardId: cardId, teamId: teamId, data: result, replaceStages: _replaceStages),
      success: 'Isi guidebook diterapkan',
    );
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, result);
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) showMessage(context, 'Tidak bisa membuka $url');
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final result = _result;
    Widget step(int n, String title, String body, List<Widget> actions) => FlatCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: hc.ink, shape: BoxShape.circle),
                child: Text('$n', style: context.tt.labelLarge?.copyWith(color: hc.paper)),
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: context.tt.titleMedium)),
            ]),
            const SizedBox(height: 8),
            Text(body, style: context.tt.bodyMedium?.copyWith(color: hc.ink2)),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: actions),
            ],
          ]),
        );

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
            ),
            const SizedBox(height: 10),
            Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(child: Text('Bedah guidebook', style: context.tt.displayLarge)),
              const Mascot(Pose.baca, who: Cast.heksa, size: 72),
            ]),
            const SizedBox(height: 6),
            Text(
              'AI membaca guidebook, app mengisi tahapan, tanggal, persyaratan, kriteria, dan hadiah. '
              'Gratis, pakai akun AI-mu sendiri.',
              style: context.tt.bodyLarge?.copyWith(color: hc.ink3),
            ),
            const SizedBox(height: 16),
            step(1, 'Salin prompt', 'Prompt ini meminta AI menjawab dalam format yang dibaca app.', [
              PillButton(label: 'Salin prompt', icon: Icons.content_copy_rounded, kind: PillKind.accent, onPressed: _copyPrompt),
            ]),
            const SizedBox(height: 10),
            step(2, 'Kirim ke AI bersama guidebook', 'Tempel prompt, lalu lampirkan PDF guidebook atau tempel isinya di bawah prompt.', [
              PillButton(label: 'ChatGPT', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://chatgpt.com')),
              PillButton(label: 'Gemini', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://gemini.google.com/app')),
              PillButton(label: 'Claude', icon: Icons.open_in_new_rounded, kind: PillKind.soft, onPressed: () => _open('https://claude.ai')),
            ]),
            const SizedBox(height: 10),
            step(3, 'Tempel jawaban AI', 'Salin seluruh jawabannya (termasuk tanda { dan }), lalu tempel di sini.', [
              PillButton(label: 'Tempel dari clipboard', icon: Icons.content_paste_rounded, kind: PillKind.accent, onPressed: _paste),
            ]),
            const SizedBox(height: 10),
            TextField(
              controller: _answer,
              minLines: 3,
              maxLines: 8,
              style: context.tt.bodySmall,
              decoration: fieldDecoration(context, hint: '{ "nama_lomba": ... }'),
              onChanged: (_) => setState(() => _error = null),
            ),
            const SizedBox(height: 10),
            PillButton(label: 'Baca hasil', icon: Icons.auto_awesome_rounded, kind: PillKind.primary, expand: true, onPressed: _read),
            if (_error != null) ...[
              const SizedBox(height: 12),
              FlatCard(
                color: hc.tone(Tone.coral).soft,
                padding: const EdgeInsets.all(14),
                child: Text(_error!, style: context.tt.bodyMedium?.copyWith(color: hc.tone(Tone.coral).ink)),
              ),
            ],
            if (result != null) ...[
              const SectionTitle('Pratinjau'),
              _Preview(data: result),
              if (widget.cardId != null && result.stages.isNotEmpty) ...[
                const SizedBox(height: 12),
                FlatCard(
                  padding: const EdgeInsets.fromLTRB(14, 6, 8, 6),
                  child: Row(children: [
                    Expanded(
                      child: Text('Ganti tahapan lomba dengan tahapan dari guidebook',
                          style: context.tt.bodyMedium),
                    ),
                    Switch(value: _replaceStages, onChanged: (v) => setState(() => _replaceStages = v)),
                  ]),
                ),
              ],
              const SizedBox(height: 16),
              PillButton(
                label: widget.cardId == null ? 'Pakai hasil ini' : 'Terapkan ke lomba',
                icon: Icons.check_rounded,
                kind: PillKind.accent,
                large: true,
                expand: true,
                busy: _busy,
                onPressed: _apply,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Preview extends StatelessWidget {
  const _Preview({required this.data});

  final GuidebookImport data;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    Widget group(String title, List<String> items) => items.isEmpty
        ? const SizedBox.shrink()
        : Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: context.tt.labelLarge?.copyWith(color: hc.ink3)),
              const SizedBox(height: 4),
              for (final i in items) Text('• $i', style: context.tt.bodyMedium),
            ]),
          );
    return FlatCard(
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (data.title != null) Text(data.title!, style: context.tt.titleLarge),
        Wrap(spacing: 6, runSpacing: 6, children: [
          if (data.kind != null) Tag(cardKindLabels[data.kind] ?? data.kind!, tone: Tone.blue),
          if (data.organizer != null) Tag(data.organizer!, icon: Icons.apartment_rounded),
        ]),
        if (data.theme != null) ...[
          const SizedBox(height: 8),
          Text('Tema: ${data.theme}', style: context.tt.bodyMedium),
        ],
        group('Tahapan', [
          for (final s in data.stages)
            [
              '${s.title}${s.due == null ? '' : ' — ${formatDate(s.due, withTime: s.due!.hour != 23)}'}',
              if (s.criteria.isNotEmpty) '${s.criteria.length} kriteria khusus',
              if (s.deliverables.isNotEmpty) 'berkas: ${s.deliverables.join(', ')}',
            ].join(' · '),
        ]),
        group('Persyaratan (jadi to-do yang selesai saat dilampiri)', data.requirements),
        group('Berkas wajib', data.deliverables),
        group('Kriteria penilaian', [
          for (final c in data.criteria) '${c.name}${c.weight == null ? '' : ' (${formatWeight(c.weight)}%)'}',
        ]),
        group('Hadiah', [for (final p in data.prizes) '${p.rank}: ${p.prize}']),
        group('Catatan penting (disimpan sebagai catatan)', data.notes),
      ]),
    );
  }
}

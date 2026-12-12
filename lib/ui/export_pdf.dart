import 'dart:io';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/report.dart';
import '../services/pdf_export.dart';
import 'budget_screen.dart';
import 'kit.dart';
import 'lomba_extras.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Ekspor PDF lomba: laporan keikutsertaan (LPJ/SKPI) atau proposal
/// permohonan bantuan dana, dengan tiga layout, logo di sampul, kop surat,
/// dan kolom tanda tangan yang bisa diatur. Isian disimpan di lomba; kop dan
/// penanda tangan bisa dijadikan bawaan tim oleh ketua.
Future<void> openExportPdf(BuildContext context, {required String cardId, required bool canSave, bool proposal = false}) =>
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => ExportPdfScreen(cardId: cardId, canSave: canSave, proposal: proposal)),
    );

/// Bagikan berkas PDF yang sudah jadi (dipakai juga portofolio).
Future<void> showPdfReady(BuildContext context, File file) async {
  HapticFeedback.mediumImpact();
  await showHihuSheet<void>(
    context,
    builder: (sheetContext) => SheetBody(
      leading: const Mascot(Pose.juara, who: Cast.heksa, size: 84),
      title: 'PDF siap',
      message: '${file.uri.pathSegments.last}\nPeriksa lagi isinya sebelum dikirim.',
      children: [
        PillButton(
          label: 'Buka',
          icon: Icons.picture_as_pdf_rounded,
          kind: PillKind.primary,
          expand: true,
          onPressed: () async {
            final r = await OpenFilex.open(file.path, type: 'application/pdf');
            if (r.type != ResultType.done && sheetContext.mounted) {
              showMessage(sheetContext, r.type == ResultType.noAppToOpen ? 'Tidak ada app pembuka PDF' : r.message);
            }
          },
        ),
        const SizedBox(height: 10),
        PillButton(
          label: 'Bagikan (WA, email, Drive)',
          icon: Icons.ios_share_rounded,
          kind: PillKind.soft,
          expand: true,
          onPressed: () => SharePlus.instance.share(ShareParams(files: [fs.XFile(file.path, mimeType: 'application/pdf')])),
        ),
      ],
    ),
  );
}

class ExportPdfScreen extends StatefulWidget {
  const ExportPdfScreen({super.key, required this.cardId, required this.canSave, this.proposal = false});

  final String cardId;

  /// Isian disimpan ke lomba (anggota/tamu, lomba belum diarsipkan).
  final bool canSave;

  /// Langsung memilih proposal (dari layar Dana).
  final bool proposal;

  @override
  State<ExportPdfScreen> createState() => _ExportPdfScreenState();
}

class _ExportPdfScreenState extends State<ExportPdfScreen> {
  Map<String, dynamic>? _data;
  PdfKind _kind = PdfKind.laporan;
  ReportMeta _meta = const ReportMeta();
  List<Signer> _signers = const [];
  bool _signersOwn = false;
  bool _busy = false;
  final _kampus = TextEditingController();
  final _kota = TextEditingController();
  final _kepada = TextEditingController();
  final _lokasi = TextEditingController();
  final Map<String, TextEditingController> _nim = {};

  Map<String, dynamic> get _card => _data!['card'] as Map<String, dynamic>;
  bool get _isLeader => (_card['i_lead'] as int? ?? 0) == 1;
  String get _teamId => _card['team_id'] as String;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in [_kampus, _kota, _kepada, _lokasi, ..._nim.values]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load({bool keepInputs = false}) async {
    final data = await reportRepo.gather(widget.cardId);
    if (!mounted) return;
    final card = data['card'] as Map<String, dynamic>;
    final meta = keepInputs ? _currentMeta : ReportMeta.decode(card['report_meta'] as String?);
    final people = [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    setState(() {
      _data = data;
      if (keepInputs) return;
      _meta = meta;
      _signersOwn = meta.signers.isNotEmpty;
      _signers = resolveSigners(own: meta.signers, teamDefault: decodeSigners(card['team_signers']), kepada: meta.kepada);
      if (widget.proposal || card['status'] == 'diincar' || card['status'] == 'persiapan') _kind = PdfKind.proposal;
      _kampus.text = meta.kampus.isNotEmpty ? meta.kampus : (card['institution_name'] as String? ?? '');
      _kota.text = meta.kota;
      _kepada.text = meta.kepada;
      _lokasi.text = meta.lokasi;
      for (final p in people) {
        final id = p['id'] as String?;
        if (id != null) _nim[id] = TextEditingController(text: meta.nim[id] ?? '');
      }
    });
  }

  ReportMeta get _currentMeta => _meta.copyWith(
        kampus: _kampus.text,
        kota: _kota.text,
        kepada: _kepada.text,
        lokasi: _lokasi.text,
        nim: {for (final e in _nim.entries) e.key: e.value.text},
        signers: _signersOwn ? _signers : const [],
      );

  Future<void> _generate() async {
    final data = _data;
    if (data == null) return;
    setState(() => _busy = true);
    final meta = _currentMeta;
    final budget = decodeBudget(_card['budget_table'] as String?);
    File? file;
    final ok = await runAction(context, () async {
      if (widget.canSave) await cardRepo.updateFields(widget.cardId, {'report_meta': meta.encode()});
      file = await buildLombaPdf(data: data, kind: _kind, meta: meta, budget: budget);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final result = file;
    if (ok && result != null) await showPdfReady(context, result);
  }

  // -- Tanda tangan ------------------------------------------------------------

  void _setSigners(List<Signer> next) => setState(() {
        _signers = next;
        _signersOwn = true;
      });

  Future<void> _editSigner([int? index]) async {
    final result = await showHihuSheet<Object>(context, builder: (_) => _SignerSheet(initial: index == null ? null : _signers[index]));
    if (!mounted || result == null) return;
    final next = [..._signers];
    if (result == 'hapus' && index != null) {
      next.removeAt(index);
    } else if (result == 'naik' && index != null && index > 0) {
      next.insert(index - 1, next.removeAt(index));
    } else if (result is Signer) {
      if (index == null) {
        next.add(result);
      } else {
        next[index] = result;
      }
    } else {
      return;
    }
    _setSigners(next);
  }

  Future<void> _preset() async {
    final key = await showOptionsSheet<String>(
      context,
      title: 'Pakai susunan',
      message: 'Jabatan tiap kampus atau sekolah berbeda. Susunan ini titik awal yang bisa diubah.',
      options: const [
        SheetOption('kampus', 'Kampus', Icons.account_balance_rounded,
            subtitle: 'Ketua, dosen pembimbing, BEM, wakil dekan, wakil rektor', tone: Tone.blue),
        SheetOption('sekolah', 'Sekolah', Icons.school_rounded,
            subtitle: 'Ketua, guru pembimbing, pembina OSIS, wakasek, kepala sekolah', tone: Tone.lime),
      ],
    );
    if (key != null) _setSigners([...signerPresets[key]!]);
  }

  Future<void> _saveTeamDefault() async {
    final ok = await runAction(
      context,
      () => reportRepo.setTeamReport(_teamId, signers: _signers),
      success: 'Jadi bawaan tim. Lomba lain di tim ini memakai susunan yang sama.',
    );
    if (ok) await _load(keepInputs: true);
  }

  // -- Kop ---------------------------------------------------------------------

  Future<void> _editInstitution() async {
    final name = await askText(
      context,
      title: 'Nama institusi',
      message: 'Tampil di kop surat dan sampul, mis. "Universitas Negeri Surabaya" atau "SMA Negeri 5 Malang".',
      initial: _card['institution_name'] as String?,
      capitalization: TextCapitalization.words,
    );
    if (name == null || !mounted) return;
    final ok = await runAction(context, () => reportRepo.setTeamReport(_teamId, institutionName: name));
    if (ok) await _load(keepInputs: true);
  }

  Future<void> _editInstitutionLogo() async {
    final has = _card['institution_logo'] != null;
    if (has) {
      final choice = await showOptionsSheet<String>(
        context,
        title: 'Logo institusi',
        options: const [
          SheetOption('ganti', 'Ganti logo', Icons.image_rounded, tone: Tone.blue),
          SheetOption('hapus', 'Hapus logo', Icons.delete_outline_rounded, danger: true),
        ],
      );
      if (choice == null || !mounted) return;
      if (choice == 'hapus') {
        final ok = await runAction(context, () => reportRepo.setTeamReport(_teamId, clearLogo: true));
        if (ok) await _load(keepInputs: true);
        return;
      }
    }
    final logo = await pickLogo(context);
    if (logo == null || !mounted) return;
    final ok = await runAction(context, () => reportRepo.setTeamReport(_teamId, institutionLogo: logo));
    if (ok) await _load(keepInputs: true);
  }

  Widget _field(TextEditingController c, String label, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, label: label, hint: hint),
        ),
      );

  Widget _choice<T>({
    required T value,
    required T group,
    required String title,
    required String subtitle,
    required IconData icon,
    required Tone tone,
    required VoidCallback onTap,
  }) {
    final hc = context.hc;
    final selected = value == group;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Pressable(
        onTap: onTap,
        semanticLabel: title,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? hc.tone(tone).soft : hc.card,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: selected ? hc.ink : hc.line, width: selected ? 2 : 1),
          ),
          child: Row(children: [
            IconTile(icon, tone: tone, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: context.tt.titleSmall),
                Text(subtitle, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
              ]),
            ),
            if (selected) Icon(Icons.check_circle_rounded, color: hc.ink),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final data = _data;
    if (data == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final people = [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    final budget = decodeBudget(_card['budget_table'] as String?);
    final institution = (_card['institution_name'] as String? ?? '').trim();
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40), children: [
          Row(children: [
            CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
            const SizedBox(width: 8),
            Expanded(child: Text('Ekspor PDF', style: context.tt.headlineMedium)),
          ]),
          const SizedBox(height: 14),
          _choice(
            value: PdfKind.laporan,
            group: _kind,
            title: 'Laporan lomba (LPJ/SKPI)',
            subtitle: 'Identitas, tim, kronologi, capaian, ringkasan SKPI, pengesahan',
            icon: Icons.description_rounded,
            tone: Tone.blue,
            onTap: () => setState(() => _kind = PdfKind.laporan),
          ),
          _choice(
            value: PdfKind.proposal,
            group: _kind,
            title: 'Proposal bantuan dana',
            subtitle: 'Sampul, pengesahan, latar belakang, deskripsi, tim, RAB, penutup',
            icon: Icons.request_quote_rounded,
            tone: Tone.lime,
            onTap: () => setState(() => _kind = PdfKind.proposal),
          ),
          const SectionTitle('Layout'),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final l in PdfLayout.values)
              ChoicePill(
                label: pdfLayoutLabels[l]!,
                selected: _meta.layout == l,
                onTap: () => setState(() => _meta = _meta.copyWith(layout: l)),
              ),
          ]),
          const SizedBox(height: 6),
          Text(pdfLayoutHints[_meta.layout]!, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
          const SectionTitle('Kop dan logo sampul'),
          FlatCard(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Pressable(
                  onTap: _isLeader ? _editInstitutionLogo : null,
                  semanticLabel: 'Logo institusi',
                  child: LogoBadge(
                    data: _card['institution_logo'] as String?,
                    size: 52,
                    fallback: IconTile(Icons.account_balance_rounded, tone: Tone.blue, size: 52),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(institution.isEmpty ? 'Nama institusi belum diisi' : institution, style: context.tt.titleSmall),
                    Text(
                      _isLeader ? 'Ketuk logo atau ubah nama. Dipakai semua lomba di tim ini.' : 'Diatur ketua tim, dipakai semua lomba tim.',
                      style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                    ),
                  ]),
                ),
                if (_isLeader) IconButton(tooltip: 'Ubah nama institusi', icon: const Icon(Icons.edit_rounded), onPressed: _editInstitution),
              ]),
              const SizedBox(height: 8),
              Text(
                'Sampul memakai logo institusi di kiri dan logo lomba atau tim di kanan. Kalau hanya ada satu, logonya di tengah.',
                style: context.tt.bodySmall?.copyWith(color: hc.ink3),
              ),
            ]),
          ),
          const SectionTitle('Isian dokumen'),
          Text('Tingkat lomba', style: context.tt.labelLarge),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final e in tingkatLabels.entries)
              ChoicePill(
                label: e.value,
                selected: _meta.tingkat == e.key,
                onTap: () => setState(() => _meta = _meta.tingkat == e.key ? _meta.copyWith(clearTingkat: true) : _meta.copyWith(tingkat: e.key)),
              ),
          ]),
          const SizedBox(height: 14),
          _field(_kampus, 'Kampus, sekolah, atau ormawa', 'Mis. BEM Universitas Negeri Surabaya'),
          _field(_kota, 'Kota (untuk tanggal pengesahan)', 'Mis. Surabaya'),
          _field(_lokasi, 'Tempat lomba', 'Mis. Daring, atau Universitas X, Malang'),
          if (_kind == PdfKind.proposal) _field(_kepada, 'Ditujukan kepada', 'Mis. Wakil Rektor III Bidang Kemahasiswaan'),
          SectionTitle('Tanda tangan', count: _signers.length, action: '+ Penanda tangan', onAction: () => _editSigner()),
          Text(
            _signersOwn
                ? 'Susunan khusus lomba ini.'
                : (decodeSigners(_card['team_signers']).isNotEmpty ? 'Memakai bawaan tim.' : 'Susunan sederhana. Ketuk untuk mengubah.'),
            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
          ),
          const SizedBox(height: 8),
          FlatCard(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: Column(children: [
              for (var i = 0; i < _signers.length; i++)
                Pressable(
                  onTap: () => _editSigner(i),
                  semanticLabel: _signers[i].jabatan,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Row(children: [
                      Tag(signerGroups[_signers[i].kelompok] ?? '', tone: switch (_signers[i].kelompok) {
                        'mengetahui' => Tone.lavender,
                        'menyetujui' => Tone.coral,
                        _ => Tone.blue,
                      }),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(_signers[i].jabatan, style: context.tt.titleSmall),
                          Text(
                            _signers[i].nama.isEmpty ? 'Nama otomatis atau dikosongkan' : _signers[i].nama,
                            style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                          ),
                        ]),
                      ),
                      Icon(Icons.chevron_right_rounded, color: hc.ink3),
                    ]),
                  ),
                ),
            ]),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: [
            PillButton(label: 'Pakai susunan kampus/sekolah', icon: Icons.auto_fix_high_rounded, kind: PillKind.soft, onPressed: _preset),
            if (_isLeader)
              PillButton(label: 'Jadikan bawaan tim', icon: Icons.groups_rounded, kind: PillKind.soft, onPressed: _saveTeamDefault),
          ]),
          if (people.isNotEmpty) ...[
            const SectionTitle('NIM/NIP'),
            for (final p in people)
              if (_nim[p['id']] != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: TextField(
                    controller: _nim[p['id']],
                    keyboardType: TextInputType.number,
                    decoration: fieldDecoration(context, label: '${p['display_name'] ?? 'Anggota'} · ${p['peran'] ?? 'Pembimbing'}'),
                  ),
                ),
          ],
          SectionTitle(
            _kind == PdfKind.proposal ? 'Rencana anggaran (RAB)' : 'Rincian dana (opsional)',
            action: 'Ubah di Dana',
            onAction: () async {
              await openBudget(context, cardId: widget.cardId, canEdit: widget.canSave);
              if (mounted) await _load(keepInputs: true);
            },
          ),
          Text(
            budget.isEmpty
                ? 'Belum ada. Isi di Dana: biaya pendaftaran, transportasi, akomodasi, cetak, dan lainnya.'
                : '${budget.length} biaya · total ${formatRupiah(budgetTotal(budget))}',
            style: context.tt.bodyMedium?.copyWith(color: budget.isEmpty ? hc.ink3 : hc.ink),
          ),
          const SizedBox(height: 20),
          if (!widget.canSave)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text('Isian ini tidak disimpan ke lomba (lomba diarsipkan atau kamu pembimbing).',
                  style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
            ),
          PillButton(
            label: 'Buat PDF',
            icon: Icons.picture_as_pdf_rounded,
            kind: PillKind.accent,
            large: true,
            expand: true,
            busy: _busy,
            onPressed: _busy ? null : _generate,
          ),
          const SizedBox(height: 8),
          Text('Data diambil dari lomba ini: tahapan, tim, pembimbing, keputusan, berkas, kriteria, dan hadiah.',
              textAlign: TextAlign.center, style: context.tt.bodySmall?.copyWith(color: hc.ink3)),
        ]),
      ),
    );
  }
}

/// Isian satu penanda tangan. Hasil: [Signer], 'hapus', 'naik', atau null.
class _SignerSheet extends StatefulWidget {
  const _SignerSheet({this.initial});

  final Signer? initial;

  @override
  State<_SignerSheet> createState() => _SignerSheetState();
}

class _SignerSheetState extends State<_SignerSheet> {
  late final _jabatan = TextEditingController(text: widget.initial?.jabatan ?? '');
  late final _nama = TextEditingController(text: widget.initial?.nama ?? '');
  late final _nomor = TextEditingController(text: widget.initial?.nomor ?? '');
  late String _group = widget.initial?.kelompok ?? 'pengusul';

  @override
  void dispose() {
    for (final c in [_jabatan, _nama, _nomor]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (_jabatan.text.trim().isEmpty) {
      showMessage(context, 'Jabatan wajib diisi');
      return;
    }
    Navigator.pop(context, Signer(jabatan: _jabatan.text.trim(), nama: _nama.text.trim(), nomor: _nomor.text.trim(), kelompok: _group));
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: widget.initial == null ? 'Penanda tangan baru' : 'Ubah penanda tangan',
      message: 'Nama "Ketua Tim" dan "Pembimbing" yang dikosongkan diisi otomatis dari data lomba.',
      children: [
        TextField(
          controller: _jabatan,
          autofocus: widget.initial == null,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, label: 'Jabatan', hint: 'Mis. Wakil Dekan Bidang Kemahasiswaan'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nama,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, label: 'Nama (opsional)', hint: 'Kosongkan jika belum tahu'),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _nomor,
          decoration: fieldDecoration(context, label: 'NIP/NIM (opsional)'),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final e in signerGroups.entries)
            ChoicePill(label: e.value, selected: _group == e.key, onTap: () => setState(() => _group = e.key)),
        ]),
        const SizedBox(height: 16),
        PillButton(label: 'Simpan', icon: Icons.check_rounded, kind: PillKind.primary, expand: true, onPressed: _save),
        if (widget.initial != null) ...[
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextButton(onPressed: () => Navigator.pop(context, 'naik'), child: const Text('Pindah ke atas'))),
            Expanded(child: TextButton(onPressed: () => Navigator.pop(context, 'hapus'), child: const Text('Hapus'))),
          ]),
        ],
      ],
    );
  }
}

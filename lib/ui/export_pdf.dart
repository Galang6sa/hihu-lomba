import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../data/repositories.dart';
import '../domain/report.dart';
import '../services/pdf_export.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Ekspor PDF lomba: laporan keikutsertaan (LPJ/SKPI) atau proposal
/// permohonan bantuan dana. Isian tambahan (tingkat, kampus, NIM, RAB)
/// disimpan di lomba supaya tidak perlu diketik ulang.
Future<void> openExportPdf(BuildContext context, {required String cardId, required bool canSave}) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => ExportPdfScreen(cardId: cardId, canSave: canSave)));

class ExportPdfScreen extends StatefulWidget {
  const ExportPdfScreen({super.key, required this.cardId, required this.canSave});

  final String cardId;

  /// Isian disimpan ke lomba (anggota/tamu, lomba belum diarsipkan).
  final bool canSave;

  @override
  State<ExportPdfScreen> createState() => _ExportPdfScreenState();
}

class _ExportPdfScreenState extends State<ExportPdfScreen> {
  Map<String, dynamic>? _data;
  PdfKind _kind = PdfKind.laporan;
  ReportMeta _meta = const ReportMeta();
  List<BudgetRow> _budget = [];
  bool _busy = false;
  final _kampus = TextEditingController();
  final _kota = TextEditingController();
  final _kepada = TextEditingController();
  final _lokasi = TextEditingController();
  final Map<String, TextEditingController> _nim = {};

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

  Future<void> _load() async {
    final data = await reportRepo.gather(widget.cardId);
    if (!mounted) return;
    final card = data['card'] as Map<String, dynamic>;
    final meta = ReportMeta.decode(card['report_meta'] as String?);
    final people = [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    setState(() {
      _data = data;
      _meta = meta;
      _budget = decodeBudget(card['budget_table'] as String?);
      if (card['status'] == 'diincar' || card['status'] == 'persiapan') _kind = PdfKind.proposal;
      _kampus.text = meta.kampus;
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
      );

  Future<void> _generate() async {
    final data = _data;
    if (data == null) return;
    setState(() => _busy = true);
    final meta = _currentMeta;
    File? file;
    final ok = await runAction(context, () async {
      if (widget.canSave) {
        await cardRepo.updateFields(widget.cardId, {'report_meta': meta.encode(), 'budget_table': encodeBudget(_budget)});
      }
      file = await buildLombaPdf(data: data, kind: _kind, meta: meta, budget: _budget);
    });
    if (!mounted) return;
    setState(() => _busy = false);
    final result = file;
    if (!ok || result == null) return;
    HapticFeedback.mediumImpact();
    await showHihuSheet<void>(
      context,
      builder: (sheetContext) => SheetBody(
        leading: const Mascot(Pose.juara, who: Cast.heksa, size: 84),
        title: 'PDF siap',
        message: '${result.uri.pathSegments.last}\nPeriksa lagi isinya sebelum dikirim.',
        children: [
          PillButton(
            label: 'Buka',
            icon: Icons.picture_as_pdf_rounded,
            kind: PillKind.primary,
            expand: true,
            onPressed: () async {
              final r = await OpenFilex.open(result.path, type: 'application/pdf');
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
            onPressed: () => SharePlus.instance.share(ShareParams(files: [XFile(result.path, mimeType: 'application/pdf')])),
          ),
        ],
      ),
    );
  }

  Future<void> _editBudget([int? index]) async {
    final initial = index == null ? null : _budget[index];
    final result = await showHihuSheet<Object>(context, builder: (_) => _BudgetSheet(initial: initial));
    if (!mounted || result == null) return;
    setState(() {
      if (result == 'hapus' && index != null) {
        _budget.removeAt(index);
      } else if (result is BudgetRow) {
        if (index == null) {
          _budget.add(result);
        } else {
          _budget[index] = result;
        }
      }
    });
  }

  Widget _field(TextEditingController c, String label, String hint) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: c,
          textCapitalization: TextCapitalization.words,
          decoration: fieldDecoration(context, label: label, hint: hint),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    final data = _data;
    final people = data == null
        ? const <Map<String, dynamic>>[]
        : [...(data['team'] as List), ...(data['advisors'] as List)].cast<Map<String, dynamic>>();
    return Scaffold(
      body: SafeArea(
        child: data == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40), children: [
                Row(children: [
                  CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                  const SizedBox(width: 8),
                  Expanded(child: Text('Ekspor PDF', style: context.tt.headlineMedium)),
                ]),
                const SizedBox(height: 14),
                for (final (kind, title, subtitle, icon, tone) in const [
                  (PdfKind.laporan, 'Laporan lomba (LPJ/SKPI)', 'Identitas, tim, kronologi, capaian, ringkasan SKPI, pengesahan',
                      Icons.description_rounded, Tone.blue),
                  (PdfKind.proposal, 'Proposal bantuan dana', 'Sampul, pengesahan, latar belakang, deskripsi, tim, RAB, penutup',
                      Icons.request_quote_rounded, Tone.lime),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Pressable(
                      onTap: () => setState(() => _kind = kind),
                      semanticLabel: title,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 180),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: _kind == kind ? hc.tone(tone).soft : hc.card,
                          borderRadius: BorderRadius.circular(22),
                          border: Border.all(color: _kind == kind ? hc.ink : hc.line, width: _kind == kind ? 2 : 1),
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
                          if (_kind == kind) Icon(Icons.check_circle_rounded, color: hc.ink),
                        ]),
                      ),
                    ),
                  ),
                const SectionTitle('Isian dokumen'),
                Text('Tingkat lomba', style: context.tt.labelLarge),
                const SizedBox(height: 6),
                Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final e in tingkatLabels.entries)
                    ChoicePill(
                      label: e.value,
                      selected: _meta.tingkat == e.key,
                      onTap: () => setState(() => _meta = ReportMeta(
                            tingkat: _meta.tingkat == e.key ? null : e.key,
                            kampus: _meta.kampus,
                            kota: _meta.kota,
                            kepada: _meta.kepada,
                            lokasi: _meta.lokasi,
                            nim: _meta.nim,
                          )),
                    ),
                ]),
                const SizedBox(height: 14),
                _field(_kampus, 'Kampus atau institusi', 'Mis. Universitas Negeri Surabaya'),
                _field(_kota, 'Kota (untuk tanggal pengesahan)', 'Mis. Surabaya'),
                _field(_lokasi, 'Tempat lomba', 'Mis. Daring, atau Universitas X, Malang'),
                if (_kind == PdfKind.proposal) _field(_kepada, 'Ditujukan kepada', 'Mis. Wakil Rektor III Bidang Kemahasiswaan'),
                if (people.isNotEmpty) ...[
                  const SectionTitle('NIM/NIP'),
                  for (final p in people)
                    if (_nim[p['id']] != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TextField(
                          controller: _nim[p['id']],
                          keyboardType: TextInputType.number,
                          decoration: fieldDecoration(context, label: '${p['display_name'] ?? 'Anggota'} · ${p['peran'] ?? 'Dosen pembimbing'}'),
                        ),
                      ),
                ],
                SectionTitle(_kind == PdfKind.proposal ? 'Rencana anggaran (RAB)' : 'Rincian dana (opsional)',
                    action: '+ Biaya', onAction: () => _editBudget()),
                if (_budget.isEmpty)
                  Text('Belum ada. Tambahkan biaya pendaftaran, transportasi, akomodasi, cetak, dan lainnya.',
                      style: context.tt.bodySmall?.copyWith(color: hc.ink3))
                else
                  FlatCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    child: Column(children: [
                      for (var i = 0; i < _budget.length; i++)
                        Pressable(
                          onTap: () => _editBudget(i),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(children: [
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(_budget[i].item, style: context.tt.titleSmall),
                                  Text(
                                    '${_budget[i].qty}${_budget[i].unit.isEmpty ? '' : ' ${_budget[i].unit}'} × ${formatRupiah(_budget[i].price)}',
                                    style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                                  ),
                                ]),
                              ),
                              Text(formatRupiah(_budget[i].subtotal), style: context.tt.labelLarge),
                            ]),
                          ),
                        ),
                      Divider(color: hc.line),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(children: [
                          Expanded(child: Text('Total', style: context.tt.titleSmall)),
                          Text(formatRupiah(budgetTotal(_budget)), style: context.tt.titleMedium),
                        ]),
                      ),
                    ]),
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

class _BudgetSheet extends StatefulWidget {
  const _BudgetSheet({this.initial});

  final BudgetRow? initial;

  @override
  State<_BudgetSheet> createState() => _BudgetSheetState();
}

class _BudgetSheetState extends State<_BudgetSheet> {
  late final _item = TextEditingController(text: widget.initial?.item ?? '');
  late final _qty = TextEditingController(text: '${widget.initial?.qty ?? 1}');
  late final _unit = TextEditingController(text: widget.initial?.unit ?? '');
  late final _price = TextEditingController(text: widget.initial == null ? '' : '${widget.initial!.price}');

  @override
  void dispose() {
    for (final c in [_item, _qty, _unit, _price]) {
      c.dispose();
    }
    super.dispose();
  }

  int _num(TextEditingController c) => int.tryParse(c.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _save() {
    if (_item.text.trim().isEmpty) {
      showMessage(context, 'Uraian wajib diisi');
      return;
    }
    Navigator.pop(
      context,
      BudgetRow(item: _item.text.trim(), qty: _num(_qty).clamp(1, 100000), unit: _unit.text.trim(), price: _num(_price)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: widget.initial == null ? 'Tambah biaya' : 'Ubah biaya',
      children: [
        TextField(
          controller: _item,
          autofocus: widget.initial == null,
          textCapitalization: TextCapitalization.sentences,
          decoration: fieldDecoration(context, label: 'Uraian', hint: 'Mis. Tiket kereta Surabaya–Malang PP'),
        ),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: TextField(
              controller: _qty,
              keyboardType: TextInputType.number,
              decoration: fieldDecoration(context, label: 'Jumlah'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(controller: _unit, decoration: fieldDecoration(context, label: 'Satuan', hint: 'orang')),
          ),
        ]),
        const SizedBox(height: 10),
        TextField(
          controller: _price,
          keyboardType: TextInputType.number,
          decoration: fieldDecoration(context, label: 'Harga satuan (Rp)', hint: '150000'),
        ),
        const SizedBox(height: 16),
        PillButton(label: 'Simpan', icon: Icons.check_rounded, kind: PillKind.primary, expand: true, onPressed: _save),
        if (widget.initial != null) ...[
          const SizedBox(height: 8),
          TextButton(onPressed: () => Navigator.pop(context, 'hapus'), child: const Text('Hapus baris ini')),
        ],
      ],
    );
  }
}

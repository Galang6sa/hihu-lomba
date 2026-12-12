import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/report.dart';
import 'export_pdf.dart';
import 'kit.dart';
import 'mascot.dart';
import 'theme.dart';
import 'widgets.dart';

/// Dana lomba (RAB): tersimpan langsung setiap baris diubah, terpisah dari
/// ekspor PDF supaya bisa diisi kapan saja. Dipakai proposal dan laporan.
Future<void> openBudget(BuildContext context, {required String cardId, required bool canEdit}) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => BudgetScreen(cardId: cardId, canEdit: canEdit)),
    );

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key, required this.cardId, required this.canEdit});

  final String cardId;
  final bool canEdit;

  Future<void> _edit(BuildContext context, List<BudgetRow> rows, [int? index]) async {
    final result = await showHihuSheet<Object>(context, builder: (_) => BudgetRowSheet(initial: index == null ? null : rows[index]));
    if (result == null || !context.mounted) return;
    final next = [...rows];
    if (result == 'hapus' && index != null) {
      next.removeAt(index);
    } else if (result is BudgetRow) {
      if (index == null) {
        next.add(result);
      } else {
        next[index] = result;
      }
    } else {
      return;
    }
    await runAction(context, () => cardRepo.updateFields(cardId, {'budget_table': encodeBudget(next)}));
  }

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    return Scaffold(
      body: SafeArea(
        child: Live<Map<String, dynamic>?>(
          stream: () => cardRepo.watchCard(cardId),
          builder: (context, card) {
            final rows = decodeBudget(card?['budget_table'] as String?);
            return ListView(padding: const EdgeInsets.fromLTRB(hPage, 4, hPage, 40), children: [
              Row(children: [
                CircleIconButton(icon: Icons.arrow_back_rounded, tooltip: 'Kembali', onPressed: () => Navigator.maybePop(context)),
                const Spacer(),
                if (canEdit)
                  CircleIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Tambah biaya',
                    background: Brand.lime,
                    foreground: Brand.ink,
                    onPressed: () => _edit(context, rows),
                  ),
              ]),
              const SizedBox(height: 12),
              Text('Dana lomba', style: context.tt.displayLarge),
              const SizedBox(height: 4),
              Text(
                'Rencana anggaran (RAB) ${card?['title'] ?? ''}. Tersimpan otomatis dan dipakai di proposal serta laporan.',
                style: context.tt.bodyMedium?.copyWith(color: hc.ink3),
              ),
              const SizedBox(height: 16),
              if (rows.isEmpty)
                EmptyState(
                  pose: Pose.mikir,
                  who: Cast.koko,
                  compact: true,
                  title: 'Belum ada biaya',
                  message: canEdit
                      ? 'Tambahkan biaya pendaftaran, transportasi, akomodasi, cetak, dan lainnya.'
                      : 'Belum ada rencana anggaran.',
                  action: canEdit
                      ? PillButton(label: 'Tambah biaya', icon: Icons.add_rounded, kind: PillKind.accent, onPressed: () => _edit(context, rows))
                      : null,
                )
              else
                FlatCard(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  child: Column(children: [
                    for (var i = 0; i < rows.length; i++)
                      Pressable(
                        onTap: canEdit ? () => _edit(context, rows, i) : null,
                        semanticLabel: '${rows[i].item}, ${formatRupiah(rows[i].subtotal)}',
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(children: [
                            Expanded(
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                Text(rows[i].item, style: context.tt.titleSmall),
                                Text(
                                  '${rows[i].qty}${rows[i].unit.isEmpty ? '' : ' ${rows[i].unit}'} × ${formatRupiah(rows[i].price)}',
                                  style: context.tt.bodySmall?.copyWith(color: hc.ink3),
                                ),
                              ]),
                            ),
                            Text(formatRupiah(rows[i].subtotal), style: context.tt.labelLarge),
                          ]),
                        ),
                      ),
                    Divider(color: hc.line),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Row(children: [
                        Expanded(child: Text('Total', style: context.tt.titleSmall)),
                        Text(formatRupiah(budgetTotal(rows)), style: context.tt.titleMedium),
                      ]),
                    ),
                  ]),
                ),
              const SizedBox(height: 18),
              PillButton(
                label: 'Buat proposal bantuan dana',
                icon: Icons.picture_as_pdf_rounded,
                kind: PillKind.soft,
                expand: true,
                onPressed: () => openExportPdf(context, cardId: cardId, canSave: canEdit, proposal: true),
              ),
            ]);
          },
        ),
      ),
    );
  }
}

/// Isian satu baris RAB. Hasil: [BudgetRow], 'hapus', atau null.
class BudgetRowSheet extends StatefulWidget {
  const BudgetRowSheet({super.key, this.initial});

  final BudgetRow? initial;

  @override
  State<BudgetRowSheet> createState() => _BudgetRowSheetState();
}

class _BudgetRowSheetState extends State<BudgetRowSheet> {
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

import 'dart:typed_data';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/material.dart';

import '../data/repositories.dart';
import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/templates.dart';
import '../services/image_tools.dart';
import '../services/links.dart';
import 'kit.dart';
import 'theme.dart';
import 'widgets.dart';

// ---------------------------------------------------------------------------
// Logo lomba dan tim
// ---------------------------------------------------------------------------

/// Logo dari base64 di database (tampil offline), atau [fallback] jika kosong.
class LogoBadge extends StatelessWidget {
  const LogoBadge({super.key, required this.data, required this.fallback, this.size = 44, this.radius = 14});

  final String? data;
  final Widget fallback;
  final double size;
  final double radius;

  static final _cache = <String, Uint8List>{};

  static Uint8List? _bytes(String? data) {
    if (data == null || data.isEmpty) return null;
    final hit = _cache[data];
    if (hit != null) return hit;
    final bytes = logoBytes(data);
    if (bytes != null) {
      if (_cache.length > 40) _cache.clear();
      _cache[data] = bytes;
    }
    return bytes;
  }

  @override
  Widget build(BuildContext context) {
    final bytes = _bytes(data);
    if (bytes == null) return SizedBox(width: size, height: size, child: fallback);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: size,
        height: size,
        color: Colors.white,
        child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true, errorBuilder: (_, __, ___) => fallback),
      ),
    );
  }
}

/// Avatar tim: logo jika ada, kalau belum ada inisial berwarna dari nama tim.
/// Dipakai di semua tempat tim tampil, supaya tim selalu dikenali dari gambarnya.
class TeamAvatar extends StatelessWidget {
  const TeamAvatar({super.key, required this.name, this.logo, this.size = 40, this.radius});

  final String? name;
  final String? logo;
  final double size;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final r = radius ?? size * 0.3;
    final t = context.hc.tone(toneFor(name));
    final clean = (name ?? '').trim();
    final initial = clean.isEmpty ? '?' : clean.characters.first.toUpperCase();
    final fallback = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.soft, borderRadius: BorderRadius.circular(r)),
      child: Text(
        initial,
        style: context.tt.labelLarge?.copyWith(fontSize: size * 0.44, fontWeight: FontWeight.w800, color: t.ink, height: 1),
      ),
    );
    return LogoBadge(data: logo, size: size, radius: r, fallback: fallback);
  }
}

/// Memilih gambar lalu mengecilkannya menjadi logo. null = batal atau gagal.
Future<String?> pickLogo(BuildContext context) async {
  final fs.XFile? file;
  try {
    file = await fs.openFile(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Gambar', extensions: ['jpg', 'jpeg', 'png', 'webp'], mimeTypes: ['image/*']),
    ]);
  } catch (e) {
    if (context.mounted) showMessage(context, errorMessage(e));
    return null;
  }
  if (file == null) return null;
  final logo = await makeLogo(await file.readAsBytes());
  if (logo == null && context.mounted) showMessage(context, 'Gambar tidak bisa dibaca. Coba JPG atau PNG lain.');
  return logo;
}

/// Ganti/hapus logo lewat lembar pilihan.
Future<void> logoFlow(
  BuildContext context, {
  required bool hasLogo,
  required Future<void> Function(String? data) save,
}) async {
  final choice = await showOptionsSheet<String>(
    context,
    title: 'Logo',
    options: [
      SheetOption('pick', hasLogo ? 'Ganti logo' : 'Pilih logo', Icons.image_rounded, tone: Tone.blue),
      if (hasLogo) const SheetOption('remove', 'Hapus logo', Icons.hide_image_rounded, danger: true),
    ],
  );
  if (choice == null || !context.mounted) return;
  if (choice == 'remove') {
    await runAction(context, () => save(null), success: 'Logo dihapus');
    return;
  }
  final logo = await pickLogo(context);
  if (logo != null && context.mounted) await runAction(context, () => save(logo), success: 'Logo tersimpan');
}

// ---------------------------------------------------------------------------
// Tabel objektif: kriteria penilaian dan hadiah
// ---------------------------------------------------------------------------


/// Tabel kriteria penilaian, untuk lomba (kriteria umum) maupun per tahap.
class CriteriaTable extends StatelessWidget {
  const CriteriaTable({
    super.key,
    required this.title,
    required this.raw,
    required this.canEdit,
    required this.onSave,
    this.emptyText,
    this.withTitle = true,
  });

  final String title;
  final String? raw;
  final bool canEdit;
  final Future<void> Function(List<CriteriaRow> rows) onSave;
  final String? emptyText;
  final bool withTitle;

  @override
  Widget build(BuildContext context) {
    final criteria = decodeCriteria(raw);
    final total = criteria.fold<double>(0, (s, r) => s + (r.weight ?? 0));
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (withTitle)
        SectionTitle(
          title,
          count: criteria.isEmpty ? null : criteria.length,
          action: canEdit ? '+ Kriteria' : null,
          onAction: canEdit ? () => editCriteriaRow(context, criteria, null, onSave) : null,
        ),
      if (criteria.isEmpty)
        _EmptyLine(canEdit
            ? (emptyText ?? 'Salin kriteria dan bobot dari guidebook supaya tim tahu bagian mana yang paling dinilai.')
            : 'Belum ada kriteria.')
      else
        _Table(
          headers: const ['Kriteria', 'Bobot', 'Catatan'],
          flex: const [5, 2, 5],
          rows: [
            for (final r in criteria) [r.name, r.weight == null ? '–' : '${formatWeight(r.weight)}%', r.note],
          ],
          footer: total > 0 ? ['Total', '${formatWeight(total)}%', total == 100 ? '' : 'Belum 100%'] : null,
          onTapRow: canEdit ? (i) => editCriteriaRow(context, criteria, i, onSave) : null,
        ),
      if (!withTitle && canEdit)
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => editCriteriaRow(context, criteria, null, onSave),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Kriteria'),
          ),
        ),
    ]);
  }
}

Future<void> editCriteriaRow(
BuildContext context,
List<CriteriaRow> rows,
int? index,
Future<void> Function(List<CriteriaRow> rows) save,
) async {
  final current = index == null ? null : rows[index];
  final result = await showHihuSheet<(String, CriteriaRow?)>(
    context,
    builder: (_) => _RowSheet<CriteriaRow>(
      title: index == null ? 'Kriteria baru' : 'Ubah kriteria',
      fields: const [('Kriteria', 'Mis. Orisinalitas ide'), ('Bobot (%)', 'Mis. 30'), ('Catatan', 'Opsional')],
      initial: current == null ? null : [current.name, formatWeight(current.weight), current.note],
      numericIndex: 1,
      canDelete: index != null,
      canMove: index != null && rows.length > 1,
      onResult: (values) => values == null
          ? null
          : CriteriaRow(name: values[0], weight: double.tryParse(values[1].replaceAll(',', '.')), note: values[2]),
    ),
  );
  if (result == null || !context.mounted) return;
  final next = [...rows];
  final i = index ?? -1;
  final (action, row) = result;
  switch (action) {
    case 'save':
      if (row == null) return;
      if (index == null) {
        next.add(row);
      } else {
        next[index] = row;
      }
    case 'delete':
      if (i >= 0) next.removeAt(i);
    case 'up':
      if (i > 0) next.insert(i - 1, next.removeAt(i));
    case 'down':
      if (i >= 0 && i < next.length - 1) next.insert(i + 1, next.removeAt(i));
  }
  if (context.mounted) await runAction(context, () => save(next));
}


class ObjectiveTables extends StatelessWidget {
  const ObjectiveTables({super.key, required this.card, required this.canEdit});

  final Map<String, dynamic> card;
  final bool canEdit;

  String get _cardId => card['id'] as String;

  @override
  Widget build(BuildContext context) {
    final prizes = decodePrizes(card['prizes_table'] as String?);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      CriteriaTable(
        title: 'Kriteria umum',
        raw: card['criteria_table'] as String?,
        canEdit: canEdit,
        emptyText: 'Kriteria yang berlaku untuk semua tahap. Kriteria khusus tiap tahap diisi di tahapnya.',
        onSave: (rows) => lombaExtras.setCriteria(_cardId, rows),
      ),
      SectionTitle(
        'Hadiah',
        count: prizes.isEmpty ? null : prizes.length,
        action: canEdit ? '+ Hadiah' : null,
        onAction: canEdit ? () => _editPrize(context, prizes, null) : null,
      ),
      if (prizes.isEmpty)
        _EmptyLine(canEdit ? 'Catat hadiah tiap peringkat, mis. Juara 1, Juara 2, Best Paper.' : 'Belum ada data hadiah.')
      else
        _Table(
          headers: const ['Peringkat', 'Hadiah'],
          flex: const [4, 7],
          rows: [for (final r in prizes) [r.rank, r.prize]],
          onTapRow: canEdit ? (i) => _editPrize(context, prizes, i) : null,
        ),
    ]);
  }

  Future<void> _editPrize(BuildContext context, List<PrizeRow> rows, int? index) async {
    final current = index == null ? null : rows[index];
    final result = await showHihuSheet<(String, PrizeRow?)>(
      context,
      builder: (_) => _RowSheet<PrizeRow>(
        title: index == null ? 'Hadiah baru' : 'Ubah hadiah',
        fields: const [('Peringkat', 'Mis. Juara 1'), ('Hadiah', 'Mis. Rp5.000.000 + sertifikat')],
        initial: current == null ? null : [current.rank, current.prize],
        canDelete: index != null,
        canMove: index != null && rows.length > 1,
        onResult: (values) => values == null ? null : PrizeRow(rank: values[0], prize: values[1]),
      ),
    );
    if (result == null || !context.mounted) return;
    final next = [...rows];
    final i = index ?? -1;
    final (action, row) = result;
    switch (action) {
      case 'save':
        if (row == null) return;
        if (index == null) {
          next.add(row);
        } else {
          next[index] = row;
        }
      case 'delete':
        if (i >= 0) next.removeAt(i);
      case 'up':
        if (i > 0) next.insert(i - 1, next.removeAt(i));
      case 'down':
        if (i >= 0 && i < next.length - 1) next.insert(i + 1, next.removeAt(i));
    }
    if (context.mounted) await runAction(context, () => lombaExtras.setPrizes(_cardId, next));
  }
}

class _EmptyLine extends StatelessWidget {
  const _EmptyLine(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(text, style: context.tt.bodyMedium?.copyWith(color: context.hc.ink3));
}

/// Tabel sederhana yang muat di layar HP: kolom proporsional, teks membungkus.
class _Table extends StatelessWidget {
  const _Table({required this.headers, required this.flex, required this.rows, this.footer, this.onTapRow});

  final List<String> headers;
  final List<int> flex;
  final List<List<String>> rows;
  final List<String>? footer;
  final ValueChanged<int>? onTapRow;

  @override
  Widget build(BuildContext context) {
    final hc = context.hc;
    Widget line(List<String> cells, {TextStyle? style, Color? color, VoidCallback? onTap}) {
      final content = Container(
        color: color,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < cells.length; i++) ...[
            if (i > 0) const SizedBox(width: 10),
            Expanded(flex: flex[i], child: Text(cells[i], style: style)),
          ],
        ]),
      );
      return onTap == null ? content : InkWell(onTap: onTap, child: content);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(color: hc.card, border: Border.all(color: hc.line), borderRadius: BorderRadius.circular(18)),
        child: Column(children: [
          line(headers, style: context.tt.labelMedium?.copyWith(color: hc.ink3), color: hc.muted),
          for (var i = 0; i < rows.length; i++) ...[
            Divider(height: 1, color: hc.line),
            line(rows[i], style: context.tt.bodyMedium, onTap: onTapRow == null ? null : () => onTapRow!(i)),
          ],
          if (footer != null) ...[
            Divider(height: 1, color: hc.line),
            line(footer!, style: context.tt.labelLarge, color: hc.muted),
          ],
        ]),
      ),
    );
  }
}

/// Lembar isian satu baris tabel. Hasil: ('save', baris) / ('delete'|'up'|'down', null).
class _RowSheet<T> extends StatefulWidget {
  const _RowSheet({
    required this.title,
    required this.fields,
    required this.onResult,
    this.initial,
    this.numericIndex,
    this.canDelete = false,
    this.canMove = false,
  });

  final String title;
  final List<(String, String)> fields;
  final List<String>? initial;
  final int? numericIndex;
  final bool canDelete;
  final bool canMove;
  final T? Function(List<String>? values) onResult;

  @override
  State<_RowSheet<T>> createState() => _RowSheetState<T>();
}

class _RowSheetState<T> extends State<_RowSheet<T>> {
  late final _controllers = [
    for (var i = 0; i < widget.fields.length; i++) TextEditingController(text: widget.initial?[i] ?? ''),
  ];

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    final values = _controllers.map((c) => c.text.trim()).toList();
    if (values.first.isEmpty) {
      showMessage(context, '${widget.fields.first.$1} wajib diisi');
      return;
    }
    Navigator.pop(context, ('save', widget.onResult(values)));
  }

  @override
  Widget build(BuildContext context) {
    return SheetBody(
      title: widget.title,
      children: [
        for (var i = 0; i < widget.fields.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: TextField(
              controller: _controllers[i],
              autofocus: i == 0 && widget.initial == null,
              keyboardType: i == widget.numericIndex ? const TextInputType.numberWithOptions(decimal: true) : null,
              textCapitalization: TextCapitalization.sentences,
              maxLines: i == widget.fields.length - 1 ? 3 : 1,
              minLines: 1,
              style: context.tt.bodyLarge,
              decoration: fieldDecoration(context, label: widget.fields[i].$1, hint: widget.fields[i].$2),
            ),
          ),
        if (widget.canMove || widget.canDelete)
          Wrap(spacing: 8, runSpacing: 8, children: [
            if (widget.canMove) ...[
              PillButton(label: 'Naikkan', icon: Icons.arrow_upward_rounded, kind: PillKind.soft, onPressed: () => Navigator.pop(context, ('up', null))),
              PillButton(label: 'Turunkan', icon: Icons.arrow_downward_rounded, kind: PillKind.soft, onPressed: () => Navigator.pop(context, ('down', null))),
            ],
            if (widget.canDelete)
              PillButton(label: 'Hapus', icon: Icons.delete_outline_rounded, kind: PillKind.danger, onPressed: () => Navigator.pop(context, ('delete', null))),
          ]),
      ],
      actions: [PillButton(label: 'Simpan', icon: Icons.check_rounded, kind: PillKind.accent, large: true, expand: true, onPressed: _save)],
    );
  }
}

// ---------------------------------------------------------------------------
// Ringkasan lomba untuk grup WA
// ---------------------------------------------------------------------------

Future<String> buildLombaSummary(String cardId) async {
  final card = await cardRepo.watchCard(cardId).first;
  final stages = await taskRepo.watchStages(cardId).first;
  final tasks = await taskRepo.watchTasks(cardId).first;
  final notes = await noteRepo.watchNotes(cardId).first;
  if (card == null) return '';
  final open = tasks.where((t) => t['done_at'] == null).toList();
  final done = tasks.length - open.length;
  final next = stages.where((s) => s['outcome'] == null).toList();
  final decision = notes.where((n) => n['kind'] == 'keputusan').toList();
  final buffer = StringBuffer()
    ..writeln('*${card['title']}*')
    ..writeln('${cardKindLabels[card['kind']] ?? 'Lomba'} · ${cardStatusLabels[card['status']] ?? ''}');
  if (next.isNotEmpty) {
    final due = parseTime(next.first['due_at']);
    buffer.writeln('Tahap sekarang: ${next.first['title']}${due == null ? '' : ' (${formatDate(due)}, ${relativeDays(due).toLowerCase()})'}');
  }
  buffer.writeln('Progres: $done/${tasks.length} tugas selesai');
  if (open.isNotEmpty) {
    buffer.writeln('\nBelum selesai:');
    for (final t in open.take(10)) {
      final due = parseTime(t['due_at']);
      buffer.writeln('• ${t['title']} — ${t['assignee_name'] ?? 'belum ada PJ'}${due == null ? '' : ' (${formatDate(due)})'}');
    }
    if (open.length > 10) buffer.writeln('• +${open.length - 10} tugas lain');
  }
  if (decision.isNotEmpty) {
    final body = (decision.first['body'] as String? ?? '').replaceAll('\n', ' ');
    buffer.writeln('\nKeputusan terbaru: "${body.length > 160 ? '${body.substring(0, 160)}…' : body}"');
  }
  buffer.write('\n— dari Hihu Lomba');
  return buffer.toString();
}

Future<void> shareLombaSummary(BuildContext context, String cardId) async {
  final text = await buildLombaSummary(cardId);
  if (text.isEmpty || !context.mounted) return;
  final ok = await shareToWhatsApp(text);
  if (!ok && context.mounted) showMessage(context, 'WhatsApp tidak bisa dibuka');
}

// ---------------------------------------------------------------------------
// Duplikat lomba
// ---------------------------------------------------------------------------

/// Menyalin lomba ke tim pilihan. Mengembalikan id lomba baru.
Future<String?> duplicateLombaFlow(BuildContext context, {required String cardId, required String title}) async {
  final teams = (await teamRepo.watchMyTeams().first).where((t) => t['id'] != null).toList();
  if (!context.mounted) return null;
  if (teams.isEmpty) {
    showMessage(context, 'Kamu perlu jadi anggota tim untuk menduplikat lomba');
    return null;
  }
  String? teamId = teams.length == 1 ? teams.first['id'] as String : null;
  teamId ??= await showOptionsSheet<String>(
    context,
    title: 'Salin "$title" ke tim',
    message: 'Tahapan, tugas, kategori, folder, dan tabel objektif ikut tersalin. Tanggal, penugasan, catatan, dan berkas tidak.',
    options: [
      for (final t in teams)
        SheetOption(t['id'] as String, t['name'] as String? ?? 'Tim', Icons.groups_rounded,
            tone: toneFor(t['name'] as String?),
            leading: TeamAvatar(name: t['name'] as String?, logo: t['logo_data'] as String?)),
    ],
  );
  if (teamId == null || !context.mounted) return null;
  String? newId;
  final target = teamId;
  final ok = await runAction(
    context,
    () async => newId = await lombaExtras.duplicate(sourceCardId: cardId, teamId: target),
    success: 'Lomba disalin. Atur tanggal tahapan yang baru.',
  );
  return ok ? newId : null;
}

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/guidebook_import.dart';
import '../domain/labels.dart';
import '../domain/report.dart';
import '../domain/templates.dart';

/// PDF dari data lomba: laporan keikutsertaan (LPJ/SKPI) atau proposal
/// permohonan bantuan dana. Dibuat di HP, jalan offline.

enum PdfKind { laporan, proposal }

const _months = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String _longDate(DateTime t) => '${t.day} ${_months[t.month - 1]} ${t.year}';

String _period(DateTime? start, DateTime? due) {
  if (due == null) return start == null ? '-' : _longDate(start);
  if (start == null || (start.year == due.year && start.month == due.month && start.day == due.day)) return _longDate(due);
  return '${_longDate(start)} – ${_longDate(due)}';
}

String _outcome(Object? v) => switch (v) { 'lolos' => 'Lolos', 'gugur' => 'Tidak lolos', _ => '-' };

String _resultText(Map<String, dynamic> card) {
  final result = card['result'] as String?;
  if (result == null) return card['status'] == 'selesai' ? 'Selesai' : 'Sedang berlangsung';
  if (result == 'juara') return card['result_rank'] == null ? 'Juara' : 'Juara ${card['result_rank']}';
  return cardResultLabels[result] ?? result;
}

Uint8List? _logo(Map<String, dynamic> card) {
  for (final key in const ['logo_data', 'team_logo']) {
    final data = card[key] as String?;
    if (data == null || data.isEmpty) continue;
    try {
      return base64Decode(data);
    } catch (_) {}
  }
  return null;
}

/// Membuat PDF dan menyimpannya di folder dokumen app. Mengembalikan file-nya.
Future<File> buildLombaPdf({
  required Map<String, dynamic> data,
  required PdfKind kind,
  required ReportMeta meta,
  required List<BudgetRow> budget,
}) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  final theme = pw.ThemeData.withFont(base: regular, bold: bold);
  final b = _Builder(data: data, meta: meta, budget: budget);
  final doc = pw.Document(
    title: kind == PdfKind.laporan ? 'Laporan ${b.lomba}' : 'Proposal bantuan dana ${b.lomba}',
    author: 'Tim ${b.tim}',
    creator: 'Hihu Lomba',
  );
  const format = PdfPageFormat.a4;
  final margin = const pw.EdgeInsets.fromLTRB(3 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm, 2.5 * PdfPageFormat.cm);

  if (kind == PdfKind.proposal) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.cover()));
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: true)));
  }
  doc.addPage(pw.MultiPage(
    pageFormat: format,
    margin: margin,
    theme: theme,
    maxPages: 60,
    footer: (context) => pw.Container(
      alignment: pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 12),
      child: pw.Text(
        '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal'} ${b.lomba} · ${context.pageNumber}/${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
    ),
    build: (_) => kind == PdfKind.laporan ? b.report() : b.proposal(),
  ));
  if (kind == PdfKind.laporan) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: false)));
  }

  final bytes = await doc.save();
  final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/ekspor');
  await dir.create(recursive: true);
  final safe = b.lomba.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '').trim().replaceAll(RegExp(r'\s+'), ' ');
  final name = '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal dana'} ${safe.isEmpty ? 'lomba' : safe}.pdf';
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

class _Builder {
  _Builder({required this.data, required this.meta, required this.budget});

  final Map<String, dynamic> data;
  final ReportMeta meta;
  final List<BudgetRow> budget;

  Map<String, dynamic> get card => data['card'] as Map<String, dynamic>;
  List<Map<String, dynamic>> _list(String key) => (data[key] as List).cast<Map<String, dynamic>>();
  List<Map<String, dynamic>> get team => _list('team');
  List<Map<String, dynamic>> get advisors => _list('advisors');
  List<Map<String, dynamic>> get stages => _list('stages');

  String get lomba => (card['title'] as String? ?? 'Lomba').trim();
  String get tim => (card['team_name'] as String? ?? 'Tim').trim();
  String get jenis => cardKindLabels[card['kind']] ?? 'Lomba';
  String? get tingkat => tingkatLabels[meta.tingkat];
  String? get penyelenggara => (card['organizer'] as String?)?.trim();
  String _nim(Map<String, dynamic> person) => meta.nim[person['id']]?.trim() ?? '';
  String _name(Map<String, dynamic> person) => person['display_name'] as String? ?? 'Anggota';

  Map<String, dynamic>? get leader {
    for (final p in team) {
      if (p['peran'] == 'Ketua tim') return p;
    }
    return team.isEmpty ? null : team.first;
  }

  (DateTime?, DateTime?) get span {
    DateTime? first;
    DateTime? last;
    for (final s in stages) {
      for (final t in [parseTime(s['starts_at']), parseTime(s['due_at'])]) {
        if (t == null) continue;
        if (first == null || t.isBefore(first)) first = t;
        if (last == null || t.isAfter(last)) last = t;
      }
    }
    return (first, last);
  }

  // -- Gaya ------------------------------------------------------------------

  static const _ink = PdfColor.fromInt(0xFF17161B);
  static const _muted = PdfColor.fromInt(0xFF5E5D66);
  static const _accent = PdfColor.fromInt(0xFF3760F9);
  static const _soft = PdfColor.fromInt(0xFFEEF1FE);

  pw.Widget _title(String text, {double size = 15}) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
        child: pw.Text(text, style: pw.TextStyle(fontSize: size, fontWeight: pw.FontWeight.bold, color: _ink)),
      );

  pw.Widget _p(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(text, textAlign: pw.TextAlign.justify, style: const pw.TextStyle(fontSize: 11, lineSpacing: 2)),
      );

  pw.Widget _bullet(String text) => pw.Bullet(text: text, style: const pw.TextStyle(fontSize: 11));

  pw.Widget _kv(List<(String, String)> rows) => pw.Table(
        columnWidths: const {0: pw.FixedColumnWidth(140), 1: pw.FixedColumnWidth(10), 2: pw.FlexColumnWidth()},
        children: [
          for (final (k, v) in rows)
            pw.TableRow(children: [
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(k, style: const pw.TextStyle(fontSize: 11))),
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(':', style: const pw.TextStyle(fontSize: 11))),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(v.isEmpty ? '-' : v, style: const pw.TextStyle(fontSize: 11)),
              ),
            ]),
        ],
      );

  pw.Widget _table(List<String> headers, List<List<String>> rows, {Map<int, pw.TableColumnWidth>? widths, Set<int> right = const {}}) =>
      pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        columnWidths: widths,
        headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: _ink),
        headerDecoration: const pw.BoxDecoration(color: _soft),
        cellStyle: const pw.TextStyle(fontSize: 10),
        cellAlignments: {for (final i in right) i: pw.Alignment.centerRight},
        border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
        cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      );

  pw.Widget _empty(String text) => pw.Text(text, style: const pw.TextStyle(fontSize: 10, color: _muted));

  // -- Bagian ----------------------------------------------------------------

  pw.Widget _teamTable() => team.isEmpty
      ? _empty('Belum ada data anggota.')
      : _table(
          ['No', 'Nama', 'NIM', 'Peran'],
          [
            for (var i = 0; i < team.length; i++) ['${i + 1}', _name(team[i]), _nim(team[i]), team[i]['peran'] as String? ?? ''],
            for (final a in advisors) ['', _name(a), _nim(a), 'Dosen pembimbing'],
          ],
          widths: const {0: pw.FixedColumnWidth(26), 2: pw.FixedColumnWidth(90), 3: pw.FixedColumnWidth(110)},
        );

  pw.Widget _stageTable({bool outcome = true}) => stages.isEmpty
      ? _empty('Belum ada tahapan.')
      : _table(
          ['No', 'Tahap', 'Waktu', if (outcome) 'Hasil'],
          [
            for (var i = 0; i < stages.length; i++)
              [
                '${i + 1}',
                stages[i]['title'] as String? ?? '',
                _period(parseTime(stages[i]['starts_at']), parseTime(stages[i]['due_at'])),
                if (outcome) _outcome(stages[i]['outcome']),
              ],
          ],
          widths: {0: const pw.FixedColumnWidth(26), 2: const pw.FixedColumnWidth(150), if (outcome) 3: const pw.FixedColumnWidth(70)},
        );

  pw.Widget _budgetTable() {
    if (budget.isEmpty) return _empty('Rincian anggaran belum diisi.');
    return _table(
      ['No', 'Uraian', 'Jumlah', 'Harga satuan', 'Subtotal'],
      [
        for (var i = 0; i < budget.length; i++)
          [
            '${i + 1}',
            budget[i].item,
            '${budget[i].qty}${budget[i].unit.isEmpty ? '' : ' ${budget[i].unit}'}',
            formatRupiah(budget[i].price),
            formatRupiah(budget[i].subtotal),
          ],
        ['', 'Total', '', '', formatRupiah(budgetTotal(budget))],
      ],
      widths: const {0: pw.FixedColumnWidth(26), 2: pw.FixedColumnWidth(70), 3: pw.FixedColumnWidth(85), 4: pw.FixedColumnWidth(85)},
      right: const {3, 4},
    );
  }

  List<pw.Widget> _criteria() {
    final rows = decodeCriteria(card['criteria_table'] as String?);
    if (rows.isEmpty) return const [];
    return [
      pw.SizedBox(height: 6),
      pw.Text('Kriteria penilaian', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _table(['Kriteria', 'Bobot', 'Catatan'], [for (final r in rows) [r.name, formatWeight(r.weight), r.note]],
          widths: const {1: pw.FixedColumnWidth(50)}),
    ];
  }

  List<pw.Widget> _prizes() {
    final rows = decodePrizes(card['prizes_table'] as String?);
    if (rows.isEmpty) return const [];
    return [
      pw.SizedBox(height: 6),
      pw.Text('Hadiah', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _table(['Peringkat', 'Hadiah'], [for (final r in rows) [r.rank, r.prize]], widths: const {0: pw.FixedColumnWidth(110)}),
    ];
  }

  pw.Widget _signature(String role, String name, {String? id}) => pw.Column(children: [
        pw.Text(role, style: const pw.TextStyle(fontSize: 11)),
        pw.SizedBox(height: 56),
        pw.Text(name, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
        pw.Text(id == null || id.isEmpty ? 'NIM/NIP. ....................' : 'NIM/NIP. $id', style: const pw.TextStyle(fontSize: 10)),
      ]);

  String get _placeDate => '${meta.kota.trim().isEmpty ? '....................' : meta.kota.trim()}, ${_longDate(DateTime.now())}';

  // -- Dokumen ---------------------------------------------------------------

  pw.Widget cover() {
    final logo = _logo(card);
    final (first, last) = span;
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
      pw.SizedBox(height: 40),
      pw.Text('PROPOSAL', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.Text('PERMOHONAN BANTUAN DANA', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.SizedBox(height: 14),
      pw.Text('Keikutsertaan dalam', style: const pw.TextStyle(fontSize: 12, color: _muted)),
      pw.Text(lomba, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _accent)),
      if ((penyelenggara ?? '').isNotEmpty)
        pw.Text('Diselenggarakan oleh $penyelenggara', textAlign: pw.TextAlign.center, style: const pw.TextStyle(fontSize: 12)),
      if (last != null) pw.Text(_period(first, last), style: const pw.TextStyle(fontSize: 11, color: _muted)),
      pw.Spacer(),
      if (logo != null) pw.Image(pw.MemoryImage(logo), width: 120, height: 120, fit: pw.BoxFit.contain),
      pw.Spacer(),
      pw.Text('Disusun oleh', style: const pw.TextStyle(fontSize: 11, color: _muted)),
      pw.Text('Tim $tim', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      for (final p in team) pw.Text('${_name(p)}${_nim(p).isEmpty ? '' : ' (${_nim(p)})'}', style: const pw.TextStyle(fontSize: 11)),
      pw.SizedBox(height: 30),
      if (meta.kampus.trim().isNotEmpty)
        pw.Text(meta.kampus.trim().toUpperCase(), textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.Text('${DateTime.now().year}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    ]);
  }

  pw.Widget approval({required bool proposal}) {
    final head = leader;
    final advisor = advisors.isEmpty ? null : advisors.first;
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      pw.Center(child: pw.Text('LEMBAR PENGESAHAN', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold))),
      pw.SizedBox(height: 18),
      _kv([
        ('Nama kegiatan', proposal ? 'Keikutsertaan dalam $lomba' : 'Laporan keikutsertaan dalam $lomba'),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Nama tim', tim),
        ('Ketua tim', head == null ? '' : '${_name(head)}${_nim(head).isEmpty ? '' : ' (${_nim(head)})'}'),
        ('Jumlah anggota', '${team.length} orang'),
        ('Dosen pembimbing', advisor == null ? '' : _name(advisor)),
        if (!proposal) ('Hasil', _resultText(card)),
        if (budget.isNotEmpty) (proposal ? 'Dana yang diajukan' : 'Total dana', formatRupiah(budgetTotal(budget))),
      ]),
      pw.SizedBox(height: 30),
      pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(_placeDate, style: const pw.TextStyle(fontSize: 11))),
      pw.SizedBox(height: 8),
      pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceAround, children: [
        _signature('Ketua Tim', head == null ? '....................' : _name(head), id: head == null ? null : _nim(head)),
        _signature('Dosen Pembimbing', advisor == null ? '....................' : _name(advisor), id: advisor == null ? null : _nim(advisor)),
      ]),
      pw.SizedBox(height: 26),
      pw.Center(child: pw.Text('Mengetahui,', style: const pw.TextStyle(fontSize: 11))),
      pw.Center(
        child: _signature(meta.kepada.trim().isEmpty ? 'Pimpinan bidang kemahasiswaan' : meta.kepada.trim(), '....................'),
      ),
    ]);
  }

  List<pw.Widget> proposal() {
    final (first, last) = span;
    final requirements = _list('requirements');
    return [
      _title('BAB I PENDAHULUAN'),
      _title('A. Latar belakang', size: 12),
      for (final para in proposalBackground(
        lomba: lomba,
        jenis: jenis,
        penyelenggara: penyelenggara,
        tingkat: tingkat,
        tim: tim,
        kampus: meta.kampus,
        ide: card['main_idea'] as String?,
      ).split('\n\n'))
        _p(para),
      _title('B. Tujuan', size: 12),
      for (final g in proposalGoals(lomba: lomba, target: card['target'] as String?)) _bullet(g),
      _title('BAB II DESKRIPSI KEGIATAN'),
      _kv([
        ('Nama kegiatan', lomba),
        ('Jenis', jenis),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Waktu', _period(first, last)),
        ('Tempat', meta.lokasi),
        ('Tema/ide', card['main_idea'] as String? ?? ''),
        ('Guidebook', card['guidebook_url'] as String? ?? ''),
      ]),
      pw.SizedBox(height: 8),
      pw.Text('Tahapan kegiatan', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 4),
      _stageTable(outcome: false),
      if (requirements.isNotEmpty) ...[
        pw.SizedBox(height: 8),
        pw.Text('Persyaratan peserta', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        for (final r in requirements) _bullet(r['title'] as String? ?? ''),
      ],
      ..._criteria(),
      ..._prizes(),
      _title('BAB III SUSUNAN TIM'),
      _teamTable(),
      _title('BAB IV RENCANA ANGGARAN BIAYA'),
      _budgetTable(),
      if (budget.isNotEmpty)
        pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6),
          child: pw.Text('Dana yang diajukan: ${formatRupiah(budgetTotal(budget))}',
              style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ),
      _title('BAB V PENUTUP'),
      _p(proposalClosing(tim: tim)),
    ];
  }

  List<pw.Widget> report() {
    final logo = _logo(card);
    final (first, last) = span;
    final categories = _list('categories');
    final decisions = _list('decisions');
    final files = _list('files');
    final totalTasks = categories.fold<int>(0, (sum, c) => sum + _asInt(c['total']));
    final doneTasks = categories.fold<int>(0, (sum, c) => sum + _asInt(c['done']));
    final links = files.where((f) => (f['url'] as String? ?? '').isNotEmpty).toList();
    final photos = files.where((f) => (f['mime_type'] as String? ?? '').startsWith('image/')).length;
    return [
      pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
        if (logo != null) ...[
          pw.Image(pw.MemoryImage(logo), width: 48, height: 48, fit: pw.BoxFit.contain),
          pw.SizedBox(width: 12),
        ],
        pw.Expanded(
          child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
            pw.Text('LAPORAN KEIKUTSERTAAN LOMBA', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold)),
            pw.Text(lomba, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _accent)),
            pw.Text('Tim $tim${meta.kampus.trim().isEmpty ? '' : ' · ${meta.kampus.trim()}'}',
                style: const pw.TextStyle(fontSize: 10, color: _muted)),
          ]),
        ),
      ]),
      pw.Divider(color: PdfColors.grey400),
      _title('1. Identitas kegiatan', size: 12),
      _kv([
        ('Nama kegiatan', lomba),
        ('Jenis', jenis),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Waktu pelaksanaan', _period(first, last)),
        ('Tempat', meta.lokasi),
        ('Tema/ide', card['main_idea'] as String? ?? ''),
        ('Capaian', _resultText(card)),
      ]),
      _title('2. Susunan tim', size: 12),
      _teamTable(),
      _title('3. Kronologi tahapan', size: 12),
      _stageTable(),
      _title('4. Ringkasan pengerjaan', size: 12),
      _p('Tim menyelesaikan $doneTasks dari $totalTasks tugas, mencatat ${decisions.length} keputusan, '
          'dan mengumpulkan ${files.length} berkas${photos > 0 ? ' (termasuk $photos foto dokumentasi)' : ''}.'),
      if (categories.isNotEmpty)
        _table(['Bagian pekerjaan', 'Selesai'], [for (final c in categories) [c['name'] as String? ?? '', '${_asInt(c['done'])}/${_asInt(c['total'])}']],
            widths: const {1: pw.FixedColumnWidth(70)}, right: const {1}),
      if (decisions.isNotEmpty) ...[
        _title('5. Keputusan penting', size: 12),
        for (final d in decisions)
          _bullet('${formatDate(parseTime(d['created_at']))}: ${(d['body'] as String? ?? '').replaceAll('\n', ' ')}'),
      ],
      if (budget.isNotEmpty) ...[
        _title('${decisions.isEmpty ? 5 : 6}. Rincian dana', size: 12),
        _budgetTable(),
      ],
      if (links.isNotEmpty) ...[
        _title('Lampiran: berkas dan dokumentasi', size: 12),
        for (final f in links.take(40)) _bullet('${f['title'] ?? 'Berkas'}: ${f['url']}'),
      ],
      pw.SizedBox(height: 12),
      pw.Container(
        padding: const pw.EdgeInsets.all(10),
        decoration: pw.BoxDecoration(color: _soft, borderRadius: pw.BorderRadius.circular(6)),
        child: pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
          pw.Text('Ringkasan untuk SKPI', style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          _kv([
            ('Nama kegiatan', lomba),
            ('Penyelenggara', penyelenggara ?? ''),
            ('Tingkat', tingkat ?? ''),
            ('Capaian', _resultText(card)),
            ('Tanggal', last == null ? '' : _longDate(last)),
          ]),
        ]),
      ),
    ];
  }

  static int _asInt(Object? v) => v is int ? v : (v is num ? v.toInt() : 0);
}

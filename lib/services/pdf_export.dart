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

/// Gaya per layout.
class _Style {
  const _Style({
    required this.base,
    required this.heading,
    required this.accent,
    required this.soft,
    required this.center,
    required this.margin,
  });

  final double base;
  final double heading;
  final PdfColor accent;
  final PdfColor soft;

  /// Judul bab di tengah dan kapital (gaya dokumen kampus).
  final bool center;
  final pw.EdgeInsets margin;
}

const _cm = PdfPageFormat.cm;

_Style _styleFor(PdfLayout layout) => switch (layout) {
      PdfLayout.formal => const _Style(
          base: 12,
          heading: 14,
          accent: PdfColors.black,
          soft: PdfColors.grey200,
          center: true,
          margin: pw.EdgeInsets.fromLTRB(4 * _cm, 4 * _cm, 3 * _cm, 3 * _cm),
        ),
      PdfLayout.modern => const _Style(
          base: 11,
          heading: 15,
          accent: PdfColor.fromInt(0xFF3760F9),
          soft: PdfColor.fromInt(0xFFEEF1FE),
          center: false,
          margin: pw.EdgeInsets.fromLTRB(3 * _cm, 2.5 * _cm, 2.5 * _cm, 2.5 * _cm),
        ),
      PdfLayout.ringkas => const _Style(
          base: 10.5,
          heading: 13,
          accent: PdfColor.fromInt(0xFF3760F9),
          soft: PdfColor.fromInt(0xFFEEF1FE),
          center: false,
          margin: pw.EdgeInsets.all(2 * _cm),
        ),
    };

Future<pw.ThemeData> _theme(PdfLayout layout) async {
  final regular = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Regular.ttf'));
  final bold = pw.Font.ttf(await rootBundle.load('assets/fonts/PlusJakartaSans-Bold.ttf'));
  if (layout == PdfLayout.formal) {
    // Times bawaan PDF (tanpa berkas font tambahan); huruf di luar Latin
    // memakai Plus Jakarta Sans sebagai cadangan.
    return pw.ThemeData.withFont(
      base: pw.Font.times(),
      bold: pw.Font.timesBold(),
      italic: pw.Font.timesItalic(),
      fontFallback: [regular, bold],
    );
  }
  return pw.ThemeData.withFont(base: regular, bold: bold);
}

Future<File> _save(pw.Document doc, String name) async {
  final bytes = await doc.save();
  final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/ekspor');
  await dir.create(recursive: true);
  final file = File('${dir.path}/$name');
  await file.writeAsBytes(bytes, flush: true);
  return file;
}

String _safeName(String text) =>
    text.replaceAll(RegExp(r'[^A-Za-z0-9 _-]'), '').trim().replaceAll(RegExp(r'\s+'), ' ');

/// Membuat PDF dan menyimpannya di folder dokumen app. Mengembalikan file-nya.
Future<File> buildLombaPdf({
  required Map<String, dynamic> data,
  required PdfKind kind,
  required ReportMeta meta,
  required List<BudgetRow> budget,
}) async {
  final layout = meta.layout;
  final theme = await _theme(layout);
  final style = _styleFor(layout);
  final b = _Builder(data: data, meta: meta, budget: budget, style: style);
  final doc = pw.Document(
    title: kind == PdfKind.laporan ? 'Laporan ${b.lomba}' : 'Proposal bantuan dana ${b.lomba}',
    author: 'Tim ${b.tim}',
    creator: 'Hihu Lomba',
  );
  const format = PdfPageFormat.a4;
  final margin = style.margin;
  final compact = layout == PdfLayout.ringkas;

  if (kind == PdfKind.proposal && !compact) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.cover()));
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: true)));
  }
  doc.addPage(pw.MultiPage(
    pageFormat: format,
    margin: margin,
    theme: theme,
    maxPages: 60,
    footer: (context) => pw.Container(
      alignment: layout == PdfLayout.formal ? pw.Alignment.center : pw.Alignment.centerRight,
      margin: const pw.EdgeInsets.only(top: 12),
      child: pw.Text(
        layout == PdfLayout.formal
            ? '${context.pageNumber}'
            : '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal'} ${b.lomba} · ${context.pageNumber}/${context.pagesCount}',
        style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
      ),
    ),
    build: (_) => [
      if (compact) b.compactHeader(proposal: kind == PdfKind.proposal),
      ...(kind == PdfKind.laporan ? b.report(compact: compact) : b.proposal(compact: compact)),
      if (compact) ...b.signatureBlock(),
    ],
  ));
  if (kind == PdfKind.laporan && !compact) {
    doc.addPage(pw.Page(pageFormat: format, margin: margin, theme: theme, build: (_) => b.approval(proposal: false)));
  }
  final safe = _safeName(b.lomba);
  return _save(doc, '${kind == PdfKind.laporan ? 'Laporan' : 'Proposal dana'} ${safe.isEmpty ? 'lomba' : safe}.pdf');
}

/// Portofolio prestasi pribadi: semua lomba selesai milik satu orang, untuk
/// SKPI, beasiswa, atau CV.
Future<File> buildPortfolioPdf({required String name, required List<Map<String, dynamic>> rows}) async {
  final theme = await _theme(PdfLayout.modern);
  const accent = PdfColor.fromInt(0xFF3760F9);
  final doc = pw.Document(title: 'Portofolio prestasi $name', author: name, creator: 'Hihu Lomba');
  String year(Map<String, dynamic> r) => '${(parseTime(r['last_due']) ?? parseTime(r['updated_at']))?.year ?? ''}';
  final wins = rows.where((r) => r['result'] == 'juara').length;
  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(2.5 * _cm),
    theme: theme,
    build: (_) => [
      pw.Text('PORTOFOLIO PRESTASI', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
      pw.Text(name, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: accent)),
      pw.SizedBox(height: 4),
      pw.Text('${rows.length} lomba diikuti · $wins juara · dibuat ${_longDate(DateTime.now())}',
          style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700)),
      pw.SizedBox(height: 14),
      if (rows.isEmpty)
        pw.Text('Belum ada lomba yang selesai.', style: const pw.TextStyle(fontSize: 11))
      else
        pw.TableHelper.fromTextArray(
          headers: ['No', 'Lomba', 'Penyelenggara', 'Tingkat', 'Tahun', 'Peran', 'Capaian'],
          data: [
            for (var i = 0; i < rows.length; i++)
              [
                '${i + 1}',
                rows[i]['title'] as String? ?? '',
                rows[i]['organizer'] as String? ?? '',
                tingkatLabels[ReportMeta.decode(rows[i]['report_meta'] as String?).tingkat] ?? '',
                year(rows[i]),
                rows[i]['role'] == 'ketua' ? 'Ketua tim' : 'Anggota',
                _resultText(rows[i]),
              ],
          ],
          headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
          headerDecoration: const pw.BoxDecoration(color: PdfColor.fromInt(0xFFEEF1FE)),
          cellStyle: const pw.TextStyle(fontSize: 9),
          border: pw.TableBorder.all(color: PdfColors.grey400, width: 0.5),
          cellPadding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          columnWidths: const {0: pw.FixedColumnWidth(22), 3: pw.FixedColumnWidth(58), 4: pw.FixedColumnWidth(34)},
        ),
      pw.SizedBox(height: 12),
      pw.Text('Data dari aplikasi Hihu Lomba. Bukti (sertifikat, SK, foto) dilampirkan terpisah.',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
    ],
  ));
  final safe = _safeName(name);
  return _save(doc, 'Portofolio prestasi ${safe.isEmpty ? 'saya' : safe}.pdf');
}

class _Builder {
  _Builder({required this.data, required this.meta, required this.budget, required this.style});

  final Map<String, dynamic> data;
  final ReportMeta meta;
  final List<BudgetRow> budget;
  final _Style style;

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
  PdfColor get _accent => style.accent;
  PdfColor get _soft => style.soft;
  double get _fs => style.base;

  /// Judul bab: di tengah dan kapital untuk layout formal.
  pw.Widget _title(String text, {double? size}) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 14, bottom: 6),
        child: pw.Text(
          style.center && size == null ? text.toUpperCase() : text,
          textAlign: style.center && size == null ? pw.TextAlign.center : pw.TextAlign.left,
          style: pw.TextStyle(fontSize: size ?? style.heading, fontWeight: pw.FontWeight.bold, color: _ink),
        ),
      );

  pw.Widget _p(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 6),
        child: pw.Text(text, textAlign: pw.TextAlign.justify, style: pw.TextStyle(fontSize: _fs, lineSpacing: style.center ? 4 : 2)),
      );

  pw.Widget _bullet(String text) => pw.Bullet(text: text, style: pw.TextStyle(fontSize: _fs));

  pw.Widget _kv(List<(String, String)> rows) => pw.Table(
        columnWidths: const {0: pw.FixedColumnWidth(140), 1: pw.FixedColumnWidth(10), 2: pw.FlexColumnWidth()},
        children: [
          for (final (k, v) in rows)
            pw.TableRow(children: [
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(k, style: pw.TextStyle(fontSize: _fs))),
              pw.Padding(padding: const pw.EdgeInsets.symmetric(vertical: 2), child: pw.Text(':', style: pw.TextStyle(fontSize: _fs))),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 2),
                child: pw.Text(v.isEmpty ? '-' : v, style: pw.TextStyle(fontSize: _fs)),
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
        headerDecoration: pw.BoxDecoration(color: _soft),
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
    final general = decodeCriteria(card['criteria_table'] as String?);
    final perStage = [
      for (final st in stages)
        if (decodeCriteria(st['criteria_table'] as String?).isNotEmpty)
          (st['title'] as String? ?? 'Tahap', decodeCriteria(st['criteria_table'] as String?)),
    ];
    pw.Widget table(List<CriteriaRow> rows) => _table(
        ['Kriteria', 'Bobot', 'Catatan'], [for (final r in rows) [r.name, formatWeight(r.weight), r.note]],
        widths: const {1: pw.FixedColumnWidth(50)});
    if (general.isEmpty && perStage.isEmpty) return const [];
    return [
      if (general.isNotEmpty) ...[
        pw.SizedBox(height: 6),
        pw.Text(perStage.isEmpty ? 'Kriteria penilaian' : 'Kriteria penilaian umum',
            style: pw.TextStyle(fontSize: _fs, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        table(general),
      ],
      // Kriteria tiap tahap ditulis terpisah, tidak dicampur.
      for (final (title, rows) in perStage) ...[
        pw.SizedBox(height: 6),
        pw.Text('Kriteria penilaian tahap $title', style: pw.TextStyle(fontSize: _fs, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 4),
        table(rows),
      ],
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

  // -- Logo, kop, dan tanda tangan --------------------------------------------

  static Uint8List? _decode(Object? data) {
    if (data is! String || data.isEmpty) return null;
    try {
      return base64Decode(data);
    } catch (_) {
      return null;
    }
  }

  Uint8List? get _institutionLogo => _decode(card['institution_logo']);

  /// Logo lomba, atau logo tim kalau lomba tidak punya logo.
  Uint8List? get _ownLogo => _logo(card);

  String get _institution {
    final team = (card['institution_name'] as String? ?? '').trim();
    return team.isNotEmpty ? team : meta.kampus.trim();
  }

  pw.Widget _image(Uint8List bytes, double size) => pw.Image(pw.MemoryImage(bytes), width: size, height: size, fit: pw.BoxFit.contain);

  /// Dua logo (institusi kiri, lomba/tim kanan) atau satu logo di tengah.
  pw.Widget _logoRow(double size) {
    final left = _institutionLogo;
    final right = _ownLogo;
    if (left != null && right != null) {
      return pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [_image(left, size), _image(right, size)]);
    }
    final one = left ?? right;
    return one == null ? pw.SizedBox() : pw.Center(child: _image(one, size * 1.3));
  }

  /// Kop surat: logo institusi dan namanya, dengan garis bawah tebal.
  pw.Widget? _kop() {
    final logo = _institutionLogo;
    final name = _institution;
    if (logo == null && name.isEmpty) return null;
    return pw.Column(children: [
      pw.Row(children: [
        if (logo != null) ...[_image(logo, 56), pw.SizedBox(width: 12)],
        pw.Expanded(
          child: pw.Column(children: [
            if (name.isNotEmpty)
              pw.Text(name.toUpperCase(), textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs + 2, fontWeight: pw.FontWeight.bold)),
            pw.Text('Tim $tim', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs - 1)),
          ]),
        ),
        if (logo != null) pw.SizedBox(width: 68),
      ]),
      pw.SizedBox(height: 6),
      pw.Container(height: 2, color: PdfColors.black),
      pw.SizedBox(height: 1.5),
      pw.Container(height: 0.6, color: PdfColors.black),
      pw.SizedBox(height: 14),
    ]);
  }

  /// Penanda tangan dengan nama otomatis untuk ketua tim dan pembimbing.
  List<Signer> get _signers {
    final list = resolveSigners(
      own: meta.signers,
      teamDefault: decodeSigners(card['team_signers']),
      kepada: meta.kepada,
    );
    final head = leader;
    final advisor = advisors.isEmpty ? null : advisors.first;
    return [
      for (final s in list)
        () {
          final role = s.jabatan.toLowerCase();
          if (s.nama.isNotEmpty) return s;
          if ((role.contains('ketua tim') || role.contains('ketua pelaksana')) && head != null) {
            return Signer(jabatan: s.jabatan, nama: _name(head), nomor: s.nomor.isEmpty ? _nim(head) : s.nomor, kelompok: s.kelompok);
          }
          if (role.contains('pembimbing') && advisor != null) {
            return Signer(jabatan: s.jabatan, nama: _name(advisor), nomor: s.nomor.isEmpty ? _nim(advisor) : s.nomor, kelompok: s.kelompok);
          }
          return s;
        }(),
    ];
  }

  pw.Widget _signature(Signer s) => pw.SizedBox(
        width: 210,
        child: pw.Column(children: [
          pw.Text(s.jabatan, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs)),
          pw.SizedBox(height: 56),
          pw.Text(s.nama.isEmpty ? '(....................................)' : s.nama,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: _fs, fontWeight: pw.FontWeight.bold, decoration: pw.TextDecoration.underline)),
          pw.Text(s.nomor.isEmpty ? 'NIM/NIP. ....................' : 'NIM/NIP. ${s.nomor}',
              textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs - 1)),
        ]),
      );

  /// Dua kolom per baris; jumlah ganjil, yang terakhir di tengah.
  List<pw.Widget> _signatureRows(List<Signer> group) => [
        for (var i = 0; i < group.length; i += 2)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 14),
            child: pw.Row(
              mainAxisAlignment: i + 1 < group.length ? pw.MainAxisAlignment.spaceAround : pw.MainAxisAlignment.center,
              children: [_signature(group[i]), if (i + 1 < group.length) _signature(group[i + 1])],
            ),
          ),
      ];

  /// Semua kelompok tanda tangan: pengusul, lalu "Mengetahui," dan "Menyetujui,".
  List<pw.Widget> signatureBlock() {
    final all = _signers;
    final out = <pw.Widget>[
      pw.SizedBox(height: 18),
      pw.Align(alignment: pw.Alignment.centerRight, child: pw.Text(_placeDate, style: pw.TextStyle(fontSize: _fs))),
      pw.SizedBox(height: 8),
    ];
    for (final group in signerGroups.keys) {
      final members = all.where((s) => s.kelompok == group).toList();
      if (members.isEmpty) continue;
      if (group != 'pengusul') {
        out.add(pw.Padding(
          padding: const pw.EdgeInsets.only(top: 6, bottom: 4),
          child: pw.Center(child: pw.Text('${signerGroups[group]},', style: pw.TextStyle(fontSize: _fs))),
        ));
      }
      out.addAll(_signatureRows(members));
    }
    return out;
  }

  String get _placeDate => '${meta.kota.trim().isEmpty ? '....................' : meta.kota.trim()}, ${_longDate(DateTime.now())}';

  // -- Dokumen ---------------------------------------------------------------

  pw.Widget cover() {
    final (first, last) = span;
    final hasLogo = _institutionLogo != null || _ownLogo != null;
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
      if (hasLogo) _logoRow(72),
      pw.SizedBox(height: hasLogo ? 28 : 40),
      pw.Text('PROPOSAL', style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.Text('PERMOHONAN BANTUAN DANA', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: _ink)),
      pw.SizedBox(height: 14),
      pw.Text('Keikutsertaan dalam', style: pw.TextStyle(fontSize: _fs + 1, color: _muted)),
      pw.Text(lomba, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold, color: _accent)),
      if ((penyelenggara ?? '').isNotEmpty)
        pw.Text('Diselenggarakan oleh $penyelenggara', textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs + 1)),
      if (last != null) pw.Text(_period(first, last), style: pw.TextStyle(fontSize: _fs, color: _muted)),
      pw.Spacer(),
      pw.Text('Disusun oleh', style: pw.TextStyle(fontSize: _fs, color: _muted)),
      pw.Text('Tim $tim', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 6),
      for (final p in team) pw.Text('${_name(p)}${_nim(p).isEmpty ? '' : ' (${_nim(p)})'}', style: pw.TextStyle(fontSize: _fs)),
      pw.SizedBox(height: 30),
      if (_institution.isNotEmpty)
        pw.Text(_institution.toUpperCase(), textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
      pw.Text('${DateTime.now().year}', style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold)),
    ]);
  }

  /// Judul dan identitas di awal layout Ringkas (tanpa sampul terpisah).
  pw.Widget compactHeader({required bool proposal}) {
    final kop = _kop();
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      if (kop != null) kop,
      pw.Text(proposal ? 'PROPOSAL PERMOHONAN BANTUAN DANA' : 'LAPORAN KEIKUTSERTAAN LOMBA',
          textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: style.heading, fontWeight: pw.FontWeight.bold)),
      pw.Text(lomba, textAlign: pw.TextAlign.center, style: pw.TextStyle(fontSize: _fs + 2, fontWeight: pw.FontWeight.bold, color: _accent)),
      pw.SizedBox(height: 10),
    ]);
  }

  pw.Widget approval({required bool proposal}) {
    final head = leader;
    final advisor = advisors.isEmpty ? null : advisors.first;
    final kop = _kop();
    return pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.stretch, children: [
      if (kop != null) kop,
      pw.Center(child: pw.Text('LEMBAR PENGESAHAN', style: pw.TextStyle(fontSize: 15, fontWeight: pw.FontWeight.bold))),
      pw.SizedBox(height: 18),
      _kv([
        ('Nama kegiatan', proposal ? 'Keikutsertaan dalam $lomba' : 'Laporan keikutsertaan dalam $lomba'),
        ('Penyelenggara', penyelenggara ?? ''),
        ('Tingkat', tingkat ?? ''),
        ('Nama tim', tim),
        ('Ketua tim', head == null ? '' : '${_name(head)}${_nim(head).isEmpty ? '' : ' (${_nim(head)})'}'),
        ('Jumlah anggota', '${team.length} orang'),
        ('Pembimbing', advisor == null ? '' : _name(advisor)),
        if (!proposal) ('Hasil', _resultText(card)),
        if (budget.isNotEmpty) (proposal ? 'Dana yang diajukan' : 'Total dana', formatRupiah(budgetTotal(budget))),
      ]),
      ...signatureBlock(),
    ]);
  }

  List<pw.Widget> proposal({bool compact = false}) {
    final (first, last) = span;
    final requirements = compact ? const <Map<String, dynamic>>[] : _list('requirements');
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
      ).split('\n\n').take(compact ? 1 : 9))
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
      if (!compact) ..._criteria(),
      if (!compact) ..._prizes(),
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

  List<pw.Widget> report({bool compact = false}) {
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
      if (!compact) ...[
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
      ],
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
      if (categories.isNotEmpty && !compact)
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
      if (links.isNotEmpty && !compact) ...[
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

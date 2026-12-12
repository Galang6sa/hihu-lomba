import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/report.dart';

void main() {
  test('RAB disimpan dan dihitung', () {
    final rows = [
      const BudgetRow(item: 'Biaya pendaftaran', qty: 1, unit: 'tim', price: 150000),
      const BudgetRow(item: 'Tiket kereta', qty: 3, unit: 'orang', price: 275000),
    ];
    final back = decodeBudget(encodeBudget(rows));
    expect(back.length, 2);
    expect(back[1].subtotal, 825000);
    expect(budgetTotal(back), 975000);
    expect(decodeBudget('rusak'), isEmpty);
    expect(decodeBudget('[{"item":"Cetak","jumlah":"2","harga":"Rp15.000"}]').first.price, 15000);
    expect(encodeBudget(const []), isNull);
  });

  test('format rupiah', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(950), 'Rp950');
    expect(formatRupiah(1250000), 'Rp1.250.000');
    expect(formatRupiah(-5000), '-Rp5.000');
  });

  test('isian laporan', () {
    const meta = ReportMeta(tingkat: 'nasional', kampus: 'Universitas X', nim: {'u1': '2210001', 'u2': ' '});
    final back = ReportMeta.decode(meta.encode());
    expect(back.tingkat, 'nasional');
    expect(back.kampus, 'Universitas X');
    expect(back.nim, {'u1': '2210001'});
    expect(ReportMeta.decode('{"tingkat":"galaksi"}').tingkat, isNull);
    expect(const ReportMeta().encode(), isNull);
  });

  test('teks proposal', () {
    final text = proposalBackground(lomba: 'LKTI X', jenis: 'Karya tulis', penyelenggara: 'BEM Y', tingkat: 'Nasional', tim: 'Hihu');
    expect(text, contains('LKTI X merupakan kompetisi karya tulis tingkat nasional yang diselenggarakan oleh BEM Y.'));
    expect(proposalGoals(lomba: 'LKTI X', target: 'Juara 1').first, 'Mencapai target tim: Juara 1.');
  });

  test('penanda tangan dan layout ikut tersimpan', () {
    const meta = ReportMeta(
      layout: PdfLayout.formal,
      signers: [Signer(jabatan: 'Ketua Tim'), Signer(jabatan: 'Wakil Dekan', nama: 'Dr. A', nomor: '1980', kelompok: 'mengetahui')],
    );
    final back = ReportMeta.decode(meta.encode());
    expect(back.layout, PdfLayout.formal);
    expect(back.signers.length, 2);
    expect(back.signers.last.nama, 'Dr. A');
    expect(back.signers.last.kelompok, 'mengetahui');
    expect(back.copyWith(clearTingkat: true).signers.length, 2);
    expect(ReportMeta.decode('{"layout":"aneh"}').layout, PdfLayout.modern);
  });

  test('urutan penanda tangan: lomba, bawaan tim, lalu sederhana', () {
    const own = [Signer(jabatan: 'Kepala Sekolah', kelompok: 'menyetujui')];
    const team = [Signer(jabatan: 'Ketua Tim'), Signer(jabatan: 'Pembina OSIS', kelompok: 'mengetahui')];
    expect(resolveSigners(own: own, teamDefault: team, kepada: ''), own);
    expect(resolveSigners(own: const [], teamDefault: team, kepada: ''), team);
    final simple = resolveSigners(own: const [], teamDefault: const [], kepada: 'Wakil Rektor III');
    expect(simple.map((s) => s.jabatan), ['Ketua Tim', 'Dosen Pembimbing', 'Wakil Rektor III']);
    expect(decodeSigners('[{"jabatan": ""}, {"jabatan": "Ketua", "kelompok": "x"}]').single.kelompok, 'pengusul');
    expect(decodeSigners('rusak'), isEmpty);
    expect(encodeSigners(const []), isNull);
  });
}

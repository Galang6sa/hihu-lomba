import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/text_clean.dart';

void main() {
  group('cleanWhatsApp', () {
    test('membuang jam dan tanggal, nama pengirim tetap', () {
      const raw = '[11/12/26 19.02] Raka: Abstrak dikumpul Jumat ya\n'
          '[11/12/26 19.03] Sinta: Oke, aku cek format';
      expect(hasWhatsAppStamps(raw), isTrue);
      expect(cleanWhatsApp(raw), 'Raka: Abstrak dikumpul Jumat ya\nSinta: Oke, aku cek format');
    });

    test('format ekspor dan AM/PM', () {
      expect(cleanWhatsApp('11/12/26 19.02 - Raka: siap'), 'Raka: siap');
      expect(cleanWhatsApp('[11/12/2026, 7:02 PM] Raka: siap'), 'Raka: siap');
    });

    test('teks biasa tidak diubah', () {
      const raw = 'Deadline full paper 20 Des, jam 23.59';
      expect(hasWhatsAppStamps(raw), isFalse);
      expect(cleanWhatsApp(raw), raw);
    });
  });

  group('normalisasi isian', () {
    test('kode tim menerima huruf kecil, spasi, dan tanda hubung', () {
      expect(normalizeJoinCode(' k7p-q2m '), 'K7PQ2M');
      expect(normalizeJoinCode('K7P Q2M'), 'K7PQ2M');
    });

    test('link tanpa https ditambahkan', () {
      expect(normalizeUrl('drive.google.com/x'), 'https://drive.google.com/x');
      expect(normalizeUrl('http://a.b'), 'http://a.b');
      expect(normalizeUrl('  '), '');
    });

    test('token undangan bebas spasi dan baris baru', () {
      expect(normalizeToken(' ab12\ncd34 '), 'ab12cd34');
    });
  });
}

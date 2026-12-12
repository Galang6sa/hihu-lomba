import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/stages.dart';

void main() {
  final now = DateTime(2026, 9, 10, 10);
  Map<String, dynamic> st(String id, int pos, {String? start, String? due, String? outcome}) =>
      {'id': id, 'title': id, 'position': pos, 'starts_at': start, 'due_at': due, 'outcome': outcome};

  group('pickCurrentStage', () {
    test('periode yang mencakup hari ini menang', () {
      final c = pickCurrentStage([
        st('daftar', 0, start: '2026-09-01T00:00:00Z', due: '2026-09-05T16:59:00Z'),
        st('karya', 1, start: '2026-09-07T00:00:00Z', due: '2026-09-14T16:59:00Z'),
        st('final', 2, due: '2026-10-01T16:59:00Z'),
      ], now: now);
      expect(c.id, 'karya');
      expect(c.waiting, isFalse);
    });

    test('tanpa periode berjalan: tahap terdekat yang belum lewat', () {
      final c = pickCurrentStage([
        st('daftar', 0, due: '2026-09-05T16:59:00Z'),
        st('final', 2, due: '2026-10-01T16:59:00Z'),
        st('semifinal', 1, due: '2026-09-20T16:59:00Z'),
      ], now: now);
      expect(c.id, 'semifinal');
    });

    test('semua lewat tanpa hasil: menunggu hasil tahap terakhir', () {
      final c = pickCurrentStage([
        st('daftar', 0, due: '2026-09-01T16:59:00Z', outcome: 'lolos'),
        st('karya', 1, due: '2026-09-05T16:59:00Z'),
      ], now: now);
      expect(c.id, 'karya');
      expect(c.waiting, isTrue);
      expect(stageState(c.stage!, now: now), StageState.menungguHasil);
    });

    test('pilihan manual dipakai selama tahapnya ada', () {
      final stages = [
        st('daftar', 0, due: '2026-09-20T16:59:00Z'),
        st('final', 1, due: '2026-10-01T16:59:00Z'),
      ];
      expect(pickCurrentStage(stages, manualId: 'final', now: now).id, 'final');
      expect(pickCurrentStage(stages, manualId: 'final', now: now).manual, isTrue);
      expect(pickCurrentStage(stages, manualId: 'hilang', now: now).id, 'daftar');
    });

    test('tahap tanpa tanggal dipakai kalau tidak ada yang bertanggal', () {
      final c = pickCurrentStage([st('a', 0, outcome: 'lolos'), st('b', 1), st('c', 2)], now: now);
      expect(c.id, 'b');
    });

    test('semua tahap sudah ada hasilnya: tidak ada tahap aktif', () {
      expect(pickCurrentStage([st('a', 0, outcome: 'lolos')], now: now).stage, isNull);
    });
  });

  test('saring To-do per tahap tetap menampilkan tugas umum', () {
    expect(taskInStage({'stage_id': 'a'}, 'a'), isTrue);
    expect(taskInStage({'stage_id': null}, 'a'), isTrue);
    expect(taskInStage({'stage_id': 'b'}, 'a'), isFalse);
    expect(taskInStage({'stage_id': 'b'}, null), isTrue);
  });
}

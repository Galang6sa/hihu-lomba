import 'package:flutter_test/flutter_test.dart';
import 'package:hihu_lomba/domain/labels.dart';
import 'package:hihu_lomba/domain/progress.dart';

void main() {
  final now = DateTime(2026, 12, 11, 10);

  group('computeProgress', () {
    test('tahap aktif = tahap pertama yang belum punya hasil', () {
      final p = computeProgress(
        now: now,
        stages: [
          {'id': 's1', 'title': 'Pendaftaran', 'position': 0, 'outcome': 'lolos', 'due_at': null},
          {'id': 's2', 'title': 'Abstrak', 'position': 1, 'outcome': null, 'due_at': '2026-12-15T16:59:00.000Z'},
          {'id': 's3', 'title': 'Final', 'position': 2, 'outcome': null, 'due_at': null},
        ],
        tasks: [
          {'stage_id': 's2', 'done_at': '2026-12-10T00:00:00Z'},
          {'stage_id': 's2', 'done_at': null},
          {'stage_id': 's3', 'done_at': null},
        ],
      );
      expect(p.stageTitle, 'Abstrak');
      expect(p.doneInStage, 1);
      expect(p.totalInStage, 2);
    });

    test('tanpa tahap: pecahan dari semua tugas, tugas terhapus diabaikan', () {
      final p = computeProgress(
        now: now,
        stages: const [],
        tasks: [
          {'done_at': '2026-12-10T00:00:00Z'},
          {'done_at': null},
          {'done_at': null, 'deleted_at': '2026-12-09T00:00:00Z'},
        ],
      );
      expect(p.stageTitle, isNull);
      expect(p.doneInStage, 1);
      expect(p.totalInStage, 2);
    });

    test('tanda bahaya: tugas lewat tenggat dan persyaratan tanpa lampiran', () {
      final p = computeProgress(
        now: now,
        stages: const [],
        tasks: [
          {'done_at': null, 'due_at': '2026-12-01T00:00:00Z'},
          {'done_at': '2026-12-02T00:00:00Z', 'due_at': '2026-12-01T00:00:00Z'},
          {'done_at': null, 'requires_attachment': 1},
          {'done_at': '2026-12-02T00:00:00Z', 'requires_attachment': 1},
        ],
      );
      expect(p.overdueCount, 1);
      expect(p.missingRequirements, 1);
      expect(p.hasWarnings, isTrue);
    });
  });

  group('relativeDays', () {
    test('menyebut hari dalam bahasa sehari-hari', () {
      expect(relativeDays(DateTime(2026, 12, 11, 23), now: now), 'hari ini');
      expect(relativeDays(DateTime(2026, 12, 12), now: now), 'besok');
      expect(relativeDays(DateTime(2026, 12, 14), now: now), '3 hari lagi');
      expect(relativeDays(DateTime(2026, 12, 9), now: now), 'lewat 2 hari');
    });
  });
}

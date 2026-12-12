/// Aturan tahapan lomba (tanpa Flutter, mudah dites).
///
/// Tahap aktif dipilih otomatis dari tanggal hari ini, kecuali tim memilihnya
/// manual (`cards.current_stage_id`):
///   1. tahap yang periodenya mencakup hari ini;
///   2. kalau tidak ada, tahap terdekat yang deadline-nya belum lewat;
///   3. kalau tidak ada, tahap pertama yang belum bertanggal;
///   4. kalau semua sudah lewat, tahap terakhir yang masih menunggu hasil.
/// Tahap yang deadline-nya lewat tapi belum ada hasilnya berstatus
/// "Menunggu hasil", bukan dianggap selesai.
library;

import 'labels.dart';

enum StageState { selesai, berjalan, akanDatang, menungguHasil, tanpaTanggal }

const stageStateLabels = {
  StageState.selesai: 'Selesai',
  StageState.berjalan: 'Berjalan',
  StageState.akanDatang: 'Akan datang',
  StageState.menungguHasil: 'Menunggu hasil',
  StageState.tanpaTanggal: 'Belum bertanggal',
};

class CurrentStage {
  const CurrentStage({this.stage, this.manual = false, this.waiting = false});

  /// Null jika lomba belum punya tahap atau semua tahap sudah ada hasilnya.
  final Map<String, dynamic>? stage;

  /// Dipilih manual oleh tim.
  final bool manual;

  /// Deadline tahap ini sudah lewat dan hasilnya belum diumumkan.
  final bool waiting;

  String? get id => stage?['id'] as String?;
  String? get title => stage?['title'] as String?;
}

DateTime _day(DateTime t) {
  final l = t.toLocal();
  return DateTime(l.year, l.month, l.day);
}

/// Urutan tampil: posisi, lalu deadline (yang kosong di belakang).
List<Map<String, dynamic>> orderStages(Iterable<Map<String, dynamic>> stages) {
  return [...stages]..sort((a, b) {
      final byPosition = ((a['position'] as int?) ?? 0).compareTo((b['position'] as int?) ?? 0);
      if (byPosition != 0) return byPosition;
      final ad = parseTime(a['due_at']);
      final bd = parseTime(b['due_at']);
      if (ad == null && bd == null) return 0;
      if (ad == null) return 1;
      if (bd == null) return -1;
      return ad.compareTo(bd);
    });
}

StageState stageState(Map<String, dynamic> stage, {DateTime? now}) {
  if (stage['outcome'] != null) return StageState.selesai;
  final today = _day(now ?? DateTime.now());
  final start = parseTime(stage['starts_at']);
  final due = parseTime(stage['due_at']);
  if (start == null && due == null) return StageState.tanpaTanggal;
  if (due != null && _day(due).isBefore(today)) return StageState.menungguHasil;
  if (start != null && !_day(start).isAfter(today)) return StageState.berjalan;
  return StageState.akanDatang;
}

CurrentStage pickCurrentStage(Iterable<Map<String, dynamic>> stages, {String? manualId, DateTime? now}) {
  final current = now ?? DateTime.now();
  final ordered = orderStages(stages);
  if (manualId != null) {
    for (final s in ordered) {
      if (s['id'] == manualId) {
        return CurrentStage(stage: s, manual: true, waiting: stageState(s, now: current) == StageState.menungguHasil);
      }
    }
  }
  final open = ordered.where((s) => s['outcome'] == null).toList();
  for (final s in open) {
    if (stageState(s, now: current) == StageState.berjalan) return CurrentStage(stage: s);
  }
  Map<String, dynamic>? next;
  DateTime? nextDue;
  for (final s in open) {
    if (stageState(s, now: current) != StageState.akanDatang) continue;
    final due = parseTime(s['due_at']) ?? parseTime(s['starts_at']);
    if (due == null) continue;
    if (nextDue == null || due.isBefore(nextDue)) {
      next = s;
      nextDue = due;
    }
  }
  if (next != null) return CurrentStage(stage: next);
  for (final s in open) {
    if (stageState(s, now: current) == StageState.tanpaTanggal) return CurrentStage(stage: s);
  }
  final waiting = open.where((s) => stageState(s, now: current) == StageState.menungguHasil).toList();
  if (waiting.isNotEmpty) return CurrentStage(stage: waiting.last, waiting: true);
  return const CurrentStage();
}

/// Tugas yang tampil saat To-do disaring ke satu tahap: tugas tahap itu
/// ditambah tugas tanpa tahap (pekerjaan umum tetap terlihat).
bool taskInStage(Map<String, dynamic> task, String? stageId) {
  if (stageId == null) return true;
  final s = task['stage_id'];
  return s == null || s == stageId;
}

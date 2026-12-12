import 'labels.dart';
import 'stages.dart';

/// Progres card ditampilkan sebagai tiga sinyal, bukan satu angka persen:
///   1. posisi: tahap sekarang dan sisa hari ke deadline-nya
///   2. pecahan: tugas selesai / total tugas tahap itu
///   3. tanda bahaya: tugas lewat tenggat dan persyaratan tanpa lampiran
/// Dihitung dari data lokal, jadi tetap jalan saat offline.
class CardProgress {
  const CardProgress({
    required this.stageId,
    required this.stageTitle,
    required this.stageDue,
    required this.doneInStage,
    required this.totalInStage,
    required this.overdueCount,
    required this.missingRequirements,
    this.manualStage = false,
    this.waitingResult = false,
  });

  /// Null jika card belum punya tahap atau semua tahap sudah ada hasilnya.
  final String? stageId;
  final String? stageTitle;
  final DateTime? stageDue;
  final int doneInStage;
  final int totalInStage;
  final int overdueCount;
  final int missingRequirements;

  /// Tahap aktif dipilih manual oleh tim.
  final bool manualStage;

  /// Deadline tahap aktif sudah lewat dan hasilnya belum diumumkan.
  final bool waitingResult;

  bool get hasWarnings => overdueCount > 0 || missingRequirements > 0;
}

CardProgress computeProgress({
  required List<Map<String, dynamic>> stages,
  required List<Map<String, dynamic>> tasks,
  String? currentStageId,
  DateTime? now,
}) {
  final current = now ?? DateTime.now();
  final liveTasks = tasks.where((t) => t['deleted_at'] == null).toList();

  final picked = pickCurrentStage(stages, manualId: currentStageId, now: current);
  final stage = picked.stage;

  // Tanpa tahap aktif, pecahan dihitung dari semua tugas card.
  final stageTasks = stage == null
      ? liveTasks
      : liveTasks.where((t) => t['stage_id'] == stage['id']).toList();

  bool isDone(Map<String, dynamic> t) => t['done_at'] != null;

  final overdue = liveTasks.where((t) {
    if (isDone(t)) return false;
    final due = parseTime(t['due_at']);
    return due != null && due.isBefore(current);
  }).length;

  final missing = liveTasks
      .where((t) => !isDone(t) && (t['requires_attachment'] as int? ?? 0) == 1)
      .length;

  return CardProgress(
    stageId: stage?['id'] as String?,
    stageTitle: stage?['title'] as String?,
    stageDue: stage == null ? null : parseTime(stage['due_at']),
    doneInStage: stageTasks.where(isDone).length,
    totalInStage: stageTasks.length,
    overdueCount: overdue,
    missingRequirements: missing,
    manualStage: picked.manual,
    waitingResult: picked.waiting,
  );
}

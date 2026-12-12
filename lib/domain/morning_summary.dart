/// Ringkasan pagi (notifikasi lokal): dihitung dari tugasku dan tahap lomba.
library;

/// Judul dan isi ringkasan pagi untuk [day], atau null jika hari itu tidak
/// ada yang perlu diingat (tidak ada tenggat, tugas lewat, atau tahap dekat).
(String, String)? morningSummary({
  required DateTime day,
  required List<(String, DateTime?)> tasks,
  required List<(String, DateTime?)> stages,
}) {
  final start = DateTime(day.year, day.month, day.day);
  final end = start.add(const Duration(days: 1));
  final today = [for (final t in tasks) if (t.$2 != null && !t.$2!.isBefore(start) && t.$2!.isBefore(end)) t.$1];
  final overdue = tasks.where((t) => t.$2 != null && t.$2!.isBefore(start)).length;
  final near = <String>[];
  for (final s in stages) {
    final due = s.$2;
    if (due == null || due.isBefore(start)) continue;
    final gap = DateTime(due.year, due.month, due.day).difference(start).inDays;
    if (gap <= 2) near.add(gap == 0 ? '${s.$1} hari ini' : '${s.$1} $gap hari lagi');
  }
  if (today.isEmpty && overdue == 0 && near.isEmpty) return null;
  final title = today.isEmpty
      ? (overdue > 0 ? '$overdue tugas lewat tenggat' : 'Tahap lomba sudah dekat')
      : '${today.length} tugas bertenggat hari ini';
  final parts = [
    if (today.isNotEmpty) today.take(3).join(', ') + (today.length > 3 ? ', +${today.length - 3} lagi' : ''),
    if (overdue > 0 && today.isNotEmpty) '$overdue lewat tenggat',
    if (near.isNotEmpty) 'Tahap: ${near.take(2).join('; ')}',
  ];
  return (title, '${parts.join('. ')}.');
}

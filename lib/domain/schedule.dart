/// Aturan tanggal kecil yang dipakai beberapa layar (tanpa Flutter, mudah dites).
library;

DateTime _dayOf(DateTime t) => DateTime(t.year, t.month, t.day);

/// "Tunda" tugas lewat geser kiri: tenggat yang sudah lewat, hari ini, atau
/// kosong pindah ke besok (jam lama dipertahankan, kosong = 23:59); tenggat
/// di masa depan mundur satu hari.
DateTime postponeDue(DateTime? due, {DateTime? now}) {
  final today = _dayOf(now ?? DateTime.now());
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  if (due == null) return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 23, 59);
  if (!_dayOf(due).isAfter(today)) {
    return DateTime(tomorrow.year, tomorrow.month, tomorrow.day, due.hour, due.minute);
  }
  return DateTime(due.year, due.month, due.day + 1, due.hour, due.minute);
}

/// Label geser kiri: "Besok" atau "+1 hari".
String postponeLabel(DateTime? due, {DateTime? now}) {
  final today = _dayOf(now ?? DateTime.now());
  return due == null || !_dayOf(due).isAfter(today) ? 'Besok' : '+1 hari';
}

/// Deadline efektif persyaratan: tenggat tugasnya, deadline tahapnya, atau
/// tahap terdekat lomba yang belum lewat.
DateTime? effectiveDeadline({DateTime? taskDue, DateTime? stageDue, Iterable<DateTime> cardStageDues = const [], DateTime? now}) {
  if (taskDue != null) return taskDue;
  if (stageDue != null) return stageDue;
  final from = now ?? DateTime.now();
  DateTime? best;
  for (final d in cardStageDues) {
    if (d.isBefore(from)) continue;
    if (best == null || d.isBefore(best)) best = d;
  }
  return best;
}

/// Sisa hari kalender dari [now] ke [t] (negatif = lewat).
int daysUntil(DateTime t, {DateTime? now}) => _dayOf(t).difference(_dayOf(now ?? DateTime.now())).inDays;

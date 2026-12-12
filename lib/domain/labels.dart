/// Teks yang tampil di layar untuk nilai-nilai di database.
const cardStatusLabels = <String, String>{
  'diincar': 'Diincar',
  'persiapan': 'Persiapan daftar',
  'berjalan': 'Berjalan',
  'selesai': 'Selesai',
};

const cardResultLabels = <String, String>{
  'juara': 'Juara',
  'finalis': 'Finalis',
  'tidak_lolos': 'Tidak lolos',
  'batal': 'Batal ikut',
};

const noteKindLabels = <String, String>{
  'catatan': 'Catatan',
  'keputusan': 'Keputusan',
  'masukan': 'Masukan pembimbing',
  'komentar': 'Komentar',
};

const stageOutcomeLabels = <String, String>{
  'lolos': 'Lolos',
  'gugur': 'Gugur',
};

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

DateTime? parseTime(Object? value) =>
    value is String ? DateTime.tryParse(value)?.toLocal() : null;

/// "12 Des 2026" atau "12 Des 2026, 19.00" jika withTime.
String formatDate(DateTime? t, {bool withTime = false}) {
  if (t == null) return '-';
  final date = '${t.day} ${_months[t.month - 1]} ${t.year}';
  if (!withTime) return date;
  final hh = t.hour.toString().padLeft(2, '0');
  final mm = t.minute.toString().padLeft(2, '0');
  return '$date, $hh.$mm';
}

/// "hari ini", "besok", "3 hari lagi", "lewat 2 hari".
String relativeDays(DateTime due, {DateTime? now}) {
  final today = _dateOnly(now ?? DateTime.now());
  final days = _dateOnly(due).difference(today).inDays;
  if (days == 0) return 'hari ini';
  if (days == 1) return 'besok';
  if (days > 1) return '$days hari lagi';
  return 'lewat ${-days} hari';
}

DateTime _dateOnly(DateTime t) => DateTime(t.year, t.month, t.day);

/// "7–14 Sep 2026", "28 Sep – 3 Okt 2026", atau "12 Des 2025 – 4 Jan 2026".
/// Tanpa [start] (atau di hari yang sama) sama dengan [formatDate].
String formatPeriod(DateTime? start, DateTime? due) {
  if (due == null) return formatDate(start);
  if (start == null || _dateOnly(start) == _dateOnly(due)) return formatDate(due);
  if (start.year != due.year) return '${formatDate(start)} – ${formatDate(due)}';
  if (start.month != due.month) return '${start.day} ${_months[start.month - 1]} – ${formatDate(due)}';
  return '${start.day}–${formatDate(due)}';
}

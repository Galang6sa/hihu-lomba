import 'package:flutter/material.dart';

import '../domain/labels.dart';
import 'mascot.dart';
import 'theme.dart';

/// Pemetaan data -> ikon & nada warna. Satu tempat supaya arti warna konsisten
/// di semua layar (Law of Similarity) dan mudah diubah.

class Visual {
  const Visual(this.icon, this.tone);

  final IconData icon;
  final Tone tone;
}

Visual kindVisual(String? kind) => switch (kind) {
      'karya_tulis' => const Visual(Icons.history_edu_rounded, Tone.lavender),
      'hackathon' => const Visual(Icons.terminal_rounded, Tone.blue),
      'bisnis' => const Visual(Icons.rocket_launch_rounded, Tone.lime),
      _ => const Visual(Icons.emoji_events_rounded, Tone.coral),
    };

Visual statusVisual(String? status) => switch (status) {
      'persiapan' => const Visual(Icons.edit_calendar_rounded, Tone.lavender),
      'berjalan' => const Visual(Icons.bolt_rounded, Tone.blue),
      'selesai' => const Visual(Icons.done_all_rounded, Tone.lime),
      _ => const Visual(Icons.bookmark_rounded, Tone.neutral),
    };

Visual resultVisual(String? result) => switch (result) {
      'juara' => const Visual(Icons.emoji_events_rounded, Tone.lime),
      'finalis' => const Visual(Icons.workspace_premium_rounded, Tone.blue),
      'tidak_lolos' => const Visual(Icons.school_rounded, Tone.lavender),
      _ => const Visual(Icons.do_not_disturb_on_rounded, Tone.neutral),
    };

String resultText(String? result, Object? rank) {
  final label = cardResultLabels[result] ?? 'Selesai';
  if (result == 'juara') {
    // Kolom result_rank bertipe INTEGER; nilai lama atau dari sumber lain bisa saja teks.
    if (rank is num) return 'Juara ${rank.toInt()}';
    if (rank is String && rank.trim().isNotEmpty) return 'Juara ${rank.trim()}';
  }
  return label;
}

const _categoryTones = [Tone.lavender, Tone.blue, Tone.lime, Tone.coral];

/// Ikon kategori to-do dari namanya (template memakai nama yang tetap).
Visual categoryVisual(String name, int index) {
  final n = name.toLowerCase();
  final tone = _categoryTones[index % _categoryTones.length];
  final IconData icon;
  if (n.contains('administrasi')) {
    icon = Icons.badge_rounded;
  } else if (n.contains('riset')) {
    icon = Icons.query_stats_rounded;
  } else if (n.contains('penulisan')) {
    icon = Icons.edit_note_rounded;
  } else if (n.contains('presentasi')) {
    icon = Icons.slideshow_rounded;
  } else if (n.contains('produk') || n.contains('dev')) {
    icon = Icons.code_rounded;
  } else if (n.contains('desain')) {
    icon = Icons.palette_rounded;
  } else if (n.contains('pitch')) {
    icon = Icons.campaign_rounded;
  } else if (n.contains('model')) {
    icon = Icons.account_tree_rounded;
  } else if (n.contains('persiapan')) {
    icon = Icons.checklist_rounded;
  } else if (n.contains('pelaksanaan')) {
    icon = Icons.flag_rounded;
  } else {
    icon = Icons.category_rounded;
  }
  return Visual(icon, tone);
}

Visual noteVisual(String? kind) => switch (kind) {
      'keputusan' => const Visual(Icons.gavel_rounded, Tone.lime),
      'masukan' => const Visual(Icons.school_rounded, Tone.lavender),
      'komentar' => const Visual(Icons.chat_bubble_rounded, Tone.blue),
      _ => const Visual(Icons.sticky_note_2_rounded, Tone.neutral),
    };

/// Nada tenggat: lewat/hari ini = coral, 3 hari = biru, selebihnya netral.
Tone dueTone(DateTime? due, {bool done = false}) {
  if (due == null || done) return Tone.neutral;
  final today = DateUtils.dateOnly(DateTime.now());
  final days = DateUtils.dateOnly(due).difference(today).inDays;
  if (days <= 0) return Tone.coral;
  if (days <= 3) return Tone.blue;
  return Tone.neutral;
}

/// Pose maskot untuk keadaan sebuah card/tahap.
Pose poseFor({required int overdue, required DateTime? due, required int done, required int total, bool hasStage = true}) {
  if (overdue > 0) return Pose.panik;
  if (due != null) {
    final days = DateUtils.dateOnly(due).difference(DateUtils.dateOnly(DateTime.now())).inDays;
    if (days <= 2) return Pose.panik;
  }
  if (total > 0 && done == total) return Pose.senang;
  if (!hasStage) return Pose.mikir;
  return Pose.normal;
}

const _days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _monthsLong = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// "Jumat, 11 Desember".
String longDate(DateTime t) => '${_days[t.weekday - 1]}, ${t.day} ${_monthsLong[t.month - 1]}';

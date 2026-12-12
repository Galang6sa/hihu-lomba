import 'package:flutter/foundation.dart';

/// Peristiwa dari luar layar (notifikasi diketuk, link undangan dibuka) yang
/// ditangani oleh HomeShell begitu pengguna sudah masuk.

/// Tujuan yang perlu dibuka (dari notifikasi pengingat atau push), dalam
/// bentuk teks: "idLomba", "idLomba|tugas:idTugas", atau "idLomba|catatan:idCatatan".
final pendingOpenCard = ValueNotifier<String?>(null);

/// Tujuan notifikasi yang sudah diurai.
class OpenTarget {
  const OpenTarget(this.cardId, {this.taskId, this.noteId});

  final String cardId;
  final String? taskId;
  final String? noteId;

  String encode() => [cardId, if (taskId != null) 'tugas:$taskId', if (noteId != null) 'catatan:$noteId'].join('|');

  static OpenTarget? decode(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split('|');
    String? task, note;
    for (final p in parts.skip(1)) {
      if (p.startsWith('tugas:')) task = p.substring(6);
      if (p.startsWith('catatan:')) note = p.substring(8);
    }
    return parts.first.isEmpty ? null : OpenTarget(parts.first, taskId: task, noteId: note);
  }
}

/// Kode tim atau token undangan dari link `hihulomba://gabung?k=...`.
final pendingJoinCode = ValueNotifier<String?>(null);

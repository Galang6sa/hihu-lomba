import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

/// Pesan error yang bisa dibaca manusia. Pesan RPC buatan kita sudah
/// berbahasa Indonesia; pesan bawaan Postgres, Storage, atau jaringan yang
/// berbahasa Inggris dan teknis diterjemahkan ke kalimat biasa.
String friendlyError(Object error) {
  // Kesalahan program (salah tipe, salah indeks, dll.) bukan salah pengguna;
  // pesannya teknis dan berbahasa Inggris, jadi tidak ditampilkan mentah.
  if (isProgramError(error)) return programErrorMessage;
  if (error is PostgrestException) return _postgres(error);
  if (error is AuthException) {
    final m = error.message.toLowerCase();
    if (m.contains('expired') || m.contains('jwt')) return 'Sesi masuk habis. Tutup lalu buka lagi app-nya.';
    return 'Gagal masuk: ${error.message}';
  }
  if (error is FunctionException) {
    final details = error.details;
    if (details is Map && details['error'] != null) return details['error'].toString();
    return 'Server sedang menolak permintaan. Coba lagi beberapa saat lagi.';
  }
  if (error is StorageException) {
    final code = error.statusCode ?? '';
    if (code == '413' || error.message.toLowerCase().contains('size')) return 'Berkas terlalu besar (maksimal 20 MB).';
    if (code == '403' || code == '401') return 'Kamu tidak punya izin mengubah berkas di lomba ini.';
    if (code == '404') return 'Berkas tidak ditemukan di server. Mungkin sudah dihapus.';
    return 'Berkas gagal diproses. Coba lagi saat koneksi stabil.';
  }
  if (error is SocketException || error is TimeoutException || error is HttpException) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  final text = error.toString();
  if (text.contains('SocketException') || text.contains('ClientException') || text.contains('Failed host lookup')) {
    return 'Tidak ada koneksi. Aksi ini butuh internet.';
  }
  final clean = text.replaceFirst('Exception: ', '').replaceFirst('Bad state: ', '').trim();
  // Pesan teknis (nama kelas, kode, jejak) tidak ditampilkan mentah.
  if (RegExp(r'[A-Z][a-zA-Z]+(Exception|Error)\b|\bcode\b|\bnull\b|at line|\{|=>|is not a subtype|type \x27').hasMatch(clean)) {
    return 'Terjadi kesalahan. Coba lagi, dan kalau terus terjadi laporkan lewat Profil & pengaturan.';
  }
  return clean;
}

String _postgres(PostgrestException e) {
  final m = e.message;
  final lower = m.toLowerCase();
  if (e.code == '42501' || lower.contains('row-level security') || lower.contains('permission denied')) {
    return 'Kamu tidak punya izin untuk mengubah data ini.';
  }
  if (lower.contains('violates check constraint')) return 'Isian terlalu panjang atau tidak valid.';
  if (lower.contains('duplicate key')) return 'Data ini sudah ada.';
  if (lower.contains('violates foreign key')) return 'Data yang dirujuk sudah tidak ada. Tarik ke bawah untuk memuat ulang.';
  if (lower.contains('jwt')) return 'Sesi masuk habis. Tutup lalu buka lagi app-nya.';
  // Pesan dari fungsi database kita sudah berbahasa Indonesia.
  return m;
}

/// Pesan untuk kesalahan program. Detail teknisnya ikut di Laporkan masalah.
const programErrorMessage =
    'Ada bagian app yang salah membaca data. Laporkan lewat Profil & pengaturan > Laporkan masalah supaya cepat diperbaiki.';

/// Kesalahan dari kode app sendiri, bukan dari jaringan, server, atau isian
/// pengguna. StateError dan ArgumentError sengaja tidak masuk karena app memakai
/// keduanya untuk pesan berbahasa Indonesia (kecuali RangeError).
bool isProgramError(Object error) =>
    error is TypeError ||
    error is NoSuchMethodError ||
    error is RangeError ||
    error is ConcurrentModificationError ||
    error is UnimplementedError ||
    error is AssertionError;

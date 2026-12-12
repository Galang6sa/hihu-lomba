import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Menampilkan halaman PDF di dalam app memakai PdfRenderer bawaan Android
/// (tanpa paket tambahan). Setiap halaman dirender jadi PNG selebar [width].
const _channel = MethodChannel('hihu/pdf');

Future<int> pdfPageCount(String path) async {
  try {
    return await _channel.invokeMethod<int>('jumlah', {'path': path}) ?? 0;
  } on PlatformException catch (e) {
    throw StateError(e.message ?? 'PDF tidak bisa dibaca');
  } on MissingPluginException {
    throw StateError('Pratinjau PDF belum tersedia di versi app ini');
  }
}

Future<Uint8List?> pdfPage(String path, int index, {int width = 1200}) async {
  try {
    return await _channel.invokeMethod<Uint8List>('halaman', {'path': path, 'index': index, 'width': width});
  } on PlatformException catch (e) {
    throw StateError(e.message ?? 'Halaman PDF tidak bisa dibaca');
  }
}

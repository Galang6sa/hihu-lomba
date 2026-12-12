import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';

/// Foto langsung dari kamera HP lewat app kamera bawaan (tanpa paket
/// tambahan). Null jika dibatalkan atau tidak ada app kamera.
const _channel = MethodChannel('hihu/kamera');

Future<Uint8List?> takePhoto() async {
  try {
    final path = await _channel.invokeMethod<String>('ambil');
    if (path == null) return null;
    final file = File(path);
    if (!file.existsSync()) return null;
    final bytes = await file.readAsBytes();
    try {
      file.deleteSync();
    } catch (_) {}
    return bytes.isEmpty ? null : bytes;
  } on PlatformException catch (e) {
    throw StateError(e.message ?? 'Kamera tidak bisa dibuka');
  } on MissingPluginException {
    throw StateError('Kamera belum tersedia di versi app ini');
  }
}

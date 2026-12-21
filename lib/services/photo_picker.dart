import 'dart:io';

import 'package:file_selector/file_selector.dart' as fs;
import 'package:flutter/services.dart';

/// Memilih foto lewat kode native (tool/android/kotlin/Foto.kt).
///
/// [PhotoSource.galeri] membuka Photo Picker bawaan Android (Android 13+,
/// tanpa izin); [PhotoSource.appLain] membuka daftar app seperti Google
/// Photos, Galeri, atau Files.
const _channel = MethodChannel('hihu/foto');

enum PhotoSource { galeri, appLain }

class PickedPhoto {
  const PickedPhoto(this.name, this.bytes);

  final String name;
  final Uint8List bytes;
}

/// Daftar kosong berarti dibatalkan.
Future<List<PickedPhoto>> pickPhotos({PhotoSource source = PhotoSource.galeri, int max = 20}) async {
  try {
    final raw = await _channel.invokeListMethod<Object?>(
      source == PhotoSource.galeri ? 'galeri' : 'appLain',
      {'maks': max},
    );
    final out = <PickedPhoto>[];
    for (final item in raw ?? const <Object?>[]) {
      if (item is! Map) continue;
      final path = item['path'];
      if (path is! String) continue;
      final file = File(path);
      if (!file.existsSync()) continue;
      final bytes = await file.readAsBytes();
      try {
        file.deleteSync();
      } catch (_) {}
      if (bytes.isEmpty) continue;
      final name = item['nama'];
      out.add(PickedPhoto(name is String && name.isNotEmpty ? name : 'foto.jpg', bytes));
    }
    return out;
  } on PlatformException catch (e) {
    throw StateError(e.message ?? 'Foto tidak bisa dipilih');
  } on MissingPluginException {
    // Versi app tanpa kode native ini: pakai pemilih file biasa.
    final files = await fs.openFiles(acceptedTypeGroups: const [
      fs.XTypeGroup(label: 'Foto', extensions: ['jpg', 'jpeg', 'png', 'webp', 'heic'], mimeTypes: ['image/*']),
    ]);
    return [for (final f in files) PickedPhoto(f.name, await f.readAsBytes())];
  }
}

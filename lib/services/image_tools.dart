import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:image/image.dart' as img;

/// Foto dikecilkan sebelum diunggah supaya kuota Storage gratis (1 GB) awet:
/// sisi terpanjang [maxSide] px, JPEG kualitas [quality]. Hasilnya biasanya
/// 200–400 KB dari foto HP 3–6 MB. Gagal membaca (mis. HEIC di HP lama) = null.
Future<Uint8List?> compressPhoto(Uint8List bytes, {int maxSide = 1600, int quality = 80}) async {
  final raw = await _decode(bytes, maxSide);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  return Isolate.run(() {
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    return img.encodeJpg(image, quality: quality);
  });
}

/// Logo kecil (maks. 192 px) dalam base64, disimpan langsung di database supaya
/// tampil offline. Gambar transparan disimpan PNG, selain itu JPEG.
Future<String?> makeLogo(Uint8List bytes) async {
  final raw = await _decode(bytes, 192);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  final encoded = await Isolate.run(() {
    var transparent = false;
    for (var i = 3; i < rgba.length; i += 4) {
      if (rgba[i] < 250) {
        transparent = true;
        break;
      }
    }
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    return transparent ? img.encodePng(image, level: 6) : img.encodeJpg(image, quality: 85);
  });
  final text = base64Encode(encoded);
  return text.length > 110000 ? null : text;
}

/// Foto profil: dipotong persegi di tengah, 256 px, JPEG, base64 (maks. ±60 KB).
Future<String?> makeAvatar(Uint8List bytes) async {
  final raw = await _decode(bytes, 512);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  final encoded = await Isolate.run(() {
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    final side = math.min(width, height);
    final square = img.copyCrop(image, x: (width - side) ~/ 2, y: (height - side) ~/ 2, width: side, height: side);
    final small = side > 256 ? img.copyResize(square, width: 256, height: 256, interpolation: img.Interpolation.average) : square;
    for (final q in const [82, 70, 58]) {
      final jpg = img.encodeJpg(small, quality: q);
      if (jpg.length < 60000) return jpg;
    }
    return img.encodeJpg(small, quality: 45);
  });
  final text = base64Encode(encoded);
  return text.length > 90000 ? null : text;
}

/// Thumbnail berkas gambar untuk tampilan kotak: sisi terpanjang 240 px,
/// JPEG, base64 (maks. ±18 KB). Disimpan di baris berkas supaya tampil offline.
Future<String?> makeThumb(Uint8List bytes) async {
  final raw = await _decode(bytes, 240);
  if (raw == null) return null;
  final (rgba, width, height) = raw;
  final encoded = await Isolate.run(() {
    final image = img.Image.fromBytes(width: width, height: height, bytes: rgba.buffer, numChannels: 4, order: img.ChannelOrder.rgba);
    for (final q in const [72, 60, 48]) {
      final jpg = img.encodeJpg(image, quality: q);
      if (jpg.length < 16000) return jpg;
    }
    return img.encodeJpg(image, quality: 40);
  });
  final text = base64Encode(encoded);
  return text.length > 23000 ? null : text;
}

Future<(Uint8List, int, int)?> _decode(Uint8List bytes, int maxSide) async {
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final codec = await ui.instantiateImageCodecWithSize(buffer, getTargetSize: (int w, int h) {
      final longest = math.max(w, h);
      if (longest <= maxSide) return ui.TargetImageSize(width: w, height: h);
      final scale = maxSide / longest;
      return ui.TargetImageSize(width: math.max(1, (w * scale).round()), height: math.max(1, (h * scale).round()));
    });
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final result = data == null ? null : (data.buffer.asUint8List(), image.width, image.height);
    image.dispose();
    codec.dispose();
    return result;
  } catch (_) {
    return null;
  }
}

/// Logo base64 menjadi bytes untuk Image.memory (null jika rusak).
Uint8List? logoBytes(String? base64) {
  if (base64 == null || base64.isEmpty) return null;
  try {
    return base64Decode(base64);
  } catch (_) {
    return null;
  }
}

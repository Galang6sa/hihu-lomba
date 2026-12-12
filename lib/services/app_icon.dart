import 'dart:io';

import 'package:flutter/services.dart';

/// Ikon app pilihan (Android). Kuncinya sama dengan tool/mascot.py.
const appIconKeys = ['semi', 'heksa', 'koko', 'trio'];

const appIconNames = {
  'semi': 'Semi',
  'heksa': 'Heksa',
  'koko': 'Koko',
  'trio': 'Trio',
};

const _channel = MethodChannel('hihu/icon');

bool get canChangeAppIcon => Platform.isAndroid;

/// Ikon yang sedang dipakai, atau null jika tidak bisa dibaca.
Future<String?> currentAppIcon() async {
  if (!canChangeAppIcon) return null;
  try {
    return await _channel.invokeMethod<String>('current');
  } on MissingPluginException {
    return null;
  } on PlatformException {
    return null;
  }
}

Future<void> setAppIcon(String key) => _channel.invokeMethod<void>('set', {'key': key});

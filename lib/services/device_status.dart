import 'package:flutter/services.dart';

/// Membaca setelan HP lewat kode native (channel "hihu/sistem" di MainActivity).
const _channel = MethodChannel('hihu/sistem');

/// true = app dikecualikan dari penghemat baterai, jadi pengingat tidak ditunda.
/// null = tidak bisa dibaca di HP ini.
Future<bool?> batteryUnrestricted() async {
  try {
    return await _channel.invokeMethod<bool>('baterai');
  } on PlatformException {
    return null;
  } on MissingPluginException {
    return null;
  }
}

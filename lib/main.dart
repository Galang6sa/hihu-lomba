import 'package:flutter/material.dart';

import 'app_config.dart';
import 'data/backend.dart';
import 'services/links.dart';
import 'services/reminders.dart';
import 'ui/app.dart';
import 'ui/sync_sheet.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Di versi rilis, bagian layar yang gagal digambar biasanya hanya jadi kotak
  // abu-abu. Tampilkan pesannya supaya bisa disalin dan dilaporkan.
  final presentError = FlutterError.onError;
  FlutterError.onError = (details) {
    lastUiError = details.exceptionAsString();
    presentError?.call(details);
  };
  ErrorWidget.builder = (details) => ReadableError(details.exceptionAsString());

  final missing = AppConfig.missingKeys();
  if (missing.isNotEmpty) {
    runApp(ConfigMissingApp(missing: missing));
    return;
  }

  await initBackend();
  // Sebelum login pun didengarkan: link undangan yang membuka app disimpan
  // dulu, lalu ditawarkan setelah pengguna masuk.
  startLinkListener();
  await initReminders();
  runApp(const HihuApp());
}

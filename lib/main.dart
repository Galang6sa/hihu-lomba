import 'package:flutter/material.dart';

import 'app_config.dart';
import 'data/backend.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final missing = AppConfig.missingKeys();
  if (missing.isNotEmpty) {
    runApp(ConfigMissingApp(missing: missing));
    return;
  }

  await initBackend();
  runApp(const HihuApp());
}

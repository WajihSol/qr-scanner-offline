import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/db/app_database.dart';
import 'core/repositories/scan_repository.dart';
import 'core/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final preferences = await SharedPreferences.getInstance();
  final appDatabase = AppDatabase();
  final scanRepository = ScanRepository(appDatabase);
  final settingsRepository = SettingsRepository(preferences);

  runApp(
    QrScannerApp(
      scanRepository: scanRepository,
      settingsRepository: settingsRepository,
    ),
  );
}

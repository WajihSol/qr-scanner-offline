import 'package:flutter/material.dart';

import 'core/repositories/scan_repository.dart';
import 'core/repositories/settings_repository.dart';
import 'features/history/history_page.dart';
import 'features/scanner/scanner_page.dart';
import 'features/settings/settings_page.dart';

class QrScannerApp extends StatelessWidget {
  const QrScannerApp({
    required this.scanRepository,
    required this.settingsRepository,
    super.key,
  });

  final ScanRepository scanRepository;
  final SettingsRepository settingsRepository;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline QR Scanner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1F6FEB)),
      ),
      home: HomeShell(
        scanRepository: scanRepository,
        settingsRepository: settingsRepository,
      ),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.scanRepository,
    required this.settingsRepository,
    super.key,
  });

  final ScanRepository scanRepository;
  final SettingsRepository settingsRepository;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ScannerPage(
        scanRepository: widget.scanRepository,
        settingsRepository: widget.settingsRepository,
      ),
      HistoryPage(scanRepository: widget.scanRepository),
      SettingsPage(
        scanRepository: widget.scanRepository,
        settingsRepository: widget.settingsRepository,
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (value) {
          setState(() => _selectedIndex = value);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.qr_code_scanner_outlined),
            selectedIcon: Icon(Icons.qr_code_scanner),
            label: 'Scanner',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

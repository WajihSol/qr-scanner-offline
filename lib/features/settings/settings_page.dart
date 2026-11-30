import 'package:flutter/material.dart';

import '../../core/repositories/scan_repository.dart';
import '../../core/repositories/settings_repository.dart';
import 'privacy_notice_page.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({
    required this.scanRepository,
    required this.settingsRepository,
    super.key,
  });

  final ScanRepository scanRepository;
  final SettingsRepository settingsRepository;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool _historyEnabled;
  late bool _vibrationEnabled;

  @override
  void initState() {
    super.initState();
    _historyEnabled = widget.settingsRepository.isHistoryEnabled;
    _vibrationEnabled = widget.settingsRepository.isVibrationEnabled;
  }

  Future<void> _confirmClearHistory() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Clear history?'),
          content: const Text('This removes all locally saved scan history.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Clear'),
            ),
          ],
        );
      },
    );

    if (shouldClear != true) {
      return;
    }

    await widget.scanRepository.clearHistory();
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('History cleared')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Save scan history'),
            subtitle: const Text('Store scans locally on this device only'),
            value: _historyEnabled,
            onChanged: (value) async {
              setState(() => _historyEnabled = value);
              await widget.settingsRepository.setHistoryEnabled(value);
            },
          ),
          SwitchListTile(
            title: const Text('Vibration on scan'),
            subtitle: const Text('Use device vibration when a QR code is read'),
            value: _vibrationEnabled,
            onChanged: (value) async {
              setState(() => _vibrationEnabled = value);
              await widget.settingsRepository.setVibrationEnabled(value);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Clear history'),
            subtitle: const Text('Deletes all locally stored scans'),
            trailing: const Icon(Icons.delete_outline),
            onTap: _confirmClearHistory,
          ),
          const Divider(),
          ListTile(
            title: const Text('Privacy notice'),
            subtitle: const Text('How your data is handled'),
            trailing: const Icon(Icons.privacy_tip_outlined),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrivacyNoticePage(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

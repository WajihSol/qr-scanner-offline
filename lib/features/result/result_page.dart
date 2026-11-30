import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/models/scan_type.dart';
import '../../core/repositories/scan_repository.dart';
import '../../core/repositories/settings_repository.dart';
import '../../core/services/action_service.dart';
import '../../core/services/qr_parser_service.dart';

class ResultPage extends StatefulWidget {
  const ResultPage({
    required this.content,
    this.scanRepository,
    this.settingsRepository,
    this.saveToHistoryOnOpen = false,
    super.key,
  });

  final String content;
  final ScanRepository? scanRepository;
  final SettingsRepository? settingsRepository;
  final bool saveToHistoryOnOpen;

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  final ActionService _actionService = ActionService();
  final QrParserService _parserService = QrParserService();
  late final ScanType _type;

  @override
  void initState() {
    super.initState();
    _type = _parserService.detectType(widget.content);
    unawaited(_saveIfEnabled());
  }

  Future<void> _saveIfEnabled() async {
    if (!widget.saveToHistoryOnOpen) {
      return;
    }

    final settings = widget.settingsRepository;
    final repository = widget.scanRepository;
    if (settings == null || repository == null) {
      return;
    }

    await repository.addScanIfEnabled(
      saveHistoryEnabled: settings.isHistoryEnabled,
      content: widget.content,
      type: _type,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Result')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Type: ${_type.label}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 12),
                    SelectableText(
                      widget.content,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => _actionService.copyText(context, widget.content),
              icon: const Icon(Icons.copy_outlined),
              label: const Text('Copy'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => _actionService.shareText(widget.content),
              icon: const Icon(Icons.share_outlined),
              label: const Text('Share'),
            ),
            const SizedBox(height: 8),
            if (_type == ScanType.url)
              OutlinedButton.icon(
                onPressed: () =>
                    _actionService.openUrl(context, widget.content),
                icon: const Icon(Icons.open_in_new_outlined),
                label: const Text('Open URL'),
              ),
          ],
        ),
      ),
    );
  }
}

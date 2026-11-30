import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../core/repositories/scan_repository.dart';
import '../../core/repositories/settings_repository.dart';
import '../result/result_page.dart';

class ScannerPage extends StatefulWidget {
  const ScannerPage({
    required this.scanRepository,
    required this.settingsRepository,
    super.key,
  });

  final ScanRepository scanRepository;
  final SettingsRepository settingsRepository;

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  late final MobileScannerController _scannerController;

  bool _isHandlingScan = false;

  @override
  void initState() {
    super.initState();
    _scannerController = MobileScannerController(
      detectionSpeed: DetectionSpeed.noDuplicates,
      formats: const [BarcodeFormat.qrCode],
      facing: CameraFacing.back,
    );
  }

  @override
  void dispose() {
    _scannerController.dispose();
    super.dispose();
  }

  Future<void> _onDetect(BarcodeCapture capture) async {
    if (_isHandlingScan) {
      return;
    }

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) {
      return;
    }

    final rawValue = barcodes.first.rawValue?.trim();
    if (rawValue == null || rawValue.isEmpty) {
      return;
    }

    _isHandlingScan = true;
    await _scannerController.stop();

    final shouldVibrate = widget.settingsRepository.isVibrationEnabled;

    if (shouldVibrate) {
      await HapticFeedback.mediumImpact();
    }

    if (!mounted) {
      _isHandlingScan = false;
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ResultPage(
          content: rawValue,
          scanRepository: widget.scanRepository,
          settingsRepository: widget.settingsRepository,
          saveToHistoryOnOpen: true,
        ),
      ),
    );

    await _scannerController.start();
    _isHandlingScan = false;
  }

  Future<void> _toggleTorch() async {
    await _scannerController.toggleTorch();
  }

  Future<void> _retryCamera() async {
    await _scannerController.start();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scanner'),
        actions: [
          ValueListenableBuilder<MobileScannerState>(
            valueListenable: _scannerController,
            builder: (context, state, _) {
              final torchState = state.torchState;
              final isUnavailable = torchState == TorchState.unavailable;
              final isOn = torchState == TorchState.on;

              return IconButton(
                onPressed: isUnavailable ? null : _toggleTorch,
                icon: Icon(
                  isOn ? Icons.flash_on_outlined : Icons.flash_off_outlined,
                ),
                tooltip: 'Flashlight',
              );
            },
          ),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _scannerController,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
              final bool permissionDenied =
                  error.errorCode == MobileScannerErrorCode.permissionDenied;

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        permissionDenied
                            ? Icons.no_photography_outlined
                            : Icons.error_outline,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        permissionDenied
                            ? 'Camera permission was denied.\nAllow camera access to scan QR codes.'
                            : 'Unable to start camera preview.\nPlease try again.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: _retryCamera,
                        child: const Text('Retry Camera'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          IgnorePointer(
            child: Center(
              child: Container(
                width: 240,
                height: 240,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 3),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

import '../models/scan_type.dart';

class QrParserService {
  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );
  static final RegExp _phonePattern = RegExp(r'^\+?[0-9 ()-]{5,}$');

  ScanType detectType(String rawValue) {
    final value = rawValue.trim();
    final lower = value.toLowerCase();

    if (lower.startsWith('wifi:')) {
      return ScanType.wifi;
    }

    if (lower.startsWith('mailto:')) {
      return ScanType.email;
    }

    if (lower.startsWith('tel:')) {
      return ScanType.phone;
    }

    final uri = Uri.tryParse(value);
    if (uri != null &&
        uri.hasScheme &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty) {
      return ScanType.url;
    }

    if (_emailPattern.hasMatch(value)) {
      return ScanType.email;
    }

    if (_phonePattern.hasMatch(value)) {
      return ScanType.phone;
    }

    return ScanType.text;
  }
}

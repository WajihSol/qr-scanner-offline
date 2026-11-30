enum ScanType {
  text,
  url,
  email,
  phone,
  wifi,
}

extension ScanTypeX on ScanType {
  String get label {
    switch (this) {
      case ScanType.text:
        return 'Text';
      case ScanType.url:
        return 'URL';
      case ScanType.email:
        return 'Email';
      case ScanType.phone:
        return 'Phone';
      case ScanType.wifi:
        return 'Wi-Fi';
    }
  }

  String get dbValue => name;

  static ScanType fromDb(String value) {
    return ScanType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => ScanType.text,
    );
  }
}

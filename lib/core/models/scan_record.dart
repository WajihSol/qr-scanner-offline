import 'scan_type.dart';

class ScanRecord {
  const ScanRecord({
    this.id,
    required this.content,
    required this.type,
    required this.scannedAt,
  });

  final int? id;
  final String content;
  final ScanType type;
  final DateTime scannedAt;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'content': content,
      'type': type.dbValue,
      'scannedAt': scannedAt.millisecondsSinceEpoch,
    };
  }

  factory ScanRecord.fromMap(Map<String, Object?> map) {
    return ScanRecord(
      id: map['id'] as int?,
      content: map['content'] as String? ?? '',
      type: ScanTypeX.fromDb(map['type'] as String? ?? ScanType.text.dbValue),
      scannedAt: DateTime.fromMillisecondsSinceEpoch(
        map['scannedAt'] as int? ?? 0,
      ),
    );
  }
}

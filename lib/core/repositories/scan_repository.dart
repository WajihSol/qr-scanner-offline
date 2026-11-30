import '../db/app_database.dart';
import '../models/scan_record.dart';
import '../models/scan_type.dart';

class ScanRepository {
  const ScanRepository(this._appDatabase);

  static const String _tableName = 'scans';
  final AppDatabase _appDatabase;

  Future<void> addScan({
    required String content,
    required ScanType type,
  }) async {
    final db = await _appDatabase.database;
    final record = ScanRecord(
      content: content,
      type: type,
      scannedAt: DateTime.now(),
    );
    await db.insert(_tableName, record.toMap());
  }

  Future<void> addScanIfEnabled({
    required bool saveHistoryEnabled,
    required String content,
    required ScanType type,
  }) async {
    if (!saveHistoryEnabled) {
      return;
    }
    await addScan(content: content, type: type);
  }

  Future<List<ScanRecord>> getHistory() async {
    final db = await _appDatabase.database;
    final rows = await db.query(
      _tableName,
      orderBy: 'scannedAt DESC',
    );

    return rows.map(ScanRecord.fromMap).toList();
  }

  Future<void> deleteScanById(int id) async {
    final db = await _appDatabase.database;
    await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> clearHistory() async {
    final db = await _appDatabase.database;
    await db.delete(_tableName);
  }
}

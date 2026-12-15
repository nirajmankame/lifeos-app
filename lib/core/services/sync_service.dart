import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../database/app_database.dart';
import '../database/db_tables.dart';

class SyncStatusSnapshot {
  const SyncStatusSnapshot({
    required this.isOnline,
    required this.pendingCount,
    required this.lastSyncedLabel,
  });

  final bool isOnline;
  final int pendingCount;
  final String lastSyncedLabel;
}

class SyncService {
  SyncService._();
  static final SyncService instance = SyncService._();

  Future<void> enqueue({
    required String table,
    required int entityId,
    required String operation,
    required Map<String, dynamic> payload,
  }) async {
    final db = await AppDatabase.instance.database;
    await db.insert(DbTables.syncQueue, {
      'entity_table': table,
      'entity_id': entityId,
      'operation': operation,
      'payload_json': jsonEncode(payload),
      'status': 'pending',
      'retry_count': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<SyncStatusSnapshot> getStatus() async {
    final db = await AppDatabase.instance.database;
    final rows = await db.rawQuery(
      "SELECT COUNT(*) as c FROM ${DbTables.syncQueue} WHERE status = 'pending'",
    );
    final pending = (rows.first['c'] as int?) ?? 0;

    final setting = await db.query(
      DbTables.appSettings,
      where: 'key = ?',
      whereArgs: ['last_synced_at'],
    );
    final lastSynced = setting.isNotEmpty
        ? (setting.first['value'] as String)
        : 'Local Only';

    bool online = false;
    try {
      final result = await Connectivity().checkConnectivity();
      online = !result.contains(ConnectivityResult.none);
    } catch (_) {
      online = false;
    }

    return SyncStatusSnapshot(
      isOnline: online,
      pendingCount: pending,
      lastSyncedLabel: lastSynced,
    );
  }
}

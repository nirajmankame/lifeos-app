import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../database/db_tables.dart';

abstract final class ExportService {
  static Future<String> buildBackupJson({Database? dbOverride}) async {
    final db = dbOverride ?? await AppDatabase.instance.database;
    final payload = {
      'app': 'LIFEOS',
      'version': '1.0',
      'exported_at': DateTime.now().toIso8601String(),
      'user_profile': await db.query(DbTables.userProfile),
      'user_goals': await db.query(DbTables.userGoals),
      'dietary_preferences': await db.query(DbTables.dietaryPreferences),
      'custom_foods':
          await db.query(DbTables.foodCatalog, where: 'is_custom = 1'),
      'food_logs': await db.query(DbTables.foodLogs),
      'water_logs': await db.query(DbTables.waterLogs),
      'sleep_logs': await db.query(DbTables.sleepLogs),
      'activity_logs': await db.query(DbTables.activityLogs),
      'daily_step_snapshots': await db.query(DbTables.dailyStepSnapshots),
      'weight_logs': await db.query(DbTables.weightLogs),
      'daily_plan_items': await db.query(DbTables.dailyPlanItems),
      'coach_messages': await db.query(DbTables.coachMessages),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  static Future<String> exportToLocalFile() async {
    final jsonStr = await buildBackupJson();
    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/lifeos_backup_${DateTime.now().millisecondsSinceEpoch}.json',
    );
    await file.writeAsString(jsonStr);
    return file.path;
  }

  static Future<String> exportAndShare() async {
    final path = await exportToLocalFile();
    try {
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(path)],
          subject: 'LIFEOS Personal Health Data Export',
        ),
      );
    } catch (_) {
      // File is still saved locally even if share sheet is unavailable.
    }
    return path;
  }

  static Future<bool> importBackupJson(
    String rawJson, {
    Database? dbOverride,
  }) async {
    final decoded = jsonDecode(rawJson);
    if (decoded is! Map<String, dynamic> || decoded['app'] != 'LIFEOS') {
      return false;
    }

    final db = dbOverride ?? await AppDatabase.instance.database;
    await db.transaction((txn) async {
      await txn.delete(DbTables.userProfile);
      await txn.delete(DbTables.userGoals);
      await txn.delete(DbTables.dietaryPreferences);
      await txn.delete(DbTables.foodLogs);
      await txn.delete(DbTables.waterLogs);
      await txn.delete(DbTables.sleepLogs);
      await txn.delete(DbTables.activityLogs);
      await txn.delete(DbTables.dailyStepSnapshots);
      await txn.delete(DbTables.weightLogs);
      await txn.delete(DbTables.dailyPlanItems);
      await txn.delete(DbTables.coachMessages);

      Future<void> insertRows(String table, String key) async {
        final rows = decoded[key] as List<dynamic>? ?? const [];
        for (final row in rows) {
          if (row is Map<String, dynamic>) {
            await txn.insert(table, row,
                conflictAlgorithm: ConflictAlgorithm.replace);
          }
        }
      }

      await insertRows(DbTables.userProfile, 'user_profile');
      await insertRows(DbTables.userGoals, 'user_goals');
      await insertRows(DbTables.dietaryPreferences, 'dietary_preferences');
      await insertRows(DbTables.foodCatalog, 'custom_foods');
      await insertRows(DbTables.foodLogs, 'food_logs');
      await insertRows(DbTables.waterLogs, 'water_logs');
      await insertRows(DbTables.sleepLogs, 'sleep_logs');
      await insertRows(DbTables.activityLogs, 'activity_logs');
      await insertRows(DbTables.dailyStepSnapshots, 'daily_step_snapshots');
      await insertRows(DbTables.weightLogs, 'weight_logs');
      await insertRows(DbTables.dailyPlanItems, 'daily_plan_items');
      await insertRows(DbTables.coachMessages, 'coach_messages');
    });
    return true;
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/data/lifeos_repository.dart';
import 'package:lifeos_app/core/database/app_database.dart';
import 'package:lifeos_app/core/services/export_service.dart';
import 'package:lifeos_app/core/services/health_calculator.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late LifeosRepository repo;
  late String today;

  setUp(() async {
    await AppDatabase.instance.close();
    await AppDatabase.instance.initForTest(seed: true);
    repo = LifeosRepository(appDatabase: AppDatabase.instance);
    today = HealthCalculator.toDateIso(DateTime.now());
  });

  tearDown(() async {
    await AppDatabase.instance.close();
  });

  test('seeds Indian food catalog and supports food, water, sleep, activity logging',
      () async {
    final foods = await repo.searchFoods('Dal');
    expect(foods, isNotEmpty);
    expect(foods.first.name, contains('Dal Tadka'));

    await repo.logFood(
      dateIso: today,
      mealType: 'lunch',
      food: foods.first,
      servings: 2,
    );
    await repo.logWater(today, 250);
    await repo.logWater(today, 500);

    final now = DateTime.now();
    await repo.logSleep(
      dateIso: today,
      bedtime: now.subtract(const Duration(hours: 7, minutes: 30)),
      wakeTime: now,
    );
    await repo.logActivity(
      dateIso: today,
      title: 'Evening Walk',
      activityType: 'walk',
      durationMin: 20,
      steps: 2000,
    );

    final summary = await repo.getDaySummary(today);
    expect(summary.calories, foods.first.calories * 2);
    expect(summary.waterMl, 750);
    expect(summary.sleepMin, 450);
    expect(summary.steps, 2000);
    expect(summary.hasAnyLog, isTrue);
  });

  test('exports and re-imports JSON backup cleanly', () async {
    await repo.logWater(today, 500);
    final db = await AppDatabase.instance.database;
    final backupJson = await ExportService.buildBackupJson(dbOverride: db);

    await AppDatabase.instance.resetAllUserData();
    final afterReset = await repo.getDaySummary(today);
    expect(afterReset.waterMl, 0);

    final ok =
        await ExportService.importBackupJson(backupJson, dbOverride: db);
    expect(ok, isTrue);
    final restored = await repo.getDaySummary(today);
    expect(restored.waterMl, 500);
  });
}

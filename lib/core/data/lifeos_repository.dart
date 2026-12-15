import 'dart:convert';
import 'dart:math' as math;
import 'package:sqflite/sqflite.dart';
import '../database/app_database.dart';
import '../database/db_tables.dart';
import '../models/core_models.dart';
import '../services/coach_engine.dart';
import '../services/health_calculator.dart';

class DayMetricsSummary {
  const DayMetricsSummary({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.waterMl,
    required this.sleepMin,
    required this.steps,
    required this.distanceKm,
    required this.activeMin,
    required this.exerciseMin,
    required this.hasAnyLog,
  });

  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final int waterMl;
  final int sleepMin;
  final int steps;
  final double distanceKm;
  final int activeMin;
  final int exerciseMin;
  final bool hasAnyLog;
}

class WeeklyReportSummary {
  const WeeklyReportSummary({
    required this.periodLabel,
    required this.deltaVsLastWeekPct,
    required this.latestWeightKg,
    required this.weightDeltaKg,
    required this.habitConsistencyPct,
    required this.loggedDays,
    required this.avgCalories,
    required this.avgProteinG,
    required this.avgWaterMl,
    required this.avgSleepMin,
    required this.avgActiveMin,
    required this.weeklySummaryText,
    required this.positiveAchievement,
    required this.improvementOpportunity,
  });

  final String periodLabel;
  final int deltaVsLastWeekPct;
  final double latestWeightKg;
  final double weightDeltaKg;
  final int habitConsistencyPct;
  final int loggedDays;
  final int avgCalories;
  final double avgProteinG;
  final int avgWaterMl;
  final int avgSleepMin;
  final int avgActiveMin;
  final String weeklySummaryText;
  final String positiveAchievement;
  final String improvementOpportunity;
}

class LifeosRepository {
  LifeosRepository({AppDatabase? appDatabase})
      : _appDatabase = appDatabase ?? AppDatabase.instance;

  final AppDatabase _appDatabase;

  Future<Database> get _db => _appDatabase.database;

  Future<void> _enqueueSync(
    Database db,
    String table,
    int entityId,
    String op,
    Map<String, dynamic> payload,
  ) async {
    await db.insert(DbTables.syncQueue, {
      'entity_table': table,
      'entity_id': entityId,
      'operation': op,
      'payload_json': jsonEncode(payload),
      'status': 'pending',
      'retry_count': 0,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // -------------------- PROFILE, GOALS & DIET --------------------

  Future<UserProfile> getProfile() async {
    final db = await _db;
    final rows = await db.query(DbTables.userProfile, where: 'id = 1');
    if (rows.isEmpty) {
      final now = DateTime.now().toIso8601String();
      return UserProfile(
        name: 'Aarav Mehta',
        age: 29,
        heightCm: 172,
        currentWeightKg: 72,
        targetWeightKg: 66,
        gender: 'Female',
        workEnvironment: 'Work From Home',
        activityLevel: 'Moderately Active (3–4 days/week)',
        wakeTime: '06:45',
        sleepTime: '22:45',
        workStartTime: '09:30',
        workEndTime: '18:00',
        breakfastTime: '08:15',
        lunchTime: '13:15',
        dinnerTime: '20:00',
        waterGoalMl: 2500,
        teaCoffeeFreq: '1–2 cups per day',
        outsideFoodFreq: 'Occasionally (1–2 times/week)',
        calorieGoal: 1900,
        proteinGoalG: 78,
        carbsGoalG: 220,
        fatGoalG: 60,
        fiberGoalG: 28,
        stepGoal: 8500,
        activeMinGoal: 45,
        sleepGoalMin: 480,
        onboardingStep: 1,
        onboardingCompleted: false,
        createdAt: now,
        updatedAt: now,
      );
    }
    return UserProfile.fromMap(rows.first);
  }

  Future<void> saveProfile(UserProfile profile,
      {bool recalculateGoals = true}) async {
    final db = await _db;
    var updated = profile.copyWith(updatedAt: DateTime.now().toIso8601String());
    if (recalculateGoals) {
      final goals = await getGoals();
      final calc = HealthCalculator.calculateTargets(updated, goals);
      updated = updated.copyWith(
        calorieGoal: calc.calorieGoal,
        proteinGoalG: calc.proteinGoalG,
        carbsGoalG: calc.carbsGoalG,
        fatGoalG: calc.fatGoalG,
        fiberGoalG: calc.fiberGoalG,
        stepGoal: calc.stepGoal,
        activeMinGoal: calc.activeMinGoal,
        sleepGoalMin: calc.sleepGoalMin,
      );
    }
    await db.insert(
      DbTables.userProfile,
      updated.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _enqueueSync(db, DbTables.userProfile, 1, 'upsert', updated.toMap());
  }

  Future<List<UserGoal>> getGoals() async {
    final db = await _db;
    final rows = await db.query(DbTables.userGoals, orderBy: 'id ASC');
    return rows.map(UserGoal.fromMap).toList();
  }

  Future<void> toggleGoal(String goalKey) async {
    final db = await _db;
    final rows = await db.query(DbTables.userGoals,
        where: 'goal_key = ?', whereArgs: [goalKey]);
    if (rows.isEmpty) return;
    final current = ((rows.first['is_active'] as int?) ?? 0) == 1;
    await db.update(
      DbTables.userGoals,
      {'is_active': current ? 0 : 1},
      where: 'goal_key = ?',
      whereArgs: [goalKey],
    );
    final profile = await getProfile();
    await saveProfile(profile, recalculateGoals: true);
  }

  Future<DietaryPreferences> getDietaryPreferences() async {
    final db = await _db;
    final rows = await db.query(DbTables.dietaryPreferences, where: 'id = 1');
    if (rows.isEmpty) {
      return const DietaryPreferences(dietType: 'Vegetarian');
    }
    return DietaryPreferences.fromMap(rows.first);
  }

  Future<void> saveDietaryPreferences(DietaryPreferences prefs) async {
    final db = await _db;
    await db.insert(
      DbTables.dietaryPreferences,
      prefs.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    await _enqueueSync(
        db, DbTables.dietaryPreferences, 1, 'upsert', prefs.toMap());
  }

  // -------------------- DAILY PLAN & PRIORITIES --------------------

  Future<void>? _seedingPlanFuture;

  Future<List<DailyPlanItem>> getDailyPlanItems(String dateIso) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.dailyPlanItems,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
      orderBy: 'sort_order ASC, id ASC',
    );
    if (rows.isEmpty) {
      _seedingPlanFuture ??= generateDailyPlanForDate(dateIso);
      try {
        await _seedingPlanFuture;
      } finally {
        _seedingPlanFuture = null;
      }
      final seeded = await db.query(
        DbTables.dailyPlanItems,
        where: 'date_iso = ?',
        whereArgs: [dateIso],
        orderBy: 'sort_order ASC, id ASC',
      );
      return seeded.map(DailyPlanItem.fromMap).toList();
    }
    return rows.map(DailyPlanItem.fromMap).toList();
  }

  Future<void> generateDailyPlanForDate(String dateIso) async {
    final db = await _db;
    final profile = await getProfile();
    await db.delete(DbTables.dailyPlanItems,
        where: 'date_iso = ?', whereArgs: [dateIso]);

    final items = [
      (
        HealthCalculator.formatTime12h(profile.wakeTime),
        'Wake Up & Morning Hydration (500 ml)',
        'hydration',
        1,
      ),
      ('7:30 AM', 'Morning Walk / Stretch (20 min)', 'activity', 0),
      (
        HealthCalculator.formatTime12h(profile.breakfastTime),
        'Breakfast',
        'meal',
        0,
      ),
      (
        HealthCalculator.formatTime12h(profile.workStartTime),
        'Work Starts',
        'work',
        0,
      ),
      (
        HealthCalculator.formatTime12h(profile.lunchTime),
        'Lunch',
        'meal',
        0,
      ),
      (
        '5:00 PM',
        'Protein-Rich Healthy Snack (${(profile.proteinGoalG * 0.25).round()}g)',
        'meal',
        1,
      ),
      ('7:00 PM', '20-minute Evening Walk', 'activity', 1),
      (
        HealthCalculator.formatTime12h(profile.dinnerTime),
        'Dinner',
        'meal',
        0,
      ),
      (
        HealthCalculator.formatTime12h(profile.sleepTime),
        'Sleep Preparation',
        'sleep',
        0,
      ),
    ];

    final batch = db.batch();
    for (var i = 0; i < items.length; i++) {
      batch.insert(DbTables.dailyPlanItems, {
        'date_iso': dateIso,
        'scheduled_time': items[i].$1,
        'title': items[i].$2,
        'category': items[i].$3,
        'is_completed': 0,
        'is_priority': items[i].$4,
        'sort_order': i,
      });
    }
    await batch.commit(noResult: true);
  }

  Future<void> toggleDailyPlanItem(int id, bool currentState) async {
    final db = await _db;
    await db.update(
      DbTables.dailyPlanItems,
      {'is_completed': currentState ? 0 : 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // -------------------- NUTRITION --------------------

  Future<List<FoodItem>> searchFoods(String query) async {
    final db = await _db;
    final trimmed = query.trim();
    final rows = trimmed.isEmpty
        ? await db.query(DbTables.foodCatalog, orderBy: 'is_custom DESC, id ASC')
        : await db.query(
            DbTables.foodCatalog,
            where: 'LOWER(name) LIKE ?',
            whereArgs: ['%${trimmed.toLowerCase()}%'],
            orderBy: 'is_custom DESC, id ASC',
          );
    return rows.map(FoodItem.fromMap).toList();
  }

  Future<int> addCustomFood({
    required String name,
    required String servingLabel,
    required int calories,
    required double proteinG,
    double carbsG = 0,
    double fatG = 0,
    double fiberG = 0,
  }) async {
    final db = await _db;
    final id = await db.insert(DbTables.foodCatalog, {
      'name': name.trim(),
      'serving_label': servingLabel.trim(),
      'calories': calories,
      'protein_g': proteinG,
      'carbs_g': carbsG,
      'fat_g': fatG,
      'fiber_g': fiberG,
      'is_custom': 1,
      'diet_tags': 'veg,vegan,eggetarian,non_veg',
      'allergen_tags': '',
      'created_at': DateTime.now().toIso8601String(),
    });
    return id;
  }

  Future<int> logFood({
    required String dateIso,
    required String mealType,
    required FoodItem food,
    required double servings,
  }) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    final map = {
      'date_iso': dateIso,
      'meal_type': mealType,
      'food_id': food.id,
      'food_name': food.name,
      'servings': servings,
      'serving_label': servings == 1
          ? food.servingLabel
          : '${servings.toStringAsFixed(servings.truncateToDouble() == servings ? 0 : 1)} × ${food.servingLabel}',
      'calories': (food.calories * servings).round(),
      'protein_g': double.parse((food.proteinG * servings).toStringAsFixed(1)),
      'carbs_g': double.parse((food.carbsG * servings).toStringAsFixed(1)),
      'fat_g': double.parse((food.fatG * servings).toStringAsFixed(1)),
      'fiber_g': double.parse((food.fiberG * servings).toStringAsFixed(1)),
      'logged_at': now,
      'sync_status': 'pending',
    };
    final id = await db.insert(DbTables.foodLogs, map);
    await _enqueueSync(db, DbTables.foodLogs, id, 'upsert', map);
    return id;
  }

  Future<List<FoodLogEntry>> getFoodLogsForDate(String dateIso) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.foodLogs,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
      orderBy: 'id DESC',
    );
    return rows.map(FoodLogEntry.fromMap).toList();
  }

  Future<void> deleteFoodLog(int id) async {
    final db = await _db;
    await db.delete(DbTables.foodLogs, where: 'id = ?', whereArgs: [id]);
    await _enqueueSync(db, DbTables.foodLogs, id, 'delete', {'id': id});
  }

  // -------------------- WATER --------------------

  Future<int> logWater(String dateIso, int amountMl) async {
    final db = await _db;
    final map = {
      'date_iso': dateIso,
      'amount_ml': amountMl,
      'logged_at': DateTime.now().toIso8601String(),
      'sync_status': 'pending',
    };
    final id = await db.insert(DbTables.waterLogs, map);
    await _enqueueSync(db, DbTables.waterLogs, id, 'upsert', map);
    return id;
  }

  Future<List<WaterLogEntry>> getWaterLogsForDate(String dateIso) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.waterLogs,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
      orderBy: 'id DESC',
    );
    return rows.map(WaterLogEntry.fromMap).toList();
  }

  Future<void> deleteWaterLog(int id) async {
    final db = await _db;
    await db.delete(DbTables.waterLogs, where: 'id = ?', whereArgs: [id]);
    await _enqueueSync(db, DbTables.waterLogs, id, 'delete', {'id': id});
  }

  // -------------------- SLEEP --------------------

  Future<int> logSleep({
    required String dateIso,
    required DateTime bedtime,
    required DateTime wakeTime,
    String qualityNote = '',
  }) async {
    final db = await _db;
    var diffMin = wakeTime.difference(bedtime).inMinutes;
    if (diffMin <= 0) diffMin += 24 * 60;
    final durationMin = diffMin.clamp(30, 16 * 60);
    final map = {
      'date_iso': dateIso,
      'bedtime_iso': bedtime.toIso8601String(),
      'wake_time_iso': wakeTime.toIso8601String(),
      'duration_min': durationMin,
      'quality_note': qualityNote,
      'logged_at': DateTime.now().toIso8601String(),
      'sync_status': 'pending',
    };
    final id = await db.insert(DbTables.sleepLogs, map);
    await _enqueueSync(db, DbTables.sleepLogs, id, 'upsert', map);
    return id;
  }

  Future<List<SleepLogEntry>> getRecentSleepLogs({int limit = 14}) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.sleepLogs,
      orderBy: 'date_iso DESC, id DESC',
      limit: limit,
    );
    return rows.map(SleepLogEntry.fromMap).toList();
  }

  Future<void> deleteSleepLog(int id) async {
    final db = await _db;
    await db.delete(DbTables.sleepLogs, where: 'id = ?', whereArgs: [id]);
  }

  // -------------------- ACTIVITY & STEPS --------------------

  Future<int> logActivity({
    required String dateIso,
    required String title,
    required String activityType,
    required int durationMin,
    int steps = 0,
    double distanceKm = 0,
    String? timeBucket,
  }) async {
    final db = await _db;
    final now = DateTime.now();
    final computedSteps = steps > 0
        ? steps
        : (activityType == 'walk' || activityType == 'run'
            ? durationMin * 95
            : 0);
    final computedDist = distanceKm > 0
        ? distanceKm
        : double.parse((computedSteps * 0.00075).toStringAsFixed(2));
    final map = {
      'date_iso': dateIso,
      'title': title.trim(),
      'activity_type': activityType,
      'duration_min': durationMin,
      'steps': computedSteps,
      'distance_km': computedDist,
      'time_bucket':
          timeBucket ?? HealthCalculator.timeBucketFromHour(now.hour),
      'logged_at': now.toIso8601String(),
      'sync_status': 'pending',
    };
    final id = await db.insert(DbTables.activityLogs, map);
    await _enqueueSync(db, DbTables.activityLogs, id, 'upsert', map);
    await _refreshStepSnapshot(db, dateIso);
    return id;
  }

  Future<void> updateSensorSteps(String dateIso, int sensorSteps) async {
    final db = await _db;
    final existing = await db.query(
      DbTables.dailyStepSnapshots,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
    );
    final manualSteps = existing.isNotEmpty
        ? (existing.first['manual_steps'] as int?) ?? 0
        : 0;
    final total = math.max(sensorSteps, 0) + manualSteps;
    await db.insert(
      DbTables.dailyStepSnapshots,
      {
        'date_iso': dateIso,
        'sensor_steps': math.max(sensorSteps, 0),
        'manual_steps': manualSteps,
        'total_steps': total,
        'distance_km': double.parse((total * 0.00075).toStringAsFixed(2)),
        'active_min': (total / 100).round(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> _refreshStepSnapshot(Database db, String dateIso) async {
    final actRows = await db.query(
      DbTables.activityLogs,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
    );
    var manualSteps = 0;
    var activeMin = 0;
    for (final r in actRows) {
      manualSteps += (r['steps'] as int?) ?? 0;
      activeMin += (r['duration_min'] as int?) ?? 0;
    }
    final existing = await db.query(
      DbTables.dailyStepSnapshots,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
    );
    final sensorSteps = existing.isNotEmpty
        ? (existing.first['sensor_steps'] as int?) ?? 0
        : 0;
    final total = sensorSteps + manualSteps;
    await db.insert(
      DbTables.dailyStepSnapshots,
      {
        'date_iso': dateIso,
        'sensor_steps': sensorSteps,
        'manual_steps': manualSteps,
        'total_steps': total,
        'distance_km': double.parse((total * 0.00075).toStringAsFixed(2)),
        'active_min': math.max(activeMin, (sensorSteps / 110).round()),
        'updated_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ActivityLogEntry>> getActivityLogs({int limit = 20}) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.activityLogs,
      orderBy: 'date_iso DESC, id DESC',
      limit: limit,
    );
    return rows.map(ActivityLogEntry.fromMap).toList();
  }

  Future<List<ActivityLogEntry>> getActivityLogsForDate(String dateIso) async {
    final db = await _db;
    final rows = await db.query(
      DbTables.activityLogs,
      where: 'date_iso = ?',
      whereArgs: [dateIso],
      orderBy: 'id DESC',
    );
    return rows.map(ActivityLogEntry.fromMap).toList();
  }

  Future<void> deleteActivityLog(int id, String dateIso) async {
    final db = await _db;
    await db.delete(DbTables.activityLogs, where: 'id = ?', whereArgs: [id]);
    await _refreshStepSnapshot(db, dateIso);
  }

  // -------------------- WEIGHT --------------------

  Future<void> logWeight(String dateIso, double weightKg, {String note = ''}) async {
    final db = await _db;
    final map = {
      'date_iso': dateIso,
      'weight_kg': weightKg,
      'note': note,
      'logged_at': DateTime.now().toIso8601String(),
      'sync_status': 'pending',
    };
    await db.insert(DbTables.weightLogs, map);
    final profile = await getProfile();
    await saveProfile(profile.copyWith(currentWeightKg: weightKg));
  }

  // -------------------- AGGREGATIONS & REPORTS --------------------

  Future<DayMetricsSummary> getDaySummary(String dateIso) async {
    final db = await _db;
    final foods = await getFoodLogsForDate(dateIso);
    final waters = await getWaterLogsForDate(dateIso);
    final sleeps = await db.query(DbTables.sleepLogs,
        where: 'date_iso = ?', whereArgs: [dateIso]);
    final activities = await getActivityLogsForDate(dateIso);
    final stepSnap = await db.query(DbTables.dailyStepSnapshots,
        where: 'date_iso = ?', whereArgs: [dateIso]);

    var cal = 0;
    var pro = 0.0;
    var carb = 0.0;
    var fat = 0.0;
    var fiber = 0.0;
    for (final f in foods) {
      cal += f.calories;
      pro += f.proteinG;
      carb += f.carbsG;
      fat += f.fatG;
      fiber += f.fiberG;
    }

    var waterMl = 0;
    for (final w in waters) {
      waterMl += w.amountMl;
    }

    var sleepMin = 0;
    for (final s in sleeps) {
      sleepMin += (s['duration_min'] as int?) ?? 0;
    }

    var exerciseMin = 0;
    var actSteps = 0;
    var actDist = 0.0;
    for (final a in activities) {
      exerciseMin += a.durationMin;
      actSteps += a.steps;
      actDist += a.distanceKm;
    }

    final snapSteps = stepSnap.isNotEmpty
        ? (stepSnap.first['total_steps'] as int?) ?? actSteps
        : actSteps;
    final snapDist = stepSnap.isNotEmpty
        ? (stepSnap.first['distance_km'] as num?)?.toDouble() ?? actDist
        : actDist;
    final snapActiveMin = stepSnap.isNotEmpty
        ? math.max(
            (stepSnap.first['active_min'] as int?) ?? 0, exerciseMin)
        : exerciseMin;

    final hasAny = foods.isNotEmpty ||
        waters.isNotEmpty ||
        sleeps.isNotEmpty ||
        activities.isNotEmpty ||
        snapSteps > 0;

    return DayMetricsSummary(
      calories: cal,
      proteinG: pro,
      carbsG: carb,
      fatG: fat,
      fiberG: fiber,
      waterMl: waterMl,
      sleepMin: sleepMin,
      steps: snapSteps,
      distanceKm: snapDist,
      activeMin: snapActiveMin,
      exerciseMin: exerciseMin,
      hasAnyLog: hasAny,
    );
  }

  Future<List<({String label, int value})>> getLast7DaysActivityMinutes(
    DateTime anchor,
  ) async {
    final result = <({String label, int value})>[];
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    for (var i = 6; i >= 0; i--) {
      final dt = anchor.subtract(Duration(days: i));
      final summary = await getDaySummary(HealthCalculator.toDateIso(dt));
      result.add((
        label: weekdays[dt.weekday - 1],
        value: summary.activeMin,
      ));
    }
    return result;
  }

  Future<List<({String label, int durationMin})>> getLast7DaysSleep(
    DateTime anchor,
  ) async {
    final result = <({String label, int durationMin})>[];
    const weekdays = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    for (var i = 6; i >= 0; i--) {
      final dt = anchor.subtract(Duration(days: i));
      final summary = await getDaySummary(HealthCalculator.toDateIso(dt));
      result.add((
        label: weekdays[dt.weekday - 1],
        durationMin: summary.sleepMin,
      ));
    }
    return result;
  }

  Future<WeeklyReportSummary> getWeeklyReport(DateTime anchor) async {
    final db = await _db;
    final profile = await getProfile();
    var totalCal = 0;
    var totalPro = 0.0;
    var totalWater = 0;
    var totalSleep = 0;
    var totalActive = 0;
    var loggedDays = 0;
    var sleepDays = 0;
    var foodDays = 0;
    var waterDays = 0;

    for (var i = 6; i >= 0; i--) {
      final dt = anchor.subtract(Duration(days: i));
      final s = await getDaySummary(HealthCalculator.toDateIso(dt));
      if (s.hasAnyLog) loggedDays++;
      if (s.calories > 0) {
        totalCal += s.calories;
        totalPro += s.proteinG;
        foodDays++;
      }
      if (s.waterMl > 0) {
        totalWater += s.waterMl;
        waterDays++;
      }
      if (s.sleepMin > 0) {
        totalSleep += s.sleepMin;
        sleepDays++;
      }
      totalActive += s.activeMin;
    }

    final weights = await db.query(DbTables.weightLogs,
        orderBy: 'date_iso DESC, id DESC', limit: 10);
    final latestWeight = weights.isNotEmpty
        ? (weights.first['weight_kg'] as num).toDouble()
        : profile.currentWeightKg;
    final oldestWeight = weights.length >= 2
        ? (weights.last['weight_kg'] as num).toDouble()
        : latestWeight;

    final startDt = anchor.subtract(const Duration(days: 6));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    final periodLabel =
        '${months[startDt.month - 1]} ${startDt.day} – ${months[anchor.month - 1]} ${anchor.day}';

    final avgCal = foodDays > 0 ? (totalCal / foodDays).round() : 0;
    final avgPro = foodDays > 0 ? (totalPro / foodDays) : 0.0;
    final avgWater = waterDays > 0 ? (totalWater / waterDays).round() : 0;
    final avgSleep = sleepDays > 0 ? (totalSleep / sleepDays).round() : 0;
    final avgActive = (totalActive / 7).round();
    var prevLoggedDays = 0;
    for (var i = 13; i >= 7; i--) {
      final dt = anchor.subtract(Duration(days: i));
      final s = await getDaySummary(HealthCalculator.toDateIso(dt));
      if (s.hasAnyLog) prevLoggedDays++;
    }
    final prevConsistencyPct = ((prevLoggedDays / 7) * 100).round();
    final consistencyPct = ((loggedDays / 7) * 100).round();
    final deltaVsLastWeekPct =
        prevLoggedDays == 0 ? 0 : (consistencyPct - prevConsistencyPct);

    final summaryText = loggedDays == 0
        ? 'Start logging your meals, hydration, sleep, and movement to unlock your weekly insights.'
        : 'You logged habits on $loggedDays of 7 days with an average of ${(avgWater / 1000).toStringAsFixed(1)} L water and $avgActive active min/day.';

    final positive = sleepDays > 0 && avgSleep >= 420
        ? 'Maintained an average of ${HealthCalculator.formatDuration(avgSleep)} sleep across $sleepDays logged nights.'
        : loggedDays > 0
            ? 'Built steady tracking consistency across $loggedDays days this week.'
            : 'Your baseline profile is ready—log your first habits to see wins here.';

    final proteinGap = (profile.proteinGoalG - avgPro).round();
    final opportunity = foodDays > 0 && proteinGap > 10
        ? 'Increasing daily protein by ~${proteinGap}g will bring your weekly average closer to your ${profile.proteinGoalG}g target.'
        : avgWater < profile.waterGoalMl
            ? 'Adding one extra 250–350 ml glass of water midday will help reach your ${(profile.waterGoalMl / 1000).toStringAsFixed(1)} L goal.'
            : 'Adding a 15-minute evening walk on lighter days keeps momentum high.';

    return WeeklyReportSummary(
      periodLabel: periodLabel,
      deltaVsLastWeekPct: deltaVsLastWeekPct,
      latestWeightKg: latestWeight,
      weightDeltaKg:
          double.parse((latestWeight - oldestWeight).toStringAsFixed(1)),
      habitConsistencyPct: consistencyPct,
      loggedDays: loggedDays,
      avgCalories: avgCal,
      avgProteinG: avgPro,
      avgWaterMl: avgWater,
      avgSleepMin: avgSleep,
      avgActiveMin: avgActive,
      weeklySummaryText: summaryText,
      positiveAchievement: positive,
      improvementOpportunity: opportunity,
    );
  }

  // -------------------- AI COACH --------------------

  Future<List<CoachMessage>> getCoachMessages() async {
    final db = await _db;
    final rows = await db.query(DbTables.coachMessages, orderBy: 'id ASC');
    return rows.map(CoachMessage.fromMap).toList();
  }

  Future<CoachContext> buildCoachContext(String todayIso) async {
    final profile = await getProfile();
    final dietary = await getDietaryPreferences();
    final goals = await getGoals();
    final today = await getDaySummary(todayIso);
    final foods = await searchFoods('');
    final weekly = await getWeeklyReport(DateTime.now());

    return CoachContext(
      profile: profile,
      dietary: dietary,
      goals: goals,
      todayCalories: today.calories,
      todayProtein: today.proteinG,
      todayWaterMl: today.waterMl,
      todaySteps: today.steps,
      todayActiveMin: today.activeMin,
      todaySleepMin: today.sleepMin,
      foods: foods,
      weeklyAvgCalories: weekly.avgCalories,
      weeklyAvgProtein: weekly.avgProteinG,
      weeklyAvgWaterMl: weekly.avgWaterMl,
      weeklyAvgSleepMin: weekly.avgSleepMin,
      weeklyLoggedDays: weekly.loggedDays,
    );
  }

  Future<void> sendCoachPrompt(String text, String todayIso) async {
    final db = await _db;
    final now = DateTime.now().toIso8601String();
    await db.insert(DbTables.coachMessages, {
      'sender': 'user',
      'tag': null,
      'message_text': text.trim(),
      'created_at': now,
    });

    final ctx = await buildCoachContext(todayIso);
    final reply = CoachEngine.respond(text, ctx);

    await db.insert(DbTables.coachMessages, {
      'sender': 'coach',
      'tag': reply.tag,
      'message_text': reply.message,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  // -------------------- SETTINGS --------------------

  Future<String?> getSetting(String key) async {
    final db = await _db;
    final rows = await db.query(DbTables.appSettings,
        where: 'key = ?', whereArgs: [key]);
    if (rows.isEmpty) return null;
    return rows.first['value'] as String;
  }

  Future<void> setSetting(String key, String value) async {
    final db = await _db;
    await db.insert(
      DbTables.appSettings,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}

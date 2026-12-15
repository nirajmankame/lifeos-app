import 'dart:math' as math;
import '../models/core_models.dart';

class CalculatedTargets {
  const CalculatedTargets({
    required this.calorieGoal,
    required this.proteinGoalG,
    required this.carbsGoalG,
    required this.fatGoalG,
    required this.fiberGoalG,
    required this.stepGoal,
    required this.activeMinGoal,
    required this.sleepGoalMin,
  });

  final int calorieGoal;
  final int proteinGoalG;
  final int carbsGoalG;
  final int fatGoalG;
  final int fiberGoalG;
  final int stepGoal;
  final int activeMinGoal;
  final int sleepGoalMin;
}

abstract final class HealthCalculator {
  static String toDateIso(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String formatDuration(int minutes) {
    final safe = math.max(0, minutes);
    final h = safe ~/ 60;
    final m = safe % 60;
    return '${h}h ${m.toString().padLeft(2, '0')}m';
  }

  static String formatTime12h(String hhmm) {
    final parts = hhmm.split(':');
    if (parts.length != 2) return hhmm;
    final h24 = int.tryParse(parts[0]) ?? 0;
    final m = int.tryParse(parts[1]) ?? 0;
    final period = h24 >= 12 ? 'PM' : 'AM';
    final h12 = h24 % 12 == 0 ? 12 : h24 % 12;
    return '$h12:${m.toString().padLeft(2, '0')} $period';
  }

  static String formatIsoTime12h(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    final h12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    return '$h12:${dt.minute.toString().padLeft(2, '0')} $period';
  }

  static int calculateSleepDurationMin(String bedtime24, String wake24) {
    final bParts = bedtime24.split(':');
    final wParts = wake24.split(':');
    if (bParts.length != 2 || wParts.length != 2) return 450;
    final bMin =
        (int.tryParse(bParts[0]) ?? 22) * 60 + (int.tryParse(bParts[1]) ?? 45);
    final wMin =
        (int.tryParse(wParts[0]) ?? 6) * 60 + (int.tryParse(wParts[1]) ?? 45);
    var diff = wMin - bMin;
    if (diff <= 0) diff += 24 * 60;
    return diff.clamp(60, 16 * 60);
  }

  static String timeBucketFromHour(int hour) {
    if (hour < 9) return '7A';
    if (hour < 12) return '10A';
    if (hour < 15) return '1P';
    if (hour < 17) return '4P';
    if (hour < 20) return '6P';
    return '9P';
  }

  static CalculatedTargets calculateTargets(
    UserProfile profile,
    List<UserGoal> goals,
  ) {
    final activeKeys =
        goals.where((g) => g.isActive).map((g) => g.goalKey).toSet();

    // Mifflin-St Jeor BMR
    final genderOffset = switch (profile.gender) {
      'Male' => 5.0,
      'Female' => -161.0,
      _ => -78.0,
    };
    final bmr = (10 * profile.currentWeightKg) +
        (6.25 * profile.heightCm) -
        (5 * profile.age) +
        genderOffset;

    final activityLower = profile.activityLevel.toLowerCase();
    final multiplier = activityLower.contains('sedentary')
        ? 1.2
        : activityLower.contains('lightly')
            ? 1.375
            : activityLower.contains('very')
                ? 1.725
                : 1.55;

    var tdee = (bmr * multiplier).round();

    if (activeKeys.contains('lose_weight') ||
        profile.targetWeightKg < profile.currentWeightKg - 0.5) {
      tdee -= 350;
    } else if (activeKeys.contains('gain_weight') ||
        activeKeys.contains('build_muscle')) {
      tdee += 250;
    }

    final calorieGoal = ((tdee / 50).round() * 50).clamp(1300, 3400);

    final proteinPerKg = activeKeys.contains('build_muscle')
        ? 1.5
        : activeKeys.contains('lose_weight')
            ? 1.1
            : 1.0;
    final proteinGoalG =
        (profile.currentWeightKg * proteinPerKg).round().clamp(50, 180);
    final fatGoalG = ((calorieGoal * 0.28) / 9).round().clamp(40, 120);
    final carbsGoalG = ((calorieGoal - (proteinGoalG * 4) - (fatGoalG * 9)) / 4)
        .round()
        .clamp(100, 420);
    final fiberGoalG = (calorieGoal / 70).round().clamp(22, 40);

    final stepGoal = activityLower.contains('very')
        ? 10000
        : activityLower.contains('sedentary')
            ? 7000
            : 8500;
    final activeMinGoal = activityLower.contains('very')
        ? 60
        : activityLower.contains('sedentary')
            ? 30
            : 45;

    final sleepTarget = calculateSleepDurationMin(
      profile.sleepTime,
      profile.wakeTime,
    ).clamp(420, 540);

    return CalculatedTargets(
      calorieGoal: calorieGoal,
      proteinGoalG: proteinGoalG,
      carbsGoalG: carbsGoalG,
      fatGoalG: fatGoalG,
      fiberGoalG: fiberGoalG,
      stepGoal: stepGoal,
      activeMinGoal: activeMinGoal,
      sleepGoalMin: sleepTarget,
    );
  }

  static ({int consistencyPct, int windowMin}) calculateSleepConsistency(
    List<SleepLogEntry> logs,
  ) {
    if (logs.length < 2) {
      return (consistencyPct: logs.isEmpty ? 0 : 90, windowMin: 15);
    }
    final bedMins = logs.map((l) {
      final dt = DateTime.tryParse(l.bedtimeIso);
      if (dt == null) return 22 * 60 + 45;
      var m = dt.hour * 60 + dt.minute;
      if (m < 12 * 60) m += 24 * 60; // Past midnight wraparound
      return m;
    }).toList();

    final avg = bedMins.reduce((a, b) => a + b) / bedMins.length;
    final avgDev =
        bedMins.map((m) => (m - avg).abs()).reduce((a, b) => a + b) /
            bedMins.length;
    final windowMin = avgDev.round().clamp(5, 120);
    final pct = (100 - (avgDev * 0.7)).round().clamp(40, 99);
    return (consistencyPct: pct, windowMin: windowMin);
  }
}

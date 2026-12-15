import 'dart:math' as math;
import '../models/core_models.dart';
import 'health_calculator.dart';

class CoachContext {
  const CoachContext({
    required this.profile,
    required this.dietary,
    required this.goals,
    required this.todayCalories,
    required this.todayProtein,
    required this.todayWaterMl,
    required this.todaySteps,
    required this.todayActiveMin,
    required this.todaySleepMin,
    required this.foods,
    required this.weeklyAvgCalories,
    required this.weeklyAvgProtein,
    required this.weeklyAvgWaterMl,
    required this.weeklyAvgSleepMin,
    required this.weeklyLoggedDays,
  });

  final UserProfile profile;
  final DietaryPreferences dietary;
  final List<UserGoal> goals;
  final int todayCalories;
  final double todayProtein;
  final int todayWaterMl;
  final int todaySteps;
  final int todayActiveMin;
  final int todaySleepMin;
  final List<FoodItem> foods;
  final int weeklyAvgCalories;
  final double weeklyAvgProtein;
  final int weeklyAvgWaterMl;
  final int weeklyAvgSleepMin;
  final int weeklyLoggedDays;
}

class CoachReply {
  const CoachReply({
    required this.tag,
    required this.message,
  });

  final String tag;
  final String message;
}

/// Zero-cost, offline deterministic health coach engine.
/// Generates personalized, non-judgmental, non-medical coaching responses
/// from live SQLite user logs, dietary preferences, and Indian food catalog.
abstract final class CoachEngine {
  static String buildDailyInsight(CoachContext ctx) {
    final proteinGap = (ctx.profile.proteinGoalG - ctx.todayProtein).round();
    final waterGap = ctx.profile.waterGoalMl - ctx.todayWaterMl;

    if (ctx.todayCalories == 0 && ctx.todayWaterMl == 0) {
      return 'Your fresh day starts here. Log a glass of water or your first meal to unlock tailored insights.';
    }
    if (proteinGap > 15 && ctx.todayWaterMl > 0) {
      return "You've logged ${ctx.todayWaterMl} ml of water and ${ctx.todayProtein.round()}g protein so far. Adding a protein-rich meal or snack can help close your ${proteinGap}g gap.";
    }
    if (waterGap > 800) {
      return 'You are at ${ctx.todayWaterMl} ml of your ${ctx.profile.waterGoalMl} ml hydration goal. Sipping 250 ml over the next hour keeps energy steady.';
    }
    if (ctx.todaySteps >= ctx.profile.stepGoal) {
      return 'Great momentum today—you crossed ${ctx.todaySteps} steps! Keep hydration steady into the evening.';
    }
    return 'Steady progress today: ${ctx.todayCalories} kcal, ${ctx.todayProtein.round()}g protein, and ${ctx.todayWaterMl} ml water logged so far.';
  }

  static CoachReply respond(String prompt, CoachContext ctx) {
    final q = prompt.toLowerCase().trim();

    if (q.contains('next meal') ||
        q.contains('eat') ||
        q.contains('dinner') ||
        q.contains('lunch') ||
        q.contains('breakfast') ||
        q.contains('snack')) {
      return _suggestNextMeal(ctx);
    }
    if (q.contains('diet') ||
        q.contains('calorie') ||
        q.contains('protein') ||
        q.contains('food') ||
        q.contains('nutrition')) {
      return _analyzeDiet(ctx);
    }
    if (q.contains('sleep') || q.contains('tired') || q.contains('bedtime')) {
      return _improveSleep(ctx);
    }
    if (q.contains('schedule') ||
        q.contains('routine') ||
        q.contains('walk') ||
        q.contains('activity') ||
        q.contains('steps')) {
      return _adjustSchedule(ctx);
    }
    if (q.contains('weekly') || q.contains('progress') || q.contains('week')) {
      return _reviewWeekly(ctx);
    }
    if (q.contains('water') || q.contains('hydrat')) {
      final rem = math.max(0, ctx.profile.waterGoalMl - ctx.todayWaterMl);
      return CoachReply(
        tag: 'Hydration check',
        message: rem == 0
            ? 'You hit your ${ctx.profile.waterGoalMl} ml hydration goal for today! Maintain gentle sips if active.'
            : 'You have logged ${ctx.todayWaterMl} ml so far with $rem ml remaining. Try a 250 ml glass before your next meal.',
      );
    }

    return CoachReply(
      tag: 'Tailored to your routine',
      message:
          'Today you are at ${ctx.todayCalories}/${ctx.profile.calorieGoal} kcal, ${ctx.todayProtein.round()}/${ctx.profile.proteinGoalG}g protein, ${ctx.todayWaterMl} ml water, and ${ctx.todaySteps} steps. Tap a suggestion chip below for meal ideas, diet analysis, or sleep tips.',
    );
  }

  static CoachReply _suggestNextMeal(CoachContext ctx) {
    final remCal = math.max(0, ctx.profile.calorieGoal - ctx.todayCalories);
    final remProtein =
        math.max(0, ctx.profile.proteinGoalG - ctx.todayProtein.round());
    final diet = ctx.dietary.dietType.toLowerCase();
    final allergies = ctx.dietary.allergyList;
    final disliked = ctx.dietary.dislikedFoods
        .split(',')
        .map((e) => e.trim().toLowerCase())
        .where((e) => e.isNotEmpty)
        .toList();

    final safeFoods = ctx.foods.where((f) {
      final fAllergens = f.allergenTags.toLowerCase();
      for (final a in allergies) {
        if (fAllergens.contains(a) || f.name.toLowerCase().contains(a)) {
          return false;
        }
      }
      for (final d in disliked) {
        if (f.name.toLowerCase().contains(d)) return false;
      }
      final tags = f.dietTags
          .toLowerCase()
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toSet();
      if (diet == 'vegan') return tags.contains('vegan');
      if (diet == 'vegetarian') {
        return tags.contains('veg') || tags.contains('vegan');
      }
      if (diet == 'eggetarian') {
        return tags.contains('veg') ||
            tags.contains('vegan') ||
            tags.contains('eggetarian');
      }
      return true;
    }).toList();

    safeFoods.sort((a, b) => b.proteinG.compareTo(a.proteinG));
    final top = safeFoods.take(2).toList();

    final mealSuggestion = top.isEmpty
        ? 'a balanced home-cooked meal with dal, vegetables, and whole grains'
        : top.map((f) => '${f.name} (${f.proteinG.round()}g protein)').join(' or ');

    final dinnerTime = HealthCalculator.formatTime12h(ctx.profile.dinnerTime);
    return CoachReply(
      tag: "Based on today's estimates",
      message:
          'With $remCal kcal and ${remProtein}g protein remaining today, try $mealSuggestion around $dinnerTime (aligned with your ${ctx.dietary.dietType} preference).',
    );
  }

  static CoachReply _analyzeDiet(CoachContext ctx) {
    final calPct = ctx.profile.calorieGoal > 0
        ? ((ctx.todayCalories / ctx.profile.calorieGoal) * 100).round()
        : 0;
    final proPct = ctx.profile.proteinGoalG > 0
        ? ((ctx.todayProtein / ctx.profile.proteinGoalG) * 100).round()
        : 0;
    final gap = math.max(0, ctx.profile.proteinGoalG - ctx.todayProtein.round());
    final advice = gap > 15
        ? 'Adding Moong Sprouts Salad, Curd, or Paneer/Dal can comfortably close your ${gap}g protein gap.'
        : 'Your protein pace looks well balanced for your daily target.';
    return CoachReply(
      tag: "Today's nutrition check",
      message:
          'You have logged ${ctx.todayCalories} kcal ($calPct% of ${ctx.profile.calorieGoal} kcal) and ${ctx.todayProtein.round()}g protein ($proPct% of ${ctx.profile.proteinGoalG}g). $advice',
    );
  }

  static CoachReply _improveSleep(CoachContext ctx) {
    final bed = HealthCalculator.formatTime12h(ctx.profile.sleepTime);
    final wake = HealthCalculator.formatTime12h(ctx.profile.wakeTime);
    final current = ctx.todaySleepMin > 0
        ? 'Last logged sleep was ${HealthCalculator.formatDuration(ctx.todaySleepMin)}. '
        : '';
    return CoachReply(
      tag: 'Sleep & recovery',
      message:
          '${current}Aim to wind down 30 minutes before your $bed target bedtime (wake-up $wake). Keeping caffeine before 2 PM and dimming screens helps steady your rhythm.',
    );
  }

  static CoachReply _adjustSchedule(CoachContext ctx) {
    final remMin = math.max(0, ctx.profile.activeMinGoal - ctx.todayActiveMin);
    final workEnd = HealthCalculator.formatTime12h(ctx.profile.workEndTime);
    return CoachReply(
      tag: 'Routine adjustment',
      message: remMin == 0
          ? 'You already reached your ${ctx.profile.activeMinGoal}-minute movement goal! Take short posture breaks if wrapping up your ${ctx.profile.workEnvironment} block.'
          : 'You have $remMin active minutes left toward today’s goal. Try a brisk ${math.min(25, remMin)}-minute walk right after finishing work around $workEnd.',
    );
  }

  static CoachReply _reviewWeekly(CoachContext ctx) {
    final sleepStr = ctx.weeklyAvgSleepMin > 0
        ? HealthCalculator.formatDuration(ctx.weeklyAvgSleepMin)
        : 'not yet logged';
    return CoachReply(
      tag: '7-day summary',
      message:
          'Over the past 7 days (${ctx.weeklyLoggedDays} active days logged), your averages are ${ctx.weeklyAvgCalories} kcal/day, ${ctx.weeklyAvgProtein.round()}g protein/day, ${(ctx.weeklyAvgWaterMl / 1000).toStringAsFixed(1)} L water/day, and $sleepStr sleep.',
    );
  }
}

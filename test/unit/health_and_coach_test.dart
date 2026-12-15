import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/core/models/core_models.dart';
import 'package:lifeos_app/core/services/coach_engine.dart';
import 'package:lifeos_app/core/services/health_calculator.dart';

void main() {
  group('HealthCalculator', () {
    test('calculates overnight sleep duration accurately', () {
      expect(
        HealthCalculator.calculateSleepDurationMin('22:45', '06:15'),
        450,
      );
      expect(
        HealthCalculator.calculateSleepDurationMin('00:30', '07:00'),
        390,
      );
    });

    test('formats durations and 12h times', () {
      expect(HealthCalculator.formatDuration(450), '7h 30m');
      expect(HealthCalculator.formatTime12h('06:45'), '6:45 AM');
      expect(HealthCalculator.formatTime12h('22:45'), '10:45 PM');
    });

    test('computes personalized calorie and protein targets', () {
      final now = DateTime.now().toIso8601String();
      final profile = UserProfile(
        name: 'Aarav Mehta',
        age: 29,
        heightCm: 172,
        currentWeightKg: 72,
        targetWeightKg: 66,
        gender: 'Male',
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
        outsideFoodFreq: 'Occasionally',
        calorieGoal: 1900,
        proteinGoalG: 78,
        carbsGoalG: 220,
        fatGoalG: 60,
        fiberGoalG: 28,
        stepGoal: 8500,
        activeMinGoal: 45,
        sleepGoalMin: 480,
        onboardingStep: 6,
        onboardingCompleted: true,
        createdAt: now,
        updatedAt: now,
      );
      final goals = [
        const UserGoal(
          id: 1,
          goalKey: 'lose_weight',
          label: 'Lose Weight',
          isActive: true,
        ),
      ];
      final targets = HealthCalculator.calculateTargets(profile, goals);
      expect(targets.calorieGoal, inInclusiveRange(1500, 2500));
      expect(targets.proteinGoalG, greaterThanOrEqualTo(70));
      expect(targets.stepGoal, 8500);
    });
  });

  group('CoachEngine', () {
    test('excludes allergens and non-vegetarian foods for vegetarian user', () {
      final now = DateTime.now().toIso8601String();
      final ctx = CoachContext(
        profile: UserProfile(
          name: 'Aarav Mehta',
          age: 29,
          heightCm: 172,
          currentWeightKg: 72,
          targetWeightKg: 66,
          workEnvironment: 'Work From Home',
          activityLevel: 'Moderately Active',
          wakeTime: '06:45',
          sleepTime: '22:45',
          workStartTime: '09:30',
          workEndTime: '18:00',
          breakfastTime: '08:15',
          lunchTime: '13:15',
          dinnerTime: '20:00',
          waterGoalMl: 2500,
          teaCoffeeFreq: '1–2 cups',
          outsideFoodFreq: 'Occasionally',
          calorieGoal: 1900,
          proteinGoalG: 78,
          carbsGoalG: 220,
          fatGoalG: 60,
          fiberGoalG: 28,
          stepGoal: 8500,
          activeMinGoal: 45,
          sleepGoalMin: 480,
          onboardingStep: 6,
          onboardingCompleted: true,
          createdAt: now,
          updatedAt: now,
        ),
        dietary: const DietaryPreferences(
          dietType: 'Vegetarian',
          allergies: 'Peanuts',
        ),
        goals: const [],
        todayCalories: 1200,
        todayProtein: 45,
        todayWaterMl: 1600,
        todaySteps: 6420,
        todayActiveMin: 34,
        todaySleepMin: 450,
        foods: const [
          FoodItem(
            id: 1,
            name: 'Kanda Poha',
            servingLabel: '1 bowl',
            calories: 250,
            proteinG: 5,
            carbsG: 45,
            fatG: 6,
            fiberG: 3,
            isCustom: false,
            dietTags: 'veg,vegan',
            allergenTags: 'peanuts',
          ),
          FoodItem(
            id: 2,
            name: 'Grilled Chicken Breast',
            servingLabel: '120g',
            calories: 198,
            proteinG: 36,
            carbsG: 0,
            fatG: 4,
            fiberG: 0,
            isCustom: false,
            dietTags: 'non_veg',
            allergenTags: '',
          ),
          FoodItem(
            id: 3,
            name: 'Paneer Bhurji / Grilled',
            servingLabel: '100g',
            calories: 265,
            proteinG: 18,
            carbsG: 3,
            fatG: 20,
            fiberG: 0.5,
            isCustom: false,
            dietTags: 'veg',
            allergenTags: 'dairy',
          ),
        ],
        weeklyAvgCalories: 1800,
        weeklyAvgProtein: 62,
        weeklyAvgWaterMl: 2100,
        weeklyAvgSleepMin: 445,
        weeklyLoggedDays: 5,
      );

      final reply = CoachEngine.respond('Suggest My Next Meal', ctx);
      expect(reply.message, contains('Paneer Bhurji'));
      expect(reply.message, isNot(contains('Chicken')));
      expect(reply.message, isNot(contains('Poha')));
    });
  });
}

class UserProfile {
  const UserProfile({
    this.id = 1,
    required this.name,
    required this.age,
    required this.heightCm,
    required this.currentWeightKg,
    required this.targetWeightKg,
    this.gender,
    required this.workEnvironment,
    required this.activityLevel,
    required this.wakeTime,
    required this.sleepTime,
    required this.workStartTime,
    required this.workEndTime,
    required this.breakfastTime,
    required this.lunchTime,
    required this.dinnerTime,
    required this.waterGoalMl,
    required this.teaCoffeeFreq,
    required this.outsideFoodFreq,
    this.healthConditions = '',
    this.medications = '',
    this.exerciseLimitations = '',
    required this.calorieGoal,
    required this.proteinGoalG,
    required this.carbsGoalG,
    required this.fatGoalG,
    required this.fiberGoalG,
    required this.stepGoal,
    required this.activeMinGoal,
    required this.sleepGoalMin,
    required this.onboardingStep,
    required this.onboardingCompleted,
    this.observationStartDate,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final int age;
  final double heightCm;
  final double currentWeightKg;
  final double targetWeightKg;
  final String? gender;
  final String workEnvironment;
  final String activityLevel;
  final String wakeTime;
  final String sleepTime;
  final String workStartTime;
  final String workEndTime;
  final String breakfastTime;
  final String lunchTime;
  final String dinnerTime;
  final int waterGoalMl;
  final String teaCoffeeFreq;
  final String outsideFoodFreq;
  final String healthConditions;
  final String medications;
  final String exerciseLimitations;
  final int calorieGoal;
  final int proteinGoalG;
  final int carbsGoalG;
  final int fatGoalG;
  final int fiberGoalG;
  final int stepGoal;
  final int activeMinGoal;
  final int sleepGoalMin;
  final int onboardingStep;
  final bool onboardingCompleted;
  final String? observationStartDate;
  final String createdAt;
  final String updatedAt;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'L';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      id: (map['id'] as int?) ?? 1,
      name: (map['name'] as String?) ?? 'Aarav Mehta',
      age: (map['age'] as int?) ?? 29,
      heightCm: (map['height_cm'] as num?)?.toDouble() ?? 172,
      currentWeightKg: (map['current_weight_kg'] as num?)?.toDouble() ?? 72,
      targetWeightKg: (map['target_weight_kg'] as num?)?.toDouble() ?? 66,
      gender: map['gender'] as String?,
      workEnvironment:
          (map['work_environment'] as String?) ?? 'Work From Home',
      activityLevel: (map['activity_level'] as String?) ??
          'Moderately Active (3–4 days/week)',
      wakeTime: (map['wake_time'] as String?) ?? '06:45',
      sleepTime: (map['sleep_time'] as String?) ?? '22:45',
      workStartTime: (map['work_start_time'] as String?) ?? '09:30',
      workEndTime: (map['work_end_time'] as String?) ?? '18:00',
      breakfastTime: (map['breakfast_time'] as String?) ?? '08:15',
      lunchTime: (map['lunch_time'] as String?) ?? '13:15',
      dinnerTime: (map['dinner_time'] as String?) ?? '20:00',
      waterGoalMl: (map['water_goal_ml'] as int?) ?? 2500,
      teaCoffeeFreq: (map['tea_coffee_freq'] as String?) ?? '1–2 cups per day',
      outsideFoodFreq: (map['outside_food_freq'] as String?) ??
          'Occasionally (1–2 times/week)',
      healthConditions: (map['health_conditions'] as String?) ?? '',
      medications: (map['medications'] as String?) ?? '',
      exerciseLimitations: (map['exercise_limitations'] as String?) ?? '',
      calorieGoal: (map['calorie_goal'] as int?) ?? 1900,
      proteinGoalG: (map['protein_goal_g'] as int?) ?? 78,
      carbsGoalG: (map['carbs_goal_g'] as int?) ?? 220,
      fatGoalG: (map['fat_goal_g'] as int?) ?? 60,
      fiberGoalG: (map['fiber_goal_g'] as int?) ?? 28,
      stepGoal: (map['step_goal'] as int?) ?? 8500,
      activeMinGoal: (map['active_min_goal'] as int?) ?? 45,
      sleepGoalMin: (map['sleep_goal_min'] as int?) ?? 480,
      onboardingStep: (map['onboarding_step'] as int?) ?? 1,
      onboardingCompleted: ((map['onboarding_completed'] as int?) ?? 0) == 1,
      observationStartDate: map['observation_start_date'] as String?,
      createdAt:
          (map['created_at'] as String?) ?? DateTime.now().toIso8601String(),
      updatedAt:
          (map['updated_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'age': age,
        'height_cm': heightCm,
        'current_weight_kg': currentWeightKg,
        'target_weight_kg': targetWeightKg,
        'gender': gender,
        'work_environment': workEnvironment,
        'activity_level': activityLevel,
        'wake_time': wakeTime,
        'sleep_time': sleepTime,
        'work_start_time': workStartTime,
        'work_end_time': workEndTime,
        'breakfast_time': breakfastTime,
        'lunch_time': lunchTime,
        'dinner_time': dinnerTime,
        'water_goal_ml': waterGoalMl,
        'tea_coffee_freq': teaCoffeeFreq,
        'outside_food_freq': outsideFoodFreq,
        'health_conditions': healthConditions,
        'medications': medications,
        'exercise_limitations': exerciseLimitations,
        'calorie_goal': calorieGoal,
        'protein_goal_g': proteinGoalG,
        'carbs_goal_g': carbsGoalG,
        'fat_goal_g': fatGoalG,
        'fiber_goal_g': fiberGoalG,
        'step_goal': stepGoal,
        'active_min_goal': activeMinGoal,
        'sleep_goal_min': sleepGoalMin,
        'onboarding_step': onboardingStep,
        'onboarding_completed': onboardingCompleted ? 1 : 0,
        'observation_start_date': observationStartDate,
        'created_at': createdAt,
        'updated_at': updatedAt,
      };

  UserProfile copyWith({
    String? name,
    int? age,
    double? heightCm,
    double? currentWeightKg,
    double? targetWeightKg,
    String? gender,
    String? workEnvironment,
    String? activityLevel,
    String? wakeTime,
    String? sleepTime,
    String? workStartTime,
    String? workEndTime,
    String? breakfastTime,
    String? lunchTime,
    String? dinnerTime,
    int? waterGoalMl,
    String? teaCoffeeFreq,
    String? outsideFoodFreq,
    String? healthConditions,
    String? medications,
    String? exerciseLimitations,
    int? calorieGoal,
    int? proteinGoalG,
    int? carbsGoalG,
    int? fatGoalG,
    int? fiberGoalG,
    int? stepGoal,
    int? activeMinGoal,
    int? sleepGoalMin,
    int? onboardingStep,
    bool? onboardingCompleted,
    String? observationStartDate,
    String? updatedAt,
  }) {
    return UserProfile(
      id: id,
      name: name ?? this.name,
      age: age ?? this.age,
      heightCm: heightCm ?? this.heightCm,
      currentWeightKg: currentWeightKg ?? this.currentWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      gender: gender ?? this.gender,
      workEnvironment: workEnvironment ?? this.workEnvironment,
      activityLevel: activityLevel ?? this.activityLevel,
      wakeTime: wakeTime ?? this.wakeTime,
      sleepTime: sleepTime ?? this.sleepTime,
      workStartTime: workStartTime ?? this.workStartTime,
      workEndTime: workEndTime ?? this.workEndTime,
      breakfastTime: breakfastTime ?? this.breakfastTime,
      lunchTime: lunchTime ?? this.lunchTime,
      dinnerTime: dinnerTime ?? this.dinnerTime,
      waterGoalMl: waterGoalMl ?? this.waterGoalMl,
      teaCoffeeFreq: teaCoffeeFreq ?? this.teaCoffeeFreq,
      outsideFoodFreq: outsideFoodFreq ?? this.outsideFoodFreq,
      healthConditions: healthConditions ?? this.healthConditions,
      medications: medications ?? this.medications,
      exerciseLimitations: exerciseLimitations ?? this.exerciseLimitations,
      calorieGoal: calorieGoal ?? this.calorieGoal,
      proteinGoalG: proteinGoalG ?? this.proteinGoalG,
      carbsGoalG: carbsGoalG ?? this.carbsGoalG,
      fatGoalG: fatGoalG ?? this.fatGoalG,
      fiberGoalG: fiberGoalG ?? this.fiberGoalG,
      stepGoal: stepGoal ?? this.stepGoal,
      activeMinGoal: activeMinGoal ?? this.activeMinGoal,
      sleepGoalMin: sleepGoalMin ?? this.sleepGoalMin,
      onboardingStep: onboardingStep ?? this.onboardingStep,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      observationStartDate: observationStartDate ?? this.observationStartDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now().toIso8601String(),
    );
  }
}

class UserGoal {
  const UserGoal({
    required this.id,
    required this.goalKey,
    required this.label,
    required this.isActive,
  });

  final int id;
  final String goalKey;
  final String label;
  final bool isActive;

  factory UserGoal.fromMap(Map<String, dynamic> map) => UserGoal(
        id: map['id'] as int,
        goalKey: map['goal_key'] as String,
        label: map['label'] as String,
        isActive: ((map['is_active'] as int?) ?? 0) == 1,
      );
}

class DietaryPreferences {
  const DietaryPreferences({
    required this.dietType,
    this.allergies = '',
    this.restrictions = '',
    this.dislikedFoods = '',
  });

  final String dietType;
  final String allergies;
  final String restrictions;
  final String dislikedFoods;

  List<String> get allergyList => allergies
      .split(',')
      .map((e) => e.trim().toLowerCase())
      .where((e) => e.isNotEmpty)
      .toList();

  factory DietaryPreferences.fromMap(Map<String, dynamic> map) =>
      DietaryPreferences(
        dietType: (map['diet_type'] as String?) ?? 'Vegetarian',
        allergies: (map['allergies'] as String?) ?? '',
        restrictions: (map['restrictions'] as String?) ?? '',
        dislikedFoods: (map['disliked_foods'] as String?) ?? '',
      );

  Map<String, dynamic> toMap() => {
        'id': 1,
        'diet_type': dietType,
        'allergies': allergies,
        'restrictions': restrictions,
        'disliked_foods': dislikedFoods,
      };
}

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.servingLabel,
    this.servingGrams,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.isCustom,
    this.dietTags = '',
    this.allergenTags = '',
  });

  final int id;
  final String name;
  final String servingLabel;
  final double? servingGrams;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final bool isCustom;
  final String dietTags;
  final String allergenTags;

  factory FoodItem.fromMap(Map<String, dynamic> map) => FoodItem(
        id: map['id'] as int,
        name: map['name'] as String,
        servingLabel: map['serving_label'] as String,
        servingGrams: (map['serving_grams'] as num?)?.toDouble(),
        calories: map['calories'] as int,
        proteinG: (map['protein_g'] as num).toDouble(),
        carbsG: (map['carbs_g'] as num?)?.toDouble() ?? 0,
        fatG: (map['fat_g'] as num?)?.toDouble() ?? 0,
        fiberG: (map['fiber_g'] as num?)?.toDouble() ?? 0,
        isCustom: ((map['is_custom'] as int?) ?? 0) == 1,
        dietTags: (map['diet_tags'] as String?) ?? '',
        allergenTags: (map['allergen_tags'] as String?) ?? '',
      );
}

class FoodLogEntry {
  const FoodLogEntry({
    required this.id,
    required this.dateIso,
    required this.mealType,
    this.foodId,
    required this.foodName,
    required this.servings,
    required this.servingLabel,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.loggedAt,
  });

  final int id;
  final String dateIso;
  final String mealType;
  final int? foodId;
  final String foodName;
  final double servings;
  final String servingLabel;
  final int calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final String loggedAt;

  factory FoodLogEntry.fromMap(Map<String, dynamic> map) => FoodLogEntry(
        id: map['id'] as int,
        dateIso: map['date_iso'] as String,
        mealType: map['meal_type'] as String,
        foodId: map['food_id'] as int?,
        foodName: map['food_name'] as String,
        servings: (map['servings'] as num).toDouble(),
        servingLabel: map['serving_label'] as String,
        calories: map['calories'] as int,
        proteinG: (map['protein_g'] as num).toDouble(),
        carbsG: (map['carbs_g'] as num?)?.toDouble() ?? 0,
        fatG: (map['fat_g'] as num?)?.toDouble() ?? 0,
        fiberG: (map['fiber_g'] as num?)?.toDouble() ?? 0,
        loggedAt: map['logged_at'] as String,
      );
}

class WaterLogEntry {
  const WaterLogEntry({
    required this.id,
    required this.dateIso,
    required this.amountMl,
    required this.loggedAt,
  });

  final int id;
  final String dateIso;
  final int amountMl;
  final String loggedAt;

  factory WaterLogEntry.fromMap(Map<String, dynamic> map) => WaterLogEntry(
        id: map['id'] as int,
        dateIso: map['date_iso'] as String,
        amountMl: map['amount_ml'] as int,
        loggedAt: map['logged_at'] as String,
      );
}

class SleepLogEntry {
  const SleepLogEntry({
    required this.id,
    required this.dateIso,
    required this.bedtimeIso,
    required this.wakeTimeIso,
    required this.durationMin,
    this.qualityNote = '',
    required this.loggedAt,
  });

  final int id;
  final String dateIso;
  final String bedtimeIso;
  final String wakeTimeIso;
  final int durationMin;
  final String qualityNote;
  final String loggedAt;

  factory SleepLogEntry.fromMap(Map<String, dynamic> map) => SleepLogEntry(
        id: map['id'] as int,
        dateIso: map['date_iso'] as String,
        bedtimeIso: map['bedtime_iso'] as String,
        wakeTimeIso: map['wake_time_iso'] as String,
        durationMin: map['duration_min'] as int,
        qualityNote: (map['quality_note'] as String?) ?? '',
        loggedAt: map['logged_at'] as String,
      );
}

class ActivityLogEntry {
  const ActivityLogEntry({
    required this.id,
    required this.dateIso,
    required this.title,
    required this.activityType,
    required this.durationMin,
    required this.steps,
    required this.distanceKm,
    required this.timeBucket,
    required this.loggedAt,
  });

  final int id;
  final String dateIso;
  final String title;
  final String activityType;
  final int durationMin;
  final int steps;
  final double distanceKm;
  final String timeBucket;
  final String loggedAt;

  factory ActivityLogEntry.fromMap(Map<String, dynamic> map) => ActivityLogEntry(
        id: map['id'] as int,
        dateIso: map['date_iso'] as String,
        title: map['title'] as String,
        activityType: map['activity_type'] as String,
        durationMin: map['duration_min'] as int,
        steps: (map['steps'] as int?) ?? 0,
        distanceKm: (map['distance_km'] as num?)?.toDouble() ?? 0,
        timeBucket: (map['time_bucket'] as String?) ?? '6P',
        loggedAt: map['logged_at'] as String,
      );
}

class DailyPlanItem {
  const DailyPlanItem({
    required this.id,
    required this.dateIso,
    required this.scheduledTime,
    required this.title,
    required this.category,
    required this.isCompleted,
    required this.isPriority,
    required this.sortOrder,
  });

  final int id;
  final String dateIso;
  final String scheduledTime;
  final String title;
  final String category;
  final bool isCompleted;
  final bool isPriority;
  final int sortOrder;

  factory DailyPlanItem.fromMap(Map<String, dynamic> map) => DailyPlanItem(
        id: map['id'] as int,
        dateIso: map['date_iso'] as String,
        scheduledTime: map['scheduled_time'] as String,
        title: map['title'] as String,
        category: map['category'] as String,
        isCompleted: ((map['is_completed'] as int?) ?? 0) == 1,
        isPriority: ((map['is_priority'] as int?) ?? 0) == 1,
        sortOrder: (map['sort_order'] as int?) ?? 0,
      );
}

class CoachMessage {
  const CoachMessage({
    required this.id,
    required this.sender,
    this.tag,
    required this.messageText,
    required this.createdAt,
  });

  final int id;
  final String sender; // 'user' | 'coach'
  final String? tag;
  final String messageText;
  final String createdAt;

  factory CoachMessage.fromMap(Map<String, dynamic> map) => CoachMessage(
        id: map['id'] as int,
        sender: map['sender'] as String,
        tag: map['tag'] as String?,
        messageText: map['message_text'] as String,
        createdAt: map['created_at'] as String,
      );
}

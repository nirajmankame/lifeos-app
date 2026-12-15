import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:sqflite/sqflite.dart';
import 'db_tables.dart';

abstract final class SeedLoader {
  static Future<void> ensureSeeded(
    Database db, {
    bool useAssetBundle = true,
  }) async {
    await ensureDefaultsOnly(db);

    final count = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.foodCatalog}'),
        ) ??
        0;
    if (count > 0) return;

    List<dynamic> items;
    if (useAssetBundle) {
      try {
        final raw =
            await rootBundle.loadString('assets/data/indian_food_seed.json');
        items = jsonDecode(raw) as List<dynamic>;
      } catch (_) {
        items = _fallbackFoods;
      }
    } else {
      items = _fallbackFoods;
    }

    final now = DateTime.now().toIso8601String();
    final batch = db.batch();
    for (final raw in items) {
      final item = raw as Map<String, dynamic>;
      batch.insert(DbTables.foodCatalog, {
        'name': item['name'],
        'serving_label': item['serving_label'],
        'serving_grams': (item['serving_grams'] as num?)?.toDouble(),
        'calories': item['calories'],
        'protein_g': (item['protein_g'] as num).toDouble(),
        'carbs_g': (item['carbs_g'] as num?)?.toDouble() ?? 0.0,
        'fat_g': (item['fat_g'] as num?)?.toDouble() ?? 0.0,
        'fiber_g': (item['fiber_g'] as num?)?.toDouble() ?? 0.0,
        'is_custom': 0,
        'diet_tags': item['diet_tags'] ?? '',
        'allergen_tags': item['allergen_tags'] ?? '',
        'created_at': now,
      });
    }
    await batch.commit(noResult: true);
  }

  static Future<void> ensureDefaultsOnly(Database db) async {
    final now = DateTime.now().toIso8601String();
    final profileCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.userProfile}'),
        ) ??
        0;
    if (profileCount == 0) {
      await db.insert(DbTables.userProfile, {
        'id': 1,
        'name': 'Aarav Mehta',
        'age': 29,
        'height_cm': 172.0,
        'current_weight_kg': 72.0,
        'target_weight_kg': 66.0,
        'gender': 'Female',
        'work_environment': 'Work From Home',
        'activity_level': 'Moderately Active (3–4 days/week)',
        'wake_time': '06:45',
        'sleep_time': '22:45',
        'work_start_time': '09:30',
        'work_end_time': '18:00',
        'breakfast_time': '08:15',
        'lunch_time': '13:15',
        'dinner_time': '20:00',
        'water_goal_ml': 2500,
        'tea_coffee_freq': '1–2 cups per day',
        'outside_food_freq': 'Occasionally (1–2 times/week)',
        'calorie_goal': 1900,
        'protein_goal_g': 78,
        'carbs_goal_g': 220,
        'fat_goal_g': 60,
        'fiber_goal_g': 28,
        'step_goal': 8500,
        'active_min_goal': 45,
        'sleep_goal_min': 480,
        'onboarding_step': 1,
        'onboarding_completed': 0,
        'created_at': now,
        'updated_at': now,
      });
    }

    final dietCount = Sqflite.firstIntValue(
          await db.rawQuery(
              'SELECT COUNT(*) FROM ${DbTables.dietaryPreferences}'),
        ) ??
        0;
    if (dietCount == 0) {
      await db.insert(DbTables.dietaryPreferences, {
        'id': 1,
        'diet_type': 'Vegetarian',
        'allergies': 'Peanuts',
        'restrictions': '',
        'disliked_foods': '',
      });
    }

    final goalCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.userGoals}'),
        ) ??
        0;
    if (goalCount == 0) {
      final defaultGoals = [
        ('lose_weight', 'Lose Weight', 1),
        ('gain_weight', 'Gain Weight', 0),
        ('build_muscle', 'Build Muscle', 0),
        ('improve_fitness', 'Improve Fitness', 0),
        ('maintain_health', 'Maintain Health', 0),
        ('improve_energy', 'Improve Energy', 1),
      ];
      final batch = db.batch();
      for (final g in defaultGoals) {
        batch.insert(DbTables.userGoals, {
          'goal_key': g.$1,
          'label': g.$2,
          'is_active': g.$3,
        });
      }
      await batch.commit(noResult: true);
    }

    final msgCount = Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM ${DbTables.coachMessages}'),
        ) ??
        0;
    if (msgCount == 0) {
      await db.insert(DbTables.coachMessages, {
        'sender': 'coach',
        'tag': null,
        'message_text':
            "Hi! I'm your LIFEOS health coach. How can I help you today?",
        'created_at': now,
      });
    }
  }

  static const List<Map<String, dynamic>> _fallbackFoods = [
    {
      'name': 'Chapati / Roti',
      'serving_label': '1 medium, 35g',
      'serving_grams': 35,
      'calories': 104,
      'protein_g': 3.0,
      'carbs_g': 20.0,
      'fat_g': 1.5,
      'fiber_g': 2.8,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': 'gluten,wheat',
    },
    {
      'name': 'Dal Tadka',
      'serving_label': '1 katori, 150g',
      'serving_grams': 150,
      'calories': 165,
      'protein_g': 9.0,
      'carbs_g': 22.0,
      'fat_g': 4.5,
      'fiber_g': 5.2,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': '',
    },
    {
      'name': 'Steamed Rice',
      'serving_label': '1 katori, 150g',
      'serving_grams': 150,
      'calories': 195,
      'protein_g': 4.0,
      'carbs_g': 42.0,
      'fat_g': 0.4,
      'fiber_g': 0.6,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': '',
    },
    {
      'name': 'Kanda Poha',
      'serving_label': '1 bowl, 180g',
      'serving_grams': 180,
      'calories': 250,
      'protein_g': 5.0,
      'carbs_g': 45.0,
      'fat_g': 6.0,
      'fiber_g': 3.0,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': 'peanuts',
    },
    {
      'name': 'Vegetable Upma',
      'serving_label': '1 bowl, 180g',
      'serving_grams': 180,
      'calories': 230,
      'protein_g': 6.0,
      'carbs_g': 38.0,
      'fat_g': 6.0,
      'fiber_g': 3.5,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': 'gluten',
    },
    {
      'name': 'Idli',
      'serving_label': '2 pieces, 120g',
      'serving_grams': 120,
      'calories': 156,
      'protein_g': 5.0,
      'carbs_g': 32.0,
      'fat_g': 0.6,
      'fiber_g': 1.8,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': '',
    },
    {
      'name': 'Plain Dosa',
      'serving_label': '1 medium, 100g',
      'serving_grams': 100,
      'calories': 168,
      'protein_g': 4.0,
      'carbs_g': 28.0,
      'fat_g': 4.0,
      'fiber_g': 1.6,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': '',
    },
    {
      'name': 'Paneer Bhurji / Grilled',
      'serving_label': '100g',
      'serving_grams': 100,
      'calories': 265,
      'protein_g': 18.0,
      'carbs_g': 3.0,
      'fat_g': 20.0,
      'fiber_g': 0.5,
      'diet_tags': 'veg,eggetarian',
      'allergen_tags': 'dairy',
    },
    {
      'name': 'Moong Sprouts Salad',
      'serving_label': '1 bowl, 100g',
      'serving_grams': 100,
      'calories': 110,
      'protein_g': 8.0,
      'carbs_g': 18.0,
      'fat_g': 0.5,
      'fiber_g': 5.5,
      'diet_tags': 'veg,vegan,eggetarian',
      'allergen_tags': '',
    },
  ];
}

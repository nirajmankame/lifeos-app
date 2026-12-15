/// SQLite table and column constants for LIFEOS offline-first storage.
abstract final class DbTables {
  static const String userProfile = 'user_profile';
  static const String userGoals = 'user_goals';
  static const String dietaryPreferences = 'dietary_preferences';
  static const String foodCatalog = 'food_catalog';
  static const String foodLogs = 'food_logs';
  static const String waterLogs = 'water_logs';
  static const String sleepLogs = 'sleep_logs';
  static const String activityLogs = 'activity_logs';
  static const String dailyStepSnapshots = 'daily_step_snapshots';
  static const String weightLogs = 'weight_logs';
  static const String dailyPlanItems = 'daily_plan_items';
  static const String coachMessages = 'coach_messages';
  static const String syncQueue = 'sync_queue';
  static const String appSettings = 'app_settings';
}

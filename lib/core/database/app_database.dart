import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'db_tables.dart';
import 'seed_loader.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();

  static const int _dbVersion = 1;
  static const String _dbName = 'lifeos.db';

  Database? _db;
  Future<Database>? _opening;

  Future<Database> get database {
    if (_db != null && _db!.isOpen) return Future.value(_db!);
    _opening ??= _openDefault();
    return _opening!;
  }

  Future<Database> _openDefault() async {
    try {
      final dbDir = await getDatabasesPath();
      final path = p.join(dbDir, _dbName);
      _db = await openDatabase(
        path,
        version: _dbVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      );
      await SeedLoader.ensureSeeded(_db!);
      return _db!;
    } finally {
      _opening = null;
    }
  }

  /// Opens an isolated in-memory SQLite database for automated tests.
  Future<Database> initForTest({bool seed = true}) async {
    _opening = null;
    _db = await openDatabase(
      inMemoryDatabasePath,
      version: _dbVersion,
      onCreate: _onCreate,
    );
    if (seed) {
      await SeedLoader.ensureSeeded(_db!, useAssetBundle: false);
    }
    return _db!;
  }

  Future<void> close() async {
    _opening = null;
    if (_db != null && _db!.isOpen) {
      await _db!.close();
    }
    _db = null;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${DbTables.userProfile} (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL DEFAULT 'Aarav Mehta',
        age INTEGER NOT NULL DEFAULT 29,
        height_cm REAL NOT NULL DEFAULT 172,
        current_weight_kg REAL NOT NULL DEFAULT 72,
        target_weight_kg REAL NOT NULL DEFAULT 66,
        gender TEXT DEFAULT 'Prefer not to say',
        work_environment TEXT NOT NULL DEFAULT 'Work From Home',
        activity_level TEXT NOT NULL DEFAULT 'Moderately Active (3–4 days/week)',
        wake_time TEXT NOT NULL DEFAULT '06:45',
        sleep_time TEXT NOT NULL DEFAULT '22:45',
        work_start_time TEXT NOT NULL DEFAULT '09:30',
        work_end_time TEXT NOT NULL DEFAULT '18:00',
        breakfast_time TEXT NOT NULL DEFAULT '08:15',
        lunch_time TEXT NOT NULL DEFAULT '13:15',
        dinner_time TEXT NOT NULL DEFAULT '20:00',
        water_goal_ml INTEGER NOT NULL DEFAULT 2500,
        tea_coffee_freq TEXT DEFAULT '1–2 cups per day',
        outside_food_freq TEXT DEFAULT 'Occasionally (1–2 times/week)',
        health_conditions TEXT DEFAULT '',
        medications TEXT DEFAULT '',
        exercise_limitations TEXT DEFAULT '',
        calorie_goal INTEGER NOT NULL DEFAULT 1900,
        protein_goal_g INTEGER NOT NULL DEFAULT 78,
        carbs_goal_g INTEGER NOT NULL DEFAULT 220,
        fat_goal_g INTEGER NOT NULL DEFAULT 60,
        fiber_goal_g INTEGER NOT NULL DEFAULT 28,
        step_goal INTEGER NOT NULL DEFAULT 8500,
        active_min_goal INTEGER NOT NULL DEFAULT 45,
        sleep_goal_min INTEGER NOT NULL DEFAULT 480,
        onboarding_step INTEGER NOT NULL DEFAULT 1,
        onboarding_completed INTEGER NOT NULL DEFAULT 0,
        observation_start_date TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.userGoals} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        goal_key TEXT UNIQUE NOT NULL,
        label TEXT NOT NULL,
        is_active INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.dietaryPreferences} (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        diet_type TEXT NOT NULL DEFAULT 'Vegetarian',
        allergies TEXT DEFAULT '',
        restrictions TEXT DEFAULT '',
        disliked_foods TEXT DEFAULT ''
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.foodCatalog} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        serving_label TEXT NOT NULL,
        serving_grams REAL,
        calories INTEGER NOT NULL,
        protein_g REAL NOT NULL,
        carbs_g REAL NOT NULL DEFAULT 0,
        fat_g REAL NOT NULL DEFAULT 0,
        fiber_g REAL NOT NULL DEFAULT 0,
        is_custom INTEGER NOT NULL DEFAULT 0,
        diet_tags TEXT DEFAULT '',
        allergen_tags TEXT DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.foodLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        meal_type TEXT NOT NULL,
        food_id INTEGER,
        food_name TEXT NOT NULL,
        servings REAL NOT NULL DEFAULT 1.0,
        serving_label TEXT NOT NULL,
        calories INTEGER NOT NULL,
        protein_g REAL NOT NULL,
        carbs_g REAL NOT NULL DEFAULT 0,
        fat_g REAL NOT NULL DEFAULT 0,
        fiber_g REAL NOT NULL DEFAULT 0,
        logged_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_food_logs_date ON ${DbTables.foodLogs}(date_iso)');

    await db.execute('''
      CREATE TABLE ${DbTables.waterLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        amount_ml INTEGER NOT NULL,
        logged_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_water_logs_date ON ${DbTables.waterLogs}(date_iso)');

    await db.execute('''
      CREATE TABLE ${DbTables.sleepLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        bedtime_iso TEXT NOT NULL,
        wake_time_iso TEXT NOT NULL,
        duration_min INTEGER NOT NULL,
        quality_note TEXT DEFAULT '',
        logged_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_sleep_logs_date ON ${DbTables.sleepLogs}(date_iso)');

    await db.execute('''
      CREATE TABLE ${DbTables.activityLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        title TEXT NOT NULL,
        activity_type TEXT NOT NULL,
        duration_min INTEGER NOT NULL,
        steps INTEGER NOT NULL DEFAULT 0,
        distance_km REAL NOT NULL DEFAULT 0,
        time_bucket TEXT NOT NULL,
        logged_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_activity_logs_date ON ${DbTables.activityLogs}(date_iso)');

    await db.execute('''
      CREATE TABLE ${DbTables.dailyStepSnapshots} (
        date_iso TEXT PRIMARY KEY,
        sensor_steps INTEGER NOT NULL DEFAULT 0,
        manual_steps INTEGER NOT NULL DEFAULT 0,
        total_steps INTEGER NOT NULL DEFAULT 0,
        distance_km REAL NOT NULL DEFAULT 0,
        active_min INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.weightLogs} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        weight_kg REAL NOT NULL,
        note TEXT DEFAULT '',
        logged_at TEXT NOT NULL,
        sync_status TEXT NOT NULL DEFAULT 'pending'
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.dailyPlanItems} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date_iso TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        is_completed INTEGER NOT NULL DEFAULT 0,
        is_priority INTEGER NOT NULL DEFAULT 0,
        sort_order INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_daily_plan_date ON ${DbTables.dailyPlanItems}(date_iso)');

    await db.execute('''
      CREATE TABLE ${DbTables.coachMessages} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sender TEXT NOT NULL,
        tag TEXT,
        message_text TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.syncQueue} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        entity_table TEXT NOT NULL,
        entity_id INTEGER NOT NULL,
        operation TEXT NOT NULL,
        payload_json TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        retry_count INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${DbTables.appSettings} (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Reserved for future schema migrations.
  }

  /// Clears all user data while preserving the seeded food catalog.
  Future<void> resetAllUserData() async {
    final db = await database;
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
      await txn.delete(DbTables.syncQueue);
      await txn.delete(DbTables.appSettings);
      await txn.delete(DbTables.foodCatalog, where: 'is_custom = 1');
    });
    await SeedLoader.ensureDefaultsOnly(db);
  }
}

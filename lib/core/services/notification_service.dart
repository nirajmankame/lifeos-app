import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Offline-first Android local reminder scheduler.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);
      _initialized = true;
    } catch (_) {
      // Safe no-op in unit tests / unsupported platforms.
    }
  }

  Future<void> requestPermissionIfNeeded() async {
    if (!_initialized) return;
    try {
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
    } catch (_) {}
  }

  Future<void> scheduleDailyWellnessReminders({
    required bool enabled,
    required String wakeTime,
    required String lunchTime,
    required String dinnerTime,
    required String sleepTime,
  }) async {
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
      if (!enabled) return;

      await _scheduleDaily(
        id: 101,
        title: 'Morning Hydration',
        body: 'Start your morning with a refreshing glass of water.',
        hhmm: wakeTime,
      );
      await _scheduleDaily(
        id: 102,
        title: 'Lunch Check-In',
        body: 'Log your lunch to stay on top of your daily protein goal.',
        hhmm: lunchTime,
      );
      await _scheduleDaily(
        id: 103,
        title: 'Evening Walk & Dinner',
        body: 'A short walk before dinner supports steady energy.',
        hhmm: dinnerTime,
      );
      await _scheduleDaily(
        id: 104,
        title: 'Wind Down for Sleep',
        body: 'Time to prepare for restful sleep.',
        hhmm: sleepTime,
      );
    } catch (_) {}
  }

  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required String hhmm,
  }) async {
    final parts = hhmm.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = int.tryParse(parts[1]) ?? 0;

    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'lifeos_daily_reminders',
        'LIFEOS Daily Wellness Reminders',
        channelDescription: 'Calm hydration, meal, movement, and sleep nudges.',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
    );

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduled,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }
}

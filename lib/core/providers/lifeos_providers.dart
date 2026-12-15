import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/lifeos_repository.dart';
import '../models/core_models.dart';
import '../services/coach_engine.dart';
import '../services/health_calculator.dart';
import '../services/sync_service.dart';

final repositoryProvider = Provider<LifeosRepository>((ref) {
  return LifeosRepository();
});

/// Bump this counter whenever local SQLite data changes so dependent
/// FutureProviders refresh cleanly and deterministically.
final dataRefreshProvider = StateProvider<int>((ref) => 0);

final todayIsoProvider = Provider<String>((ref) {
  return HealthCalculator.toDateIso(DateTime.now());
});

final userProfileProvider = FutureProvider<UserProfile>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getProfile();
});

final userGoalsProvider = FutureProvider<List<UserGoal>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getGoals();
});

final dietaryPreferencesProvider =
    FutureProvider<DietaryPreferences>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getDietaryPreferences();
});

final todaySummaryProvider = FutureProvider<DayMetricsSummary>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  return ref.read(repositoryProvider).getDaySummary(dateIso);
});

final dailyPlanProvider = FutureProvider<List<DailyPlanItem>>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  return ref.read(repositoryProvider).getDailyPlanItems(dateIso);
});

final weeklyActivityChartProvider =
    FutureProvider<List<({String label, int value})>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getLast7DaysActivityMinutes(DateTime.now());
});

final weeklySleepChartProvider =
    FutureProvider<List<({String label, int durationMin})>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getLast7DaysSleep(DateTime.now());
});

final waterLogsTodayProvider = FutureProvider<List<WaterLogEntry>>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  return ref.read(repositoryProvider).getWaterLogsForDate(dateIso);
});

final sleepLogsProvider = FutureProvider<List<SleepLogEntry>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getRecentSleepLogs();
});

final activityLogsProvider =
    FutureProvider<List<ActivityLogEntry>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getActivityLogs();
});

final todayActivityLogsProvider =
    FutureProvider<List<ActivityLogEntry>>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  return ref.read(repositoryProvider).getActivityLogsForDate(dateIso);
});

final foodLogsTodayProvider = FutureProvider<List<FoodLogEntry>>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  return ref.read(repositoryProvider).getFoodLogsForDate(dateIso);
});

final foodSearchQueryProvider = StateProvider<String>((ref) => '');

final foodCatalogProvider = FutureProvider<List<FoodItem>>((ref) async {
  ref.watch(dataRefreshProvider);
  final q = ref.watch(foodSearchQueryProvider);
  return ref.read(repositoryProvider).searchFoods(q);
});

final weeklyReportProvider = FutureProvider<WeeklyReportSummary>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getWeeklyReport(DateTime.now());
});

final coachMessagesProvider = FutureProvider<List<CoachMessage>>((ref) async {
  ref.watch(dataRefreshProvider);
  return ref.read(repositoryProvider).getCoachMessages();
});

final coachDailyInsightProvider = FutureProvider<String>((ref) async {
  ref.watch(dataRefreshProvider);
  final dateIso = ref.watch(todayIsoProvider);
  final ctx = await ref.read(repositoryProvider).buildCoachContext(dateIso);
  return CoachEngine.buildDailyInsight(ctx);
});

final syncStatusProvider = FutureProvider<SyncStatusSnapshot>((ref) async {
  ref.watch(dataRefreshProvider);
  return SyncService.instance.getStatus();
});

final mainTabIndexProvider = StateProvider<int>((ref) => 0);

void invalidateLifeosData(WidgetRef ref) {
  ref.read(dataRefreshProvider.notifier).state++;
}

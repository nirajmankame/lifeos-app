import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/quick_log_sheets.dart';
import '../../sleep/presentation/sleep_tracker_screen.dart';

class ActivityTrackerScreen extends ConsumerWidget {
  const ActivityTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final summary = ref.watch(todaySummaryProvider).valueOrNull;
    final todayActivities =
        ref.watch(todayActivityLogsProvider).valueOrNull ?? const [];
    final allActivities =
        ref.watch(activityLogsProvider).valueOrNull ?? const [];
    final weeklyBars =
        ref.watch(weeklyActivityChartProvider).valueOrNull ?? const [];

    final steps = summary?.steps ?? 0;
    final stepGoal = profile?.stepGoal ?? 8500;
    final stepPct = stepGoal > 0 ? ((steps / stepGoal) * 100).round() : 0;
    final distanceKm = summary?.distanceKm ?? 0.0;
    final activeMin = summary?.activeMin ?? 0;
    final activeGoal = profile?.activeMinGoal ?? 45;
    final activeLeft = math.max(0, activeGoal - activeMin);
    final exerciseMin = summary?.exerciseMin ?? 0;

    final fmt = NumberFormat.decimalPattern();

    const buckets = ['7A', '10A', '1P', '4P', '6P', '9P'];
    final bucketMinutes = <String, int>{for (final b in buckets) b: 0};
    for (final a in todayActivities) {
      bucketMinutes[a.timeBucket] =
          (bucketMinutes[a.timeBucket] ?? 0) + a.durationMin;
    }
    final maxBucket =
        bucketMinutes.values.fold<int>(20, (m, v) => math.max(m, v));

    final weeklyActiveMins =
        weeklyBars.fold<int>(0, (sum, e) => sum + e.value);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Daily Movement', style: AppTypography.labelMd),
                      Text(
                        'Stay Active',
                        style: AppTypography.headlineLg,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Sleep Tracker',
                      onPressed: () => Navigator.of(context).push(
                        LifeosPageRoute(
                            builder: (_) => const SleepTrackerScreen()),
                      ),
                      icon: const Icon(Icons.bedtime_outlined,
                          color: AppColors.primary),
                    ),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.onPrimary,
                        shape: const StadiumBorder(),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                          vertical: AppSpacing.sm,
                        ),
                      ),
                      onPressed: () =>
                          QuickLogSheets.showAddActivitySheet(context, ref),
                      icon: const Icon(Icons.add, size: 18),
                      label: Text(
                        'Add Activity',
                        style: AppTypography.labelMd.copyWith(
                          color: AppColors.onPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // 4 Core Activity Metric Cards
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 1.28,
              children: [
                LifeosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Steps', style: AppTypography.labelMd),
                          Icon(Icons.directions_walk,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                      LifeosAnimatedIntCounter(
                        value: steps,
                        formatter: fmt.format,
                        style: AppTypography.headlineMd,
                      ),
                      Text(
                        '$stepPct% of ${fmt.format(stepGoal)}',
                        style: AppTypography.labelMd.tabular
                            .copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
                LifeosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Distance', style: AppTypography.labelMd),
                          Icon(Icons.route,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                      Text(
                        '${distanceKm.toStringAsFixed(1)} km',
                        style: AppTypography.headlineMd.tabular,
                      ),
                      const Text('Walking today', style: AppTypography.labelMd),
                    ],
                  ),
                ),
                LifeosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              'Active Minutes',
                              style: AppTypography.labelMd,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.bolt,
                              size: 18, color: AppColors.accentOrange),
                        ],
                      ),
                      Text(
                        '$activeMin min',
                        style: AppTypography.headlineMd.tabular,
                      ),
                      Text(
                        activeLeft == 0
                            ? 'Daily goal reached!'
                            : '$activeLeft min to goal',
                        style: AppTypography.labelMd.tabular
                            .copyWith(color: AppColors.accentOrange),
                      ),
                    ],
                  ),
                ),
                LifeosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Exercise', style: AppTypography.labelMd),
                          Icon(Icons.fitness_center,
                              size: 18, color: AppColors.primary),
                        ],
                      ),
                      Text(
                        '$exerciseMin min',
                        style: AppTypography.headlineMd.tabular,
                      ),
                      Text(
                        todayActivities.isNotEmpty
                            ? todayActivities.first.title
                            : 'No session yet',
                        style: AppTypography.labelMd,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Daily Activity Chart
            LifeosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Daily Activity Chart',
                          style: AppTypography.titleMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Text('6 AM – 9 PM', style: AppTypography.labelMd),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LifeosWeeklyBarChart(
                    items: buckets.map((b) {
                      final mins = bucketMinutes[b] ?? 0;
                      final isEveningHighlight = b == '6P' && mins > 0;
                      return BarChartDatum(
                        label: b,
                        fraction: mins == 0 ? 0.14 : mins / maxBucket,
                        color: mins == 0
                            ? AppColors.surfaceSubtle
                            : isEveningHighlight
                                ? AppColors.accentOrange
                                : AppColors.primary,
                        highlightLabel: isEveningHighlight,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Weekly Activity Summary
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primaryTint,
                borderRadius: AppRadii.lgAll,
                border: Border.all(color: AppColors.outlineSubtle),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Weekly Summary',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.primary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '$weeklyActiveMins active mins · ${fmt.format(steps)} steps today',
                          style: AppTypography.bodyMd.tabular,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  const Icon(Icons.trending_up,
                      size: 24, color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Exercise History
            LifeosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Exercise History', style: AppTypography.titleMd),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  const SizedBox(height: AppSpacing.md),
                  if (allActivities.isEmpty)
                    Text(
                      'No exercises logged yet. Tap Add Activity above.',
                      style: AppTypography.bodyMd
                          .copyWith(color: AppColors.onSurfaceMuted),
                    )
                  else
                    for (final item in allActivities)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.md),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: item.activityType == 'walk'
                                          ? AppColors.accentTint
                                          : AppColors.primaryTint,
                                      borderRadius: AppRadii.smAll,
                                    ),
                                    child: Icon(
                                      item.activityType == 'walk'
                                          ? Icons.directions_walk
                                          : Icons.self_improvement,
                                      size: 18,
                                      color: item.activityType == 'walk'
                                          ? AppColors.accentOrange
                                          : AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.title,
                                          style: AppTypography.bodyMd,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          '${item.dateIso} · ${HealthCalculator.formatIsoTime12h(item.loggedAt)}',
                                          style: AppTypography.labelMd.tabular,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  '${item.durationMin} min',
                                  style: AppTypography.labelMd.tabular
                                      .copyWith(color: AppColors.primary),
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                InkWell(
                                  onTap: () async {
                                    await ref
                                        .read(repositoryProvider)
                                        .deleteActivityLog(
                                            item.id, item.dateIso);
                                    invalidateLifeosData(ref);
                                  },
                                  child: const Icon(
                                    Icons.close,
                                    size: 16,
                                    color: AppColors.onSurfaceMuted,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

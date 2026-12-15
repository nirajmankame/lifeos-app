import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_feedback.dart';
import '../../../core/widgets/lifeos_shimmer.dart';
import '../../../core/widgets/quick_log_sheets.dart';
import '../../sleep/presentation/sleep_tracker_screen.dart';
import '../../water/presentation/water_tracker_screen.dart';
import 'weekly_health_report_screen.dart';

class MainHomeDashboardScreen extends ConsumerStatefulWidget {
  const MainHomeDashboardScreen({super.key});

  @override
  ConsumerState<MainHomeDashboardScreen> createState() =>
      _MainHomeDashboardScreenState();
}

class _MainHomeDashboardScreenState
    extends ConsumerState<MainHomeDashboardScreen> {
  bool _previewEmpty = false;

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);
    final summaryAsync = ref.watch(todaySummaryProvider);
    final planAsync = ref.watch(dailyPlanProvider);
    final weeklyAsync = ref.watch(weeklyActivityChartProvider);
    final insightAsync = ref.watch(coachDailyInsightProvider);
    final syncAsync = ref.watch(syncStatusProvider);

    final profile = profileAsync.valueOrNull;
    final summary = summaryAsync.valueOrNull;
    final plan = planAsync.valueOrNull ?? const [];
    final sync = syncAsync.valueOrNull;

    final now = DateTime.now();
    final dateHeader = DateFormat('EEEE, MMM d').format(now);
    final greeting =
        '${_greetingForHour(now.hour)}, ${profile?.firstName ?? 'Aarav'}';

    final showEmpty =
        _previewEmpty || (summary != null && !summary.hasAnyLog);

    final priorities = plan.where((i) => i.isPriority).toList();
    final doneCount = plan.where((i) => i.isCompleted).length;
    final firstPendingIdx = plan.indexWhere((i) => !i.isCompleted);

    final hasPendingNudges = summary == null ||
        summary.waterMl < (profile?.waterGoalMl ?? 2500) ||
        summary.proteinG < (profile?.proteinGoalG ?? 78) ||
        summary.activeMin < (profile?.activeMinGoal ?? 45);

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: AppColors.surfaceCard,
        onRefresh: () async => invalidateLifeosData(ref),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(dateHeader,
                            style: AppTypography.labelMd.tabular),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          greeting,
                          style: AppTypography.headlineLg,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      LifeosIconButton(
                        icon: Icons.notifications_outlined,
                        tooltip: 'Reminders',
                        showBadgeDot: hasPendingNudges,
                        onPressed: () => _showNotificationsSheet(
                            context, ref, profile, summary),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      LifeosIconButton(
                        icon: Icons.person_outline,
                        tooltip: 'Profile',
                        backgroundColor: AppColors.primaryGreen,
                        borderColor: AppColors.softMint.withValues(alpha: 0.3),
                        iconColor: AppColors.onPrimaryGreen,
                        onPressed: () => ref
                            .read(mainTabIndexProvider.notifier)
                            .state = 4,
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Offline & Sync Status Bar
              LifeosOfflineSyncBar(
                isOnline: sync?.isOnline ?? false,
                pendingCount: sync?.pendingCount ?? 0,
                lastSyncedLabel: sync?.lastSyncedLabel ?? 'Local Only',
              ),
              const SizedBox(height: AppSpacing.xl),

              // Quick Actions
              const Text('Quick Actions', style: AppTypography.titleMd),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: LifeosQuickActionTile(
                      icon: Icons.restaurant,
                      label: 'Add Food',
                      onTap: () => QuickLogSheets.showLogFoodSheet(context, ref),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: LifeosQuickActionTile(
                      icon: Icons.water_drop,
                      label: 'Add Water',
                      onTap: () => Navigator.of(context).push(
                        LifeosPageRoute(
                            builder: (_) => const WaterTrackerScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: LifeosQuickActionTile(
                      icon: Icons.directions_run,
                      label: 'Activity',
                      isAccent: true,
                      onTap: () =>
                          QuickLogSheets.showAddActivitySheet(context, ref),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: LifeosQuickActionTile(
                      icon: Icons.bedtime,
                      label: 'Log Sleep',
                      onTap: () => Navigator.of(context).push(
                        LifeosPageRoute(
                            builder: (_) => const SleepTrackerScreen()),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Main Health Summary Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Text(
                      'Your Health Today',
                      style: AppTypography.titleLg,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: AppColors.surfaceCard,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: AppRadii.fullAll,
                        side:
                            const BorderSide(color: AppColors.outlineSubtle),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.xs,
                      ),
                    ),
                    onPressed: () =>
                        setState(() => _previewEmpty = !_previewEmpty),
                    child: Text(
                      _previewEmpty ? 'Show Live Data' : 'Preview Empty State',
                      style: AppTypography.labelMd
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // 6 Health Metric Cards / Loading / Error / Empty State
              AnimatedSwitcher(
                duration: AppMotion.resolve(
                    context, const Duration(milliseconds: 260)),
                child: summaryAsync.hasError && summary == null
                    ? LifeosErrorBanner(
                        message: 'Could not load today’s health metrics.',
                        onRetry: () => invalidateLifeosData(ref),
                      )
                    : summaryAsync.isLoading && summary == null
                        ? const LifeosDashboardSkeleton()
                    : showEmpty
                        ? LifeosCard(
                            padding: const EdgeInsets.all(AppSpacing.xl),
                            child: Column(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: const BoxDecoration(
                                    color: AppColors.primaryTint,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.edit_note,
                                    size: 24,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                const Text(
                                  'No habits logged yet today',
                                  style: AppTypography.titleMd,
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  'Log your first meal, glass of water, or walk to see your daily summary come alive.',
                                  style: AppTypography.bodyMd.copyWith(
                                      color: AppColors.onSurfaceMuted),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: AppSpacing.md),
                                SizedBox(
                                  width: 170,
                                  child: LifeosPrimaryButton(
                                    label: 'Log First Entry',
                                    padding: const EdgeInsets.symmetric(
                                      vertical: AppSpacing.sm,
                                      horizontal: AppSpacing.lg,
                                    ),
                                    onPressed: () {
                                      setState(() => _previewEmpty = false);
                                      QuickLogSheets.showLogFoodSheet(
                                          context, ref);
                                    },
                                  ),
                                ),
                              ],
                            ),
                          )
                        : _buildMetricGrid(context, ref, profile, summary!),
              ),
              const SizedBox(height: AppSpacing.xl),

              // AI Health Insight
              LifeosTintedInsightCard(
                title: 'AI Health Insight',
                body: insightAsync.valueOrNull ??
                    'Log your meals and hydration to get tailored daily coaching.',
                icon: Icons.auto_awesome,
              ),
              const SizedBox(height: AppSpacing.xl),

              // Today's Priority
              if (priorities.isNotEmpty) ...[
                LifeosCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Today's Priority", style: AppTypography.titleMd),
                      const SizedBox(height: AppSpacing.md),
                      for (final item in priorities) ...[
                        InkWell(
                          borderRadius: AppRadii.mdAll,
                          onTap: () async {
                            await ref
                                .read(repositoryProvider)
                                .toggleDailyPlanItem(
                                    item.id, item.isCompleted);
                            invalidateLifeosData(ref);
                          },
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            margin:
                                const EdgeInsets.only(bottom: AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: item.isCompleted
                                  ? AppColors.surfaceSubtle
                                  : AppColors.background,
                              borderRadius: AppRadii.mdAll,
                              border: item.isCompleted
                                  ? null
                                  : Border.all(
                                      color: AppColors.outlineSubtle),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  item.isCompleted
                                      ? Icons.check_circle
                                      : Icons.radio_button_unchecked,
                                  size: 20,
                                  color: item.isCompleted
                                      ? AppColors.primary
                                      : AppColors.accentOrange,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: AppTypography.bodyMd.copyWith(
                                      color: item.isCompleted
                                          ? AppColors.onSurfaceMuted
                                          : AppColors.textPrimary,
                                      decoration: item.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
              ],

              // Your Daily Plan
              LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Your Daily Plan',
                            style: AppTypography.titleMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '$doneCount of ${plan.length} done',
                          style: AppTypography.labelMd.tabular
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    for (var i = 0; i < plan.length; i++) ...[
                      _DailyPlanRow(
                        item: plan[i],
                        isCurrentHighlight: i == firstPendingIdx,
                        onTap: () async {
                          await ref
                              .read(repositoryProvider)
                              .toggleDailyPlanItem(
                                  plan[i].id, plan[i].isCompleted);
                          invalidateLifeosData(ref);
                        },
                      ),
                      if (i < plan.length - 1)
                        const SizedBox(height: AppSpacing.sm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Weekly Activity Card (Tappable -> Weekly Report)
              LifeosCard(
                onTap: () {
                  Navigator.of(context).push(
                    LifeosPageRoute(
                      builder: (_) => const WeeklyHealthReportScreen(),
                    ),
                  );
                },
                child: Builder(
                  builder: (context) {
                    final bars = weeklyAsync.valueOrNull ?? const [];
                    final maxVal = bars.isEmpty
                        ? 45
                        : bars
                            .map((b) => b.value)
                            .reduce((a, b) => a > b ? a : b)
                            .clamp(45, 300);
                    final avgMin = bars.isEmpty
                        ? 0
                        : (bars.map((b) => b.value).reduce((a, b) => a + b) /
                                bars.length)
                            .round();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Weekly Activity',
                                style: AppTypography.titleMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Row(
                              children: [
                                Text(
                                  'Avg $avgMin min/day',
                                  style: AppTypography.labelMd.tabular
                                      .copyWith(color: AppColors.primary),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.chevron_right,
                                    size: 16, color: AppColors.primary),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LifeosWeeklyBarChart(
                          items: List.generate(bars.length, (i) {
                            final b = bars[i];
                            final isToday = i == bars.length - 1;
                            return BarChartDatum(
                              label: b.label,
                              fraction: b.value == 0 ? 0.12 : b.value / maxVal,
                              color: isToday
                                  ? AppColors.accentOrange
                                  : b.value == 0
                                      ? AppColors.surfaceSubtle
                                      : AppColors.primary,
                              highlightLabel: isToday,
                            );
                          }),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricGrid(
    BuildContext context,
    WidgetRef ref,
    dynamic profile,
    dynamic summary,
  ) {
    final calGoal = (profile?.calorieGoal ?? 1900) as int;
    final proGoal = (profile?.proteinGoalG ?? 78) as int;
    final waterGoal = (profile?.waterGoalMl ?? 2500) as int;
    final sleepGoal = (profile?.sleepGoalMin ?? 480) as int;
    final stepGoal = (profile?.stepGoal ?? 8500) as int;
    final activeGoal = (profile?.activeMinGoal ?? 45) as int;

    final calLeft = (calGoal - (summary.calories as int)).clamp(0, calGoal);
    final proLeft =
        (proGoal - (summary.proteinG as double).round()).clamp(0, proGoal);
    final waterLeftL =
        ((waterGoal - (summary.waterMl as int)).clamp(0, waterGoal) / 1000)
            .toStringAsFixed(1);

    final fmt = NumberFormat.decimalPattern();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: AppSpacing.md,
        crossAxisSpacing: AppSpacing.md,
        mainAxisExtent: 140,
      ),
      itemCount: 6,
      itemBuilder: (_, index) {
        return switch (index) {
          0 => LifeosMetricCard(
              label: 'CALORIES',
              valueText: fmt.format(summary.calories),
              targetText: '/ ${fmt.format(calGoal)}',
              footerText: '$calLeft kcal left',
              progress: summary.calories / calGoal,
              icon: Icons.local_fire_department,
              useAccent: true,
              onTap: () => ref.read(mainTabIndexProvider.notifier).state = 1,
            ),
          1 => LifeosMetricCard(
              label: 'PROTEIN',
              valueText: '${(summary.proteinG as double).round()}g',
              targetText: '/ ${proGoal}g',
              footerText: '${proLeft}g remaining',
              progress: summary.proteinG / proGoal,
              icon: Icons.egg_alt_outlined,
              onTap: () => ref.read(mainTabIndexProvider.notifier).state = 1,
            ),
          2 => LifeosMetricCard(
              label: 'WATER',
              valueText:
                  '${((summary.waterMl as int) / 1000).toStringAsFixed(1)} L',
              targetText: '/ ${(waterGoal / 1000).toStringAsFixed(1)} L',
              footerText: '$waterLeftL L remaining',
              progress: summary.waterMl / waterGoal,
              icon: Icons.water_drop,
              onTap: () => Navigator.of(context).push(
                LifeosPageRoute(builder: (_) => const WaterTrackerScreen()),
              ),
            ),
          3 => LifeosMetricCard(
              label: 'SLEEP',
              valueText: summary.sleepMin > 0
                  ? HealthCalculator.formatDuration(summary.sleepMin as int)
                  : '0h 00m',
              footerText:
                  'Goal: ${HealthCalculator.formatDuration(sleepGoal)}',
              progress: summary.sleepMin / sleepGoal,
              icon: Icons.bedtime,
              onTap: () => Navigator.of(context).push(
                LifeosPageRoute(builder: (_) => const SleepTrackerScreen()),
              ),
            ),
          4 => LifeosMetricCard(
              label: 'STEPS',
              valueText: fmt.format(summary.steps),
              footerText: 'Target: ${fmt.format(stepGoal)}',
              progress: summary.steps / stepGoal,
              icon: Icons.directions_walk,
              onTap: () => ref.read(mainTabIndexProvider.notifier).state = 2,
            ),
          _ => LifeosMetricCard(
              label: 'ACTIVITY',
              valueText: '${summary.activeMin} min',
              footerText: '$activeGoal min goal',
              progress: summary.activeMin / activeGoal,
              icon: Icons.directions_run,
              useAccent: true,
              onTap: () => ref.read(mainTabIndexProvider.notifier).state = 2,
            ),
        };
      },
    );
  }

  void _showNotificationsSheet(
    BuildContext context,
    WidgetRef ref,
    dynamic profile,
    dynamic summary,
  ) {
    final waterGoal = (profile?.waterGoalMl ?? 2500) as int;
    final proGoal = (profile?.proteinGoalG ?? 78) as int;
    final activeGoal = (profile?.activeMinGoal ?? 45) as int;
    final waterRem = (waterGoal - ((summary?.waterMl ?? 0) as int)).clamp(0, waterGoal);
    final proRem = (proGoal - ((summary?.proteinG ?? 0.0) as double).round()).clamp(0, proGoal);
    final activeRem = (activeGoal - ((summary?.activeMin ?? 0) as int)).clamp(0, activeGoal);

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Daily Wellness Nudges', style: AppTypography.headlineMd),
            const SizedBox(height: AppSpacing.md),
            if (waterRem > 0)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.water_drop, color: AppColors.primary),
                title: const Text('Hydration Reminder'),
                subtitle: Text('$waterRem ml remaining toward today’s goal.'),
              ),
            if (proRem > 0)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.egg_alt_outlined, color: AppColors.primary),
                title: const Text('Protein Check-In'),
                subtitle: Text('${proRem}g protein remaining across today’s meals.'),
              ),
            if (activeRem > 0)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.directions_walk, color: AppColors.accentOrange),
                title: const Text('Movement Goal'),
                subtitle: Text('$activeRem active min left for today.'),
              ),
            if (waterRem == 0 && proRem == 0 && activeRem == 0)
              const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.check_circle, color: AppColors.primary),
                title: Text('All daily targets on track'),
                subtitle: Text('Great consistency across water, nutrition, and activity.'),
              ),
            const SizedBox(height: AppSpacing.sm),
            LifeosSecondaryButton(
              label: 'Manage in Profile Settings',
              onPressed: () {
                Navigator.pop(ctx);
                ref.read(mainTabIndexProvider.notifier).state = 4;
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DailyPlanRow extends StatelessWidget {
  const _DailyPlanRow({
    required this.item,
    required this.isCurrentHighlight,
    required this.onTap,
  });

  final dynamic item;
  final bool isCurrentHighlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final done = item.isCompleted as bool;
    return InkWell(
      borderRadius: AppRadii.mdAll,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCurrentHighlight ? AppSpacing.sm : 0,
          vertical: AppSpacing.xs,
        ),
        decoration: isCurrentHighlight
            ? BoxDecoration(
                color: AppColors.accentTint.withValues(alpha: 0.5),
                borderRadius: AppRadii.mdAll,
                border: Border.all(
                  color: AppColors.accentOrange.withValues(alpha: 0.3),
                ),
              )
            : null,
        child: Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle
                  : isCurrentHighlight
                      ? Icons.schedule
                      : Icons.radio_button_unchecked,
              size: 18,
              color: done
                  ? AppColors.primary
                  : isCurrentHighlight
                      ? AppColors.accentOrange
                      : AppColors.outline,
            ),
            const SizedBox(width: AppSpacing.md),
            SizedBox(
              width: 68,
              child: Text(
                item.scheduledTime as String,
                style: AppTypography.labelMd.tabular.copyWith(
                  color: isCurrentHighlight
                      ? AppColors.accentOrange
                      : done
                          ? AppColors.onSurfaceMuted
                          : AppColors.textPrimary,
                ),
              ),
            ),
            Expanded(
              child: Text(
                item.title as String,
                style: (isCurrentHighlight
                        ? AppTypography.labelLg
                        : AppTypography.bodyMd)
                    .copyWith(
                  color: done
                      ? AppColors.onSurfaceMuted
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/quick_log_sheets.dart';
import 'lifestyle_analysis_screen.dart';

final workObservedProvider = FutureProvider<bool>((ref) async {
  ref.watch(dataRefreshProvider);
  final today = ref.watch(todayIsoProvider);
  final val = await ref.read(repositoryProvider).getSetting('obs_work_$today');
  return val == '1';
});

class LifestyleObservationScreen extends ConsumerWidget {
  const LifestyleObservationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final summaryAsync = ref.watch(todaySummaryProvider);
    final foodsAsync = ref.watch(foodLogsTodayProvider);
    final activitiesAsync = ref.watch(todayActivityLogsProvider);
    final sleepAsync = ref.watch(sleepLogsProvider);
    final workLogged = ref.watch(workObservedProvider).valueOrNull ?? false;

    final profile = profileAsync.valueOrNull;
    final summary = summaryAsync.valueOrNull;
    final foods = foodsAsync.valueOrNull ?? const [];
    final activities = activitiesAsync.valueOrNull ?? const [];
    final sleeps = sleepAsync.valueOrNull ?? const [];

    final breakfastLogged = foods.any((f) => f.mealType == 'breakfast');
    final lunchLogged = foods.any((f) => f.mealType == 'lunch');
    final dinnerLogged = foods.any((f) => f.mealType == 'dinner');
    final snacksLogged = foods.any((f) => f.mealType == 'snacks');
    final morningLogged =
        (summary?.waterMl ?? 0) > 0 || activities.isNotEmpty;
    final eveningLogged = snacksLogged || activities.length > 1;
    final sleepLogged = sleeps.isNotEmpty;

    final completedSections = [
      morningLogged,
      breakfastLogged,
      workLogged,
      lunchLogged,
      eveningLogged,
      dinnerLogged,
      sleepLogged,
    ].where((e) => e).length;

    final pct = ((completedSections / 7) * 100).round();

    var obsDay = 1;
    if (profile?.observationStartDate != null) {
      final start = DateTime.tryParse(profile!.observationStartDate!);
      if (start != null) {
        obsDay = (DateTime.now().difference(start).inDays + 1).clamp(1, 2);
      }
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: LifeosStatusPill(
                      label: 'Day $obsDay of 2 · Observation',
                      icon: Icons.auto_awesome,
                      backgroundColor: AppColors.accentTint,
                      foregroundColor: AppColors.accentOrange,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$pct% Complete',
                    style: AppTypography.labelMd.tabular
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              const Text("Let's Understand Your Lifestyle.",
                  style: AppTypography.headlineLg),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Track your daily habits for the next 1–2 days. LIFEOS will use this information to understand your routine.',
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.onSurfaceMuted),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Observation Completion Card
              LifeosCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "Today's Routine Logged",
                            style: AppTypography.labelMd
                                .copyWith(color: AppColors.textPrimary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '$completedSections of 7 sections',
                          style: AppTypography.labelMd.tabular,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    LifeosLinearProgressBar(
                      progress: completedSections / 7,
                      height: 10,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 4 Quick Action Buttons
              Row(
                children: [
                  Expanded(
                    child: _QuickObsButton(
                      icon: Icons.restaurant,
                      label: 'Log Food',
                      onTap: () => QuickLogSheets.showLogFoodSheet(context, ref),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickObsButton(
                      icon: Icons.water_drop,
                      label: 'Add Water',
                      onTap: () => QuickLogSheets.showAddWaterSheet(context, ref),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _QuickObsButton(
                      icon: Icons.directions_walk,
                      label: 'Add Activity',
                      onTap: () =>
                          QuickLogSheets.showAddActivitySheet(context, ref),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: _QuickObsButton(
                      icon: Icons.bedtime,
                      label: 'Record Sleep',
                      onTap: () =>
                          QuickLogSheets.showRecordSleepSheet(context, ref),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // 7 Timeline Cards
              _TimelineCard(
                title: 'MORNING',
                icon: Icons.wb_sunny_outlined,
                accentIcon: true,
                isDone: morningLogged,
                statusLabel: 'Pending',
                columns: [
                  (
                    'Wake-up Time',
                    HealthCalculator.formatTime12h(
                        profile?.wakeTime ?? '06:45'),
                  ),
                  ('Water Intake', '${summary?.waterMl ?? 0} ml'),
                  (
                    'Morning Exercise',
                    activities.isNotEmpty
                        ? '${activities.first.durationMin}m ${activities.first.activityType}'
                        : 'Tap to log',
                  ),
                ],
                onTap: () => QuickLogSheets.showAddWaterSheet(context, ref),
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'BREAKFAST',
                icon: Icons.breakfast_dining_outlined,
                isDone: breakfastLogged,
                statusLabel: 'Pending',
                columns: [
                  (
                    'Food Name',
                    breakfastLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'breakfast')
                            .foodName
                        : 'Tap Log Food',
                  ),
                  (
                    'Quantity',
                    breakfastLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'breakfast')
                            .servingLabel
                        : '—',
                  ),
                  (
                    'Meal Time',
                    HealthCalculator.formatTime12h(
                        profile?.breakfastTime ?? '08:15'),
                  ),
                ],
                onTap: () => QuickLogSheets.showLogFoodSheet(
                  context,
                  ref,
                  initialMeal: 'breakfast',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'WORK',
                icon: Icons.laptop_mac,
                isDone: workLogged,
                statusLabel: 'Tap to log',
                columns: [
                  (
                    'Work Start',
                    HealthCalculator.formatTime12h(
                        profile?.workStartTime ?? '09:30'),
                  ),
                  ('Mode', profile?.workEnvironment ?? 'WFH'),
                  (
                    'Work End',
                    HealthCalculator.formatTime12h(
                        profile?.workEndTime ?? '18:00'),
                  ),
                ],
                onTap: () async {
                  final today = ref.read(todayIsoProvider);
                  await ref
                      .read(repositoryProvider)
                      .setSetting('obs_work_$today', workLogged ? '0' : '1');
                  invalidateLifeosData(ref);
                },
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'LUNCH',
                icon: Icons.lunch_dining_outlined,
                isDone: lunchLogged,
                statusLabel: 'Pending',
                columns: [
                  (
                    'Food Items',
                    lunchLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'lunch')
                            .foodName
                        : 'Tap Log Food',
                  ),
                  (
                    'Quantity',
                    lunchLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'lunch')
                            .servingLabel
                        : '—',
                  ),
                  (
                    'Meal Time',
                    HealthCalculator.formatTime12h(
                        profile?.lunchTime ?? '13:15'),
                  ),
                ],
                onTap: () => QuickLogSheets.showLogFoodSheet(
                  context,
                  ref,
                  initialMeal: 'lunch',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'EVENING',
                icon: Icons.local_cafe_outlined,
                accentIcon: true,
                isDone: eveningLogged,
                statusLabel: 'Upcoming',
                columns: [
                  ('Tea/Coffee', profile?.teaCoffeeFreq ?? '1–2 cups'),
                  (
                    'Snacks',
                    snacksLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'snacks')
                            .foodName
                        : 'Tap to log',
                  ),
                  (
                    'Walk / Exercise',
                    activities.isNotEmpty
                        ? '${summary?.activeMin ?? 0} min'
                        : 'Tap to log',
                  ),
                ],
                onTap: () => QuickLogSheets.showLogFoodSheet(
                  context,
                  ref,
                  initialMeal: 'snacks',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'DINNER',
                icon: Icons.dinner_dining_outlined,
                isDone: dinnerLogged,
                statusLabel: 'Pending',
                columns: [
                  (
                    'Food Items',
                    dinnerLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'dinner')
                            .foodName
                        : 'Tap Log Food',
                  ),
                  (
                    'Quantity',
                    dinnerLogged
                        ? foods
                            .firstWhere((f) => f.mealType == 'dinner')
                            .servingLabel
                        : '—',
                  ),
                  (
                    'Meal Time',
                    '~${HealthCalculator.formatTime12h(profile?.dinnerTime ?? '20:00')}',
                  ),
                ],
                onTap: () => QuickLogSheets.showLogFoodSheet(
                  context,
                  ref,
                  initialMeal: 'dinner',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              _TimelineCard(
                title: 'SLEEP',
                icon: Icons.bedtime_outlined,
                isDone: sleepLogged,
                statusLabel: 'Tonight',
                columns: [
                  (
                    'Bedtime',
                    sleepLogged
                        ? HealthCalculator.formatIsoTime12h(
                            sleeps.first.bedtimeIso)
                        : 'Target ${HealthCalculator.formatTime12h(profile?.sleepTime ?? '22:45')}',
                  ),
                  (
                    'Wake-up Time',
                    sleepLogged
                        ? HealthCalculator.formatIsoTime12h(
                            sleeps.first.wakeTimeIso)
                        : 'Target ${HealthCalculator.formatTime12h(profile?.wakeTime ?? '06:45')}',
                  ),
                ],
                onTap: () => QuickLogSheets.showRecordSleepSheet(context, ref),
              ),
              const SizedBox(height: AppSpacing.xl),

              LifeosPrimaryButton(
                label: 'Analyze My Lifestyle',
                trailingIcon: Icons.arrow_forward,
                onPressed: () {
                  Navigator.of(context).push(
                    LifeosPageRoute(
                      builder: (_) => const LifestyleAnalysisScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickObsButton extends StatelessWidget {
  const _QuickObsButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryTint,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.mdAll,
        side: const BorderSide(color: AppColors.outlineSubtle),
      ),
      child: InkWell(
        borderRadius: AppRadii.mdAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  label,
                  style:
                      AppTypography.labelMd.copyWith(color: AppColors.primary),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TimelineCard extends StatelessWidget {
  const _TimelineCard({
    required this.title,
    required this.icon,
    required this.isDone,
    required this.statusLabel,
    required this.columns,
    this.accentIcon = false,
    this.onTap,
  });

  final String title;
  final IconData icon;
  final bool isDone;
  final String statusLabel;
  final List<(String, String)> columns;
  final bool accentIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return LifeosCard(
      onTap: onTap,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: accentIcon
                          ? AppColors.accentTint
                          : AppColors.primaryTint,
                      borderRadius: AppRadii.smAll,
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: accentIcon
                          ? AppColors.accentOrange
                          : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(title, style: AppTypography.titleMd),
                ],
              ),
              isDone
                  ? const Icon(
                      Icons.check_circle,
                      size: 20,
                      color: AppColors.primary,
                    )
                  : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: AppRadii.fullAll,
                      ),
                      child: Text(statusLabel, style: AppTypography.labelMd),
                    ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.outlineSubtle),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: columns.map((col) {
              return Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      col.$1,
                      style: AppTypography.labelMd,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      col.$2,
                      style: AppTypography.bodyMd.tabular.copyWith(
                        color: isDone
                            ? AppColors.textPrimary
                            : AppColors.onSurfaceMuted,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

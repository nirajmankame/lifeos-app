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
import '../../../core/widgets/lifeos_chips.dart';
import '../../dashboard/presentation/main_shell_screen.dart';
import '../../onboarding/presentation/personal_health_survey_screen.dart';

class PersonalizedHealthReportScreen extends ConsumerWidget {
  const PersonalizedHealthReportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final goals = ref.watch(userGoalsProvider).valueOrNull ?? const [];
    final summary = ref.watch(todaySummaryProvider).valueOrNull;
    final sleepLogs = ref.watch(sleepLogsProvider).valueOrNull ?? const [];
    final consistency = HealthCalculator.calculateSleepConsistency(sleepLogs);

    final activeGoals = goals.where((g) => g.isActive).toList();
    final sleepDisplay = (summary?.sleepMin ?? 0) > 0
        ? HealthCalculator.formatDuration(summary!.sleepMin)
        : HealthCalculator.formatDuration(profile?.sleepGoalMin ?? 450);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: LifeosStatusPill(
                      label: 'Blueprint Ready',
                      icon: Icons.verified_outlined,
                    ),
                  ),
                  SizedBox(width: AppSpacing.sm),
                  Text('Personalized Plan', style: AppTypography.labelMd),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Your Personal Health Blueprint',
                  style: AppTypography.headlineLg),
              const SizedBox(height: AppSpacing.xs),
              Text(
                "Here's what we learned about your lifestyle.",
                style: AppTypography.bodyMd
                    .copyWith(color: AppColors.onSurfaceMuted),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Section 1: Lifestyle Overview
              _ReportSectionCard(
                icon: Icons.schedule,
                title: 'Lifestyle Overview',
                items: [
                  (
                    'Daily Routine',
                    '${HealthCalculator.formatTime12h(profile?.wakeTime ?? '06:45')} – ${HealthCalculator.formatTime12h(profile?.sleepTime ?? '22:45')}',
                  ),
                  (
                    'Work Schedule',
                    '${HealthCalculator.formatTime12h(profile?.workStartTime ?? '09:30')} – ${HealthCalculator.formatTime12h(profile?.workEndTime ?? '18:00')}',
                  ),
                  ('Sleep Schedule', '$sleepDisplay target'),
                  (
                    'Activity Level',
                    (profile?.activityLevel ?? 'Moderately Active')
                        .split('(')
                        .first
                        .trim(),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Section 2: Nutrition Analysis
              _ReportSectionCard(
                icon: Icons.restaurant,
                title: 'Nutrition Analysis',
                items: [
                  (
                    'Est. Calorie Target',
                    '~${profile?.calorieGoal ?? 1900} kcal / day',
                  ),
                  (
                    'Protein Goal',
                    '${profile?.proteinGoalG ?? 78}g / day',
                  ),
                  ('Meal Timing', 'Regular 3 meals'),
                  ('Fiber Target', '${profile?.fiberGoalG ?? 28}g whole foods'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Section 3: Sleep Analysis
              _ReportSectionCard(
                icon: Icons.bedtime,
                title: 'Sleep Analysis',
                items: [
                  ('Duration', sleepDisplay),
                  (
                    'Consistency',
                    sleepLogs.isEmpty
                        ? 'Baseline'
                        : '${consistency.consistencyPct}%',
                  ),
                  (
                    'Window',
                    HealthCalculator.formatTime12h(
                        profile?.sleepTime ?? '22:45'),
                  ),
                ],
                columns: 3,
              ),
              const SizedBox(height: AppSpacing.md),

              // Section 4: Hydration
              _ReportSectionCard(
                icon: Icons.water_drop,
                title: 'Hydration',
                items: [
                  (
                    'Daily Goal',
                    '${((profile?.waterGoalMl ?? 2500) / 1000).toStringAsFixed(1)} L / day',
                  ),
                  ('Hydration Habits', 'Morning anchor'),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Section 5: Improvement Opportunities
              LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.accentTint,
                            borderRadius: AppRadii.smAll,
                          ),
                          child: const Icon(Icons.lightbulb_outline,
                              size: 18, color: AppColors.accentOrange),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        const Expanded(
                          child: Text(
                            'Improvement Opportunities',
                            style: AppTypography.titleMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.md),
                    _InsightBox(
                      label: 'Positive Habits',
                      text:
                          'Consistent ${HealthCalculator.formatTime12h(profile?.wakeTime ?? '06:45')} wake-up time and morning hydration set a strong daily anchor.',
                      bg: AppColors.primaryTint.withValues(alpha: 0.6),
                      labelColor: AppColors.primary,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    _InsightBox(
                      label: 'Areas for Improvement',
                      text:
                          'Longer ${profile?.workEnvironment ?? 'WFH'} desk blocks and closing your ${profile?.proteinGoalG ?? 78}g daily protein target evenly across meals.',
                      bg: AppColors.accentTint.withValues(alpha: 0.6),
                      labelColor: AppColors.accentOrange,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const _InsightBox(
                      label: 'Suggested Daily Changes',
                      text:
                          'Add a protein-rich afternoon snack around 5:00 PM and a 15–20 minute post-work walk.',
                      bg: AppColors.surfaceSubtle,
                      labelColor: AppColors.onSurfaceMuted,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),

              // Section 6: Selected Health Goals
              LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your Selected Health Goals',
                        style: AppTypography.titleMd),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: activeGoals.map((g) {
                        return LifeosStatusPill(
                          label: g.label,
                          icon: Icons.check_circle_outline,
                          borderColor:
                              AppColors.primary.withValues(alpha: 0.3),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Actions
              LifeosPrimaryButton(
                label: 'Create My Daily Plan',
                trailingIcon: Icons.arrow_forward,
                onPressed: () async {
                  final repo = ref.read(repositoryProvider);
                  final today = ref.read(todayIsoProvider);
                  await repo.setSetting('observation_completed', '1');
                  await repo.generateDailyPlanForDate(today);
                  invalidateLifeosData(ref);
                  if (!context.mounted) return;
                  Navigator.of(context).pushAndRemoveUntil(
                    LifeosPageRoute(builder: (_) => const MainShellScreen()),
                    (_) => false,
                  );
                },
              ),
              const SizedBox(height: AppSpacing.md),
              LifeosSecondaryButton(
                label: 'Review My Information',
                onPressed: () {
                  Navigator.of(context).push(
                    LifeosPageRoute(
                      builder: (_) => const PersonalHealthSurveyScreen(),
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

class _ReportSectionCard extends StatelessWidget {
  const _ReportSectionCard({
    required this.icon,
    required this.title,
    required this.items,
    this.columns = 2,
  });

  final IconData icon;
  final String title;
  final List<(String, String)> items;
  final int columns;

  @override
  Widget build(BuildContext context) {
    return LifeosCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: AppRadii.smAll,
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: AppTypography.titleMd,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.outlineSubtle),
          const SizedBox(height: AppSpacing.md),
          GridView.count(
            crossAxisCount: columns,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: AppSpacing.md,
            crossAxisSpacing: AppSpacing.sm,
            childAspectRatio: columns == 3 ? 1.55 : 2.3,
            children: items.map((item) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    item.$1,
                    style: AppTypography.labelMd,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    item.$2,
                    style: AppTypography.bodyMd.tabular,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _InsightBox extends StatelessWidget {
  const _InsightBox({
    required this.label,
    required this.text,
    required this.bg,
    required this.labelColor,
  });

  final String label;
  final String text;
  final Color bg;
  final Color labelColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTypography.labelMd.copyWith(color: labelColor)),
          const SizedBox(height: AppSpacing.xs),
          Text(text, style: AppTypography.bodyMd),
        ],
      ),
    );
  }
}

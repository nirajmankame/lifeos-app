import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_bottom_nav.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_chips.dart';

class WeeklyHealthReportScreen extends ConsumerWidget {
  const WeeklyHealthReportScreen({super.key});

  Future<void> _showLogWeightDialog(
    BuildContext context,
    WidgetRef ref,
    double currentWeight,
  ) async {
    final ctrl = TextEditingController(text: currentWeight.toStringAsFixed(1));
    String? error;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: const Text('Log Current Weight', style: AppTypography.headlineMd),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: ctrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                ),
              ),
              if (error != null) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  error!,
                  style: AppTypography.labelMd.copyWith(color: AppColors.error),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            SizedBox(
              width: 110,
              child: LifeosPrimaryButton(
                label: 'Save',
                padding: const EdgeInsets.symmetric(vertical: 10),
                onPressed: () async {
                  final w = double.tryParse(ctrl.text.trim());
                  if (w == null || w < 30 || w > 250) {
                    setDialogState(
                        () => error = 'Enter a weight between 30 and 250 kg.');
                    return;
                  }
                  final today = ref.read(todayIsoProvider);
                  await ref.read(repositoryProvider).logWeight(today, w);
                  invalidateLifeosData(ref);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportAsync = ref.watch(weeklyReportProvider);
    final report = reportAsync.valueOrNull;
    final fmt = NumberFormat.decimalPattern();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: report == null
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: AppSpacing.pagePadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.of(context).pop(),
                                icon: const Icon(Icons.arrow_back,
                                    color: AppColors.textPrimary),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      report.periodLabel,
                                      style: AppTypography.labelMd,
                                    ),
                                    const Text(
                                      'Your Weekly Progress',
                                      style: AppTypography.headlineLg,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        LifeosStatusPill(
                          label: report.deltaVsLastWeekPct > 0
                              ? '+${report.deltaVsLastWeekPct}% vs last wk'
                              : report.deltaVsLastWeekPct < 0
                                  ? '${report.deltaVsLastWeekPct}% vs last wk'
                                  : 'Current Week',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Weekly Summary
                    LifeosTintedInsightCard(
                      title: 'Weekly Summary',
                      body: report.weeklySummaryText,
                      icon: Icons.insights_outlined,
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Weight & Habit Consistency
                    Row(
                      children: [
                        Expanded(
                          child: LifeosCard(
                            onTap: () => _showLogWeightDialog(
                              context,
                              ref,
                              report.latestWeightKg,
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Weight Trend',
                                        style: AppTypography.labelMd,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    Icon(Icons.edit,
                                        size: 14, color: AppColors.primary),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${report.latestWeightKg.toStringAsFixed(1)} kg',
                                  style: AppTypography.headlineMd.tabular,
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  report.weightDeltaKg == 0
                                      ? 'Tap to log weight'
                                      : '${report.weightDeltaKg > 0 ? '+' : ''}${report.weightDeltaKg} kg this week',
                                  style: AppTypography.labelMd.tabular
                                      .copyWith(color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: LifeosCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Habit Consistency',
                                    style: AppTypography.labelMd),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${report.habitConsistencyPct}%',
                                  style: AppTypography.headlineMd.tabular
                                      .copyWith(color: AppColors.primary),
                                ),
                                const SizedBox(height: AppSpacing.xs),
                                Text(
                                  '${report.loggedDays} of 7 days logged',
                                  style: AppTypography.labelMd.tabular,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Calorie & Protein Intake
                    LifeosCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Calorie & Protein Intake',
                              style: AppTypography.titleMd),
                          const SizedBox(height: AppSpacing.md),
                          const Divider(
                              height: 1, color: AppColors.outlineSubtle),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Avg Calories',
                                        style: AppTypography.labelMd),
                                    Text(
                                      report.avgCalories > 0
                                          ? '${fmt.format(report.avgCalories)} kcal/d'
                                          : '—',
                                      style: AppTypography.titleMd.tabular,
                                    ),
                                  ],
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Avg Protein',
                                        style: AppTypography.labelMd),
                                    Text(
                                      report.avgProteinG > 0
                                          ? '${report.avgProteinG.round()} g/day'
                                          : '—',
                                      style: AppTypography.titleMd.tabular
                                          .copyWith(
                                              color: AppColors.accentOrange),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Daily Averages
                    LifeosCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Daily Averages', style: AppTypography.titleMd),
                          const SizedBox(height: AppSpacing.md),
                          const Divider(
                              height: 1, color: AppColors.outlineSubtle),
                          const SizedBox(height: AppSpacing.md),
                          _avgRow(
                            'Water Consumption',
                            report.avgWaterMl > 0
                                ? '${(report.avgWaterMl / 1000).toStringAsFixed(1)} L / day'
                                : '—',
                            AppColors.primary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _avgRow(
                            'Sleep Duration',
                            report.avgSleepMin > 0
                                ? '${HealthCalculator.formatDuration(report.avgSleepMin)} / night'
                                : '—',
                            AppColors.primary,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          _avgRow(
                            'Physical Activity',
                            '${report.avgActiveMin} min / day',
                            AppColors.accentOrange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Positive Achievements & Improvement Opportunities
                    LifeosCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Positive Achievements',
                            style: AppTypography.labelMd
                                .copyWith(color: AppColors.primary),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(report.positiveAchievement,
                              style: AppTypography.bodyMd),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LifeosCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Improvement Opportunities',
                            style: AppTypography.labelMd
                                .copyWith(color: AppColors.accentOrange),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(report.improvementOpportunity,
                              style: AppTypography.bodyMd),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: LifeosBottomNavBar(
        currentIndex: 0,
        onTap: (index) {
          ref.read(mainTabIndexProvider.notifier).state = index;
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Widget _avgRow(String label, String value, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTypography.bodyMd,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(value, style: AppTypography.labelMd.tabular.copyWith(color: color)),
      ],
    );
  }
}

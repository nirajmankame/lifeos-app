import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_bottom_nav.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/quick_log_sheets.dart';

class SleepTrackerScreen extends ConsumerWidget {
  const SleepTrackerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final logs = ref.watch(sleepLogsProvider).valueOrNull ?? const [];
    final chartBars = ref.watch(weeklySleepChartProvider).valueOrNull ?? const [];

    final goalMin = profile?.sleepGoalMin ?? 480;
    final latest = logs.isNotEmpty ? logs.first : null;
    final loggedWithSleep = logs.where((l) => l.durationMin > 0).toList();
    final avgMin = loggedWithSleep.isEmpty
        ? 0
        : (loggedWithSleep
                    .map((e) => e.durationMin)
                    .reduce((a, b) => a + b) /
                loggedWithSleep.length)
            .round();
    final consistency = HealthCalculator.calculateSleepConsistency(logs);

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
                  Expanded(
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back,
                              color: AppColors.textPrimary),
                        ),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Last Night', style: AppTypography.labelMd),
                              Text(
                                'Your Sleep',
                                style: AppTypography.headlineLg,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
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
                        QuickLogSheets.showRecordSleepSheet(context, ref),
                    icon: const Icon(Icons.bedtime, size: 18),
                    label: Text(
                      'Record Sleep',
                      style: AppTypography.labelMd.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Sleep Summary Card
              LifeosCard(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Total Sleep Duration',
                                style: AppTypography.labelMd,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                latest != null
                                    ? HealthCalculator.formatDuration(
                                        latest.durationMin)
                                    : '0h 00m',
                                style: AppTypography.displayLgMobile.tabular,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        LifeosStatusPill(
                          label:
                              'Goal: ${HealthCalculator.formatDuration(goalMin)}',
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: _SleepTimeTile(
                            icon: Icons.nights_stay_outlined,
                            iconColor: AppColors.accentOrange,
                            label: 'Bedtime',
                            value: latest != null
                                ? HealthCalculator.formatIsoTime12h(
                                    latest.bedtimeIso)
                                : HealthCalculator.formatTime12h(
                                    profile?.sleepTime ?? '22:45'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _SleepTimeTile(
                            icon: Icons.wb_sunny_outlined,
                            iconColor: AppColors.primary,
                            label: 'Wake-up Time',
                            value: latest != null
                                ? HealthCalculator.formatIsoTime12h(
                                    latest.wakeTimeIso)
                                : HealthCalculator.formatTime12h(
                                    profile?.wakeTime ?? '06:45'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Weekly Sleep Chart
              LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            'Weekly Sleep Chart',
                            style: AppTypography.titleMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          avgMin > 0
                              ? 'Avg ${HealthCalculator.formatDuration(avgMin)}'
                              : 'No logs yet',
                          style: AppTypography.labelMd.tabular
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LifeosWeeklyBarChart(
                      height: 112,
                      items: chartBars.map((b) {
                        final frac = (b.durationMin / 540).clamp(0.10, 1.0);
                        final isShort =
                            b.durationMin > 0 && b.durationMin < goalMin - 45;
                        return BarChartDatum(
                          label: b.label,
                          fraction: b.durationMin == 0 ? 0.12 : frac,
                          color: b.durationMin == 0
                              ? AppColors.surfaceSubtle
                              : isShort
                                  ? AppColors.accentOrange
                                  : AppColors.primary,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Consistency & Average Cards
              Row(
                children: [
                  Expanded(
                    child: LifeosCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Avg Duration', style: AppTypography.labelMd),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            avgMin > 0
                                ? HealthCalculator.formatDuration(avgMin)
                                : '—',
                            style: AppTypography.headlineMd.tabular,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${loggedWithSleep.length} nights logged',
                            style: AppTypography.labelMd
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
                          const Text('Consistency', style: AppTypography.labelMd),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '${consistency.consistencyPct}%',
                            style: AppTypography.headlineMd.tabular
                                .copyWith(color: AppColors.primary),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            '±${consistency.windowMin} min window',
                            style: AppTypography.labelMd,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Sleep History
              LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Sleep History', style: AppTypography.titleMd),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.md),
                    if (logs.isEmpty)
                      Text(
                        'No sleep sessions recorded yet. Tap Record Sleep above.',
                        style: AppTypography.bodyMd
                            .copyWith(color: AppColors.onSurfaceMuted),
                      )
                    else
                      for (final item in logs)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatDayLabel(item.dateIso),
                                style: AppTypography.bodyMd,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        '${HealthCalculator.formatDuration(item.durationMin)} (${HealthCalculator.formatIsoTime12h(item.bedtimeIso)} – ${HealthCalculator.formatIsoTime12h(item.wakeTimeIso)})',
                                        style: AppTypography.labelMd.tabular
                                            .copyWith(
                                          color: item.durationMin < goalMin - 45
                                              ? AppColors.accentOrange
                                              : AppColors.primary,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    InkWell(
                                      onTap: () async {
                                        await ref
                                            .read(repositoryProvider)
                                            .deleteSleepLog(item.id);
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
      ),
      bottomNavigationBar: LifeosBottomNavBar(
        currentIndex: 2,
        onTap: (index) {
          ref.read(mainTabIndexProvider.notifier).state = index;
          Navigator.of(context).pop();
        },
      ),
    );
  }

  String _formatDayLabel(String iso) {
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return DateFormat('EEE, MMM d').format(dt);
  }
}

class _SleepTimeTile extends StatelessWidget {
  const _SleepTimeTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceSubtle,
        borderRadius: AppRadii.mdAll,
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: iconColor),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.labelMd),
                Text(
                  value,
                  style: AppTypography.titleMd.tabular,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

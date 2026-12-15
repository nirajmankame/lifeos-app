import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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
import 'personalized_health_report_screen.dart';

class LifestyleAnalysisScreen extends ConsumerStatefulWidget {
  const LifestyleAnalysisScreen({super.key});

  @override
  ConsumerState<LifestyleAnalysisScreen> createState() =>
      _LifestyleAnalysisScreenState();
}

class _LifestyleAnalysisScreenState
    extends ConsumerState<LifestyleAnalysisScreen>
    with SingleTickerProviderStateMixin {
  static const _statusMessages = [
    'Analyzing your lifestyle...',
    'Preparing your health plan...',
    'Reviewing your nutrition...',
    'Generating personalized suggestions...',
  ];

  late final AnimationController _pulseCtrl;
  Timer? _copyTimer;
  int _msgIndex = 0;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _pulseCtrl.stop();
      _copyTimer?.cancel();
      _copyTimer = null;
    } else {
      if (!_pulseCtrl.isAnimating) {
        _pulseCtrl.repeat(reverse: true);
      }
      _copyTimer ??= Timer.periodic(const Duration(milliseconds: 2400), (_) {
        if (!mounted) return;
        setState(() {
          _msgIndex = (_msgIndex + 1) % _statusMessages.length;
        });
      });
    }
  }

  @override
  void dispose() {
    _copyTimer?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final summary = ref.watch(todaySummaryProvider).valueOrNull;

    final hasNutrition = (summary?.calories ?? 0) > 0;
    final hasSleep = (summary?.sleepMin ?? 0) > 0;
    final hasWater = (summary?.waterMl ?? 0) > 0;
    final hasActivity =
        (summary?.steps ?? 0) > 0 || (summary?.activeMin ?? 0) > 0;
    final hasWork = profile != null;
    final hasFullRoutine = hasNutrition && hasSleep && hasWater && hasActivity;

    final readyCategories = [
      true, // Nutrition (observed or baseline estimated)
      hasSleep,
      hasWater,
      hasActivity,
      hasWork,
      hasFullRoutine,
    ].where((e) => e).length;
    final readyPct = ((readyCategories / 6) * 100).round().clamp(50, 100);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.pagePadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Status & Heading
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: AnimatedBuilder(
                      animation: _pulseCtrl,
                      builder: (_, child) {
                        final glowAlpha =
                            reduced ? 0.16 : 0.14 + 0.14 * _pulseCtrl.value;
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryTint,
                            borderRadius: AppRadii.fullAll,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.softMint
                                    .withValues(alpha: glowAlpha),
                                blurRadius: 12,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: child,
                        );
                      },
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.psychology_outlined,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              'LIFEOS Intelligence',
                              style: AppTypography.labelMd
                                  .copyWith(color: AppColors.primary),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    '$readyPct% Ready',
                    style: AppTypography.labelMd.tabular
                        .copyWith(color: AppColors.accentOrange),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const Text('Understanding Your Lifestyle',
                  style: AppTypography.headlineLg),
              const SizedBox(height: AppSpacing.xs),
              AnimatedSwitcher(
                duration: AppMotion.resolve(context, AppMotion.stateChange),
                child: Text(
                  _statusMessages[_msgIndex],
                  key: ValueKey(_msgIndex),
                  style: AppTypography.bodyMd
                      .copyWith(color: AppColors.onSurfaceMuted),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Central Illustration & Progress
              LifeosCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadii.lg),
                      ),
                      child: Image.asset(
                        'assets/images/analysis_pulse_hero.png',
                        height: 176,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.outlineSubtle),
                        ),
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Expanded(
                                child: Text(
                                  'Building your personalized health profile.',
                                  style: AppTypography.labelLg,
                                ),
                              ),
                              Text(
                                '$readyCategories / 6',
                                style: AppTypography.labelMd.tabular
                                    .copyWith(color: AppColors.primary),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          LifeosLinearProgressBar(
                            progress: readyPct / 100,
                            height: 8,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // 6 Analysis Categories
              _AnalysisCategoryCard(
                icon: Icons.restaurant,
                title: 'Nutrition Habits',
                subtitle: hasNutrition
                    ? '${summary!.calories} kcal · ${summary.proteinG.round()}g protein logged'
                    : 'Est. ${profile?.calorieGoal ?? 1900} kcal · ${profile?.proteinGoalG ?? 78}g target',
                statusLabel: hasNutrition ? 'Observed' : 'Estimated',
                progress: hasNutrition ? 1.0 : 0.75,
                isObserved: hasNutrition,
                isEstimated: !hasNutrition,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalysisCategoryCard(
                icon: Icons.bedtime,
                title: 'Sleep Patterns',
                subtitle: hasSleep
                    ? 'Observed ${HealthCalculator.formatDuration(summary!.sleepMin)}'
                    : 'Est. window ${HealthCalculator.formatTime12h(profile?.sleepTime ?? '22:45')} – ${HealthCalculator.formatTime12h(profile?.wakeTime ?? '06:45')}',
                statusLabel: hasSleep ? 'Observed' : 'Estimated',
                progress: hasSleep ? 1.0 : 0.7,
                isObserved: hasSleep,
                isEstimated: !hasSleep,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalysisCategoryCard(
                icon: Icons.water_drop,
                title: 'Hydration',
                subtitle: hasWater
                    ? 'Observed ${summary!.waterMl} ml logged today'
                    : 'Target ${profile?.waterGoalMl ?? 2500} ml/day from survey',
                statusLabel: hasWater ? 'Observed' : 'Estimated',
                progress: hasWater ? 1.0 : 0.65,
                isObserved: hasWater,
                isEstimated: !hasWater,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalysisCategoryCard(
                icon: Icons.directions_walk,
                title: 'Physical Activity',
                subtitle: hasActivity
                    ? 'Observed ${summary!.steps} steps · ${summary.activeMin} active min'
                    : 'Baseline: ${profile?.activityLevel ?? 'Moderately Active'}',
                statusLabel: hasActivity ? 'Observed' : 'Estimated',
                progress: hasActivity ? 1.0 : 0.65,
                isObserved: hasActivity,
                isEstimated: !hasActivity,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalysisCategoryCard(
                icon: Icons.laptop_mac,
                title: 'Work-Life Balance',
                subtitle:
                    'Est. ${HealthCalculator.formatTime12h(profile?.workStartTime ?? '09:30')} – ${HealthCalculator.formatTime12h(profile?.workEndTime ?? '18:00')} ${profile?.workEnvironment ?? 'WFH'}',
                statusLabel: 'Estimated',
                progress: 0.65,
                isObserved: false,
                isEstimated: true,
              ),
              const SizedBox(height: AppSpacing.md),
              _AnalysisCategoryCard(
                icon: Icons.schedule,
                title: 'Daily Routine',
                subtitle: hasFullRoutine
                    ? 'Full day rhythm observed and mapped'
                    : 'Log remaining meals & sleep for higher precision',
                statusLabel: hasFullRoutine ? 'Observed' : 'Insufficient Data',
                progress: hasFullRoutine ? 1.0 : 0.35,
                isObserved: hasFullRoutine,
                isEstimated: false,
              ),
              const SizedBox(height: AppSpacing.xl),

              LifeosPrimaryButton(
                label: 'View My Health Blueprint',
                trailingIcon: Icons.arrow_forward,
                onPressed: () {
                  Navigator.of(context).push(
                    LifeosPageRoute(
                      builder: (_) => const PersonalizedHealthReportScreen(),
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

class _AnalysisCategoryCard extends StatelessWidget {
  const _AnalysisCategoryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.statusLabel,
    required this.progress,
    required this.isObserved,
    required this.isEstimated,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String statusLabel;
  final double progress;
  final bool isObserved;
  final bool isEstimated;

  @override
  Widget build(BuildContext context) {
    final badgeBg = isObserved
        ? AppColors.primaryTint
        : isEstimated
            ? AppColors.accentTint
            : AppColors.surfaceSubtle;
    final badgeFg = isObserved
        ? AppColors.primary
        : isEstimated
            ? AppColors.accentOrange
            : AppColors.onSurfaceMuted;
    final barColor = isObserved
        ? AppColors.primary
        : isEstimated
            ? AppColors.accentOrange
            : AppColors.outline;

    return LifeosCard(
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: AppRadii.mdAll,
                ),
                child: Icon(icon, size: 20, color: badgeFg),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppTypography.titleMd),
                    Text(
                      subtitle,
                      style: AppTypography.labelMd.tabular,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: AppRadii.fullAll,
                ),
                child: Text(
                  statusLabel,
                  style: AppTypography.labelMd.copyWith(color: badgeFg),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LifeosLinearProgressBar(
            progress: progress,
            color: barColor,
            height: 6,
          ),
        ],
      ),
    );
  }
}

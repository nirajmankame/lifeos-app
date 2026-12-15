import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_bottom_nav.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/quick_log_sheets.dart';
import 'water_gauge_painter.dart';

class WaterTrackerScreen extends ConsumerStatefulWidget {
  const WaterTrackerScreen({super.key});

  @override
  ConsumerState<WaterTrackerScreen> createState() => _WaterTrackerScreenState();
}

class _WaterTrackerScreenState extends ConsumerState<WaterTrackerScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bubbleCtrl;
  String? _addedFeedback;
  Timer? _feedbackTimer;
  double _prevProgress = 0;

  @override
  void initState() {
    super.initState();
    _bubbleCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.bubbleLoop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _bubbleCtrl.stop();
    } else if (!_bubbleCtrl.isAnimating) {
      _bubbleCtrl.repeat();
    }
  }

  @override
  void dispose() {
    _feedbackTimer?.cancel();
    _bubbleCtrl.dispose();
    super.dispose();
  }

  Future<void> _quickAdd(int amountMl) async {
    final today = ref.read(todayIsoProvider);
    await ref.read(repositoryProvider).logWater(today, amountMl);
    invalidateLifeosData(ref);
    if (!mounted) return;
    setState(() => _addedFeedback = 'Added +$amountMl ml');
    _feedbackTimer?.cancel();
    _feedbackTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _addedFeedback = null);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final logs = ref.watch(waterLogsTodayProvider).valueOrNull ?? const [];
    final goalMl = profile?.waterGoalMl ?? 2500;
    final currentMl = logs.fold<int>(0, (sum, e) => sum + e.amountMl);
    final remMl = math.max(0, goalMl - currentMl);
    final pct = goalMl > 0 ? ((currentMl / goalMl) * 100).round().clamp(0, 100) : 0;
    final reduced = AppMotion.reducedMotion(context);
    final fmt = NumberFormat.decimalPattern();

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
                              Text('Daily Hydration',
                                  style: AppTypography.labelMd),
                              Text(
                                'Stay Hydrated',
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
                    label: '$pct%',
                    icon: Icons.water_drop,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Large Water Progress Visualization
              LifeosCard(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: Column(
                  children: [
                    SizedBox(
                      width: 176,
                      height: 176,
                      child: Builder(
                        builder: (context) {
                          final targetProgress =
                              (currentMl / goalMl).clamp(0.0, 1.0);
                          return TweenAnimationBuilder<double>(
                            tween: Tween<double>(
                              begin: _prevProgress,
                              end: targetProgress,
                            ),
                            onEnd: () => _prevProgress = targetProgress,
                            duration: AppMotion.resolve(
                                context, AppMotion.chartFill),
                            curve: AppMotion.chartFillCurve,
                            builder: (_, animatedProgress, __) {
                              return AnimatedBuilder(
                                animation: _bubbleCtrl,
                                builder: (_, __) {
                                  return CustomPaint(
                                    painter: WaterGaugePainter(
                                      progress: animatedProgress,
                                      bubblePhase: _bubbleCtrl.value,
                                      showBubbles: !reduced,
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.water_drop,
                                            size: 24,
                                            color: AppColors.primary,
                                          ),
                                          const SizedBox(height: AppSpacing.xs),
                                          LifeosAnimatedIntCounter(
                                            value: currentMl,
                                            formatter: (v) =>
                                                '${fmt.format(v)} ml',
                                            style:
                                                AppTypography.displayLgMobile,
                                          ),
                                          Text(
                                            'of ${fmt.format(goalMl)} ml goal',
                                            style:
                                                AppTypography.labelMd.tabular,
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Feedback Pill
                    AnimatedOpacity(
                      duration:
                          AppMotion.resolve(context, AppMotion.stateChange),
                      opacity: _addedFeedback != null ? 1.0 : 0.0,
                      child: LifeosStatusPill(
                        label: _addedFeedback ?? 'Water logged',
                        icon: Icons.check_circle,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.md),

                    Row(
                      children: [
                        Expanded(
                          child: _WaterStat(
                            label: 'Goal',
                            value: '${fmt.format(goalMl)} ml',
                            color: AppColors.textPrimary,
                          ),
                        ),
                        Expanded(
                          child: _WaterStat(
                            label: 'Current',
                            value: '${fmt.format(currentMl)} ml',
                            color: AppColors.primary,
                          ),
                        ),
                        Expanded(
                          child: _WaterStat(
                            label: 'Remaining',
                            value: '${fmt.format(remMl)} ml',
                            color: AppColors.accentOrange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Quick Add Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Quick Add', style: AppTypography.titleMd),
                  TextButton(
                    onPressed: () =>
                        QuickLogSheets.showAddWaterSheet(context, ref),
                    child: Text(
                      '+ Custom',
                      style: AppTypography.labelMd
                          .copyWith(color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: _QuickWaterBtn(
                      amount: 150,
                      icon: Icons.local_drink_outlined,
                      highlighted: false,
                      onTap: () => _quickAdd(150),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _QuickWaterBtn(
                      amount: 250,
                      icon: Icons.water_drop_outlined,
                      highlighted: true,
                      onTap: () => _quickAdd(250),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _QuickWaterBtn(
                      amount: 500,
                      icon: Icons.water_outlined,
                      highlighted: false,
                      onTap: () => _quickAdd(500),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xl),

              // Today's Water History
              LifeosCard(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Expanded(
                          child: Text(
                            "Today's Water History",
                            style: AppTypography.titleMd,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Text(
                          '${logs.length} entries',
                          style: AppTypography.labelMd.tabular,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.md),
                    if (logs.isEmpty)
                      Padding(
                        padding:
                            const EdgeInsets.symmetric(vertical: AppSpacing.md),
                        child: Text(
                          'No water logged today yet. Tap Quick Add above.',
                          style: AppTypography.bodyMd
                              .copyWith(color: AppColors.onSurfaceMuted),
                        ),
                      )
                    else
                      for (final entry in logs)
                        Padding(
                          padding:
                              const EdgeInsets.only(bottom: AppSpacing.sm),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                HealthCalculator.formatIsoTime12h(
                                    entry.loggedAt),
                                style: AppTypography.bodyMd.tabular,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '+${entry.amountMl} ml',
                                    style: AppTypography.labelMd.tabular
                                        .copyWith(color: AppColors.primary),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  InkWell(
                                    onTap: () async {
                                      await ref
                                          .read(repositoryProvider)
                                          .deleteWaterLog(entry.id);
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
}

class _WaterStat extends StatelessWidget {
  const _WaterStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTypography.labelMd),
        const SizedBox(height: 2),
        Text(value, style: AppTypography.titleMd.tabular.copyWith(color: color)),
      ],
    );
  }
}

class _QuickWaterBtn extends StatelessWidget {
  const _QuickWaterBtn({
    required this.amount,
    required this.icon,
    required this.highlighted,
    required this.onTap,
  });

  final int amount;
  final IconData icon;
  final bool highlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return LifeosCard(
      backgroundColor:
          highlighted ? AppColors.primaryTint : AppColors.surfaceCard,
      borderColor: highlighted
          ? AppColors.primary.withValues(alpha: 0.4)
          : AppColors.outlineSubtle,
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '+$amount ml',
            style: AppTypography.labelLg.tabular.copyWith(
              color: highlighted ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

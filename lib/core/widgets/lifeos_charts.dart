import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class LifeosLinearProgressBar extends StatefulWidget {
  const LifeosLinearProgressBar({
    super.key,
    required this.progress,
    this.color = AppColors.primary,
    this.trackColor = AppColors.surfaceSubtle,
    this.height = 8,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double height;

  @override
  State<LifeosLinearProgressBar> createState() =>
      _LifeosLinearProgressBarState();
}

class _LifeosLinearProgressBarState extends State<LifeosLinearProgressBar> {
  double _begin = 0;

  @override
  void didUpdateWidget(covariant LifeosLinearProgressBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.progress != widget.progress) {
      _begin = oldWidget.progress.clamp(0.0, 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final clamped = widget.progress.clamp(0.0, 1.0);
    final dur = AppMotion.resolve(context, AppMotion.chartFill);
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: widget.trackColor,
        borderRadius: AppRadii.fullAll,
      ),
      clipBehavior: Clip.antiAlias,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: _begin, end: clamped),
        duration: dur,
        curve: AppMotion.chartFillCurve,
        builder: (context, value, _) {
          return FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value,
            child: Container(
              decoration: BoxDecoration(
                color: widget.color,
                borderRadius: AppRadii.fullAll,
              ),
            ),
          );
        },
      ),
    );
  }
}

class BarChartDatum {
  const BarChartDatum({
    required this.label,
    required this.fraction,
    this.color = AppColors.primary,
    this.highlightLabel = false,
  });

  final String label;
  final double fraction;
  final Color color;
  final bool highlightLabel;
}

class LifeosWeeklyBarChart extends StatelessWidget {
  const LifeosWeeklyBarChart({
    super.key,
    required this.items,
    this.height = 96,
  });

  final List<BarChartDatum> items;
  final double height;

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.barRise);
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _AnimatedBarColumn(
                datum: items[i],
                duration: dur,
                delayMs: i * 35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnimatedBarColumn extends StatelessWidget {
  const _AnimatedBarColumn({
    required this.datum,
    required this.duration,
    required this.delayMs,
  });

  final BarChartDatum datum;
  final Duration duration;
  final int delayMs;

  @override
  Widget build(BuildContext context) {
    final safeFraction = datum.fraction.clamp(0.08, 1.0);
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Align(
            alignment: Alignment.bottomCenter,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.12, end: safeFraction),
              duration: duration +
                  Duration(milliseconds: duration == Duration.zero ? 0 : delayMs),
              curve: AppMotion.chartFillCurve,
              builder: (context, value, _) {
                return FractionallySizedBox(
                  heightFactor: value,
                  widthFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(
                      color: datum.color,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppRadii.sm),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          datum.label,
          style: AppTypography.labelMd.copyWith(
            color: datum.highlightLabel
                ? AppColors.accentOrange
                : AppColors.onSurfaceMuted,
          ),
        ),
      ],
    );
  }
}

class LifeosAnimatedIntCounter extends StatefulWidget {
  const LifeosAnimatedIntCounter({
    super.key,
    required this.value,
    required this.formatter,
    required this.style,
  });

  final int value;
  final String Function(int) formatter;
  final TextStyle style;

  @override
  State<LifeosAnimatedIntCounter> createState() =>
      _LifeosAnimatedIntCounterState();
}

class _LifeosAnimatedIntCounterState extends State<LifeosAnimatedIntCounter> {
  int _begin = 0;

  @override
  void didUpdateWidget(covariant LifeosAnimatedIntCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _begin = oldWidget.value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.chartFill);
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: _begin, end: widget.value),
      duration: dur,
      curve: AppMotion.chartFillCurve,
      builder: (context, v, _) => Text(
        widget.formatter(v),
        style: widget.style.tabular,
      ),
    );
  }
}

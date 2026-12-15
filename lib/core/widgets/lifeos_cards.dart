import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import 'lifeos_charts.dart';

class LifeosCard extends StatelessWidget {
  const LifeosCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.borderRadius,
    this.backgroundColor = AppColors.surfaceCard,
    this.borderColor = AppColors.outlineSubtle,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius? borderRadius;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? AppRadii.lgAll;
    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

class LifeosTintedInsightCard extends StatelessWidget {
  const LifeosTintedInsightCard({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.auto_awesome,
    this.badgeText,
  });

  final String title;
  final String body;
  final IconData icon;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: AppRadii.lgAll,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: AppRadii.mdAll,
            ),
            child: Icon(icon, size: 20, color: AppColors.onPrimary),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: AppTypography.labelMd
                            .copyWith(color: AppColors.primary),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (badgeText != null) ...[
                      const SizedBox(width: AppSpacing.xs),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background.withValues(alpha: 0.6),
                          borderRadius: AppRadii.fullAll,
                        ),
                        child: Text(
                          badgeText!,
                          style: AppTypography.labelMd.copyWith(
                            color: AppColors.onSurfaceMuted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(body, style: AppTypography.bodyMd),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LifeosSelectableCard extends StatelessWidget {
  const LifeosSelectableCard({
    super.key,
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.stateChange);
    return AnimatedContainer(
      duration: dur,
      curve: AppMotion.stateChangeCurve,
      decoration: BoxDecoration(
        color: selected ? AppColors.surfaceSubtle : AppColors.surfaceCard,
        borderRadius: AppRadii.lgAll,
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.outlineSubtle,
          width: selected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadii.lgAll,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: dur,
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color:
                        selected ? AppColors.primary : AppColors.primaryTint,
                    borderRadius: AppRadii.mdAll,
                  ),
                  child: Icon(
                    icon,
                    size: 20,
                    color:
                        selected ? AppColors.onPrimary : AppColors.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.titleMd.copyWith(
                      color:
                          selected ? AppColors.primary : AppColors.textPrimary,
                    ),
                  ),
                ),
                if (selected)
                  const Icon(
                    Icons.check_circle,
                    size: 22,
                    color: AppColors.primary,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LifeosMetricCard extends StatelessWidget {
  const LifeosMetricCard({
    super.key,
    required this.label,
    required this.valueText,
    this.targetText,
    required this.footerText,
    required this.progress,
    required this.icon,
    this.useAccent = false,
    this.onTap,
  });

  final String label;
  final String valueText;
  final String? targetText;
  final String footerText;
  final double progress;
  final IconData icon;
  final bool useAccent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final accent = useAccent ? AppColors.accentOrange : AppColors.primary;
    return LifeosCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTypography.labelMd
                      .copyWith(color: AppColors.onSurfaceMuted),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(icon, size: 18, color: accent),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text(
                  valueText,
                  style: AppTypography.headlineMd.tabular,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (targetText != null) ...[
                const SizedBox(width: AppSpacing.xs),
                Text(
                  targetText!,
                  style: AppTypography.labelMd.tabular
                      .copyWith(color: AppColors.onSurfaceMuted),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          LifeosLinearProgressBar(
            progress: progress,
            color: accent,
            height: 6,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            footerText,
            style: AppTypography.labelMd.tabular.copyWith(
              color: useAccent ? AppColors.onSurfaceMuted : AppColors.primary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

/// Exact vector reproduction of the inline SVG leaf + ECG pulse logo
/// from `welcome_screen/code.html`.
class LifeosBrandMark extends StatelessWidget {
  const LifeosBrandMark({super.key, this.size = 20});

  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(size),
      painter: _LifeosBrandMarkPainter(),
    );
  }
}

class _LifeosBrandMarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final sx = size.width / 56;
    final sy = size.height / 56;
    canvas.scale(sx, sy);

    final leafPaint = Paint()
      ..color = AppColors.softMint
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final leafPath = Path()
      ..moveTo(42, 12)
      ..cubicTo(27.5, 12, 16, 21.5, 14, 34.5)
      ..cubicTo(13.4, 38.4, 14.5, 41.8, 16.5, 44)
      ..cubicTo(19.5, 45.2, 23.5, 45.5, 27.5, 44.5)
      ..cubicTo(38.5, 41.8, 44, 31.2, 44, 17.5)
      ..cubicTo(44, 15.5, 43.3, 13.5, 42, 12)
      ..close();

    canvas.drawPath(leafPath, leafPaint);

    final pulsePaint = Paint()
      ..color = AppColors.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final pulsePath = Path()
      ..moveTo(12, 31)
      ..lineTo(21, 31)
      ..lineTo(24.5, 23.5)
      ..lineTo(29, 36.5)
      ..lineTo(32.5, 28.5)
      ..lineTo(35, 31)
      ..lineTo(44, 31);

    canvas.drawPath(pulsePath, pulsePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

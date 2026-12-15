import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';

/// Single shared-controller shimmer effect using built-in ShaderMask.
class LifeosShimmerBox extends StatefulWidget {
  const LifeosShimmerBox({
    super.key,
    this.width = double.infinity,
    required this.height,
    this.borderRadius,
  });

  final double width;
  final double height;
  final BorderRadius? borderRadius;

  @override
  State<LifeosShimmerBox> createState() => _LifeosShimmerBoxState();
}

class _LifeosShimmerBoxState extends State<LifeosShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.shimmerLoop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.borderRadius ?? AppRadii.lgAll;
    if (AppMotion.reducedMotion(context)) {
      return Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: radius,
          border: Border.all(color: AppColors.outlineSubtle),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final slide = _controller.value * 2 - 0.5;
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              begin: Alignment(slide - 0.6, -0.3),
              end: Alignment(slide + 0.6, 0.3),
              colors: [
                AppColors.surfaceCard,
                AppColors.softMint.withValues(alpha: 0.08),
                AppColors.surfaceCard,
              ],
            ).createShader(bounds);
          },
          child: child,
        );
      },
      child: Container(
        width: widget.width,
        height: widget.height,
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: radius,
          border: Border.all(color: AppColors.outlineSubtle),
        ),
      ),
    );
  }
}

class LifeosDashboardSkeleton extends StatelessWidget {
  const LifeosDashboardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Row(
          children: [
            Expanded(child: LifeosShimmerBox(height: 112)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: LifeosShimmerBox(height: 112)),
          ],
        ),
        SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: LifeosShimmerBox(height: 112)),
            SizedBox(width: AppSpacing.md),
            Expanded(child: LifeosShimmerBox(height: 112)),
          ],
        ),
      ],
    );
  }
}

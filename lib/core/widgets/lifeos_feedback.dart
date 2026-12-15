import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_motion.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';

class LifeosOfflineSyncBar extends StatefulWidget {
  const LifeosOfflineSyncBar({
    super.key,
    required this.isOnline,
    required this.pendingCount,
    required this.lastSyncedLabel,
    this.compact = true,
  });

  final bool isOnline;
  final int pendingCount;
  final String lastSyncedLabel;
  final bool compact;

  @override
  State<LifeosOfflineSyncBar> createState() => _LifeosOfflineSyncBarState();
}

class _LifeosOfflineSyncBarState extends State<LifeosOfflineSyncBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _spinController;

  @override
  void initState() {
    super.initState();
    _spinController = AnimationController(
      vsync: this,
      duration: AppMotion.syncSpinLoop,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.compact || AppMotion.reducedMotion(context)) {
      _spinController.stop();
    } else if (!_spinController.isAnimating) {
      _spinController.repeat();
    }
  }

  @override
  void dispose() {
    _spinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    if (widget.compact) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: AppRadii.mdAll,
          border: Border.all(color: AppColors.outlineSubtle),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(
                    widget.isOnline
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off,
                    size: 16,
                    color: widget.isOnline
                        ? AppColors.primary
                        : AppColors.accentOrange,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      widget.isOnline
                          ? 'Online · Local Data Saved'
                          : 'Offline · Local Data Saved',
                      style: AppTypography.labelMd
                          .copyWith(color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Flexible(
              child: Text(
                '${widget.pendingCount} pending · ${widget.lastSyncedLabel}',
                style: AppTypography.labelMd.tabular,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.outlineSubtle),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    reduced
                        ? const Icon(Icons.sync,
                            size: 20, color: AppColors.primary)
                        : RotationTransition(
                            turns: _spinController,
                            child: const Icon(Icons.sync,
                                size: 20, color: AppColors.primary),
                          ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        widget.isOnline
                            ? 'Local Storage Active'
                            : 'Offline Mode Active',
                        style: AppTypography.titleMd,
                        overflow: TextOverflow.ellipsis,
                      ),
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
                  color: AppColors.primaryTint,
                  borderRadius: AppRadii.fullAll,
                ),
                child: Text(
                  'Local Data Saved',
                  style:
                      AppTypography.labelMd.copyWith(color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.outlineSubtle),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Last Synced: ${widget.lastSyncedLabel}',
                  style: AppTypography.labelMd.tabular,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '${widget.pendingCount} Pending Sync',
                style: AppTypography.labelMd.tabular
                    .copyWith(color: AppColors.accentOrange),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LifeosTypingIndicator extends StatefulWidget {
  const LifeosTypingIndicator({super.key});

  @override
  State<LifeosTypingIndicator> createState() => _LifeosTypingIndicatorState();
}

class _LifeosTypingIndicatorState extends State<LifeosTypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.typingLoop,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(AppRadii.sm),
          topRight: Radius.circular(AppRadii.lg),
          bottomLeft: Radius.circular(AppRadii.lg),
          bottomRight: Radius.circular(AppRadii.lg),
        ),
        border: Border.fromBorderSide(
          BorderSide(color: AppColors.outlineSubtle),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (index) {
          return Padding(
            padding: EdgeInsets.only(left: index == 0 ? 0 : 4),
            child: reduced
                ? _dot(0.75)
                : AnimatedBuilder(
                    animation: _controller,
                    builder: (_, __) {
                      final phase = (_controller.value - index * 0.16) % 1.0;
                      final wave = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
                      final opacity = 0.3 + (wave * 0.7);
                      return _dot(opacity.clamp(0.3, 1.0));
                    },
                  ),
          );
        }),
      ),
    );
  }

  Widget _dot(double opacity) {
    return Opacity(
      opacity: opacity,
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class LifeosSuccessCheckmark extends StatefulWidget {
  const LifeosSuccessCheckmark({super.key, this.size = 44});

  final double size;

  @override
  State<LifeosSuccessCheckmark> createState() => _LifeosSuccessCheckmarkState();
}

class _LifeosSuccessCheckmarkState extends State<LifeosSuccessCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    )..forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    return AnimatedBuilder(
      animation: _controller,
      builder: (_, __) {
        final t =
            reduced ? 1.0 : Curves.easeOutCubic.transform(_controller.value);
        return Transform.scale(
          scale: 0.9 + (0.1 * t),
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: AppColors.primaryTint,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.softMint.withValues(alpha: 0.2),
                  blurRadius: 12,
                ),
              ],
            ),
            child: CustomPaint(
              painter: _CheckmarkPainter(progress: t),
            ),
          ),
        );
      },
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  _CheckmarkPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.68)
      ..lineTo(size.width * 0.72, size.height * 0.36);

    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Gentle horizontal shake (±4px over 280ms) from `lifeos_motion_design_spec.md` §8.
class LifeosErrorShake extends StatefulWidget {
  const LifeosErrorShake({
    super.key,
    required this.triggerKey,
    required this.child,
  });

  final int triggerKey;
  final Widget child;

  @override
  State<LifeosErrorShake> createState() => _LifeosErrorShakeState();
}

class _LifeosErrorShakeState extends State<LifeosErrorShake>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _offsetX;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );
    _offsetX = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -4), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -4, end: 4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 4, end: -4), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  @override
  void didUpdateWidget(covariant LifeosErrorShake oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.triggerKey != oldWidget.triggerKey &&
        widget.triggerKey > 0 &&
        !AppMotion.reducedMotion(context)) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _offsetX,
      builder: (_, child) => Transform.translate(
        offset: Offset(_offsetX.value, 0),
        child: child,
      ),
      child: widget.child,
    );
  }
}

class LifeosErrorBanner extends StatelessWidget {
  const LifeosErrorBanner({
    super.key,
    required this.message,
    this.onRetry,
  });

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.onError.withValues(alpha: 0.45),
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: AppTypography.bodyMd.copyWith(color: AppColors.error),
            ),
          ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              child: Text(
                'Retry',
                style: AppTypography.labelMd.copyWith(color: AppColors.primary),
              ),
            ),
        ],
      ),
    );
  }
}

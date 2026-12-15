import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/theme/app_colors.dart';

/// CustomPainter combining:
/// 1. Outer progress arc (#B9E4D0 over #1C2B24 track)
/// 2. Inner rising liquid level clipped to circle
/// 3. 3 lightweight rising Soft Mint bubbles (disabled under reduced motion)
class WaterGaugePainter extends CustomPainter {
  WaterGaugePainter({
    required this.progress,
    required this.bubblePhase,
    required this.showBubbles,
  });

  final double progress;
  final double bubblePhase;
  final bool showBubbles;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = (size.width / 2) - 10;
    final innerRadius = outerRadius - 10;

    // Inner background circle
    final innerBgPaint = Paint()
      ..color = AppColors.background.withValues(alpha: 0.55);
    canvas.drawCircle(center, innerRadius, innerBgPaint);

    // Rising liquid level clipped inside inner circle
    final clamped = progress.clamp(0.0, 1.0);
    if (clamped > 0) {
      canvas.save();
      final clipPath = Path()
        ..addOval(Rect.fromCircle(center: center, radius: innerRadius));
      canvas.clipPath(clipPath);

      final liquidTop =
          (center.dy + innerRadius) - (innerRadius * 2 * clamped);
      final liquidRect = Rect.fromLTRB(
        center.dx - innerRadius,
        liquidTop,
        center.dx + innerRadius,
        center.dy + innerRadius,
      );

      final liquidPaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.16);
      canvas.drawRect(liquidRect, liquidPaint);

      final surfaceLinePaint = Paint()
        ..color = AppColors.primary.withValues(alpha: 0.35)
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(center.dx - innerRadius, liquidTop),
        Offset(center.dx + innerRadius, liquidTop),
        surfaceLinePaint,
      );

      // 3 Floating Soft Mint Bubbles
      if (showBubbles && clamped > 0.12) {
        final specs = [
          (xOffset: -28.0, radius: 3.0, phaseShift: 0.0),
          (xOffset: 22.0, radius: 4.0, phaseShift: 0.35),
          (xOffset: 4.0, radius: 2.2, phaseShift: 0.65),
        ];
        for (final b in specs) {
          final t = (bubblePhase + b.phaseShift) % 1.0;
          final travel = math.min(34.0, innerRadius * 2 * clamped - 8);
          final y = (center.dy + innerRadius - 8) - (travel * t);
          final alpha = t < 0.3 ? (t / 0.3) * 0.45 : (1 - t) * 0.6;
          final bubblePaint = Paint()
            ..color = AppColors.primary.withValues(alpha: alpha.clamp(0.0, 0.5));
          canvas.drawCircle(
            Offset(center.dx + b.xOffset, y),
            b.radius * (0.8 + 0.2 * t),
            bubblePaint,
          );
        }
      }
      canvas.restore();
    }

    // Track ring
    final trackPaint = Paint()
      ..color = AppColors.surfaceSubtle
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12;
    canvas.drawCircle(center, outerRadius, trackPaint);

    // Progress arc starting from -90 deg
    final arcPaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius),
      -math.pi / 2,
      2 * math.pi * clamped,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant WaterGaugePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.bubblePhase != bubblePhase ||
        oldDelegate.showBubbles != showBubbles;
  }
}

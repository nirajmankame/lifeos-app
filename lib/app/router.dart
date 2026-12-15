import 'package:flutter/material.dart';
import 'theme/app_motion.dart';

/// Custom PageRoute matching `lifeos_motion_design_spec.md` §9:
/// FadeTransition + subtle 16px upward/horizontal slide (280ms, easeOutCubic).
class LifeosPageRoute<T> extends PageRouteBuilder<T> {
  LifeosPageRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: const Duration(milliseconds: 280),
          reverseTransitionDuration: AppMotion.surfaceExit,
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (AppMotion.reducedMotion(context)) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.surfaceEnterCurve,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.025),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

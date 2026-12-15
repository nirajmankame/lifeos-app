import 'package:flutter/material.dart';

/// Motion tokens from `lifeos_motion_design_spec.md` using built-in Flutter APIs.
abstract final class AppMotion {
  static const Duration stateChange = Duration(milliseconds: 200);
  static const Duration surfaceEnter = Duration(milliseconds: 320);
  static const Duration surfaceExit = Duration(milliseconds: 220);
  static const Duration chartFill = Duration(milliseconds: 380);
  static const Duration barRise = Duration(milliseconds: 360);
  static const Duration logoSignature = Duration(milliseconds: 2400);
  static const Duration shimmerLoop = Duration(milliseconds: 1400);
  static const Duration typingLoop = Duration(milliseconds: 900);
  static const Duration bubbleLoop = Duration(milliseconds: 2600);
  static const Duration syncSpinLoop = Duration(milliseconds: 2200);

  static const Curve stateChangeCurve = Curves.easeOut;
  static const Curve surfaceEnterCurve = Curves.easeOutCubic;
  static const Curve surfaceExitCurve = Curves.easeIn;
  static const Curve chartFillCurve = Curves.easeOutCubic;

  /// Respects Android's "Remove animations" accessibility setting.
  static bool reducedMotion(BuildContext context) {
    return MediaQuery.disableAnimationsOf(context);
  }

  static Duration resolve(BuildContext context, Duration duration) {
    return reducedMotion(context) ? Duration.zero : duration;
  }
}

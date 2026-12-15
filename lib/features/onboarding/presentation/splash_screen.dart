import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../dashboard/presentation/main_shell_screen.dart';
import '../../lifestyle_observation/presentation/lifestyle_observation_screen.dart';
import 'personal_health_survey_screen.dart';
import 'welcome_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key, this.autoNavigate = true});

  final bool autoNavigate;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _sequenceCtrl;
  late final AnimationController _haloCtrl;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _sequenceCtrl = AnimationController(
      vsync: this,
      duration: AppMotion.logoSignature,
    )..forward();

    _haloCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );

    if (widget.autoNavigate) {
      _scheduleStartupNavigation();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reducedMotion(context)) {
      _haloCtrl.stop();
    } else if (!_haloCtrl.isAnimating) {
      _haloCtrl.repeat(reverse: true);
    }
  }

  Future<void> _scheduleStartupNavigation() async {
    final repo = ref.read(repositoryProvider);
    final profileFuture = repo.getProfile();
    final obsDoneFuture = repo.getSetting('observation_completed');
    final minDelay = Future<void>.delayed(const Duration(milliseconds: 2400));

    final profile = await profileFuture;
    final obsDone = await obsDoneFuture;
    await minDelay;
    if (!mounted) return;

    Widget target;
    if (profile.onboardingCompleted && obsDone == '1') {
      target = const MainShellScreen();
    } else if (profile.onboardingCompleted) {
      target = const LifestyleObservationScreen();
    } else if (profile.onboardingStep > 1) {
      target = PersonalHealthSurveyScreen(initialStep: profile.onboardingStep);
    } else {
      target = const WelcomeScreen();
    }

    Navigator.of(context).pushReplacement(
      LifeosPageRoute(builder: (_) => target),
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _sequenceCtrl.dispose();
    _haloCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reducedMotion(context);
    final glowAnim = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.0, 0.25, curve: Curves.easeOutCubic),
    );
    final logoEntrance = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.08, 0.40, curve: Curves.easeOutCubic),
    );
    final leafGrow = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.18, 0.48, curve: Curves.easeOutCubic),
    );
    final lightSweep = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.40, 0.77, curve: Curves.easeOutCubic),
    );
    final brandFade = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.52, 0.70, curve: Curves.easeOutCubic),
    );
    final taglineFade = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.60, 0.78, curve: Curves.easeOutCubic),
    );
    final footerFade = CurvedAnimation(
      parent: _sequenceCtrl,
      curve: const Interval(0.71, 0.88, curve: Curves.easeOutCubic),
    );

    return Scaffold(
      backgroundColor: AppColors.primaryGreen,
      body: Stack(
        children: [
          // Decorative background rings
          Positioned(
            top: -96,
            right: -96,
            child: Container(
              width: 256,
              height: 256,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surfaceSubtle.withValues(alpha: 0.30),
              ),
            ),
          ),
          Positioned(
            bottom: -112,
            left: -96,
            child: Container(
              width: 288,
              height: 288,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.background.withValues(alpha: 0.40),
              ),
            ),
          ),
          // Step 1: Radial center glow
          Center(
            child: AnimatedBuilder(
              animation: glowAnim,
              builder: (_, __) {
                final t = reduced ? 1.0 : glowAnim.value;
                return Opacity(
                  opacity: 0.7 * t,
                  child: Transform.scale(
                    scale: 0.75 + 0.25 * t,
                    child: Container(
                      width: 256,
                      height: 256,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            AppColors.softMint.withValues(alpha: 0.16),
                            AppColors.primaryGreen.withValues(alpha: 0),
                          ],
                          stops: const [0.0, 0.7],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xxl,
                vertical: AppSpacing.xxxl,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background.withValues(alpha: 0.40),
                      borderRadius: AppRadii.fullAll,
                      border: Border.all(
                        color: AppColors.softMint.withValues(alpha: 0.20),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.accentOrange,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          'Personal Health Coach',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.softMint),
                        ),
                      ],
                    ),
                  ),

                  // Center logo + brand + tagline
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedBuilder(
                        animation: Listenable.merge([
                          _sequenceCtrl,
                          _haloCtrl,
                        ]),
                        builder: (_, child) {
                          final enterT = reduced ? 1.0 : logoEntrance.value;
                          final growT = reduced ? 1.0 : leafGrow.value;
                          final sweepT = reduced ? 1.0 : lightSweep.value;
                          final haloAlpha = reduced
                              ? 0.14
                              : 0.14 + 0.10 * _haloCtrl.value;
                          final angle = -0.07 * (1 - enterT);

                          return Opacity(
                            opacity: enterT,
                            child: Transform.scale(
                              scale: 0.85 + 0.15 * enterT,
                              child: Transform.rotate(
                                angle: angle,
                                child: Hero(
                                  tag: 'lifeos-logo',
                                  child: Container(
                                    width: 96,
                                    height: 96,
                                    padding: const EdgeInsets.all(AppSpacing.md),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: AppRadii.xxlAll,
                                      border: Border.all(
                                        color: AppColors.softMint
                                            .withValues(alpha: 0.30),
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.softMint
                                              .withValues(alpha: haloAlpha),
                                          blurRadius: 24,
                                          spreadRadius: 2,
                                        ),
                                      ],
                                    ),
                                    clipBehavior: Clip.antiAlias,
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        ClipRect(
                                          child: Align(
                                            alignment: Alignment.bottomCenter,
                                            heightFactor: growT.clamp(0.01, 1.0),
                                            child: Image.asset(
                                              'assets/images/lifeos_leaf_logo.png',
                                              fit: BoxFit.contain,
                                            ),
                                          ),
                                        ),
                                        if (!reduced &&
                                            sweepT > 0 &&
                                            sweepT < 1)
                                          Transform.translate(
                                            offset: Offset(
                                              -110 + (240 * sweepT),
                                              0,
                                            ),
                                            child: Transform.rotate(
                                              angle: -0.31,
                                              child: Container(
                                                width: 36,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      Colors.transparent,
                                                      AppColors.softMint
                                                          .withValues(
                                                              alpha: 0.38),
                                                      Colors.transparent,
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _SlideFadeText(
                        animation: brandFade,
                        reduced: reduced,
                        child: Text(
                          'LIFEOS',
                          style: AppTypography.displayLg
                              .copyWith(color: AppColors.onPrimaryGreen),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _SlideFadeText(
                        animation: taglineFade,
                        reduced: reduced,
                        child: Text(
                          'Live Better. Feel Healthier.',
                          style: AppTypography.bodyLg
                              .copyWith(color: AppColors.softMint),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ],
                  ),

                  // Bottom loading + creator credit
                  _SlideFadeText(
                    animation: footerFade,
                    reduced: reduced,
                    child: Column(
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 1.5,
                                color: AppColors.softMint,
                                backgroundColor:
                                    AppColors.softMint.withValues(alpha: 0.25),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Flexible(
                              child: Text(
                                'Preparing your wellness space',
                                style: AppTypography.labelMd.copyWith(
                                  color:
                                      AppColors.softMint.withValues(alpha: 0.8),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Container(
                          width: 128,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppColors.background.withValues(alpha: 0.4),
                            borderRadius: AppRadii.fullAll,
                          ),
                          alignment: Alignment.centerLeft,
                          child: AnimatedBuilder(
                            animation: _sequenceCtrl,
                            builder: (_, __) {
                              final p =
                                  reduced ? 0.67 : _sequenceCtrl.value.clamp(0.15, 1.0);
                              return FractionallySizedBox(
                                widthFactor: p,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.softMint,
                                    borderRadius: AppRadii.fullAll,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          width: 200,
                          padding: const EdgeInsets.only(top: AppSpacing.sm),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color:
                                    AppColors.softMint.withValues(alpha: 0.15),
                              ),
                            ),
                          ),
                          child: Text.rich(
                            TextSpan(
                              text: 'Created by ',
                              style: AppTypography.labelMd.copyWith(
                                color:
                                    AppColors.softMint.withValues(alpha: 0.7),
                              ),
                              children: const [
                                TextSpan(
                                  text: 'Niraj Mankame',
                                  style: TextStyle(
                                    color: AppColors.onPrimaryGreen,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SlideFadeText extends StatelessWidget {
  const _SlideFadeText({
    required this.animation,
    required this.reduced,
    required this.child,
  });

  final Animation<double> animation;
  final bool reduced;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (reduced) return child;
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
            offset: Offset(0, 8 * (1 - animation.value)),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
}

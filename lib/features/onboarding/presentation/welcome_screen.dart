import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/export_service.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../dashboard/presentation/main_shell_screen.dart';
import 'personal_health_survey_screen.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  Future<void> _handleRestoreBackup(
      BuildContext context, WidgetRef ref) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result == null || result.files.single.path == null) return;
      final content = await File(result.files.single.path!).readAsString();
      final ok = await ExportService.importBackupJson(content);
      if (!context.mounted) return;
      if (ok) {
        invalidateLifeosData(ref);
        Navigator.of(context).pushReplacement(
          LifeosPageRoute(builder: (_) => const MainShellScreen()),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selected file is not a valid LIFEOS backup.'),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to read backup file on this device.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dur = AppMotion.resolve(context, AppMotion.surfaceEnter);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: AppSpacing.pagePadding,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - (AppSpacing.xxl * 2),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Brand Header
                    Padding(
                      padding: const EdgeInsets.only(top: AppSpacing.sm),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Hero(
                                  tag: 'lifeos-logo',
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryGreen,
                                      borderRadius: AppRadii.mdAll,
                                      border: Border.all(
                                        color: AppColors.softMint
                                            .withValues(alpha: 0.2),
                                      ),
                                    ),
                                    child: const Center(
                                      child: LifeosBrandMark(size: 20),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.sm),
                                const Text('LIFEOS',
                                    style: AppTypography.titleLg),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: AppRadii.fullAll,
                              border:
                                  Border.all(color: AppColors.outlineSubtle),
                            ),
                            child: const Text(
                              'Personal Coach',
                              style: AppTypography.labelMd,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Illustration & Value Proposition
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: dur,
                      curve: AppMotion.surfaceEnterCurve,
                      builder: (context, t, child) {
                        return Opacity(
                          opacity: t,
                          child: Transform.translate(
                            offset: Offset(0, 10 * (1 - t)),
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: double.infinity,
                            height: 220,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceCard,
                              borderRadius: AppRadii.xlAll,
                              border:
                                  Border.all(color: AppColors.outlineSubtle),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/images/welcome_hero.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xxl),
                          const Text(
                            'Your Health Journey Starts Here.',
                            style: AppTypography.displayLgMobile,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Your lifestyle is unique. Your health plan should be too.',
                            style: AppTypography.bodyLg
                                .copyWith(color: AppColors.onSurfaceMuted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Actions & Privacy Reassurance
                    Column(
                      children: [
                        LifeosPrimaryButton(
                          label: 'Get Started',
                          trailingIcon: Icons.arrow_forward,
                          onPressed: () {
                            Navigator.of(context).push(
                              LifeosPageRoute(
                                builder: (_) =>
                                    const PersonalHealthSurveyScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        LifeosSecondaryButton(
                          label: 'Already have an account',
                          onPressed: () {
                            showModalBottomSheet<void>(
                              context: context,
                              backgroundColor: AppColors.surfaceCard,
                              shape: const RoundedRectangleBorder(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(AppRadii.xl),
                                ),
                              ),
                              builder: (ctx) => Padding(
                                padding: const EdgeInsets.all(AppSpacing.xl),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Restore Local Backup',
                                      style: AppTypography.headlineMd,
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    Text(
                                      'LIFEOS stores all data locally on your device. Import a previously exported LIFEOS JSON backup, or continue to your local dashboard.',
                                      style: AppTypography.bodyMd.copyWith(
                                        color: AppColors.onSurfaceMuted,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.lg),
                                    LifeosPrimaryButton(
                                      label: 'Import LIFEOS Backup (.json)',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        _handleRestoreBackup(context, ref);
                                      },
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    LifeosSecondaryButton(
                                      label: 'Continue to Local Profile',
                                      onPressed: () {
                                        Navigator.pop(ctx);
                                        Navigator.of(context).pushReplacement(
                                          LifeosPageRoute(
                                            builder: (_) =>
                                                const MainShellScreen(),
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: AppSpacing.xs),
                            Flexible(
                              child: Text(
                                'Your personal data stays private and encrypted on your device.',
                                style: AppTypography.labelMd,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

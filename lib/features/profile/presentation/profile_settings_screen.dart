import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/database/app_database.dart';
import '../../../core/models/core_models.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/export_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/lifeos_feedback.dart';
import '../../onboarding/presentation/personal_health_survey_screen.dart';
import '../../onboarding/presentation/welcome_screen.dart';

class ProfileSettingsScreen extends ConsumerWidget {
  const ProfileSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final goals = ref.watch(userGoalsProvider).valueOrNull ?? const [];
    final dietary = ref.watch(dietaryPreferencesProvider).valueOrNull;
    final sync = ref.watch(syncStatusProvider).valueOrNull;

    final activeGoals = goals.where((g) => g.isActive).toList();

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Your Profile', style: AppTypography.headlineLg),
            const SizedBox(height: AppSpacing.xl),

            // Profile Summary Card
            LifeosCard(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.softMint.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            profile?.initials ?? 'AM',
                            style: AppTypography.headlineMd
                                .copyWith(color: AppColors.onPrimaryGreen),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(profile?.name ?? 'Aarav Mehta',
                                style: AppTypography.titleLg),
                            Text(
                              'LIFEOS Member · Offline Profile',
                              style: AppTypography.bodyMd.copyWith(
                                  color: AppColors.onSurfaceMuted),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _ProfileStat(
                          label: 'Age',
                          value: '${profile?.age ?? 29} yrs',
                        ),
                      ),
                      Expanded(
                        child: _ProfileStat(
                          label: 'Height',
                          value: '${(profile?.heightCm ?? 172).round()} cm',
                        ),
                      ),
                      Expanded(
                        child: _ProfileStat(
                          label: 'Weight',
                          value:
                              '${(profile?.currentWeightKg ?? 72).round()} kg',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  const SizedBox(height: AppSpacing.md),
                  const Text('Health Goals', style: AppTypography.labelMd),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: activeGoals
                        .map((g) => LifeosStatusPill(label: g.label))
                        .toList(),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text('Dietary Preferences', style: AppTypography.labelMd),
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    children: [
                      LifeosStatusPill(
                        label: dietary?.dietType ?? 'Vegetarian',
                        backgroundColor: AppColors.surfaceSubtle,
                        foregroundColor: AppColors.textPrimary,
                      ),
                      if ((dietary?.allergies ?? '').isNotEmpty)
                        LifeosStatusPill(
                          label: 'No ${dietary!.allergies}',
                          backgroundColor: AppColors.surfaceSubtle,
                          foregroundColor: AppColors.textPrimary,
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Offline & Sync Status Card
            LifeosOfflineSyncBar(
              compact: false,
              isOnline: sync?.isOnline ?? false,
              pendingCount: sync?.pendingCount ?? 0,
              lastSyncedLabel: sync?.lastSyncedLabel ?? 'Local Only',
            ),
            const SizedBox(height: AppSpacing.xl),

            // Settings Group 1
            LifeosCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.person_outline,
                    label: 'Edit Personal Information',
                    onTap: () => _openEditPersonalDialog(context, ref, profile),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.flag_outlined,
                    label: 'Update Health Goals',
                    onTap: () => _openGoalsSheet(context, ref),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.schedule,
                    label: 'Lifestyle Schedule',
                    onTap: () => Navigator.of(context).push(
                      LifeosPageRoute(
                        builder: (_) =>
                            const PersonalHealthSurveyScreen(initialStep: 4),
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.restaurant,
                    label: 'Food Preferences',
                    onTap: () => Navigator.of(context).push(
                      LifeosPageRoute(
                        builder: (_) =>
                            const PersonalHealthSurveyScreen(initialStep: 3),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Settings Group 2
            LifeosCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _SettingsRow(
                    icon: Icons.notifications_outlined,
                    label: 'Notification Settings',
                    onTap: () => _openNotificationSheet(context, ref, profile),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.dark_mode,
                    label: 'Light / Dark Theme',
                    trailingText: 'Dark',
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceCard,
                        title: const Text('Theme Appearance',
                            style: AppTypography.headlineMd),
                        content: const Text(
                          'LIFEOS uses the Modern Organic Dark Minimalism palette (#0D1512 canvas & #B9E4D0 Soft Mint) designed for calm, low-glare readability at any hour.',
                          style: AppTypography.bodyMd,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.verified_user_outlined,
                    label: 'Data Privacy',
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceCard,
                        title: const Text('Data Privacy',
                            style: AppTypography.headlineMd),
                        content: const Text(
                          'All LIFEOS health, nutrition, sleep, hydration, and coaching data is stored exclusively in a local SQLite database on your Android device. Zero third-party tracking or paid cloud APIs are used.',
                          style: AppTypography.bodyMd,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.download,
                    label: 'Export My Data',
                    onTap: () async {
                      try {
                        final path = await ExportService.exportAndShare();
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Exported backup: $path')),
                        );
                      } catch (e) {
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Export failed: $e')),
                        );
                      }
                    },
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.restart_alt,
                    iconColor: AppColors.error,
                    label: 'Reset My Data',
                    labelColor: AppColors.error,
                    onTap: () => _confirmReset(context, ref),
                  ),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  _SettingsRow(
                    icon: Icons.info_outline,
                    iconColor: AppColors.onSurfaceMuted,
                    label: 'About LIFEOS',
                    trailingText: 'v1.0',
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        backgroundColor: AppColors.surfaceCard,
                        title: const Text('LIFEOS v1.0',
                            style: AppTypography.headlineMd),
                        content: const Text(
                          'LIFEOS – Personal Health Coach\nLive Better. Feel Healthier.\n\nCreated by Niraj Mankame',
                          style: AppTypography.bodyMd,
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: const Text('OK'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openEditPersonalDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile? profile,
  ) async {
    if (profile == null) return;
    final nameCtrl = TextEditingController(text: profile.name);
    final ageCtrl = TextEditingController(text: profile.age.toString());
    final heightCtrl =
        TextEditingController(text: profile.heightCm.round().toString());
    final weightCtrl =
        TextEditingController(text: profile.currentWeightKg.round().toString());

    String? errorMsg;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppColors.surfaceCard,
          title: const Text('Edit Personal Information',
              style: AppTypography.headlineMd),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Name')),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                    controller: ageCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Age')),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                    controller: heightCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Height (cm)')),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                    controller: weightCtrl,
                    keyboardType: TextInputType.number,
                    decoration:
                        const InputDecoration(labelText: 'Weight (kg)')),
                if (errorMsg != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    errorMsg!,
                    style:
                        AppTypography.labelMd.copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            SizedBox(
              width: 110,
              child: LifeosPrimaryButton(
                label: 'Save',
                padding: const EdgeInsets.symmetric(vertical: 10),
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  final age = int.tryParse(ageCtrl.text.trim());
                  final height = double.tryParse(heightCtrl.text.trim());
                  final weight = double.tryParse(weightCtrl.text.trim());
                  if (name.isEmpty ||
                      age == null ||
                      age < 13 ||
                      age > 100 ||
                      height == null ||
                      height < 100 ||
                      height > 240 ||
                      weight == null ||
                      weight < 30 ||
                      weight > 250) {
                    setDialogState(() => errorMsg =
                        'Check inputs (age 13–100, height 100–240 cm, weight 30–250 kg).');
                    return;
                  }
                  final updated = profile.copyWith(
                    name: name,
                    age: age,
                    heightCm: height,
                    currentWeightKg: weight,
                  );
                  await ref.read(repositoryProvider).saveProfile(updated);
                  invalidateLifeosData(ref);
                  if (ctx.mounted) Navigator.pop(ctx);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openGoalsSheet(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => Consumer(
        builder: (ctx, modalRef, _) {
          final goals = modalRef.watch(userGoalsProvider).valueOrNull ?? const [];
          return Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Update Health Goals', style: AppTypography.headlineMd),
                const SizedBox(height: AppSpacing.md),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: goals.map((g) {
                    return LifeosChip(
                      label: g.label,
                      selected: g.isActive,
                      onTap: () async {
                        await modalRef
                            .read(repositoryProvider)
                            .toggleGoal(g.goalKey);
                        invalidateLifeosData(modalRef);
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.xl),
                LifeosPrimaryButton(
                  label: 'Done',
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openNotificationSheet(
    BuildContext context,
    WidgetRef ref,
    UserProfile? profile,
  ) async {
    final repo = ref.read(repositoryProvider);
    final saved = await repo.getSetting('notifications_enabled');
    var enabled = saved == '1';
    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Notification Settings', style: AppTypography.headlineMd),
              const SizedBox(height: AppSpacing.sm),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                activeThumbColor: AppColors.primary,
                title: const Text('Daily Wellness Reminders'),
                subtitle: const Text(
                    'Hydration, meals, evening walk, and bedtime nudges.'),
                value: enabled,
                onChanged: (v) async {
                  setModalState(() => enabled = v);
                  await repo.setSetting('notifications_enabled', v ? '1' : '0');
                  if (v) {
                    await NotificationService.instance
                        .requestPermissionIfNeeded();
                  }
                  if (profile != null) {
                    await NotificationService.instance
                        .scheduleDailyWellnessReminders(
                      enabled: v,
                      wakeTime: profile.wakeTime,
                      lunchTime: profile.lunchTime,
                      dinnerTime: profile.dinnerTime,
                      sleepTime: profile.sleepTime,
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surfaceCard,
        title: const Text('Reset My Data?', style: AppTypography.headlineMd),
        content: const Text(
          'This will permanently erase all locally stored logs, goals, and profile settings on this device.',
          style: AppTypography.bodyMd,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              await AppDatabase.instance.resetAllUserData();
              invalidateLifeosData(ref);
              if (!context.mounted) return;
              Navigator.of(context).pushAndRemoveUntil(
                LifeosPageRoute(builder: (_) => const WelcomeScreen()),
                (_) => false,
              );
            },
            child: Text(
              'Reset',
              style: AppTypography.labelLg.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTypography.labelMd),
        const SizedBox(height: 2),
        Text(value, style: AppTypography.titleMd.tabular),
      ],
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.iconColor = AppColors.primary,
    this.labelColor = AppColors.textPrimary,
    this.trailingText,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color iconColor;
  final Color labelColor;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.md,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon, size: 20, color: iconColor),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      label,
                      style: AppTypography.bodyMd.copyWith(color: labelColor),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            trailingText != null
                ? Text(trailingText!, style: AppTypography.labelMd.tabular)
                : const Icon(Icons.chevron_right,
                    size: 18, color: AppColors.onSurfaceMuted),
          ],
        ),
      ),
    );
  }
}

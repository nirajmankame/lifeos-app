import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../../app/theme/app_typography.dart';
import '../models/core_models.dart';
import '../providers/lifeos_providers.dart';
import '../services/health_calculator.dart';
import 'lifeos_buttons.dart';
import 'lifeos_chips.dart';
import 'lifeos_feedback.dart';

abstract final class QuickLogSheets {
  static Future<void> showAddWaterSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final customController = TextEditingController();
    String? errorMsg;
    var shakeKey = 0;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) => Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.xxl,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Add Water', style: AppTypography.headlineMd),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Quickly log your hydration intake.',
                  style: AppTypography.bodyMd
                      .copyWith(color: AppColors.onSurfaceMuted),
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [150, 250, 500].map((ml) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: ml == 500 ? 0 : 8),
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            backgroundColor: ml == 250
                                ? AppColors.primaryTint
                                : AppColors.background,
                            side: BorderSide(
                              color: ml == 250
                                  ? AppColors.primary
                                  : AppColors.outlineSubtle,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: AppRadii.lgAll,
                            ),
                          ),
                          onPressed: () async {
                            final today = ref.read(todayIsoProvider);
                            await ref
                                .read(repositoryProvider)
                                .logWater(today, ml);
                            invalidateLifeosData(ref);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                          child: Text(
                            '+$ml ml',
                            style: AppTypography.labelLg.tabular.copyWith(
                              color: ml == 250
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: AppSpacing.lg),
                LifeosErrorShake(
                  triggerKey: shakeKey,
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: customController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            hintText: 'Custom amount (ml)',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      SizedBox(
                        width: 110,
                        child: LifeosPrimaryButton(
                          label: 'Add',
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          onPressed: () async {
                            final ml =
                                int.tryParse(customController.text.trim());
                            if (ml == null || ml <= 0 || ml > 3000) {
                              setModalState(() {
                                errorMsg =
                                    'Enter an amount between 1 and 3,000 ml.';
                                shakeKey++;
                              });
                              return;
                            }
                            final today = ref.read(todayIsoProvider);
                            await ref
                                .read(repositoryProvider)
                                .logWater(today, ml);
                            invalidateLifeosData(ref);
                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                if (errorMsg != null) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    errorMsg!,
                    style:
                        AppTypography.labelMd.copyWith(color: AppColors.error),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  static Future<void> showRecordSleepSheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    var bedtime = const TimeOfDay(hour: 22, minute: 45);
    var wakeTime = const TimeOfDay(hour: 6, minute: 15);
    final noteController = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final bedStr =
                '${bedtime.hour.toString().padLeft(2, '0')}:${bedtime.minute.toString().padLeft(2, '0')}';
            final wakeStr =
                '${wakeTime.hour.toString().padLeft(2, '0')}:${wakeTime.minute.toString().padLeft(2, '0')}';
            final durationMin =
                HealthCalculator.calculateSleepDurationMin(bedStr, wakeStr);

            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.xxl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Record Sleep', style: AppTypography.headlineMd),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Calculated duration: ${HealthCalculator.formatDuration(durationMin)}',
                    style: AppTypography.labelLg.tabular
                        .copyWith(color: AppColors.primary),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      Expanded(
                        child: _TimePickerBox(
                          label: 'Bedtime',
                          value: HealthCalculator.formatTime12h(bedStr),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: bedtime,
                            );
                            if (picked != null) {
                              setModalState(() => bedtime = picked);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: _TimePickerBox(
                          label: 'Wake-up Time',
                          value: HealthCalculator.formatTime12h(wakeStr),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: ctx,
                              initialTime: wakeTime,
                            );
                            if (picked != null) {
                              setModalState(() => wakeTime = picked);
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: noteController,
                    decoration: const InputDecoration(
                      hintText: 'Optional sleep note (e.g. Restful)',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LifeosPrimaryButton(
                    label: 'Save Sleep Entry',
                    onPressed: () async {
                      final now = DateTime.now();
                      final wakeDt = DateTime(
                        now.year,
                        now.month,
                        now.day,
                        wakeTime.hour,
                        wakeTime.minute,
                      );
                      var bedDt = DateTime(
                        now.year,
                        now.month,
                        now.day,
                        bedtime.hour,
                        bedtime.minute,
                      );
                      if (!bedDt.isBefore(wakeDt)) {
                        bedDt = bedDt.subtract(const Duration(days: 1));
                      }
                      final today = ref.read(todayIsoProvider);
                      await ref.read(repositoryProvider).logSleep(
                            dateIso: today,
                            bedtime: bedDt,
                            wakeTime: wakeDt,
                            qualityNote: noteController.text.trim(),
                          );
                      invalidateLifeosData(ref);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static Future<void> showAddActivitySheet(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final titleController = TextEditingController(text: 'Evening Walk');
    final durationController = TextEditingController(text: '25');
    final stepsController = TextEditingController();
    var selectedType = 'walk';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.xxl,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Add Activity', style: AppTypography.headlineMd),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      ('walk', 'Walk'),
                      ('stretch', 'Mobility / Stretch'),
                      ('run', 'Jog / Run'),
                      ('workout', 'Workout'),
                    ].map((opt) {
                      return LifeosChip(
                        label: opt.$2,
                        selected: selectedType == opt.$1,
                        onTap: () => setModalState(() {
                          selectedType = opt.$1;
                          titleController.text = opt.$2;
                        }),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: titleController,
                    decoration: const InputDecoration(labelText: 'Activity Name'),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: durationController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Duration (min)',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: TextField(
                          controller: stepsController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Steps (optional)',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  LifeosPrimaryButton(
                    label: 'Save Activity',
                    onPressed: () async {
                      final mins =
                          int.tryParse(durationController.text.trim()) ?? 20;
                      final steps =
                          int.tryParse(stepsController.text.trim()) ?? 0;
                      final today = ref.read(todayIsoProvider);
                      await ref.read(repositoryProvider).logActivity(
                            dateIso: today,
                            title: titleController.text.trim().isEmpty
                                ? 'Physical Activity'
                                : titleController.text.trim(),
                            activityType: selectedType,
                            durationMin: mins.clamp(1, 300),
                            steps: steps,
                          );
                      invalidateLifeosData(ref);
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  static Future<void> showLogFoodSheet(
    BuildContext context,
    WidgetRef ref, {
    String initialMeal = 'lunch',
  }) async {
    final searchCtrl = TextEditingController();
    var selectedMeal = initialMeal;
    var servings = 1.0;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surfaceCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xl)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return SizedBox(
              height: MediaQuery.sizeOf(ctx).height * 0.72,
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xl,
                  AppSpacing.xl,
                  AppSpacing.xl,
                  MediaQuery.viewInsetsOf(ctx).bottom + AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Log Food', style: AppTypography.headlineMd),
                        Text(
                          servings == 1
                              ? '1 serving'
                              : '${servings.toStringAsFixed(0)} servings',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: ['breakfast', 'lunch', 'snacks', 'dinner']
                            .map((meal) {
                          final label =
                              meal[0].toUpperCase() + meal.substring(1);
                          return Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.sm),
                            child: LifeosChip(
                              label: label,
                              selected: selectedMeal == meal,
                              onTap: () =>
                                  setModalState(() => selectedMeal = meal),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: searchCtrl,
                      onChanged: (_) => setModalState(() {}),
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Search Chapati, Dal, Poha, Idli, Paneer...',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        const Text('Servings:', style: AppTypography.labelMd),
                        const SizedBox(width: AppSpacing.sm),
                        IconButton(
                          onPressed: () => setModalState(
                              () => servings = (servings - 1).clamp(1, 10)),
                          icon: const Icon(Icons.remove_circle_outline,
                              color: AppColors.primary),
                        ),
                        Text(servings.toStringAsFixed(0),
                            style: AppTypography.titleMd.tabular),
                        IconButton(
                          onPressed: () => setModalState(
                              () => servings = (servings + 1).clamp(1, 10)),
                          icon: const Icon(Icons.add_circle_outline,
                              color: AppColors.primary),
                        ),
                      ],
                    ),
                    Expanded(
                      child: FutureBuilder<List<FoodItem>>(
                        future: ref
                            .read(repositoryProvider)
                            .searchFoods(searchCtrl.text),
                        builder: (context, snapshot) {
                          final foods = snapshot.data ?? const [];
                          return ListView.separated(
                            itemCount: foods.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.xs),
                            itemBuilder: (_, idx) {
                              final item = foods[idx];
                              return Container(
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: AppRadii.mdAll,
                                  border: Border.all(
                                      color: AppColors.outlineSubtle),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            '${item.name} (${item.servingLabel})',
                                            style: AppTypography.labelMd.copyWith(
                                                color: AppColors.textPrimary),
                                          ),
                                          Text(
                                            '${item.calories} kcal · P: ${item.proteinG.round()}g · C: ${item.carbsG.round()}g · F: ${item.fatG.round()}g',
                                            style:
                                                AppTypography.labelMd.tabular,
                                          ),
                                        ],
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        final today =
                                            ref.read(todayIsoProvider);
                                        await ref
                                            .read(repositoryProvider)
                                            .logFood(
                                              dateIso: today,
                                              mealType: selectedMeal,
                                              food: item,
                                              servings: servings,
                                            );
                                        invalidateLifeosData(ref);
                                        if (ctx.mounted) {
                                          Navigator.pop(ctx);
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                              content: Row(
                                                children: [
                                                  const LifeosSuccessCheckmark(
                                                      size: 24),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      'Logged ${item.name}',
                                                      style:
                                                          AppTypography.bodyMd,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }
                                      },
                                      child: Text(
                                        '+ Add',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _TimePickerBox extends StatelessWidget {
  const _TimePickerBox({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: AppRadii.defaultAll,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadii.defaultAll,
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelMd),
            const SizedBox(height: AppSpacing.xs),
            Text(value, style: AppTypography.titleMd.tabular),
          ],
        ),
      ),
    );
  }
}

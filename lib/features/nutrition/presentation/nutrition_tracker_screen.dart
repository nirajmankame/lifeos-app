import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/core_models.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/lifeos_feedback.dart';
import '../../../core/widgets/quick_log_sheets.dart';

class NutritionTrackerScreen extends ConsumerStatefulWidget {
  const NutritionTrackerScreen({super.key});

  @override
  ConsumerState<NutritionTrackerScreen> createState() =>
      _NutritionTrackerScreenState();
}

class _NutritionTrackerScreenState
    extends ConsumerState<NutritionTrackerScreen> {
  final _searchCtrl = TextEditingController();
  final _customNameCtrl = TextEditingController();
  final _customCalCtrl = TextEditingController();
  final _customProCtrl = TextEditingController();
  final _customCarbsCtrl = TextEditingController();
  final _customFatCtrl = TextEditingController();

  int _servings = 1;
  String _selectedMeal = 'lunch';
  bool _showCustomForm = false;
  bool _previewEmpty = false;
  String? _customFormError;
  int _customShakeKey = 0;

  @override
  void dispose() {
    _searchCtrl.dispose();
    _customNameCtrl.dispose();
    _customCalCtrl.dispose();
    _customProCtrl.dispose();
    _customCarbsCtrl.dispose();
    _customFatCtrl.dispose();
    super.dispose();
  }

  Future<void> _logCatalogFood(FoodItem item) async {
    final today = ref.read(todayIsoProvider);
    await ref.read(repositoryProvider).logFood(
          dateIso: today,
          mealType: _selectedMeal,
          food: item,
          servings: _servings.toDouble(),
        );
    invalidateLifeosData(ref);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${_servings}x ${item.name} to $_selectedMeal'),
      ),
    );
  }

  Future<void> _saveCustomFood() async {
    final name = _customNameCtrl.text.trim();
    final cal = int.tryParse(_customCalCtrl.text.trim());
    final pro = double.tryParse(_customProCtrl.text.trim()) ?? 0;
    final carbs = double.tryParse(_customCarbsCtrl.text.trim()) ?? 0;
    final fat = double.tryParse(_customFatCtrl.text.trim()) ?? 0;
    if (name.isEmpty || cal == null || cal <= 0 || cal > 5000) {
      setState(() {
        _customFormError = 'Enter a food name and calories (1–5,000 kcal).';
        _customShakeKey++;
      });
      return;
    }
    setState(() => _customFormError = null);

    final repo = ref.read(repositoryProvider);
    final id = await repo.addCustomFood(
      name: name,
      servingLabel: '1 serving',
      calories: cal,
      proteinG: pro,
      carbsG: carbs,
      fatG: fat,
    );
    final today = ref.read(todayIsoProvider);
    await repo.logFood(
      dateIso: today,
      mealType: _selectedMeal,
      food: FoodItem(
        id: id,
        name: name,
        servingLabel: '1 serving',
        calories: cal,
        proteinG: pro,
        carbsG: carbs,
        fatG: fat,
        fiberG: 0,
        isCustom: true,
      ),
      servings: _servings.toDouble(),
    );
    _customNameCtrl.clear();
    _customCalCtrl.clear();
    _customProCtrl.clear();
    _customCarbsCtrl.clear();
    _customFatCtrl.clear();
    setState(() => _showCustomForm = false);
    invalidateLifeosData(ref);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).valueOrNull;
    final dietary = ref.watch(dietaryPreferencesProvider).valueOrNull;
    final allergies = dietary?.allergyList ?? const <String>[];
    final summary = ref.watch(todaySummaryProvider).valueOrNull;
    final catalog = ref.watch(foodCatalogProvider).valueOrNull ?? const [];
    final todayLogs = ref.watch(foodLogsTodayProvider).valueOrNull ?? const [];

    final dateLabel = DateFormat('EEEE, MMM d').format(DateTime.now());
    final fmt = NumberFormat.decimalPattern();

    final calGoal = profile?.calorieGoal ?? 1900;
    final proGoal = profile?.proteinGoalG ?? 78;
    final carbGoal = profile?.carbsGoalG ?? 220;
    final fatGoal = profile?.fatGoalG ?? 60;
    final fiberGoal = profile?.fiberGoalG ?? 28;

    final curCal = summary?.calories ?? 0;
    final calLeft = math.max(0, calGoal - curCal);
    final showEmpty = _previewEmpty || todayLogs.isEmpty;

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
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(dateLabel, style: AppTypography.labelMd),
                      const Text(
                        'Your Nutrition',
                        style: AppTypography.headlineLg,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.onPrimary,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg,
                      vertical: AppSpacing.sm,
                    ),
                  ),
                  onPressed: () => QuickLogSheets.showLogFoodSheet(
                    context,
                    ref,
                    initialMeal: _selectedMeal,
                  ),
                  icon: const Icon(Icons.add, size: 18),
                  label: Text(
                    'Add Food',
                    style: AppTypography.labelMd.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),

            // Search Food, Indian Food Quick-Pick & Custom Entry
            LifeosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (val) =>
                        ref.read(foodSearchQueryProvider.notifier).state = val,
                    decoration: const InputDecoration(
                      fillColor: AppColors.background,
                      prefixIcon:
                          Icon(Icons.search, color: AppColors.onSurfaceMuted),
                      hintText: 'Search Chapati, Dal, Poha, Idli, Paneer...',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Target Meal Selector
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children:
                          ['breakfast', 'lunch', 'snacks', 'dinner'].map((m) {
                        final label = m[0].toUpperCase() + m.substring(1);
                        return Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.sm),
                          child: LifeosChip(
                            label: label,
                            selected: _selectedMeal == m,
                            onTap: () => setState(() => _selectedMeal = m),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),

                  // Scrollable Indian Food Quick-Pick List
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 196),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: catalog.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppSpacing.xs),
                      itemBuilder: (context, idx) {
                        final item = catalog[idx];
                        final matchedAllergens = allergies
                            .where((a) =>
                                item.allergenTags.toLowerCase().contains(a) ||
                                item.name.toLowerCase().contains(a))
                            .toList();
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.sm,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: AppRadii.mdAll,
                            border: Border.all(
                              color: matchedAllergens.isNotEmpty
                                  ? AppColors.accentOrange.withValues(alpha: 0.45)
                                  : AppColors.outlineSubtle,
                            ),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${item.name} (${item.servingLabel})',
                                      style: AppTypography.labelMd.copyWith(
                                          color: AppColors.textPrimary),
                                    ),
                                    Text(
                                      '${item.calories} kcal · P: ${item.proteinG.round()}g · C: ${item.carbsG.round()}g · F: ${item.fatG.round()}g',
                                      style: AppTypography.labelMd.tabular,
                                    ),
                                    if (matchedAllergens.isNotEmpty)
                                      Text(
                                        'Allergen alert: ${matchedAllergens.join(', ')}',
                                        style: AppTypography.labelMd.copyWith(
                                          color: AppColors.accentOrange,
                                          fontSize: 11,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              InkWell(
                                borderRadius: AppRadii.fullAll,
                                onTap: () => _logCatalogFood(item),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.sm,
                                    vertical: AppSpacing.xs,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryTint,
                                    borderRadius: AppRadii.fullAll,
                                  ),
                                  child: Text(
                                    '+ Add',
                                    style: AppTypography.labelMd.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  const Divider(height: 1, color: AppColors.outlineSubtle),
                  const SizedBox(height: AppSpacing.sm),

                  // Serving Stepper + Custom Food Toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: AppRadii.fullAll,
                          border: Border.all(color: AppColors.outlineSubtle),
                        ),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => setState(
                                  () => _servings = math.max(1, _servings - 1)),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.remove,
                                    size: 16, color: AppColors.primary),
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm),
                              child: Text(
                                '$_servings ${_servings == 1 ? 'serving' : 'servings'}',
                                style: AppTypography.labelMd.tabular
                                    .copyWith(color: AppColors.textPrimary),
                              ),
                            ),
                            InkWell(
                              onTap: () => setState(() =>
                                  _servings = math.min(10, _servings + 1)),
                              child: Container(
                                width: 24,
                                height: 24,
                                decoration: const BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add,
                                    size: 16, color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: TextButton(
                          onPressed: () =>
                              setState(() => _showCustomForm = !_showCustomForm),
                          child: Text(
                            '+ Custom Food',
                            style: AppTypography.labelMd
                                .copyWith(color: AppColors.primary),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Collapsible Custom Food Form
                  if (_showCustomForm) ...[
                    const SizedBox(height: AppSpacing.sm),
                    const Divider(height: 1, color: AppColors.outlineSubtle),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      controller: _customNameCtrl,
                      decoration: const InputDecoration(
                        fillColor: AppColors.background,
                        hintText: 'Food name',
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customCalCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              fillColor: AppColors.background,
                              hintText: 'Calories (kcal)',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextField(
                            controller: _customProCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              fillColor: AppColors.background,
                              hintText: 'Protein (g)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customCarbsCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              fillColor: AppColors.background,
                              hintText: 'Carbs (g)',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: TextField(
                            controller: _customFatCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              fillColor: AppColors.background,
                              hintText: 'Fat (g)',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    LifeosErrorShake(
                      triggerKey: _customShakeKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_customFormError != null) ...[
                            Text(
                              _customFormError!,
                              style: AppTypography.labelMd
                                  .copyWith(color: AppColors.error),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                          LifeosPrimaryButton(
                            label: 'Save & Log Custom Food',
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            onPressed: _saveCustomFood,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Daily Nutrition Summary
            LifeosCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Expanded(
                        child: Text(
                          'Daily Nutrition Summary',
                          style: AppTypography.titleMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            setState(() => _previewEmpty = !_previewEmpty),
                        child: Text(
                          _previewEmpty ? 'Live Data' : 'Empty State',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  if (showEmpty)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(Icons.restaurant_menu,
                                size: 28, color: AppColors.primary),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              'No meals logged today yet. Tap Add Food to begin.',
                              style: AppTypography.bodyMd.copyWith(
                                color: AppColors.onSurfaceMuted,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: AppRadii.mdAll,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Daily Calories',
                                  style: AppTypography.labelMd),
                              Text.rich(
                                TextSpan(
                                  text: fmt.format(curCal),
                                  style: AppTypography.headlineMd.tabular,
                                  children: [
                                    TextSpan(
                                      text: ' / ${fmt.format(calGoal)} kcal',
                                      style: AppTypography.labelMd.tabular
                                          .copyWith(
                                              color: AppColors.onSurfaceMuted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          LifeosStatusPill(
                            label: '$calLeft left',
                            backgroundColor: AppColors.accentTint,
                            foregroundColor: AppColors.accentOrange,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: AppSpacing.md,
                      crossAxisSpacing: AppSpacing.md,
                      childAspectRatio: 3.1,
                      children: [
                        _MacroBar(
                          label: 'Protein',
                          current: (summary?.proteinG ?? 0).round(),
                          goal: proGoal,
                          color: AppColors.primary,
                        ),
                        _MacroBar(
                          label: 'Carbs',
                          current: (summary?.carbsG ?? 0).round(),
                          goal: carbGoal,
                          color: AppColors.primary,
                        ),
                        _MacroBar(
                          label: 'Fat',
                          current: (summary?.fatG ?? 0).round(),
                          goal: fatGoal,
                          color: AppColors.accentOrange,
                        ),
                        _MacroBar(
                          label: 'Fiber',
                          current: (summary?.fiberG ?? 0).round(),
                          goal: fiberGoal,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),

            // Meal Sections
            _MealSectionCard(
              mealType: 'breakfast',
              title: 'Breakfast',
              icon: Icons.breakfast_dining,
              iconColor: AppColors.accentOrange,
              entries:
                  todayLogs.where((e) => e.mealType == 'breakfast').toList(),
              onLogTap: () => QuickLogSheets.showLogFoodSheet(
                context,
                ref,
                initialMeal: 'breakfast',
              ),
              onDelete: (id) async {
                await ref.read(repositoryProvider).deleteFoodLog(id);
                invalidateLifeosData(ref);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _MealSectionCard(
              mealType: 'lunch',
              title: 'Lunch',
              icon: Icons.lunch_dining,
              iconColor: AppColors.primary,
              entries: todayLogs.where((e) => e.mealType == 'lunch').toList(),
              onLogTap: () => QuickLogSheets.showLogFoodSheet(
                context,
                ref,
                initialMeal: 'lunch',
              ),
              onDelete: (id) async {
                await ref.read(repositoryProvider).deleteFoodLog(id);
                invalidateLifeosData(ref);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _MealSectionCard(
              mealType: 'snacks',
              title: 'Snacks',
              icon: Icons.bakery_dining,
              iconColor: AppColors.accentOrange,
              entries: todayLogs.where((e) => e.mealType == 'snacks').toList(),
              onLogTap: () => QuickLogSheets.showLogFoodSheet(
                context,
                ref,
                initialMeal: 'snacks',
              ),
              onDelete: (id) async {
                await ref.read(repositoryProvider).deleteFoodLog(id);
                invalidateLifeosData(ref);
              },
            ),
            const SizedBox(height: AppSpacing.md),
            _MealSectionCard(
              mealType: 'dinner',
              title: 'Dinner',
              icon: Icons.dinner_dining,
              iconColor: AppColors.onSurfaceMuted,
              entries: todayLogs.where((e) => e.mealType == 'dinner').toList(),
              onLogTap: () => QuickLogSheets.showLogFoodSheet(
                context,
                ref,
                initialMeal: 'dinner',
              ),
              onDelete: (id) async {
                await ref.read(repositoryProvider).deleteFoodLog(id);
                invalidateLifeosData(ref);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _MacroBar extends StatelessWidget {
  const _MacroBar({
    required this.label,
    required this.current,
    required this.goal,
    required this.color,
  });

  final String label;
  final int current;
  final int goal;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label,
                style: AppTypography.labelMd
                    .copyWith(color: AppColors.textPrimary)),
            Text(
              '$current / ${goal}g',
              style: AppTypography.labelMd.tabular.copyWith(color: color),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        LifeosLinearProgressBar(
          progress: goal > 0 ? current / goal : 0,
          color: color,
          height: 6,
        ),
      ],
    );
  }
}

class _MealSectionCard extends StatelessWidget {
  const _MealSectionCard({
    required this.mealType,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.entries,
    required this.onLogTap,
    required this.onDelete,
  });

  final String mealType;
  final String title;
  final IconData icon;
  final Color iconColor;
  final List<FoodLogEntry> entries;
  final VoidCallback onLogTap;
  final ValueChanged<int> onDelete;

  @override
  Widget build(BuildContext context) {
    final totalCal = entries.fold<int>(0, (sum, e) => sum + e.calories);

    if (entries.isEmpty) {
      return LifeosCard(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Row(
                children: [
                  Icon(icon, size: 20, color: iconColor),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: AppTypography.titleMd),
                        const Text(
                          'No meal logged yet',
                          style: AppTypography.labelMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            InkWell(
              borderRadius: AppRadii.fullAll,
              onTap: onLogTap,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryTint,
                  borderRadius: AppRadii.fullAll,
                ),
                child: Text(
                  '+ Log',
                  style: AppTypography.labelMd.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return LifeosCard(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(icon, size: 20, color: iconColor),
                  const SizedBox(width: AppSpacing.sm),
                  Text(title, style: AppTypography.titleMd),
                ],
              ),
              Text(
                '$totalCal kcal',
                style: AppTypography.labelMd.tabular
                    .copyWith(color: AppColors.primary),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1, color: AppColors.outlineSubtle),
          const SizedBox(height: AppSpacing.sm),
          for (final item in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(item.foodName, style: AppTypography.bodyMd),
                      ),
                      Row(
                        children: [
                          Text(
                            item.servingLabel,
                            style: AppTypography.labelMd,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          InkWell(
                            onTap: () => onDelete(item.id),
                            child: const Icon(
                              Icons.close,
                              size: 16,
                              color: AppColors.onSurfaceMuted,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    'P: ${item.proteinG.round()}g · C: ${item.carbsG.round()}g · F: ${item.fatG.round()}g · ${item.calories} kcal',
                    style: AppTypography.labelMd.tabular,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

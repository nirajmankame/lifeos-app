import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/router.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_motion.dart';
import '../../../app/theme/app_spacing.dart';
import '../../../app/theme/app_typography.dart';
import '../../../core/models/core_models.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/health_calculator.dart';
import '../../../core/widgets/lifeos_buttons.dart';
import '../../../core/widgets/lifeos_cards.dart';
import '../../../core/widgets/lifeos_charts.dart';
import '../../../core/widgets/lifeos_chips.dart';
import '../../../core/widgets/lifeos_feedback.dart';
import '../../lifestyle_observation/presentation/lifestyle_observation_screen.dart';

class PersonalHealthSurveyScreen extends ConsumerStatefulWidget {
  const PersonalHealthSurveyScreen({super.key, this.initialStep = 1});

  final int initialStep;

  @override
  ConsumerState<PersonalHealthSurveyScreen> createState() =>
      _PersonalHealthSurveyScreenState();
}

class _PersonalHealthSurveyScreenState
    extends ConsumerState<PersonalHealthSurveyScreen> {
  static const int _totalSteps = 6;
  late int _step;
  bool _loaded = false;
  bool _savedLocallyBanner = false;

  // Step 1
  int _age = 29;
  final _nameCtrl = TextEditingController(text: 'Aarav Mehta');
  final _heightCtrl = TextEditingController(text: '172');
  final _weightCtrl = TextEditingController(text: '72');
  final _targetWeightCtrl = TextEditingController(text: '66');
  String? _targetWeightError;
  String? _step1BodyError;
  int _step1ShakeKey = 0;
  String _gender = 'Female';

  // Step 2
  final Set<String> _selectedGoals = {'lose_weight', 'improve_energy'};

  // Step 3
  String _dietType = 'Vegetarian';
  final _allergiesCtrl = TextEditingController(text: 'Peanuts');
  final _restrictionsCtrl = TextEditingController();
  final _dislikedCtrl = TextEditingController();

  // Step 4
  String _wakeTime = '06:45';
  String _sleepTime = '22:45';
  String _workStart = '09:30';
  String _workEnd = '18:00';
  String _workEnv = 'Work From Home';
  String _activityLevel = 'Moderately Active (3–4 days/week)';

  // Step 5
  String _breakfastTime = '08:15';
  String _lunchTime = '13:15';
  String _dinnerTime = '20:00';
  double _waterLitres = 2.2;
  String _teaCoffee = '1–2 cups per day';
  String _outsideFood = 'Occasionally (1–2 times/week)';

  // Step 6
  final _conditionsCtrl = TextEditingController();
  final _medsCtrl = TextEditingController();
  final _limitationsCtrl = TextEditingController();

  static const _goalOptions = [
    ('lose_weight', 'Lose Weight', Icons.monitor_weight_outlined),
    ('gain_weight', 'Gain Weight', Icons.trending_up),
    ('build_muscle', 'Build Muscle', Icons.fitness_center),
    ('improve_fitness', 'Improve Fitness', Icons.directions_run),
    ('maintain_health', 'Maintain Health', Icons.favorite_outline),
    ('improve_energy', 'Improve Energy', Icons.bolt),
  ];

  @override
  void initState() {
    super.initState();
    _step = widget.initialStep.clamp(1, _totalSteps);
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final repo = ref.read(repositoryProvider);
    final profile = await repo.getProfile();
    final goals = await repo.getGoals();
    final diet = await repo.getDietaryPreferences();
    if (!mounted) return;
    setState(() {
      _nameCtrl.text = profile.name;
      _age = profile.age;
      _heightCtrl.text = profile.heightCm.round().toString();
      _weightCtrl.text = profile.currentWeightKg.round().toString();
      _targetWeightCtrl.text = profile.targetWeightKg.round().toString();
      _gender = profile.gender ?? 'Prefer not to say';
      _workEnv = profile.workEnvironment;
      _activityLevel = profile.activityLevel;
      _wakeTime = profile.wakeTime;
      _sleepTime = profile.sleepTime;
      _workStart = profile.workStartTime;
      _workEnd = profile.workEndTime;
      _breakfastTime = profile.breakfastTime;
      _lunchTime = profile.lunchTime;
      _dinnerTime = profile.dinnerTime;
      _waterLitres = (profile.waterGoalMl / 1000).clamp(0.5, 4.5);
      _teaCoffee = profile.teaCoffeeFreq;
      _outsideFood = profile.outsideFoodFreq;
      _conditionsCtrl.text = profile.healthConditions;
      _medsCtrl.text = profile.medications;
      _limitationsCtrl.text = profile.exerciseLimitations;

      final active = goals.where((g) => g.isActive).map((g) => g.goalKey);
      if (active.isNotEmpty) {
        _selectedGoals
          ..clear()
          ..addAll(active);
      }

      _dietType = diet.dietType;
      _allergiesCtrl.text = diet.allergies;
      _restrictionsCtrl.text = diet.restrictions;
      _dislikedCtrl.text = diet.dislikedFoods;
      _loaded = true;
    });
  }

  bool _validateStep1() {
    final name = _nameCtrl.text.trim();
    final h = double.tryParse(_heightCtrl.text.trim());
    final w = double.tryParse(_weightCtrl.text.trim());
    final t = double.tryParse(_targetWeightCtrl.text.trim());
    String? bodyErr;
    if (name.isEmpty) {
      bodyErr = 'Please enter your name.';
    } else if (h == null || h < 100 || h > 240) {
      bodyErr = 'Please enter a valid height between 100 and 240 cm.';
    } else if (w == null || w < 30 || w > 250) {
      bodyErr = 'Please enter a valid current weight between 30 and 250 kg.';
    }
    String? targetErr;
    if (t == null || t < 30 || t > 250) {
      targetErr = 'Please enter a valid weight between 30 and 250 kg.';
    }
    setState(() {
      _step1BodyError = bodyErr;
      _targetWeightError = targetErr;
      if (bodyErr != null || targetErr != null) {
        _step1ShakeKey++;
      }
    });
    return bodyErr == null && targetErr == null;
  }

  bool _validateTargetWeight() {
    final val = double.tryParse(_targetWeightCtrl.text.trim());
    if (val == null || val < 30 || val > 250) {
      setState(() {
        _targetWeightError =
            'Please enter a valid weight between 30 and 250 kg.';
      });
      return false;
    }
    setState(() => _targetWeightError = null);
    return true;
  }

  Future<void> _persistSurvey({required bool completed}) async {
    final repo = ref.read(repositoryProvider);
    final current = await repo.getProfile();
    final height = double.tryParse(_heightCtrl.text.trim()) ?? current.heightCm;
    final weight =
        double.tryParse(_weightCtrl.text.trim()) ?? current.currentWeightKg;
    final target = double.tryParse(_targetWeightCtrl.text.trim()) ??
        current.targetWeightKg;

    final updated = current.copyWith(
      name: _nameCtrl.text.trim().isEmpty
          ? 'Aarav Mehta'
          : _nameCtrl.text.trim(),
      age: _age,
      heightCm: height.clamp(100, 240),
      currentWeightKg: weight.clamp(30, 250),
      targetWeightKg: target.clamp(30, 250),
      gender: _gender,
      workEnvironment: _workEnv,
      activityLevel: _activityLevel,
      wakeTime: _wakeTime,
      sleepTime: _sleepTime,
      workStartTime: _workStart,
      workEndTime: _workEnd,
      breakfastTime: _breakfastTime,
      lunchTime: _lunchTime,
      dinnerTime: _dinnerTime,
      waterGoalMl: (_waterLitres * 1000).round(),
      teaCoffeeFreq: _teaCoffee,
      outsideFoodFreq: _outsideFood,
      healthConditions: _conditionsCtrl.text.trim(),
      medications: _medsCtrl.text.trim(),
      exerciseLimitations: _limitationsCtrl.text.trim(),
      onboardingStep: _step,
      onboardingCompleted: completed,
      observationStartDate: completed
          ? (current.observationStartDate ??
              HealthCalculator.toDateIso(DateTime.now()))
          : current.observationStartDate,
    );

    final goals = await repo.getGoals();
    for (final g in goals) {
      final shouldBeActive = _selectedGoals.contains(g.goalKey);
      if (g.isActive != shouldBeActive) {
        await repo.toggleGoal(g.goalKey);
      }
    }

    await repo.saveDietaryPreferences(DietaryPreferences(
      dietType: _dietType,
      allergies: _allergiesCtrl.text.trim(),
      restrictions: _restrictionsCtrl.text.trim(),
      dislikedFoods: _dislikedCtrl.text.trim(),
    ));
    await repo.saveProfile(updated, recalculateGoals: true);
    invalidateLifeosData(ref);
  }

  Future<void> _pickTime(String current, ValueChanged<String> onSelected) async {
    final parts = current.split(':');
    final initial = TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts[1]) ?? 0,
    );
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked != null) {
      onSelected(
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _heightCtrl.dispose();
    _weightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _allergiesCtrl.dispose();
    _restrictionsCtrl.dispose();
    _dislikedCtrl.dispose();
    _conditionsCtrl.dispose();
    _medsCtrl.dispose();
    _limitationsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dur = AppMotion.resolve(context, AppMotion.surfaceEnter);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.md,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      LifeosIconButton(
                        icon: Icons.arrow_back,
                        tooltip: 'Go back',
                        onPressed: () {
                          if (_step > 1) {
                            setState(() => _step--);
                          } else {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      Text(
                        'Step $_step of $_totalSteps',
                        style: AppTypography.labelMd.tabular,
                      ),
                      TextButton(
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.surfaceCard,
                          foregroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppRadii.fullAll,
                            side: const BorderSide(
                                color: AppColors.outlineSubtle),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md,
                            vertical: AppSpacing.xs,
                          ),
                        ),
                        onPressed: () async {
                          await _persistSurvey(completed: false);
                          if (!mounted) return;
                          setState(() => _savedLocallyBanner = true);
                        },
                        child: Text(
                          _savedLocallyBanner ? 'Saved Locally' : 'Save & Later',
                          style: AppTypography.labelMd
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  LifeosLinearProgressBar(
                    progress: _step / _totalSteps,
                    height: 8,
                  ),
                ],
              ),
            ),

            // Body
            Expanded(
              child: !_loaded
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.xl,
                        vertical: AppSpacing.md,
                      ),
                      child: AnimatedSwitcher(
                        duration: dur,
                        child: KeyedSubtree(
                          key: ValueKey(_step),
                          child: _buildCurrentStep(),
                        ),
                      ),
                    ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.md,
                AppSpacing.xl,
                AppSpacing.lg,
              ),
              decoration: const BoxDecoration(
                border: Border(
                  top: BorderSide(color: AppColors.outlineSubtle),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: LifeosSecondaryButton(
                      label: 'Back',
                      onPressed: () {
                        if (_step > 1) {
                          setState(() => _step--);
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: LifeosPrimaryButton(
                      label: _step == _totalSteps ? 'Finish Survey' : 'Continue',
                      onPressed: () async {
                        if (_step == 1 && !_validateStep1()) return;
                        if (_step < _totalSteps) {
                          setState(() => _step++);
                          await _persistSurvey(completed: false);
                        } else {
                          await _persistSurvey(completed: true);
                          if (!context.mounted) return;
                          Navigator.of(context).pushReplacement(
                            LifeosPageRoute(
                              builder: (_) =>
                                  const LifestyleObservationScreen(),
                            ),
                          );
                        }
                      },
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

  Widget _buildCurrentStep() {
    return switch (_step) {
      1 => _buildStep1(),
      2 => _buildStep2(),
      3 => _buildStep3(),
      4 => _buildStep4(),
      5 => _buildStep5(),
      _ => _buildStep6(),
    };
  }

  Widget _stepHeader(String tag, String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tag,
          style: AppTypography.labelMd.copyWith(color: AppColors.accentOrange),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(title, style: AppTypography.headlineLg),
        const SizedBox(height: AppSpacing.xs),
        Text(
          subtitle,
          style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
      ],
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'About You',
          'Tell us a little about yourself',
          'This helps LIFEOS tailor daily nutrition and movement suggestions to you.',
        ),
        LifeosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your Name', style: AppTypography.labelMd),
              const SizedBox(height: AppSpacing.xs),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  hintText: 'Enter your name',
                  filled: false,
                  border: InputBorder.none,
                  enabledBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.outline),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LifeosCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Age', style: AppTypography.labelLg),
                  Text(
                    '$_age yrs',
                    style: AppTypography.titleMd.tabular
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              Slider(
                min: 16,
                max: 85,
                value: _age.toDouble(),
                onChanged: (v) => setState(() => _age = v.round()),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Height (cm)', style: AppTypography.labelMd),
                    TextField(
                      controller: _heightCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTypography.titleLg.tabular,
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.outline),
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: LifeosCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Current Weight (kg)', style: AppTypography.labelMd),
                    TextField(
                      controller: _weightCtrl,
                      keyboardType: TextInputType.number,
                      style: AppTypography.titleLg.tabular,
                      decoration: const InputDecoration(
                        filled: false,
                        border: InputBorder.none,
                        enabledBorder: UnderlineInputBorder(
                          borderSide: BorderSide(color: AppColors.outline),
                        ),
                        contentPadding: EdgeInsets.symmetric(vertical: 4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (_step1BodyError != null) ...[
          LifeosErrorShake(
            triggerKey: _step1ShakeKey,
            child: Text(
              _step1BodyError!,
              style: AppTypography.labelMd.copyWith(color: AppColors.error),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        LifeosErrorShake(
          triggerKey: _step1ShakeKey,
          child: LifeosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Target Weight (kg)', style: AppTypography.labelLg),
                        Text(
                          'Your comfortable goal',
                          style: AppTypography.labelMd,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: _targetWeightCtrl,
                      keyboardType: TextInputType.number,
                      textAlign: TextAlign.right,
                      onChanged: (_) => _validateTargetWeight(),
                      style: AppTypography.titleMd.tabular
                          .copyWith(color: AppColors.primary),
                      decoration: const InputDecoration(
                        fillColor: AppColors.background,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      ),
                    ),
                  ),
                ],
              ),
              if (_targetWeightError != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Text(
                  _targetWeightError!,
                  style:
                      AppTypography.labelMd.copyWith(color: AppColors.error),
                ),
              ],
            ],
          ),
        ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Gender (optional)', style: AppTypography.labelMd),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: ['Female', 'Male', 'Non-binary', 'Prefer not to say']
              .map((g) => LifeosChip(
                    label: g,
                    selected: _gender == g,
                    onTap: () => setState(() => _gender = g),
                  ))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'Health Goals',
          'What would you like to focus on?',
          'Select one or more goals that feel right for you right now.',
        ),
        for (final g in _goalOptions) ...[
          LifeosSelectableCard(
            title: g.$2,
            icon: g.$3,
            selected: _selectedGoals.contains(g.$1),
            onTap: () {
              setState(() {
                if (_selectedGoals.contains(g.$1) &&
                    _selectedGoals.length > 1) {
                  _selectedGoals.remove(g.$1);
                } else {
                  _selectedGoals.add(g.$1);
                }
              });
            },
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  Widget _buildStep3() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'Food Preferences',
          'How do you prefer to eat?',
          'We respect your cultural, personal, and dietary choices.',
        ),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: ['Vegetarian', 'Non-Vegetarian', 'Vegan', 'Eggetarian', 'Other']
              .map((d) => LifeosChip(
                    label: d,
                    selected: _dietType == d,
                    onTap: () => setState(() => _dietType = d),
                  ))
              .toList(),
        ),
        const SizedBox(height: AppSpacing.xl),
        _labeledInput('Food Allergies', _allergiesCtrl,
            'e.g. Peanuts, Shellfish, Dairy'),
        const SizedBox(height: AppSpacing.md),
        _labeledInput('Dietary Restrictions', _restrictionsCtrl,
            'e.g. Gluten-free, Low-sodium, Lactose-free'),
        const SizedBox(height: AppSpacing.md),
        _labeledInput('Foods Disliked', _dislikedCtrl,
            'e.g. Mushrooms, Bitter gourd'),
      ],
    );
  }

  Widget _buildStep4() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'Daily Routine',
          'What does a typical day look like?',
          'Understanding your schedule helps us time reminders naturally.',
        ),
        Row(
          children: [
            Expanded(
              child: _timeBox('Wake-up Time', _wakeTime,
                  (v) => setState(() => _wakeTime = v)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _timeBox('Sleep Time', _sleepTime,
                  (v) => setState(() => _sleepTime = v)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(
              child: _timeBox('Work Start Time', _workStart,
                  (v) => setState(() => _workStart = v)),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _timeBox('Work End Time', _workEnd,
                  (v) => setState(() => _workEnd = v)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Work Environment',
            style:
                AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            Expanded(
              child: _envCard('Work From Home', Icons.home_work_outlined),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _envCard('Office', Icons.apartment_outlined),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Activity Level',
            style:
                AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: _activityLevel,
          isExpanded: true,
          dropdownColor: AppColors.surfaceCard,
          items: const [
            'Lightly Active (1–2 days/week)',
            'Moderately Active (3–4 days/week)',
            'Very Active (5+ days/week)',
            'Mostly Sedentary (Desk-bound)',
          ]
              .map((lvl) => DropdownMenuItem(value: lvl, child: Text(lvl)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _activityLevel = v);
          },
        ),
      ],
    );
  }

  Widget _buildStep5() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'Food Habits',
          'Your meal & hydration rhythm',
          'Approximate times are completely fine.',
        ),
        Row(
          children: [
            Expanded(
              child: _timeBox('Breakfast', _breakfastTime,
                  (v) => setState(() => _breakfastTime = v)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _timeBox('Lunch', _lunchTime,
                  (v) => setState(() => _lunchTime = v)),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: _timeBox('Dinner', _dinnerTime,
                  (v) => setState(() => _dinnerTime = v)),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        LifeosCard(
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Daily Water Intake', style: AppTypography.labelLg),
                  Text(
                    '${_waterLitres.toStringAsFixed(1)} L',
                    style: AppTypography.titleMd.tabular
                        .copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              Slider(
                min: 0.5,
                max: 4.5,
                divisions: 40,
                value: _waterLitres,
                onChanged: (v) => setState(
                    () => _waterLitres = double.parse(v.toStringAsFixed(1))),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Tea / Coffee Consumption',
            style:
                AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: _teaCoffee,
          isExpanded: true,
          dropdownColor: AppColors.surfaceCard,
          items: const [
            'None',
            '1–2 cups per day',
            '3+ cups per day',
          ]
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _teaCoffee = v);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Text('Outside Food Frequency',
            style:
                AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: _outsideFood,
          isExpanded: true,
          dropdownColor: AppColors.surfaceCard,
          items: const [
            'Rarely (1–2 times/month)',
            'Occasionally (1–2 times/week)',
            'Frequently (3+ times/week)',
          ]
              .map((o) => DropdownMenuItem(value: o, child: Text(o)))
              .toList(),
          onChanged: (v) {
            if (v != null) setState(() => _outsideFood = v);
          },
        ),
      ],
    );
  }

  Widget _buildStep6() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _stepHeader(
          'Health Information',
          'Anything else we should keep in mind?',
          'All fields below are optional. LIFEOS does not provide medical advice.',
        ),
        _labeledInput('Existing Health Conditions (optional)', _conditionsCtrl,
            'e.g. Mild seasonal allergies, none'),
        const SizedBox(height: AppSpacing.md),
        _labeledInput('Current Medications (optional)', _medsCtrl,
            'e.g. Vitamin D supplement'),
        const SizedBox(height: AppSpacing.md),
        _labeledInput('Exercise Limitations (optional)', _limitationsCtrl,
            'e.g. Low-impact knee exercises preferred'),
        const SizedBox(height: AppSpacing.xl),
        Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            color: AppColors.primaryTint,
            borderRadius: AppRadii.lgAll,
            border: Border.all(color: AppColors.outlineSubtle),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.lock_outline,
                  size: 20, color: AppColors.primary),
              SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Your responses are used solely to personalize your lifestyle recommendations and can be edited anytime.',
                  style: AppTypography.labelMd,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _labeledInput(
    String label,
    TextEditingController ctrl,
    String hint,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style:
                AppTypography.labelMd.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.xs),
        TextField(
          controller: ctrl,
          decoration: InputDecoration(hintText: hint),
        ),
      ],
    );
  }

  Widget _timeBox(
    String label,
    String value24,
    ValueChanged<String> onSelected,
  ) {
    return InkWell(
      borderRadius: AppRadii.defaultAll,
      onTap: () => _pickTime(value24, onSelected),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surfaceCard,
          borderRadius: AppRadii.defaultAll,
          border: Border.all(color: AppColors.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppTypography.labelMd),
            const SizedBox(height: AppSpacing.xs),
            Text(
              HealthCalculator.formatTime12h(value24),
              style: AppTypography.bodyMd.tabular,
            ),
          ],
        ),
      ),
    );
  }

  Widget _envCard(String title, IconData icon) {
    final selected = _workEnv == title;
    return LifeosCard(
      backgroundColor:
          selected ? AppColors.surfaceSubtle : AppColors.surfaceCard,
      borderColor: selected ? AppColors.primary : AppColors.outlineSubtle,
      onTap: () => setState(() => _workEnv = title),
      child: Column(
        children: [
          Icon(
            icon,
            size: 22,
            color: selected ? AppColors.primary : AppColors.onSurfaceMuted,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            title,
            style: AppTypography.labelMd.copyWith(
              color: selected ? AppColors.primary : AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

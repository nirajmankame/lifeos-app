import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/providers/lifeos_providers.dart';
import '../../../core/services/pedometer_service.dart';
import '../../../core/widgets/lifeos_bottom_nav.dart';
import '../../activity/presentation/activity_tracker_screen.dart';
import '../../ai_coach/presentation/ai_health_coach_screen.dart';
import '../../nutrition/presentation/nutrition_tracker_screen.dart';
import '../../profile/presentation/profile_settings_screen.dart';
import 'main_home_dashboard_screen.dart';

class MainShellScreen extends ConsumerStatefulWidget {
  const MainShellScreen({super.key, this.enablePedometer = true});

  final bool enablePedometer;

  @override
  ConsumerState<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends ConsumerState<MainShellScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.enablePedometer) {
      _initPedometer();
    }
  }

  Future<void> _initPedometer() async {
    final granted = await PedometerService.instance.requestActivityPermission();
    if (!granted || !mounted) return;
    PedometerService.instance.startListening(onSteps: (steps) async {
      final today = ref.read(todayIsoProvider);
      await ref.read(repositoryProvider).updateSensorSteps(today, steps);
      if (mounted) invalidateLifeosData(ref);
    });
  }

  @override
  void dispose() {
    if (widget.enablePedometer) {
      PedometerService.instance.stop();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentTab = ref.watch(mainTabIndexProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: currentTab,
        children: const [
          MainHomeDashboardScreen(),
          NutritionTrackerScreen(),
          ActivityTrackerScreen(),
          AiHealthCoachScreen(),
          ProfileSettingsScreen(),
        ],
      ),
      bottomNavigationBar: LifeosBottomNavBar(
        currentIndex: currentTab,
        onTap: (index) =>
            ref.read(mainTabIndexProvider.notifier).state = index,
      ),
    );
  }
}

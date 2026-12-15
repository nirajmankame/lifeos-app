import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos_app/app/theme/app_theme.dart';
import 'package:lifeos_app/core/database/app_database.dart';
import 'package:lifeos_app/features/dashboard/presentation/main_shell_screen.dart';
import 'package:lifeos_app/features/dashboard/presentation/weekly_health_report_screen.dart';
import 'package:lifeos_app/features/lifestyle_observation/presentation/lifestyle_analysis_screen.dart';
import 'package:lifeos_app/features/lifestyle_observation/presentation/lifestyle_observation_screen.dart';
import 'package:lifeos_app/features/lifestyle_observation/presentation/personalized_health_report_screen.dart';
import 'package:lifeos_app/features/onboarding/presentation/personal_health_survey_screen.dart';
import 'package:lifeos_app/features/onboarding/presentation/splash_screen.dart';
import 'package:lifeos_app/features/onboarding/presentation/welcome_screen.dart';
import 'package:lifeos_app/features/sleep/presentation/sleep_tracker_screen.dart';
import 'package:lifeos_app/features/water/presentation/water_tracker_screen.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  setUp(() async {
    await AppDatabase.instance.close();
    await AppDatabase.instance.initForTest(seed: true);
  });

  tearDown(() async {
    await AppDatabase.instance.close();
  });

  Widget wrap(Widget child) {
    return ProviderScope(
      child: MediaQuery(
        data: const MediaQueryData(
          size: Size(390, 844),
          disableAnimations: true,
        ),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: child,
        ),
      ),
    );
  }

  testWidgets('SplashScreen and WelcomeScreen render brand and CTAs',
      (tester) async {
    await tester.pumpWidget(wrap(const SplashScreen(autoNavigate: false)));
    await tester.pump();
    expect(find.text('LIFEOS'), findsOneWidget);
    expect(find.text('Live Better. Feel Healthier.'), findsOneWidget);

    await tester.pumpWidget(wrap(const WelcomeScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Your Health Journey Starts Here.'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Already have an account'), findsOneWidget);
  });

  testWidgets('PersonalHealthSurveyScreen steps validate and advance',
      (tester) async {
    await tester.pumpWidget(wrap(const PersonalHealthSurveyScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Step 1 of 6'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Step 2 of 6'), findsOneWidget);
    expect(find.text('Lose Weight'), findsOneWidget);
  });

  testWidgets('Discovery screens (Observation, Analysis, Blueprint) render cleanly',
      (tester) async {
    await tester.pumpWidget(wrap(const LifestyleObservationScreen()));
    await tester.pumpAndSettle();
    expect(find.text("Let's Understand Your Lifestyle."), findsOneWidget);

    await tester.pumpWidget(wrap(const LifestyleAnalysisScreen()));
    await tester.pump();
    expect(find.text('Understanding Your Lifestyle'), findsOneWidget);

    await tester.pumpWidget(wrap(const PersonalizedHealthReportScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Your Personal Health Blueprint'), findsOneWidget);
  });

  testWidgets('MainShellScreen switches tabs across 5 core sections',
      (tester) async {
    await tester.pumpWidget(
      wrap(const MainShellScreen(enablePedometer: false)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Your Health Today'), findsOneWidget);

    await tester.tap(find.text('Nutrition'));
    await tester.pumpAndSettle();
    expect(find.text('Your Nutrition'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Stay Active'), findsOneWidget);

    await tester.tap(find.text('AI Coach'));
    await tester.pumpAndSettle();
    expect(find.text('Your Personal Health Coach'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Your Profile'), findsOneWidget);
  });

  testWidgets('Water, Sleep, and Weekly Report screens update with real SQLite data',
      (tester) async {
    await tester.pumpWidget(wrap(const WaterTrackerScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Stay Hydrated'), findsOneWidget);
    await tester.tap(find.text('+250 ml'));
    await tester.pumpAndSettle();
    expect(find.text('250 ml'), findsWidgets);

    await tester.pumpWidget(wrap(const SleepTrackerScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Your Sleep'), findsOneWidget);

    await tester.pumpWidget(wrap(const WeeklyHealthReportScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Your Weekly Progress'), findsOneWidget);
  });
}

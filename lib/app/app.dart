import 'package:flutter/material.dart';
import 'theme/app_theme.dart';
import '../features/onboarding/presentation/splash_screen.dart';

class LifeosApp extends StatelessWidget {
  const LifeosApp({super.key, this.home});

  final Widget? home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LIFEOS – Personal Health Coach',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.dark,
      home: home ?? const SplashScreen(),
    );
  }
}

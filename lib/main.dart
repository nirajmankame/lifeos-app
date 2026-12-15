import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'app/theme/app_colors.dart';
import 'core/database/app_database.dart';
import 'core/services/notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.surfaceCard,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  await AppDatabase.instance.database;
  await NotificationService.instance.init();

  runApp(const ProviderScope(child: LifeosApp()));
}

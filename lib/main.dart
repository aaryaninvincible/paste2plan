import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/services/alarm_service.dart';
import 'core/services/gemini_ai_service.dart';
import 'core/services/local_storage_service.dart';
import 'core/services/notification_service.dart';
import 'core/services/widget_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set immersive status bar styling
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  // Initialize core background and local storage services
  await LocalStorageService().init();
  await NotificationService().initialize();
  await AlarmService().init();
  await WidgetService().init();

  // Load configured API key if available
  final savedApiKey = LocalStorageService().loadApiKey();
  if (savedApiKey.isNotEmpty) {
    GeminiAIService().setApiKey(savedApiKey);
  }

  runApp(
    const ProviderScope(
      child: Paste2PlanApp(),
    ),
  );
}

class Paste2PlanApp extends ConsumerWidget {
  const Paste2PlanApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);

    return MaterialApp(
      title: 'Paste2Plan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      home: const SplashScreen(),
    );
  }
}

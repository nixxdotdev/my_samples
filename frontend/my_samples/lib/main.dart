import 'package:flutter/material.dart';
import 'package:my_samples/core/notifications/local_notification_service.dart';
import 'package:my_samples/core/theme/app_theme.dart';
import 'package:my_samples/core/theme/theme_controller.dart';
import 'package:my_samples/features/feedback/data/services/feedback_service.dart';
import 'package:my_samples/features/navigation/presentation/screens/main_navigation_screen.dart';
import 'package:my_samples/features/samples/data/api/sample_api.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Load saved user color theme preference
  await ThemeController().init();

  // 2. Initialize System Tray Notification Service & create notification channel
  final notifService = LocalNotificationService();
  await notifService.init();

  // 3. Initialize local persistence, SQLite database & deadline evaluation
  await SampleApi().init();

  // 4. Retry any queued offline feedback on launch (non-blocking)
  FeedbackService().syncPendingFeedback();

  runApp(const MySampleApp());
}

class MySampleApp extends StatelessWidget {
  const MySampleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeController(),
      builder: (context, _) {
        final themeController = ThemeController();
        return MaterialApp(
          title: 'MySample',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.buildTheme(themeController.palette),
          home: const MainNavigationScreen(),
        );
      },
    );
  }
}

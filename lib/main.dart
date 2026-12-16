import 'package:flutter/material.dart';
import 'core/notifications/notification_service.dart';
import 'core/storage/settings_repository.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Инициализация хранилища настроек
  final settings = SettingsRepository();
  await settings.init();

  // Инициализация сервиса напоминаний
  final notif = NotificationService();
  await notif.init(onSelect: (response) {
    debugPrint('Notification clicked with payload: ${response.payload}');
  });

  // Автоматическая синхронизация расписания при запуске
  await notif.syncScheduleWithSettings(settings);

  runApp(const PullUpApp());
}

class PullUpApp extends StatelessWidget {
  const PullUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pull-up-App',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const HomeShell(),
    );
  }
}

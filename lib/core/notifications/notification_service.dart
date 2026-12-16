import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../storage/settings_repository.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _isInitialized = false;

  static const String channelId = 'pull_up_reminders';
  static const String channelName = 'Напоминания о турнике';
  static const String channelDesc = 'Регулярные сигналы для подхода к перекладине';

  Future<void> init({void Function(NotificationResponse)? onSelect}) async {
    if (_isInitialized) return;

    try {
      tz.initializeTimeZones();
      final tzInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(tzInfo.identifier));
    } catch (e) {
      debugPrint('Timezone init error: $e');
      tz.setLocalLocation(tz.getLocation('Europe/Moscow'));
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      settings: initSettings,
      onDidReceiveNotificationResponse: onSelect,
    );

    _isInitialized = true;
  }

  Future<bool> requestPermissions() async {
    if (Platform.isAndroid) {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      return granted ?? false;
    }
    return true;
  }

  NotificationDetails _notificationDetails() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: Importance.max,
        priority: Priority.high,
        ticker: 'Пора на турник!',
        icon: '@mipmap/ic_launcher',
        enableVibration: true,
      ),
    );
  }

  Future<void> testNotification() async {
    try {
      await requestPermissions();
      final now = tz.TZDateTime.now(tz.local);
      final scheduledTime = now.add(const Duration(seconds: 10));

      await _plugin.zonedSchedule(
        id: 9999,
        title: 'Пора на турник! 🏋️',
        body: 'Проверка связи: через 10 секунд вы готовы сделать подход.',
        scheduledDate: scheduledTime,
        notificationDetails: _notificationDetails(),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'test_hang',
      );
    } catch (e) {
      debugPrint('Test notification error: $e');
    }
  }

  Future<void> syncScheduleWithSettings(SettingsRepository settings) async {
    await _plugin.cancelAll();
    if (!settings.reminderEnabled) return;

    try {
      await requestPermissions();
      final now = tz.TZDateTime.now(tz.local);
      int notificationId = 100;

      // Планируем на 7 дней вперед
      for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
        final targetDate = now.add(Duration(days: dayOffset));
        final weekday = targetDate.weekday; // 1 = Пн, 7 = Вс

        if (!settings.daysOfWeek.contains(weekday)) continue;

        var slotTime = tz.TZDateTime(
          tz.local,
          targetDate.year,
          targetDate.month,
          targetDate.day,
          settings.startHour,
          settings.startMinute,
        );

        final endSlotTime = tz.TZDateTime(
          tz.local,
          targetDate.year,
          targetDate.month,
          targetDate.day,
          settings.endHour,
          settings.endMinute,
        );

        while (!slotTime.isAfter(endSlotTime)) {
          if (slotTime.isAfter(now)) {
            await _plugin.zonedSchedule(
              id: notificationId++,
              title: 'Пора на турник! 💪',
              body: 'Сделайте подход: вис ${settings.hangDuration} сек. Телефон готов к отсчёту.',
              scheduledDate: slotTime,
              notificationDetails: _notificationDetails(),
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              payload: 'hang_timer',
            );
          }
          slotTime = slotTime.add(Duration(minutes: settings.intervalMinutes));
        }
      }
    } catch (e) {
      debugPrint('Schedule reminders error: $e');
    }
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }
}

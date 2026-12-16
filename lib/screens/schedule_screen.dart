import 'package:flutter/material.dart';
import '../core/storage/settings_repository.dart';
import '../core/theme/app_theme.dart';
import '../core/notifications/notification_service.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  static const List<String> _dayNames = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

  void _showSamsungTips(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Row(
          children: [
            Icon(Icons.shield_outlined, color: AppTheme.prep),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Чтобы напоминания не пропадали',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'На Samsung One UI система может усыплять приложение для экономии батареи. Выполните эти 4 шага один раз:',
                style: TextStyle(fontSize: 14, color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text('1. Батарея без ограничений', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.hang)),
              Text('Настройки → Приложения → Pull-up-App → Батарея → выбрать «Не ограничено» (Без ограничений).'),
              SizedBox(height: 12),
              Text('2. Исключить из спящих', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.hang)),
              Text('Настройки → Батарея → Ограничения фоновой работы: убедитесь, что приложения нет в «Спящие приложения».'),
              SizedBox(height: 12),
              Text('3. Точные будильники', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.hang)),
              Text('Настройки → Приложения → Специальный доступ → Будильники и напоминания → включите тумблер для Pull-up-App.'),
              SizedBox(height: 12),
              Text('4. Режим «Не беспокоить»', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.hang)),
              Text('Если используете этот режим — добавьте Pull-up-App в исключения.'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('ПОНЯТНО', style: TextStyle(color: AppTheme.hang, fontSize: 16)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = SettingsRepository();
    final notif = NotificationService();

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              children: [
                // Заголовок экрана
                const Text(
                  'РАСПИСАНИЕ',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Регулярные напоминания подойти к турнику',
                  style: TextStyle(fontSize: 16, color: Colors.white54),
                ),
                const SizedBox(height: 24),

                // Главный переключатель
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: settings.reminderEnabled ? AppTheme.hang.withValues(alpha: 0.5) : Colors.transparent,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        settings.reminderEnabled ? Icons.notifications_active : Icons.notifications_off,
                        color: settings.reminderEnabled ? AppTheme.hang : Colors.white38,
                        size: 32,
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Напоминания',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              'Звук и вибрация в течение дня',
                              style: TextStyle(fontSize: 14, color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: settings.reminderEnabled,
                        activeColor: AppTheme.hang,
                        onChanged: (val) async {
                          await settings.setReminderEnabled(val);
                          await notif.syncScheduleWithSettings(settings);
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Окно активности: начало и конец
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Время тренировок',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _TimeBox(
                            title: 'С какого часа',
                            timeStr: '${settings.startHour.toString().padLeft(2, '0')}:${settings.startMinute.toString().padLeft(2, '0')}',
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(hour: settings.startHour, minute: settings.startMinute),
                              );
                              if (picked != null) {
                                await settings.setTimeWindow(picked.hour, picked.minute, settings.endHour, settings.endMinute);
                                await notif.syncScheduleWithSettings(settings);
                              }
                            },
                          ),
                          const Icon(Icons.arrow_forward, color: Colors.white38),
                          _TimeBox(
                            title: 'До какого часа',
                            timeStr: '${settings.endHour.toString().padLeft(2, '0')}:${settings.endMinute.toString().padLeft(2, '0')}',
                            onTap: () async {
                              final picked = await showTimePicker(
                                context: context,
                                initialTime: TimeOfDay(hour: settings.endHour, minute: settings.endMinute),
                              );
                              if (picked != null) {
                                await settings.setTimeWindow(settings.startHour, settings.startMinute, picked.hour, picked.minute);
                                await notif.syncScheduleWithSettings(settings);
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Интервал
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Интервал повторений',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [30, 60, 120].map((mins) {
                          final isSelected = settings.intervalMinutes == mins;
                          final label = mins == 30 ? '30 мин' : (mins == 60 ? '1 час' : '2 часа');
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4.0),
                              child: ChoiceChip(
                                label: Text(label),
                                selected: isSelected,
                                selectedColor: AppTheme.hang,
                                backgroundColor: AppTheme.surfaceLight,
                                labelStyle: TextStyle(
                                  color: isSelected ? Colors.black : Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                                onSelected: (sel) async {
                                  if (sel) {
                                    await settings.setIntervalMinutes(mins);
                                    await notif.syncScheduleWithSettings(settings);
                                  }
                                },
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Дни недели
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Дни недели',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(7, (index) {
                          final dayNumber = index + 1;
                          final isSelected = settings.daysOfWeek.contains(dayNumber);
                          return InkWell(
                            onTap: () async {
                              await settings.toggleDay(dayNumber);
                              await notif.syncScheduleWithSettings(settings);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 42,
                              height: 48,
                              decoration: BoxDecoration(
                                color: isSelected ? AppTheme.hang : AppTheme.surfaceLight,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _dayNames[index],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.black : Colors.white70,
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Автостарт при открытии из пуша
                SwitchListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  tileColor: AppTheme.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  title: const Text('Сразу запускать отсчёт', style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text('При нажатии на уведомление сразу включится отсчёт 5 с'),
                  value: settings.autoStart,
                  activeColor: AppTheme.hang,
                  onChanged: (val) => settings.setAutoStart(val),
                ),
                const SizedBox(height: 24),

                // Кнопка теста напоминания (через 10 с)
                OutlinedButton.icon(
                  onPressed: () async {
                    await notif.testNotification();
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Тестовое напоминание сработает через 10 секунд! Заблокируйте телефон.'),
                        backgroundColor: AppTheme.prep,
                        duration: Duration(seconds: 4),
                      ),
                    );
                  },
                  icon: const Icon(Icons.timer_outlined, size: 28),
                  label: const Text(
                    'ПРОВЕРИТЬ НАПОМИНАНИЕ (10 СЕК)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.prep,
                    side: const BorderSide(color: AppTheme.prep, width: 2),
                    minimumSize: const Size(double.infinity, 60),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                const SizedBox(height: 16),

                // Кнопка советов для Samsung
                TextButton.icon(
                  onPressed: () => _showSamsungTips(context),
                  icon: const Icon(Icons.help_outline, color: Colors.white70),
                  label: const Text(
                    'Чтобы напоминания не усыплялись (Samsung One UI)',
                    style: TextStyle(color: Colors.white70, decoration: TextDecoration.underline),
                  ),
                ),
                const SizedBox(height: 30),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TimeBox extends StatelessWidget {
  final String title;
  final String timeStr;
  final VoidCallback onTap;

  const _TimeBox({required this.title, required this.timeStr, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceLight,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 12, color: Colors.white54)),
            const SizedBox(height: 4),
            Text(timeStr, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          ],
        ),
      ),
    );
  }
}

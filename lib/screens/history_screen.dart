import 'package:flutter/material.dart';
import '../core/storage/settings_repository.dart';
import '../core/theme/app_theme.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = SettingsRepository();

    return AnimatedBuilder(
      animation: settings,
      builder: (context, _) {
        final history = settings.history;
        final now = DateTime.now();

        // Статистика за сегодня
        final todayEntries = history.where((e) =>
          e.dateTime.year == now.year &&
          e.dateTime.month == now.month &&
          e.dateTime.day == now.day
        ).toList();

        final totalTodaySeconds = todayEntries.fold<int>(0, (sum, e) => sum + e.actualSeconds);
        final setsCount = todayEntries.length;

        // Расчет серии дней (streak)
        int streak = 0;
        DateTime checkDate = DateTime(now.year, now.month, now.day);
        while (true) {
          final hasWorkoutOnDate = history.any((e) =>
            e.dateTime.year == checkDate.year &&
            e.dateTime.month == checkDate.month &&
            e.dateTime.day == checkDate.day
          );
          if (hasWorkoutOnDate) {
            streak++;
            checkDate = checkDate.subtract(const Duration(days: 1));
          } else {
            // Если сегодня еще не тренировался, проверяем вчера
            if (streak == 0) {
              final yesterday = checkDate.subtract(const Duration(days: 1));
              final hadYesterday = history.any((e) =>
                e.dateTime.year == yesterday.year &&
                e.dateTime.month == yesterday.month &&
                e.dateTime.day == yesterday.day
              );
              if (hadYesterday) {
                checkDate = yesterday;
                continue;
              }
            }
            break;
          }
        }

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              children: [
                const Text(
                  'ИСТОРИЯ И СЕРИИ',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Дневник ваших подходов на перекладине',
                  style: TextStyle(fontSize: 16, color: Colors.white54),
                ),
                const SizedBox(height: 24),

                // Карточки статистики
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('СЕГОДНЯ', style: TextStyle(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(
                              '$setsCount ${setsCount == 1 ? "подход" : "подходов"}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.hang),
                            ),
                            Text('$totalTodaySeconds сек виса', style: const TextStyle(fontSize: 15, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.surface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('СЕРИЯ ДНЕЙ', style: TextStyle(fontSize: 13, color: Colors.white54, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 8),
                            Text(
                              '$streak ${streak == 1 ? "день" : (streak >= 2 && streak <= 4 ? "дня" : "дней")}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.prep),
                            ),
                            const Text('Без пропусков 🔥', style: TextStyle(fontSize: 15, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                const Text(
                  'ПОСЛЕДНИЕ ПОДХОДЫ',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white70),
                ),
                const SizedBox(height: 12),

                if (history.isEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    alignment: Alignment.center,
                    child: const Column(
                      children: [
                        Icon(Icons.fitness_center, size: 50, color: Colors.white24),
                        SizedBox(height: 12),
                        Text('Подходов пока нет', style: TextStyle(fontSize: 18, color: Colors.white38)),
                        Text('Начните вис на главном экране!', style: TextStyle(fontSize: 14, color: Colors.white24)),
                      ],
                    ),
                  )
                else
                  ...history.map((entry) {
                    final dateStr = '${entry.dateTime.day.toString().padLeft(2, '0')}.${entry.dateTime.month.toString().padLeft(2, '0')} в ${entry.dateTime.hour.toString().padLeft(2, '0')}:${entry.dateTime.minute.toString().padLeft(2, '0')}';
                    return Dismissible(
                      key: Key(entry.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: AppTheme.danger,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      onDismissed: (_) => settings.deleteWorkoutEntry(entry.id),
                      child: Card(
                        color: AppTheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
                            backgroundColor: entry.isCompleted ? AppTheme.hang.withValues(alpha: 0.2) : AppTheme.prep.withValues(alpha: 0.2),
                            child: Icon(
                              entry.isCompleted ? Icons.check : Icons.timer,
                              color: entry.isCompleted ? AppTheme.hang : AppTheme.prep,
                            ),
                          ),
                          title: Text(
                            '${entry.exerciseType}: ${entry.actualSeconds} сек',
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            '$dateStr (план: ${entry.targetSeconds} с)',
                            style: const TextStyle(color: Colors.white54),
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.white38),
                            onPressed: () => settings.deleteWorkoutEntry(entry.id),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

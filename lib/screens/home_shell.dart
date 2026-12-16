import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'hang_screen.dart';
import 'history_screen.dart';
import 'program_screen.dart';
import 'schedule_screen.dart';

class HomeShell extends StatefulWidget {
  final int initialTab;
  final bool autoStartTimer;

  const HomeShell({super.key, this.initialTab = 0, this.autoStartTimer = false});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HangScreen(autoStartImmediate: widget.autoStartTimer),
      const ScheduleScreen(),
      const HistoryScreen(),
      const ProgramScreen(),
    ];

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBarTheme(
        data: NavigationBarThemeData(
          backgroundColor: AppTheme.surface,
          indicatorColor: AppTheme.hang.withValues(alpha: 0.25),
          labelTextStyle: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const TextStyle(color: AppTheme.hang, fontWeight: FontWeight.bold, fontSize: 13);
            }
            return const TextStyle(color: Colors.white54, fontSize: 12);
          }),
          iconTheme: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return const IconThemeData(color: AppTheme.hang, size: 28);
            }
            return const IconThemeData(color: Colors.white54, size: 24);
          }),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.timer_outlined),
              selectedIcon: Icon(Icons.timer),
              label: 'Вис',
            ),
            NavigationDestination(
              icon: Icon(Icons.alarm_outlined),
              selectedIcon: Icon(Icons.alarm),
              label: 'Расписание',
            ),
            NavigationDestination(
              icon: Icon(Icons.bar_chart_outlined),
              selectedIcon: Icon(Icons.bar_chart),
              label: 'История',
            ),
            NavigationDestination(
              icon: Icon(Icons.fitness_center_outlined),
              selectedIcon: Icon(Icons.fitness_center),
              label: 'Программа',
            ),
          ],
        ),
      ),
    );
  }
}

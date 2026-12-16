import 'dart:async';
import 'package:flutter/material.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../core/audio/audio_feedback_service.dart';
import '../core/storage/settings_repository.dart';
import '../core/theme/app_theme.dart';

enum ExercisePhase {
  idle,       // Ожидание старта
  prep,       // Подготовка (5 секунд)
  hanging,    // Вис на турнике
  finished,   // Подход завершен
}

class HangScreen extends StatefulWidget {
  final bool autoStartImmediate;

  const HangScreen({super.key, this.autoStartImmediate = false});

  @override
  State<HangScreen> createState() => _HangScreenState();
}

class _HangScreenState extends State<HangScreen> {
  final AudioFeedbackService _audio = AudioFeedbackService();
  final SettingsRepository _settings = SettingsRepository();

  ExercisePhase _phase = ExercisePhase.idle;
  int _currentSeconds = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _audio.init();

    if (widget.autoStartImmediate) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startExercise();
      });
    }
  }

  @override
  void dispose() {
    _stopExercise(isDisposing: true);
    super.dispose();
  }

  void _changeDuration(int delta) {
    if (_phase != ExercisePhase.idle && _phase != ExercisePhase.finished) return;
    final current = _settings.hangDuration;
    final updated = current + delta;
    if (updated >= 5 && updated <= 120) {
      _settings.setHangDuration(updated);
    }
  }

  void _startExercise() async {
    _timer?.cancel();
    try {
      await WakelockPlus.enable();
    } catch (e) {
      debugPrint('Wakelock error: $e');
    }

    setState(() {
      _phase = ExercisePhase.prep;
      _currentSeconds = 5;
    });

    if (_settings.voiceEnabled) {
      await _audio.speak('Приготовься');
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;

      if (_phase == ExercisePhase.prep) {
        setState(() {
          _currentSeconds--;
        });

        if (_settings.voiceEnabled) {
          if (_currentSeconds == 3) {
            _audio.speak('три');
          } else if (_currentSeconds == 2) {
            _audio.speak('два');
          } else if (_currentSeconds == 1) {
            _audio.speak('один');
          }
        }

        if (_currentSeconds <= 0) {
          _transitionToHanging();
        }
      } else if (_phase == ExercisePhase.hanging) {
        setState(() {
          _currentSeconds--;
        });

        if (_settings.voiceEnabled && _currentSeconds == 10 && _settings.hangDuration > 15) {
          _audio.speak('Десять секунд');
        }

        if (_currentSeconds <= 0) {
          _finishExercise();
        }
      }
    });
  }

  void _transitionToHanging() async {
    setState(() {
      _phase = ExercisePhase.hanging;
      _currentSeconds = _settings.hangDuration;
    });

    if (_settings.voiceEnabled) {
      _audio.speak('Вис');
    }
    if (_settings.vibrationEnabled) {
      _audio.vibrateShort();
    }
  }

  void _finishExercise() async {
    _timer?.cancel();
    try {
      await WakelockPlus.disable();
    } catch (e) {
      debugPrint('Wakelock disable error: $e');
    }

    final target = _settings.hangDuration;

    setState(() {
      _phase = ExercisePhase.finished;
      _currentSeconds = 0;
    });

    if (_settings.vibrationEnabled) {
      _audio.vibrateFinished();
    }
    if (_settings.voiceEnabled) {
      _audio.speak('Закончили упражнение');
    }

    // Сохранение в дневник
    _settings.addWorkoutEntry(WorkoutEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateTime: DateTime.now(),
      exerciseType: 'Вис',
      targetSeconds: target,
      actualSeconds: target,
      isCompleted: true,
    ));
  }

  void _stopExercise({bool isDisposing = false}) async {
    _timer?.cancel();
    _timer = null;
    try {
      await WakelockPlus.disable();
    } catch (e) {
      debugPrint('Wakelock disable error: $e');
    }
    _audio.stop();

    if (!isDisposing && mounted) {
      final wasHanging = _phase == ExercisePhase.hanging;
      final target = _settings.hangDuration;
      final actualSecondsDone = target - _currentSeconds;

      setState(() {
        _phase = ExercisePhase.idle;
        _currentSeconds = 0;
      });

      // Если прервали вис раньше времени и прошло больше 2 секунд — предлагаем сохранить
      if (wasHanging && actualSecondsDone >= 2) {
        _promptSaveIncomplete(target, actualSecondsDone);
      }
    }
  }

  void _promptSaveIncomplete(int target, int actual) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: const Text('Подход остановлен'),
        content: Text('Сохранить как неполный подход ($actual из $target сек)?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('НЕТ', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            onPressed: () {
              _settings.addWorkoutEntry(WorkoutEntry(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                dateTime: DateTime.now(),
                exerciseType: 'Вис (неполный)',
                targetSeconds: target,
                actualSeconds: actual,
                isCompleted: false,
              ));
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.hang, foregroundColor: Colors.black),
            child: const Text('СОХРАНИТЬ'),
          ),
        ],
      ),
    );
  }

  Color _getPhaseColor() {
    switch (_phase) {
      case ExercisePhase.idle:
        return AppTheme.idle;
      case ExercisePhase.prep:
        return AppTheme.prep;
      case ExercisePhase.hanging:
        return AppTheme.hang;
      case ExercisePhase.finished:
        return AppTheme.finished;
    }
  }

  String _getPhaseTitle() {
    switch (_phase) {
      case ExercisePhase.idle:
        return 'ГОТОВ К ВИСУ';
      case ExercisePhase.prep:
        return 'ПРИГОТОВЬТЕСЬ';
      case ExercisePhase.hanging:
        return 'ВИСИТЕ!';
      case ExercisePhase.finished:
        return 'ОТЛИЧНО!';
    }
  }

  String _getDisplayTime() {
    if (_phase == ExercisePhase.idle) {
      return '${_settings.hangDuration}';
    }
    if (_phase == ExercisePhase.finished) {
      return '0';
    }
    return '$_currentSeconds';
  }

  @override
  Widget build(BuildContext context) {
    final phaseColor = _getPhaseColor();
    final isRunning = _phase == ExercisePhase.prep || _phase == ExercisePhase.hanging;

    return AnimatedBuilder(
      animation: _settings,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppTheme.background,
          // БЕЗ AppBar сверху - только чистый экран приложения
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const SizedBox(height: 8),

                  // Верхний блок: статус и фаза
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      color: phaseColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: phaseColor, width: 2.5),
                    ),
                    child: Text(
                      _getPhaseTitle(),
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: phaseColor,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),

                  // Центральный блок: гигантский таймер
                  Expanded(
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: FittedBox(
                              fit: BoxFit.contain,
                              child: Text(
                                _getDisplayTime(),
                                style: TextStyle(
                                  fontSize: 140,
                                  fontWeight: FontWeight.w900,
                                  color: phaseColor,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _phase == ExercisePhase.prep ? 'секунд до виса' : 'секунд',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                              color: phaseColor.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Блок регулировки длительности (виден в idle и finished)
                  if (!isRunning) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: AppTheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton.filledTonal(
                            onPressed: _settings.hangDuration > 5
                                ? () => _changeDuration(-5)
                                : null,
                            icon: const Icon(Icons.remove, size: 36),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(64, 64),
                              backgroundColor: AppTheme.surfaceLight,
                            ),
                          ),
                          Column(
                            children: [
                              const Text(
                                'Время виса',
                                style: TextStyle(fontSize: 16, color: Colors.white70),
                              ),
                              Text(
                                '${_settings.hangDuration} с',
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          IconButton.filledTonal(
                            onPressed: _settings.hangDuration < 120
                                ? () => _changeDuration(5)
                                : null,
                            icon: const Icon(Icons.add, size: 36),
                            style: IconButton.styleFrom(
                              minimumSize: const Size(64, 64),
                              backgroundColor: AppTheme.surfaceLight,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Нижний блок: основные кнопки действий
                  SizedBox(
                    width: double.infinity,
                    height: 72,
                    child: isRunning
                        ? ElevatedButton.icon(
                            onPressed: () => _stopExercise(),
                            icon: const Icon(Icons.stop_rounded, size: 38),
                            label: const Text(
                              'ОСТАНОВИТЬ',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.danger,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: _startExercise,
                            icon: const Icon(Icons.play_arrow_rounded, size: 42),
                            label: const Text(
                              'НАЧАТЬ',
                              style: TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.hang,
                              foregroundColor: Colors.black,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

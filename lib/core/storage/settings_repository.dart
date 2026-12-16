import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class WorkoutEntry {
  final String id;
  final DateTime dateTime;
  final String exerciseType;
  final int targetSeconds;
  final int actualSeconds;
  final bool isCompleted;

  WorkoutEntry({
    required this.id,
    required this.dateTime,
    required this.exerciseType,
    required this.targetSeconds,
    required this.actualSeconds,
    required this.isCompleted,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'dateTime': dateTime.toIso8601String(),
    'exerciseType': exerciseType,
    'targetSeconds': targetSeconds,
    'actualSeconds': actualSeconds,
    'isCompleted': isCompleted,
  };

  factory WorkoutEntry.fromJson(Map<String, dynamic> json) => WorkoutEntry(
    id: json['id'] as String,
    dateTime: DateTime.parse(json['dateTime'] as String),
    exerciseType: json['exerciseType'] as String? ?? 'Вис',
    targetSeconds: json['targetSeconds'] as int? ?? 30,
    actualSeconds: json['actualSeconds'] as int? ?? 30,
    isCompleted: json['isCompleted'] as bool? ?? true,
  );
}

class SettingsRepository extends ChangeNotifier {
  static final SettingsRepository _instance = SettingsRepository._internal();
  factory SettingsRepository() => _instance;
  SettingsRepository._internal();

  SharedPreferences? _prefs;

  // Ключи
  static const _keyHangDuration = 'hang_duration';
  static const _keyReminderEnabled = 'reminder_enabled';
  static const _keyStartHour = 'start_hour';
  static const _keyStartMinute = 'start_minute';
  static const _keyEndHour = 'end_hour';
  static const _keyEndMinute = 'end_minute';
  static const _keyIntervalMinutes = 'interval_minutes';
  static const _keyDaysOfWeek = 'days_of_week';
  static const _keyAutoStart = 'auto_start_on_notification';
  static const _keyVoiceEnabled = 'voice_enabled';
  static const _keyVibrationEnabled = 'vibration_enabled';
  static const _keyHistory = 'workout_history_json';

  // Значения в памяти
  int _hangDuration = 30;
  bool _reminderEnabled = true;
  int _startHour = 10;
  int _startMinute = 0;
  int _endHour = 20;
  int _endMinute = 0;
  int _intervalMinutes = 60; // 30, 60, 120
  List<int> _daysOfWeek = [1, 2, 3, 4, 5, 6, 7]; // Пн..Вс
  bool _autoStart = false;
  bool _voiceEnabled = true;
  bool _vibrationEnabled = true;
  List<WorkoutEntry> _history = [];

  int get hangDuration => _hangDuration;
  bool get reminderEnabled => _reminderEnabled;
  int get startHour => _startHour;
  int get startMinute => _startMinute;
  int get endHour => _endHour;
  int get endMinute => _endMinute;
  int get intervalMinutes => _intervalMinutes;
  List<int> get daysOfWeek => List.unmodifiable(_daysOfWeek);
  bool get autoStart => _autoStart;
  bool get voiceEnabled => _voiceEnabled;
  bool get vibrationEnabled => _vibrationEnabled;
  List<WorkoutEntry> get history => List.unmodifiable(_history);

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _hangDuration = _prefs?.getInt(_keyHangDuration) ?? 30;
    _reminderEnabled = _prefs?.getBool(_keyReminderEnabled) ?? true;
    _startHour = _prefs?.getInt(_keyStartHour) ?? 10;
    _startMinute = _prefs?.getInt(_keyStartMinute) ?? 0;
    _endHour = _prefs?.getInt(_keyEndHour) ?? 20;
    _endMinute = _prefs?.getInt(_keyEndMinute) ?? 0;
    _intervalMinutes = _prefs?.getInt(_keyIntervalMinutes) ?? 60;
    
    final daysStr = _prefs?.getStringList(_keyDaysOfWeek);
    if (daysStr != null && daysStr.isNotEmpty) {
      _daysOfWeek = daysStr.map((e) => int.tryParse(e) ?? 1).toList();
    } else {
      _daysOfWeek = [1, 2, 3, 4, 5, 6, 7];
    }

    _autoStart = _prefs?.getBool(_keyAutoStart) ?? false;
    _voiceEnabled = _prefs?.getBool(_keyVoiceEnabled) ?? true;
    _vibrationEnabled = _prefs?.getBool(_keyVibrationEnabled) ?? true;

    final historyRaw = _prefs?.getString(_keyHistory);
    if (historyRaw != null) {
      try {
        final List decoded = jsonDecode(historyRaw) as List;
        _history = decoded.map((e) => WorkoutEntry.fromJson(e as Map<String, dynamic>)).toList();
      } catch (e) {
        debugPrint('Error decoding history: $e');
      }
    }

    notifyListeners();
  }

  Future<void> setHangDuration(int seconds) async {
    _hangDuration = seconds;
    await _prefs?.setInt(_keyHangDuration, seconds);
    notifyListeners();
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _reminderEnabled = enabled;
    await _prefs?.setBool(_keyReminderEnabled, enabled);
    notifyListeners();
  }

  Future<void> setTimeWindow(int sH, int sM, int eH, int eM) async {
    _startHour = sH;
    _startMinute = sM;
    _endHour = eH;
    _endMinute = eM;
    await _prefs?.setInt(_keyStartHour, sH);
    await _prefs?.setInt(_keyStartMinute, sM);
    await _prefs?.setInt(_keyEndHour, eH);
    await _prefs?.setInt(_keyEndMinute, eM);
    notifyListeners();
  }

  Future<void> setIntervalMinutes(int minutes) async {
    _intervalMinutes = minutes;
    await _prefs?.setInt(_keyIntervalMinutes, minutes);
    notifyListeners();
  }

  Future<void> toggleDay(int day) async {
    if (_daysOfWeek.contains(day)) {
      if (_daysOfWeek.length > 1) {
        _daysOfWeek.remove(day);
      }
    } else {
      _daysOfWeek.add(day);
      _daysOfWeek.sort();
    }
    await _prefs?.setStringList(_keyDaysOfWeek, _daysOfWeek.map((e) => e.toString()).toList());
    notifyListeners();
  }

  Future<void> setAutoStart(bool auto) async {
    _autoStart = auto;
    await _prefs?.setBool(_keyAutoStart, auto);
    notifyListeners();
  }

  Future<void> setVoiceEnabled(bool enabled) async {
    _voiceEnabled = enabled;
    await _prefs?.setBool(_keyVoiceEnabled, enabled);
    notifyListeners();
  }

  Future<void> setVibrationEnabled(bool enabled) async {
    _vibrationEnabled = enabled;
    await _prefs?.setBool(_keyVibrationEnabled, enabled);
    notifyListeners();
  }

  Future<void> addWorkoutEntry(WorkoutEntry entry) async {
    _history.insert(0, entry);
    final raw = jsonEncode(_history.map((e) => e.toJson()).toList());
    await _prefs?.setString(_keyHistory, raw);
    notifyListeners();
  }

  Future<void> deleteWorkoutEntry(String id) async {
    _history.removeWhere((e) => e.id == id);
    final raw = jsonEncode(_history.map((e) => e.toJson()).toList());
    await _prefs?.setString(_keyHistory, raw);
    notifyListeners();
  }
}

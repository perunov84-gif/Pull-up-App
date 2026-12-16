import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:vibration/vibration.dart';

class AudioFeedbackService {
  static final AudioFeedbackService _instance = AudioFeedbackService._internal();
  factory AudioFeedbackService() => _instance;
  AudioFeedbackService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _isTtsInitialized = false;
  bool _hasVibrator = false;

  Future<void> init() async {
    try {
      await _tts.setLanguage('ru-RU');
      await _tts.setSpeechRate(0.5);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.0);
      _isTtsInitialized = true;
    } catch (e) {
      debugPrint('TTS init error: $e');
    }

    try {
      _hasVibrator = await Vibration.hasVibrator();
    } catch (e) {
      debugPrint('Vibration check error: $e');
    }
  }

  Future<void> speak(String text) async {
    try {
      if (!_isTtsInitialized) {
        await init();
      }
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      debugPrint('TTS speak error: $e');
    }
  }

  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      debugPrint('TTS stop error: $e');
    }
  }

  Future<void> vibrateShort() async {
    try {
      if (_hasVibrator) {
        await Vibration.vibrate(duration: 300);
      }
    } catch (e) {
      debugPrint('Vibrate short error: $e');
    }
  }

  Future<void> vibrateFinished() async {
    try {
      if (_hasVibrator) {
        final hasCustom = await Vibration.hasCustomVibrationsSupport();
        if (hasCustom == true) {
          // Паттерн: пауза 0, вибро 500мс, пауза 200мс, вибро 500мс, пауза 200мс, вибро 800мс
          await Vibration.vibrate(pattern: [0, 500, 200, 500, 200, 800]);
        } else {
          await Vibration.vibrate(duration: 1000);
        }
      }
    } catch (e) {
      debugPrint('Vibrate finished error: $e');
    }
  }
}

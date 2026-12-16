import 'package:flutter/material.dart';

class AppTheme {
  // Цвета фаз тренировки
  static const Color background = Color(0xFF121212);
  static const Color surface = Color(0xFF1E1E1E);
  static const Color surfaceLight = Color(0xFF2C2C2C);

  static const Color idle = Color(0xFFE0E0E0);
  static const Color prep = Color(0xFFFF9800); // Оранжевый для подготовки
  static const Color hang = Color(0xFF00E676); // Ярко-зелёный для виса
  static const Color finished = Color(0xFF29B6F6); // Синий / голубой для финиша
  static const Color danger = Color(0xFFFF5252); // Красный для остановки / отмены

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      colorScheme: const ColorScheme.dark(
        primary: hang,
        secondary: prep,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
      ),
      textTheme: const TextTheme(
        displayLarge: TextStyle(
          fontSize: 96,
          fontWeight: FontWeight.w900,
          color: Colors.white,
          letterSpacing: -2,
        ),
        headlineMedium: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 20,
          color: Colors.white70,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF2196F3);
  static const Color primaryLight = Color(0xFF64B5F6);
  static const Color primaryDark = Color(0xFF1976D2);

  // Secondary Colors
  static const Color secondary = Color(0xFF03A9F4);
  static const Color secondaryLight = Color(0xFF4FC3F7);
  static const Color secondaryDark = Color(0xFF0288D1);

  // Accent Colors
  static const Color accent = Color(0xFF00BCD4);
  static const Color accentLight = Color(0xFF4DD0E1);
  static const Color accentDark = Color(0xFF0097A7);

  // Background Colors
  static const Color backgroundLight = Color(0xFFF5F9FF);
  static const Color backgroundDark = Color(0xFF1A1A2E);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceDark = Color(0xFF252542);

  // Progress Colors
  static const Color progressLow = Color(0xFFE57373);
  static const Color progressMedium = Color(0xFFFFB74D);
  static const Color progressHigh = Color(0xFF81C784);
  static const Color progressComplete = Color(0xFF4CAF50);

  // Text Colors
  static const Color textPrimaryLight = Color(0xFF212121);
  static const Color textSecondaryLight = Color(0xFF757575);
  static const Color textPrimaryDark = Color(0xFFFFFFFF);
  static const Color textSecondaryDark = Color(0xFFB0B0B0);

  // Other Colors
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF43A047);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF29B6F6);

  // Water Gradient
  static const List<Color> waterGradient = [
    Color(0xFF64B5F6),
    Color(0xFF2196F3),
    Color(0xFF1976D2),
  ];

  // Card Gradient Light
  static const List<Color> cardGradientLight = [
    Color(0xFFFFFFFF),
    Color(0xFFF5F9FF),
  ];

  // Card Gradient Dark
  static const List<Color> cardGradientDark = [
    Color(0xFF252542),
    Color(0xFF1A1A2E),
  ];

  static Color getProgressColor(double progress) {
    if (progress >= 1.0) return progressComplete;
    if (progress >= 0.75) return progressHigh;
    if (progress >= 0.5) return progressMedium;
    return progressLow;
  }
}

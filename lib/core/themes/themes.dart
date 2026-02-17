// lib/core/themes/themes.dart
import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color.fromARGB(255, 91, 45, 219);
  static const Color secondary = Color.fromARGB(255, 190, 147, 61);
  static const Color background = Color(0xFFF8F5F2);
  static const Color surface = Color.fromARGB(199, 228, 225, 225);
  static const Color hint = Colors.black38;
  static const Color error = Colors.redAccent;
}

final ThemeData appTheme = ThemeData(
  primaryColor: AppColors.primary,
  scaffoldBackgroundColor: AppColors.background,
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
  ),
);

import 'package:flutter/material.dart';
import 'package:reading_apps/core/colors.dart';

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: AppColors.deepNavy,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.stellarCyan,
      secondary: AppColors.nebulaPurple,
      surface: AppColors.cosmicBlue,
      error: AppColors.errorRed,
      onPrimary: AppColors.deepNavy,
      onSecondary: AppColors.starWhite,
      onSurface: AppColors.starWhite,
      onError: AppColors.starWhite,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deepNavy,
      foregroundColor: AppColors.starWhite,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: AppColors.starWhite,
        fontSize: 18,
        fontWeight: FontWeight.w600,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: AppColors.cosmicBlue,
      contentTextStyle: TextStyle(color: AppColors.starWhite),
      behavior: SnackBarBehavior.floating,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.stellarCyan,
    ),
    textTheme: const TextTheme(
      titleLarge: TextStyle(
        color: AppColors.starWhite,
        fontWeight: FontWeight.bold,
      ),
      bodyMedium: TextStyle(color: AppColors.starWhite),
      bodySmall: TextStyle(color: AppColors.dimStar),
    ),
  );
}

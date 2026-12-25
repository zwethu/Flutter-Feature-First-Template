import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_sizes.dart';

/// Builds the light and dark theme from [AppColors] and [AppSizes].
abstract final class AppTheme {
  static final ThemeData light = _build(
    const ColorScheme.light(
      primary: AppColors.lightActive,
      onPrimary: Colors.white,
      secondary: AppColors.lightSecondary,
      onSecondary: Colors.white,
      error: AppColors.lightError,
      onError: Colors.white,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightText,
      outline: AppColors.lightMediumGray,
      outlineVariant: AppColors.lightLightGray,
    ),
  );

  static final ThemeData dark = _build(
    const ColorScheme.dark(
      primary: AppColors.darkActive,
      onPrimary: AppColors.darkBackground,
      secondary: AppColors.darkSecondary,
      onSecondary: AppColors.darkBackground,
      error: AppColors.darkError,
      onError: AppColors.darkBackground,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkText,
      outline: AppColors.darkMediumGray,
      outlineVariant: AppColors.darkLightGray,
    ),
  );

  static ThemeData _build(ColorScheme colors) {
    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: colors.surface,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radius),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radius),
        ),
      ),
    );
  }
}

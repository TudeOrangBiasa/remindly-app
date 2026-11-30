import 'package:flutter/material.dart';

import 'package:remindly_app/theme/tokens.dart';

abstract final class AppTheme {
  static ThemeData light() {
    return _data(
      const ColorScheme(
        brightness: Brightness.light,
        primary: AppTokens.primaryOrange,
        onPrimary: AppTokens.onPrimary,
        secondary: AppTokens.primaryOrange,
        onSecondary: AppTokens.onPrimary,
        error: AppTokens.dangerRed,
        onError: AppTokens.onPrimary,
        surface: AppTokens.lightBackground,
        onSurface: AppTokens.lightTextPrimary,
        primaryContainer: AppTokens.orangeTint,
        onPrimaryContainer: AppTokens.orangeTintText,
        errorContainer: AppTokens.dangerSoftTint,
        onErrorContainer: AppTokens.dangerText,
        tertiary: AppTokens.successGreen,
        onTertiary: AppTokens.onPrimary,
        tertiaryContainer: AppTokens.successSoftTint,
        onTertiaryContainer: AppTokens.successText,
        surfaceContainerLowest: AppTokens.lightBackground,
        surfaceContainerLow: AppTokens.lightSecondarySurface,
        surfaceContainer: AppTokens.lightSecondarySurface,
        surfaceContainerHigh: AppTokens.lightSecondarySurface,
        surfaceContainerHighest: AppTokens.lightSecondarySurface,
        onSurfaceVariant: AppTokens.lightTextSecondary,
        outline: AppTokens.lightBorder,
        outlineVariant: AppTokens.lightMuted,
      ),
    );
  }

  static ThemeData dark() {
    return _data(
      const ColorScheme(
        brightness: Brightness.dark,
        primary: AppTokens.primaryOrangeDark,
        onPrimary: AppTokens.onPrimary,
        secondary: AppTokens.primaryOrangeDark,
        onSecondary: AppTokens.onPrimary,
        error: AppTokens.dangerRed,
        onError: AppTokens.lightTextPrimary,
        surface: AppTokens.darkBackground,
        onSurface: AppTokens.darkTextPrimary,
        primaryContainer: AppTokens.courseWarmDark,
        onPrimaryContainer: AppTokens.primaryOrangeDark,
        errorContainer: AppTokens.dangerRed,
        onErrorContainer: AppTokens.lightTextPrimary,
        tertiary: AppTokens.successGreen,
        onTertiary: AppTokens.darkBackground,
        tertiaryContainer: AppTokens.courseCoolDark,
        onTertiaryContainer: AppTokens.darkTextPrimary,
        surfaceContainerLowest: AppTokens.darkBackground,
        surfaceContainerLow: AppTokens.darkCardSurface,
        surfaceContainer: AppTokens.darkCardSurface,
        surfaceContainerHigh: AppTokens.darkElevated,
        surfaceContainerHighest: AppTokens.darkElevated,
        onSurfaceVariant: AppTokens.darkTextSecondary,
        outline: AppTokens.darkBorder,
        outlineVariant: AppTokens.darkBorder,
      ),
    );
  }

  static ThemeData _data(ColorScheme scheme) {
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      useMaterial3: true,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: const StadiumBorder(),
          minimumSize: const Size(AppTokens.touchTarget, AppTokens.touchTarget),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        floatingLabelBehavior: FloatingLabelBehavior.auto,
      ),
    );
  }
}

import 'package:flutter/material.dart';

import 'stu_colors.dart';
import 'stu_typography.dart';

/// StuBuddy theme configuration.
///
/// Provides a complete Material 3 theme with the brand colors and typography.
/// Use [StuTheme.light] for the light theme data.
abstract final class StuTheme {
  /// Light theme for StuBuddy.
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: StuColors.primary,
        brightness: Brightness.light,
        primary: StuColors.primary,
        onPrimary: Colors.white,
        secondary: StuColors.primaryLight,
        onSecondary: Colors.white,
        error: StuColors.error,
        onError: Colors.white,
        surface: StuColors.surface,
        onSurface: StuColors.textPrimary,
      ),
      scaffoldBackgroundColor: StuColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: StuColors.background,
        foregroundColor: StuColors.textPrimary,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: StuTypography.titleLarge,
      ),
      cardTheme: const CardThemeData(
        color: StuColors.surface,
        elevation: 2,
        shadowColor: StuColors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: StuColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          textStyle: StuTypography.labelLarge.copyWith(color: Colors.white),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: StuColors.primary,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          textStyle: StuTypography.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: StuColors.primary,
          minimumSize: const Size(88, 48),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          side: const BorderSide(color: StuColors.primary, width: 2),
          textStyle: StuTypography.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: StuColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: StuColors.error, width: 2),
        ),
        labelStyle: StuTypography.bodyMedium,
        hintStyle: StuTypography.bodyMedium.copyWith(
          color: StuColors.textDisabled,
        ),
        errorStyle: StuTypography.bodySmall.copyWith(
          color: StuColors.error,
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: StuColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: StuColors.surface,
        indicatorColor: StuColors.primary.withAlpha(30),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return StuTypography.labelSmall.copyWith(color: StuColors.primary);
          }
          return StuTypography.labelSmall;
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: StuColors.primary, size: 24);
          }
          return const IconThemeData(color: StuColors.textSecondary, size: 24);
        }),
      ),
      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: StuColors.primary,
      ),
      textTheme: const TextTheme(
        headlineLarge: StuTypography.headlineLarge,
        headlineMedium: StuTypography.headlineMedium,
        headlineSmall: StuTypography.headlineSmall,
        titleLarge: StuTypography.titleLarge,
        titleMedium: StuTypography.titleMedium,
        titleSmall: StuTypography.titleSmall,
        bodyLarge: StuTypography.bodyLarge,
        bodyMedium: StuTypography.bodyMedium,
        bodySmall: StuTypography.bodySmall,
        labelLarge: StuTypography.labelLarge,
        labelMedium: StuTypography.labelMedium,
        labelSmall: StuTypography.labelSmall,
      ),
    );
  }
}

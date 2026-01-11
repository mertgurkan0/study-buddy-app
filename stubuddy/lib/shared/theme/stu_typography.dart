import 'package:flutter/material.dart';

import 'stu_colors.dart';

/// StuBuddy typography styles.
///
/// Uses system fonts with custom sizing and weights for consistency.
abstract final class StuTypography {
  /// Large headline for screen titles.
  static const TextStyle headlineLarge = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: StuColors.textPrimary,
    height: 1.2,
  );

  /// Medium headline for section titles.
  static const TextStyle headlineMedium = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: StuColors.textPrimary,
    height: 1.3,
  );

  /// Small headline for card titles.
  static const TextStyle headlineSmall = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: StuColors.textPrimary,
    height: 1.3,
  );

  /// Large title for prominent text.
  static const TextStyle titleLarge = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: StuColors.textPrimary,
    height: 1.4,
  );

  /// Medium title for list items.
  static const TextStyle titleMedium = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: StuColors.textPrimary,
    height: 1.4,
  );

  /// Small title for labels.
  static const TextStyle titleSmall = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: StuColors.textPrimary,
    height: 1.4,
  );

  /// Large body text for primary content.
  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: StuColors.textPrimary,
    height: 1.5,
  );

  /// Medium body text for general content.
  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: StuColors.textPrimary,
    height: 1.5,
  );

  /// Small body text for secondary content.
  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: StuColors.textSecondary,
    height: 1.5,
  );

  /// Label style for buttons and inputs.
  static const TextStyle labelLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: StuColors.textPrimary,
    height: 1.2,
    letterSpacing: 0.5,
  );

  /// Medium label for chips and tags.
  static const TextStyle labelMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w500,
    color: StuColors.textPrimary,
    height: 1.2,
  );

  /// Small label for captions.
  static const TextStyle labelSmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: StuColors.textSecondary,
    height: 1.2,
  );
}

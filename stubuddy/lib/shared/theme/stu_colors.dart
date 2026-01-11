import 'package:flutter/material.dart';

/// StuBuddy brand colors.
///
/// Primary color is maroon (#800020) with complementary shades.
/// Background is white with subtle surface variations.
abstract final class StuColors {
  /// Primary maroon color - used for buttons, selected items, accents.
  static const Color primary = Color(0xFF800020);

  /// Lighter shade of primary for hover states and backgrounds.
  static const Color primaryLight = Color(0xFFB33344);

  /// Darker shade of primary for pressed states.
  static const Color primaryDark = Color(0xFF5C0017);

  /// Background color - pure white.
  static const Color background = Color(0xFFFFFFFF);

  /// Surface color for cards and elevated elements.
  static const Color surface = Color(0xFFFAFAFA);

  /// Error color for validation and alerts.
  static const Color error = Color(0xFFD32F2F);

  /// Success color for correct answers and confirmations.
  static const Color success = Color(0xFF388E3C);

  /// Warning color for streaks and reminders.
  static const Color warning = Color(0xFFF57C00);

  /// Text color - near black for readability.
  static const Color textPrimary = Color(0xFF1A1A1A);

  /// Secondary text color for subtitles and hints.
  static const Color textSecondary = Color(0xFF666666);

  /// Disabled text and icons.
  static const Color textDisabled = Color(0xFF9E9E9E);

  /// Border color for inputs and dividers.
  static const Color border = Color(0xFFE0E0E0);

  /// Shadow color with opacity for cards.
  static const Color shadow = Color(0x1A000000);
}

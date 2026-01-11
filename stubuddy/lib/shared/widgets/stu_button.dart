import 'package:flutter/material.dart';

import '../theme/stu_colors.dart';
import '../theme/stu_typography.dart';

/// Button variant types for [StuButton].
enum StuButtonVariant {
  /// Primary filled button with maroon background.
  primary,

  /// Secondary outlined button with maroon border.
  secondary,

  /// Text-only button for tertiary actions.
  text,
}

/// Custom button widget following StuBuddy design system.
///
/// Renders as a pill-shaped button with consistent styling.
/// Ensures minimum 44x44 touch target for accessibility.
///
/// Example:
/// ```dart
/// StuButton(
///   label: 'Start Quiz',
///   onPressed: () => startQuiz(),
/// )
/// ```
class StuButton extends StatelessWidget {
  const StuButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = StuButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.isExpanded = false,
  });

  /// Button label text.
  final String label;

  /// Callback when button is pressed. Null disables the button.
  final VoidCallback? onPressed;

  /// Visual variant of the button.
  final StuButtonVariant variant;

  /// Optional leading icon.
  final IconData? icon;

  /// Shows loading spinner when true.
  final bool isLoading;

  /// Expands to fill available width when true.
  final bool isExpanded;

  @override
  Widget build(BuildContext context) {
    final child = _buildChild();

    Widget button;
    switch (variant) {
      case StuButtonVariant.primary:
        button = ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: StuColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: StuColors.primary.withAlpha(128),
            disabledForegroundColor: Colors.white70,
            minimumSize: const Size(88, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: child,
        );
      case StuButtonVariant.secondary:
        button = OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: StuColors.primary,
            minimumSize: const Size(88, 48),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            side: BorderSide(
              color: onPressed != null ? StuColors.primary : StuColors.textDisabled,
              width: 2,
            ),
          ),
          child: child,
        );
      case StuButtonVariant.text:
        button = TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: StuColors.primary,
            minimumSize: const Size(44, 44),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: child,
        );
    }

    if (isExpanded) {
      return SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  Widget _buildChild() {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            variant == StuButtonVariant.primary ? Colors.white : StuColors.primary,
          ),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(label, style: StuTypography.labelLarge),
        ],
      );
    }

    return Text(label, style: StuTypography.labelLarge);
  }
}

import 'package:flutter/material.dart';

import '../theme/stu_colors.dart';
import '../theme/stu_typography.dart';

/// Loading indicator widget following StuBuddy design system.
///
/// Shows a branded loading indicator with optional message.
/// Can be used inline or as a full-screen overlay.
///
/// Example:
/// ```dart
/// // Inline loading
/// StuLoading(message: 'Loading study sets...')
///
/// // Full-screen loading
/// StuLoading.fullScreen(message: 'Please wait...')
/// ```
class StuLoading extends StatelessWidget {
  const StuLoading({
    super.key,
    this.message,
    this.size = 40,
    this.color,
  }) : _isFullScreen = false;

  /// Creates a full-screen loading overlay.
  const StuLoading.fullScreen({
    super.key,
    this.message,
    this.size = 48,
    this.color,
  }) : _isFullScreen = true;

  /// Optional message shown below the indicator.
  final String? message;

  /// Size of the loading indicator.
  final double size;

  /// Custom color. Defaults to primary color.
  final Color? color;

  final bool _isFullScreen;

  @override
  Widget build(BuildContext context) {
    final indicator = _buildIndicator();

    if (_isFullScreen) {
      return Container(
        color: StuColors.background.withAlpha(230),
        child: Center(
          child: indicator,
        ),
      );
    }

    return Center(child: indicator);
  }

  Widget _buildIndicator() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: CircularProgressIndicator(
            strokeWidth: 3,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? StuColors.primary,
            ),
          ),
        ),
        if (message != null) ...[
          const SizedBox(height: 16),
          Text(
            message!,
            style: StuTypography.bodyMedium.copyWith(
              color: StuColors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

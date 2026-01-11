import 'package:flutter/material.dart';

import '../theme/stu_colors.dart';

/// Mood states for the StuMascot.
enum StuMascotMood {
  /// Default happy state.
  happy,

  /// Thinking/pondering state.
  thinking,

  /// Celebrating success state.
  celebrating,
}

/// StuBuddy mascot widget that displays different moods.
///
/// The mascot is a friendly character that appears throughout the app
/// to make the experience more engaging.
///
/// Example:
/// ```dart
/// StuMascot(mood: StuMascotMood.happy)
/// StuMascot(mood: StuMascotMood.celebrating, size: 120)
/// ```
class StuMascot extends StatelessWidget {
  const StuMascot({
    super.key,
    this.mood = StuMascotMood.happy,
    this.size = 80,
  });

  /// The current mood of the mascot.
  final StuMascotMood mood;

  /// The size of the mascot widget.
  final double size;

  @override
  Widget build(BuildContext context) {
    // Try to load image asset, fallback to placeholder if not available
    return _buildMascot();
  }

  Widget _buildMascot() {
    final imagePath = _getImagePath();

    // Use Image.asset with error handling to fallback to placeholder
    return Image.asset(
      imagePath,
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to placeholder when image is not available
        return _buildPlaceholder();
      },
    );
  }

  String _getImagePath() {
    switch (mood) {
      case StuMascotMood.happy:
        return 'assets/images/mascot_happy.png';
      case StuMascotMood.thinking:
        return 'assets/images/mascot_thinking.png';
      case StuMascotMood.celebrating:
        return 'assets/images/mascot_celebrating.png';
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: _getMoodColor().withAlpha(30),
        shape: BoxShape.circle,
        border: Border.all(
          color: _getMoodColor(),
          width: 3,
        ),
      ),
      child: Center(
        child: Icon(
          _getMoodIcon(),
          size: size * 0.5,
          color: _getMoodColor(),
        ),
      ),
    );
  }

  Color _getMoodColor() {
    switch (mood) {
      case StuMascotMood.happy:
        return StuColors.primary;
      case StuMascotMood.thinking:
        return StuColors.warning;
      case StuMascotMood.celebrating:
        return StuColors.success;
    }
  }

  IconData _getMoodIcon() {
    switch (mood) {
      case StuMascotMood.happy:
        return Icons.sentiment_satisfied_alt;
      case StuMascotMood.thinking:
        return Icons.psychology;
      case StuMascotMood.celebrating:
        return Icons.celebration;
    }
  }
}

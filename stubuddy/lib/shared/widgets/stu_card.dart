import 'package:flutter/material.dart';

import '../theme/stu_colors.dart';

/// Custom card widget following StuBuddy design system.
///
/// Renders with soft shadows and rounded corners.
/// Optionally tappable with ripple effect.
///
/// Example:
/// ```dart
/// StuCard(
///   child: Text('Card content'),
///   onTap: () => navigateToDetail(),
/// )
/// ```
class StuCard extends StatelessWidget {
  const StuCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16),
    this.margin = EdgeInsets.zero,
    this.elevation = 2,
    this.borderRadius = 16,
  });

  /// Card content.
  final Widget child;

  /// Optional tap callback. Makes the card tappable with ripple effect.
  final VoidCallback? onTap;

  /// Internal padding around the child.
  final EdgeInsetsGeometry padding;

  /// External margin around the card.
  final EdgeInsetsGeometry margin;

  /// Shadow elevation. Default is 2 for subtle shadow.
  final double elevation;

  /// Corner radius. Default is 16 for rounded corners.
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final cardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(borderRadius),
    );

    Widget cardContent = Padding(
      padding: padding,
      child: child,
    );

    if (onTap != null) {
      cardContent = InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(borderRadius),
        child: cardContent,
      );
    }

    return Padding(
      padding: margin,
      child: Material(
        color: StuColors.surface,
        elevation: elevation,
        shadowColor: StuColors.shadow,
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
        child: cardContent,
      ),
    );
  }
}

import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A flippable flashcard widget that shows term on front and definition on back.
///
/// Uses a 3D flip animation when tapped to reveal the back of the card.
class FlashcardWidget extends StatefulWidget {
  const FlashcardWidget({
    super.key,
    required this.frontText,
    required this.backText,
    this.isFlipped = false,
    this.onFlip,
  });

  /// Text displayed on the front of the card (typically the term).
  final String frontText;

  /// Text displayed on the back of the card (typically the definition).
  final String backText;

  /// Whether the card is currently showing the back side.
  final bool isFlipped;

  /// Callback when the card is tapped to flip.
  final VoidCallback? onFlip;

  @override
  State<FlashcardWidget> createState() => _FlashcardWidgetState();
}

class _FlashcardWidgetState extends State<FlashcardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showFront = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    _animation.addListener(() {
      // Switch content at halfway point
      if (_animation.value >= 0.5 && _showFront) {
        setState(() => _showFront = false);
      } else if (_animation.value < 0.5 && !_showFront) {
        setState(() => _showFront = true);
      }
    });

    // Initialize based on isFlipped prop
    if (widget.isFlipped) {
      _controller.value = 1.0;
      _showFront = false;
    }
  }

  @override
  void didUpdateWidget(FlashcardWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isFlipped != oldWidget.isFlipped) {
      if (widget.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (_controller.isAnimating) return;

    if (_controller.value == 0) {
      _controller.forward();
    } else {
      _controller.reverse();
    }

    widget.onFlip?.call();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * math.pi;
          final transform = Matrix4.identity()
            ..setEntry(3, 2, 0.001) // Perspective
            ..rotateY(angle);

          return Transform(
            transform: transform,
            alignment: Alignment.center,
            child: _showFront
                ? _buildCardSide(
                    text: widget.frontText,
                    label: 'TERM',
                    isPrimary: true,
                  )
                : Transform(
                    transform: Matrix4.identity()..rotateY(math.pi),
                    alignment: Alignment.center,
                    child: _buildCardSide(
                      text: widget.backText,
                      label: 'DEFINITION',
                      isPrimary: false,
                    ),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildCardSide({
    required String text,
    required String label,
    required bool isPrimary,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isPrimary ? colorScheme.primary : colorScheme.secondary,
          width: 2,
        ),
      ),
      color: isPrimary
          ? colorScheme.primaryContainer
          : colorScheme.secondaryContainer,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Label
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: isPrimary
                    ? colorScheme.primary
                    : colorScheme.secondary,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isPrimary
                      ? colorScheme.onPrimary
                      : colorScheme.onSecondary,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Content
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  child: Text(
                    text,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: isPrimary
                          ? colorScheme.onPrimaryContainer
                          : colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Hint
            Text(
              isPrimary ? 'Tap to flip' : 'Tap to flip back',
              style: theme.textTheme.bodySmall?.copyWith(
                color: (isPrimary
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSecondaryContainer)
                    .withOpacity(0.6),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

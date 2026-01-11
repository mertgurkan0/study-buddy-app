import 'package:flutter/material.dart';

import '../../../../shared/widgets/stu_card.dart';
import '../../domain/models/study_item.dart';

/// A tile widget displaying a study item (term/definition pair).
///
/// Shows the term prominently with the definition below it.
/// Uses StuCard for consistent app-wide styling.
/// Includes a favorite toggle button.
class StudyItemTile extends StatelessWidget {
  const StudyItemTile({
    super.key,
    required this.item,
    this.onTap,
    this.onFavoriteToggle,
    this.showFavorite = true,
  });

  /// The study item to display.
  final StudyItem item;

  /// Callback when the tile is tapped.
  final VoidCallback? onTap;

  /// Callback when the favorite button is toggled.
  final VoidCallback? onFavoriteToggle;

  /// Whether to show the favorite button.
  final bool showFavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StuCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content - term and definition
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Term - displayed prominently
                Text(
                  item.term,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Definition - smaller/secondary text
                Text(
                  item.definition,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Favorite toggle button
          if (showFavorite)
            IconButton(
              icon: Icon(
                item.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: item.isFavorite ? Colors.red : null,
                semanticLabel: item.isFavorite
                    ? 'Remove from favorites'
                    : 'Add to favorites',
              ),
              onPressed: onFavoriteToggle,
              tooltip: item.isFavorite
                  ? 'Remove from favorites'
                  : 'Add to favorites',
            ),
        ],
      ),
    );
  }
}

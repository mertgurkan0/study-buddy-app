import 'package:flutter/material.dart';

import '../../../../shared/widgets/stu_card.dart';
import '../../domain/models/study_set.dart';

/// A card widget displaying a study set's information.
///
/// Shows the study set title and item count, and is tappable
/// to navigate to the study set detail screen.
class StudySetCard extends StatelessWidget {
  const StudySetCard({
    super.key,
    required this.studySet,
    this.onTap,
  });

  /// The study set to display.
  final StudySet studySet;

  /// Callback when the card is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StuCard(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      onTap: onTap,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  studySet.title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatItemCount(studySet.itemCount),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  String _formatItemCount(int count) {
    if (count == 0) {
      return 'No items yet';
    } else if (count == 1) {
      return '1 item';
    } else {
      return '$count items';
    }
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../../shared/widgets/stu_mascot.dart';
import '../../domain/models/study_item.dart';
import '../../domain/models/study_set.dart';
import '../providers/study_set_providers.dart';
import '../widgets/study_item_tile.dart';

/// Screen displaying the contents of a single study set.
///
/// Shows the list of term/definition pairs within a study set.
/// Includes loading, empty, error, and data states.
class StudySetDetailScreen extends ConsumerWidget {
  const StudySetDetailScreen({
    super.key,
    required this.studySetId,
  });

  final int studySetId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studySetAsync = ref.watch(studySetProvider(studySetId));
    final itemsAsync = ref.watch(studyItemsProvider(studySetId));

    return Scaffold(
      appBar: AppBar(
        title: studySetAsync.when(
          loading: () => const Text('Loading...'),
          error: (_, __) => const Text('Study Set'),
          data: (studySet) => Text(studySet.title),
        ),
        centerTitle: true,
        actions: [
          // Only show delete when data is loaded
          studySetAsync.maybeWhen(
            data: (studySet) => IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete study set',
              onPressed: () => _showDeleteStudySetConfirmation(context, ref, studySet),
            ),
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: itemsAsync.when(
        loading: () => const StuLoading(message: 'Loading items...'),
        error: (error, stack) => _buildErrorState(context, ref),
        data: (items) {
          if (items.isEmpty) {
            return _buildEmptyState(context);
          }
          return Column(
            children: [
              // Start Quiz button at top
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: items.isNotEmpty
                        ? () => context.push('/study-sets/$studySetId/quiz-setup')
                        : null,
                    icon: const Icon(Icons.quiz),
                    label: const Text('Start Quiz'),
                  ),
                ),
              ),
              // Items list
              Expanded(child: _buildItemsList(items, context, ref)),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push('/study-sets/$studySetId/add-item');
        },
        tooltip: 'Add item',
        child: const Icon(Icons.add, semanticLabel: 'Add item'),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const StuMascot(
              mood: StuMascotMood.happy,
              size: 120,
            ),
            const SizedBox(height: 24),
            Text(
              'Add your first item',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the + button to add terms and definitions',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(List<StudyItem> items, BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Dismissible(
          key: ValueKey(item.id),
          direction: DismissDirection.endToStart,
          confirmDismiss: (direction) => _showDeleteConfirmation(context, item),
          onDismissed: (direction) => _deleteItem(context, ref, item),
          background: _buildDeleteBackground(context),
          child: StudyItemTile(
            item: item,
            onTap: () {
              context.push('/study-sets/$studySetId/items/${item.id}/edit');
            },
            onFavoriteToggle: () => _toggleFavorite(ref, item),
          ),
        );
      },
    );
  }

  Future<void> _toggleFavorite(WidgetRef ref, StudyItem item) async {
    await ref
        .read(studyItemsProvider(studySetId).notifier)
        .updateItem(item.id, isFavorite: !item.isFavorite);
    // Also refresh favorites list
    ref.invalidate(favoritesProvider);
  }

  Widget _buildDeleteBackground(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      color: theme.colorScheme.error,
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 16),
      child: Icon(
        Icons.delete,
        color: theme.colorScheme.onError,
        semanticLabel: 'Delete',
      ),
    );
  }

  Future<bool> _showDeleteConfirmation(BuildContext context, StudyItem item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Item?'),
        content: Text('Delete "${item.term}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _deleteItem(BuildContext context, WidgetRef ref, StudyItem item) async {
    try {
      await ref
          .read(studyItemsProvider(studySetId).notifier)
          .deleteItem(item.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${item.term}" deleted'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete item. Please try again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Widget _buildErrorState(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: theme.colorScheme.error,
              semanticLabel: 'Error',
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load study items. Please try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => ref.invalidate(studyItemsProvider(studySetId)),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDeleteStudySetConfirmation(
    BuildContext context,
    WidgetRef ref,
    StudySet studySet,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Study Set?'),
        content: Text(
          'Delete "${studySet.title}" and all its items? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await _deleteStudySet(context, ref, studySet);
    }
  }

  Future<void> _deleteStudySet(
    BuildContext context,
    WidgetRef ref,
    StudySet studySet,
  ) async {
    try {
      await ref.read(studySetListProvider.notifier).delete(studySet.id);
      if (context.mounted) {
        // Navigate back to home
        context.go('/');
        // Show success message after navigation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${studySet.title}" deleted'),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to delete study set. Please try again.'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }
}

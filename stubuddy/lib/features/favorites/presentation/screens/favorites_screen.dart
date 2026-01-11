import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_card.dart';
import '../../../../shared/widgets/stu_loading.dart';
import '../../../quiz/presentation/screens/quiz_setup_screen.dart'
    show kMinItemsForQuiz;
import '../../../study_sets/presentation/providers/study_set_providers.dart';

/// Screen displaying the user's favorited study items.
///
/// Shows items marked as favorites across all study sets.
/// Items can be unfavorited and navigated to their source study set.
/// Includes "Make Me a Test" FAB when enough favorites exist.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoritesAsync = ref.watch(favoritesWithSetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
      ),
      body: favoritesAsync.when(
        loading: () => const StuLoading(message: 'Loading favorites...'),
        error: (error, stack) => _buildErrorState(context, ref),
        data: (favorites) {
          if (favorites.isEmpty) {
            return _buildEmptyState(context);
          }
          return _buildFavoritesList(context, ref, favorites);
        },
      ),
      floatingActionButton: favoritesAsync.maybeWhen(
        data: (favorites) => favorites.length >= kMinItemsForQuiz
            ? FloatingActionButton.extended(
                onPressed: () => context.push('/favorites/quiz-setup'),
                icon: const Icon(Icons.quiz),
                label: const Text('Make Me a Test'),
              )
            : null,
        orElse: () => null,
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
            Icon(
              Icons.favorite_outline,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              'No favorites yet',
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Items you mark as favorites will appear here.\n'
              'Tap the heart icon on any study item to add it.',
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
            ),
            const SizedBox(height: 16),
            Text(
              'Something went wrong',
              style: theme.textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Unable to load favorites. Please try again.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () => ref.invalidate(favoritesWithSetsProvider),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFavoritesList(
    BuildContext context,
    WidgetRef ref,
    List<FavoriteItemWithSet> favorites,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: favorites.length,
      itemBuilder: (context, index) {
        final favorite = favorites[index];
        return _FavoriteItemTile(
          favorite: favorite,
          onTap: () {
            // Navigate to the study set
            context.push('/study-sets/${favorite.item.studySetId}');
          },
          onUnfavorite: () async {
            await ref
                .read(favoritesProvider.notifier)
                .toggleFavorite(favorite.item.id, false);
            // Also invalidate study items if viewing that set
            ref.invalidate(studyItemsProvider(favorite.item.studySetId));
          },
        );
      },
    );
  }
}

/// A tile displaying a favorited study item with its source study set.
class _FavoriteItemTile extends StatelessWidget {
  const _FavoriteItemTile({
    required this.favorite,
    this.onTap,
    this.onUnfavorite,
  });

  final FavoriteItemWithSet favorite;
  final VoidCallback? onTap;
  final VoidCallback? onUnfavorite;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return StuCard(
      onTap: onTap,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Study set name label
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    favorite.studySetTitle,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                // Term
                Text(
                  favorite.item.term,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                // Definition
                Text(
                  favorite.item.definition,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // Unfavorite button
          IconButton(
            icon: const Icon(
              Icons.favorite,
              color: Colors.red,
              semanticLabel: 'Remove from favorites',
            ),
            onPressed: onUnfavorite,
            tooltip: 'Remove from favorites',
          ),
        ],
      ),
    );
  }
}

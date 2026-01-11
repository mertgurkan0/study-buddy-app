import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../../shared/widgets/stu_mascot.dart';
import '../../../study_sets/domain/models/study_item.dart';
import '../../../study_sets/presentation/providers/study_set_providers.dart';
import '../../domain/models/quiz_type.dart';
import '../widgets/quiz_type_card.dart';
import 'quiz_setup_screen.dart' show kMinItemsForQuiz;

/// Screen for configuring and starting a quiz from favorited items.
///
/// Similar to QuizSetupScreen but uses favorites instead of a specific study set.
class FavoritesQuizSetupScreen extends ConsumerStatefulWidget {
  const FavoritesQuizSetupScreen({super.key});

  @override
  ConsumerState<FavoritesQuizSetupScreen> createState() =>
      _FavoritesQuizSetupScreenState();
}

class _FavoritesQuizSetupScreenState
    extends ConsumerState<FavoritesQuizSetupScreen> {
  /// Currently selected quiz type.
  QuizType _selectedType = QuizType.flashcard;

  @override
  Widget build(BuildContext context) {
    final favoritesAsync = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites Quiz'),
        centerTitle: true,
      ),
      body: favoritesAsync.when(
        loading: () => const StuLoading(message: 'Loading favorites...'),
        error: (error, stack) => _buildErrorState(context),
        data: (favorites) {
          final hasEnoughItems = favorites.length >= kMinItemsForQuiz;
          return _buildContent(context, favorites, hasEnoughItems);
        },
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    List<StudyItem> favorites,
    bool hasEnoughItems,
  ) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Item count info
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.favorite,
                  color: Colors.red.shade400,
                ),
                const SizedBox(width: 12),
                Text(
                  '${favorites.length} favorited items',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Minimum items warning or quiz type selection
          if (!hasEnoughItems)
            _buildMinimumItemsWarning(context, favorites.length)
          else ...[
            // Section title
            Text(
              'Choose Quiz Type',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),

            // Quiz type options
            ...QuizType.values.map(
              (type) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: QuizTypeCard(
                  type: type,
                  isSelected: _selectedType == type,
                  onTap: () => setState(() => _selectedType = type),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Start button
            FilledButton.icon(
              onPressed: () => _startQuiz(context, favorites),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Start Quiz'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 56),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMinimumItemsWarning(BuildContext context, int itemCount) {
    final theme = Theme.of(context);
    final itemsNeeded = kMinItemsForQuiz - itemCount;

    return Column(
      children: [
        const SizedBox(height: 32),
        const StuMascot(
          mood: StuMascotMood.thinking,
          size: 120,
        ),
        const SizedBox(height: 24),
        Text(
          'Add at least $kMinItemsForQuiz favorites to start a quiz',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'You need $itemsNeeded more ${itemsNeeded == 1 ? 'favorite' : 'favorites'}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        Text(
          'Tap the heart icon on any study item to add it to favorites',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back),
          label: const Text('Go Back'),
        ),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context) {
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
            const SizedBox(height: 24),
            TextButton.icon(
              onPressed: () {
                ref.invalidate(favoritesProvider);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  /// Starts the quiz session with the selected quiz type using favorites.
  void _startQuiz(BuildContext context, List<StudyItem> favorites) {
    switch (_selectedType) {
      case QuizType.flashcard:
        context.goNamed(
          'favorites-flashcard-quiz',
          extra: favorites,
        );
      case QuizType.fillInBlank:
        context.goNamed(
          'favorites-fill-in-blank-quiz',
          extra: favorites,
        );
      case QuizType.multipleChoice:
        context.goNamed(
          'favorites-multiple-choice-quiz',
          extra: favorites,
        );
      case QuizType.matching:
        context.goNamed(
          'favorites-matching-quiz',
          extra: favorites,
        );
    }
  }
}

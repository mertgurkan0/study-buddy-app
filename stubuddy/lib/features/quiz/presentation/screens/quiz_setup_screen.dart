import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../../shared/widgets/stu_mascot.dart';
import '../../../study_sets/presentation/providers/study_set_providers.dart';
import '../../domain/models/quiz_type.dart';
import '../widgets/quiz_type_card.dart';

/// Minimum number of items required to start a quiz.
///
/// Set to 4 because:
/// - Multiple choice needs 4 options (1 correct + 3 distractors)
/// - Matching pairs needs at least 4 pairs to be meaningful
/// - Other quiz types also benefit from having variety
const int kMinItemsForQuiz = 4;

/// Screen for configuring and starting a quiz session.
///
/// Displays quiz type options and validates that the study set
/// has enough items before allowing the quiz to start.
class QuizSetupScreen extends ConsumerStatefulWidget {
  const QuizSetupScreen({
    super.key,
    required this.studySetId,
  });

  /// The ID of the study set to quiz on.
  final int studySetId;

  @override
  ConsumerState<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends ConsumerState<QuizSetupScreen> {
  /// Currently selected quiz type.
  QuizType _selectedType = QuizType.flashcard;

  @override
  Widget build(BuildContext context) {
    final studySetAsync = ref.watch(studySetProvider(widget.studySetId));
    final itemsAsync = ref.watch(studyItemsProvider(widget.studySetId));

    return Scaffold(
      appBar: AppBar(
        title: studySetAsync.when(
          loading: () => const Text('Quiz Setup'),
          error: (_, __) => const Text('Quiz Setup'),
          data: (studySet) => Text(studySet.title),
        ),
        centerTitle: true,
      ),
      body: itemsAsync.when(
        loading: () => const StuLoading(message: 'Loading...'),
        error: (error, stack) => _buildErrorState(context),
        data: (items) {
          final hasEnoughItems = items.length >= kMinItemsForQuiz;
          return _buildContent(context, items.length, hasEnoughItems);
        },
      ),
    );
  }

  Widget _buildContent(BuildContext context, int itemCount, bool hasEnoughItems) {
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
                  Icons.library_books,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Text(
                  '$itemCount items available',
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
            _buildMinimumItemsWarning(context, itemCount)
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
              onPressed: () => _startQuiz(context),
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
          'Add at least $kMinItemsForQuiz items to start a quiz',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          'You need $itemsNeeded more ${itemsNeeded == 1 ? 'item' : 'items'}',
          style: theme.textTheme.bodyMedium?.copyWith(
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
                ref.invalidate(studyItemsProvider(widget.studySetId));
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  /// Starts the quiz session with the selected quiz type.
  ///
  /// Routes to the appropriate quiz screen based on the selected type.
  /// Currently supports flashcard mode (Story 3-3).
  /// Other quiz types will be implemented in subsequent stories.
  void _startQuiz(BuildContext context) {
    switch (_selectedType) {
      case QuizType.flashcard:
        context.goNamed(
          'flashcard-quiz',
          pathParameters: {'id': widget.studySetId.toString()},
        );
      case QuizType.fillInBlank:
        context.goNamed(
          'fill-in-blank-quiz',
          pathParameters: {'id': widget.studySetId.toString()},
        );
      case QuizType.multipleChoice:
        context.goNamed(
          'multiple-choice-quiz',
          pathParameters: {'id': widget.studySetId.toString()},
        );
      case QuizType.matching:
        context.goNamed(
          'matching-quiz',
          pathParameters: {'id': widget.studySetId.toString()},
        );
    }
  }
}

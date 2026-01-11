import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/presentation/providers/study_set_providers.dart';
import '../../data/strategies/flashcard_strategy.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/flashcard_widget.dart';

/// Screen for the flashcard quiz mode.
///
/// Displays flashcards one at a time, allowing users to flip and
/// self-rate their knowledge with "Got it" or "Need practice" buttons.
class FlashcardQuizScreen extends ConsumerStatefulWidget {
  const FlashcardQuizScreen({
    super.key,
    required this.studySetId,
  });

  /// The ID of the study set being quizzed.
  final int studySetId;

  @override
  ConsumerState<FlashcardQuizScreen> createState() =>
      _FlashcardQuizScreenState();
}

class _FlashcardQuizScreenState extends ConsumerState<FlashcardQuizScreen> {
  bool _isFlipped = false;
  bool _isInitialized = false;

  /// Cached strategy instance to avoid creating new objects.
  static const _strategy = FlashcardStrategy();

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(studyItemsProvider(widget.studySetId));
    final quizState = ref.watch(quizSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flashcards'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitConfirmation(context),
        ),
      ),
      body: itemsAsync.when(
        loading: () => const StuLoading(message: 'Loading flashcards...'),
        error: (error, stack) => _buildErrorState(context),
        data: (items) {
          // Initialize quiz session on first load
          if (!_isInitialized && items.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(quizSessionProvider.notifier).start(
                    items: items,
                    strategy: _strategy,
                  );
              setState(() => _isInitialized = true);
            });
            return const StuLoading(message: 'Preparing flashcards...');
          }

          if (quizState == null) {
            return const StuLoading(message: 'Preparing flashcards...');
          }

          if (quizState.isComplete) {
            // Navigate to results screen
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.goNamed(
                  'quiz-results',
                  pathParameters: {'id': widget.studySetId.toString()},
                  extra: QuizResultsData(
                    sessionState: quizState,
                    quizType: QuizType.flashcard,
                  ),
                );
              }
            });
            return const StuLoading(message: 'Loading results...');
          }

          return _buildQuizContent(context, quizState);
        },
      ),
    );
  }

  Widget _buildQuizContent(BuildContext context, QuizSessionState state) {
    final currentQuestion = state.currentQuestion;
    if (currentQuestion == null) {
      // Provide a way for the user to go back when no questions available
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No questions available'),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => context.pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(context, state),
            const SizedBox(height: 24),

            // Flashcard
            Expanded(
              child: FlashcardWidget(
                frontText: currentQuestion.term,
                backText: currentQuestion.definition,
                isFlipped: _isFlipped,
                onFlip: () => setState(() => _isFlipped = !_isFlipped),
              ),
            ),
            const SizedBox(height: 24),

            // Action buttons (only visible after flip)
            if (_isFlipped) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _handleAnswer(false),
                      icon: const Icon(Icons.replay),
                      label: const Text('Need Practice'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 56),
                        foregroundColor: theme.colorScheme.error,
                        side: BorderSide(color: theme.colorScheme.error),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _handleAnswer(true),
                      icon: const Icon(Icons.check),
                      label: const Text('Got It'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 56),
                        backgroundColor: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ] else ...[
              // Instruction when not flipped
              Text(
                'Tap the card to reveal the definition',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(BuildContext context, QuizSessionState state) {
    final theme = Theme.of(context);
    final current = state.currentQuestionIndex + 1;
    final total = state.totalQuestions;
    final progress = total > 0 ? current / total : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$current of $total',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${(progress * 100).toInt()}%',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: theme.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(4),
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
                setState(() => _isInitialized = false);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAnswer(bool gotIt) {
    final notifier = ref.read(quizSessionProvider.notifier);
    notifier.submitAnswer(gotIt ? 'correct' : 'incorrect');

    // Reset flip state for next card
    setState(() => _isFlipped = false);

    // Move to next question
    notifier.nextQuestion();
  }

  Future<void> _showExitConfirmation(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text('Your progress will be lost.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Exit'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(quizSessionProvider.notifier).reset();
      context.pop();
    }
  }
}

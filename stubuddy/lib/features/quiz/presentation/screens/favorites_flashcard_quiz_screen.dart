import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/domain/models/study_item.dart';
import '../../data/strategies/flashcard_strategy.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';
import '../providers/quiz_session_provider.dart';
import '../widgets/flashcard_widget.dart';

/// Screen for the flashcard quiz mode using favorited items.
class FavoritesFlashcardQuizScreen extends ConsumerStatefulWidget {
  const FavoritesFlashcardQuizScreen({
    super.key,
    required this.items,
  });

  final List<StudyItem> items;

  @override
  ConsumerState<FavoritesFlashcardQuizScreen> createState() =>
      _FavoritesFlashcardQuizScreenState();
}

class _FavoritesFlashcardQuizScreenState
    extends ConsumerState<FavoritesFlashcardQuizScreen> {
  bool _isFlipped = false;
  bool _isInitialized = false;

  static const _strategy = FlashcardStrategy();

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites Flashcards'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitConfirmation(context),
        ),
      ),
      body: _buildBody(context, quizState),
    );
  }

  Widget _buildBody(BuildContext context, QuizSessionState? quizState) {
    // Initialize quiz session on first load
    if (!_isInitialized && widget.items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(quizSessionProvider.notifier).start(
              items: widget.items,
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
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.goNamed(
            'favorites-quiz-results',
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
  }

  Widget _buildQuizContent(BuildContext context, QuizSessionState state) {
    final currentQuestion = state.currentQuestion;
    if (currentQuestion == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No questions available'),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () => context.go('/favorites'),
              icon: const Icon(Icons.arrow_back),
              label: const Text('Go Back'),
            ),
          ],
        ),
      );
    }

    final theme = Theme.of(context);
    final current = state.currentQuestionIndex + 1;
    final total = state.totalQuestions;
    final progress = total > 0 ? current / total : 0.0;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress indicator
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

  void _handleAnswer(bool gotIt) {
    final notifier = ref.read(quizSessionProvider.notifier);
    notifier.submitAnswer(gotIt ? 'correct' : 'incorrect');
    setState(() => _isFlipped = false);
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
      context.go('/favorites');
    }
  }
}

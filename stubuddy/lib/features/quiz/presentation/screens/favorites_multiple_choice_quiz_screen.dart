import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/domain/models/study_item.dart';
import '../../data/strategies/multiple_choice_strategy.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';
import '../providers/quiz_session_provider.dart';

/// Screen for multiple choice quiz using favorited items.
class FavoritesMultipleChoiceQuizScreen extends ConsumerStatefulWidget {
  const FavoritesMultipleChoiceQuizScreen({
    super.key,
    required this.items,
  });

  final List<StudyItem> items;

  @override
  ConsumerState<FavoritesMultipleChoiceQuizScreen> createState() =>
      _FavoritesMultipleChoiceQuizScreenState();
}

class _FavoritesMultipleChoiceQuizScreenState
    extends ConsumerState<FavoritesMultipleChoiceQuizScreen> {
  bool _isInitialized = false;
  String? _selectedOption;
  Timer? _autoAdvanceTimer;

  static const _strategy = MultipleChoiceStrategy();

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Multiple Choice'),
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
    if (!_isInitialized && widget.items.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(quizSessionProvider.notifier).start(
              items: widget.items,
              strategy: _strategy,
            );
        setState(() => _isInitialized = true);
      });
      return const StuLoading(message: 'Preparing quiz...');
    }

    if (quizState == null) {
      return const StuLoading(message: 'Preparing quiz...');
    }

    if (quizState.isComplete) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) {
          context.goNamed(
            'favorites-quiz-results',
            extra: QuizResultsData(
              sessionState: quizState,
              quizType: QuizType.multipleChoice,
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress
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
            // Question
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'DEFINITION',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSecondaryContainer,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      currentQuestion.definition,
                      style: theme.textTheme.titleLarge,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            // Options
            Expanded(
              child: ListView.builder(
                itemCount: currentQuestion.options?.length ?? 0,
                itemBuilder: (context, index) {
                  final option = currentQuestion.options![index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _buildOptionButton(
                      context,
                      option,
                      currentQuestion.term,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionButton(
    BuildContext context,
    String option,
    String correctAnswer,
  ) {
    final theme = Theme.of(context);
    final isSelected = _selectedOption != null;
    final isThisSelected = _selectedOption == option;
    final isCorrect = option == correctAnswer;

    Color? backgroundColor;
    Color? foregroundColor;
    BorderSide? borderSide;

    if (isSelected) {
      if (isCorrect) {
        backgroundColor = theme.colorScheme.primaryContainer;
        foregroundColor = theme.colorScheme.onPrimaryContainer;
        borderSide = BorderSide(color: theme.colorScheme.primary, width: 2);
      } else if (isThisSelected) {
        backgroundColor = theme.colorScheme.errorContainer;
        foregroundColor = theme.colorScheme.onErrorContainer;
        borderSide = BorderSide(color: theme.colorScheme.error, width: 2);
      }
    }

    return OutlinedButton(
      onPressed: isSelected ? null : () => _selectOption(option, correctAnswer),
      style: OutlinedButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        side: borderSide,
        minimumSize: const Size(double.infinity, 56),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(
        option,
        style: theme.textTheme.titleMedium,
        textAlign: TextAlign.center,
      ),
    );
  }

  void _selectOption(String option, String correctAnswer) {
    setState(() => _selectedOption = option);

    // Submit answer
    ref.read(quizSessionProvider.notifier).submitAnswer(option);

    // Auto-advance after delay
    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        ref.read(quizSessionProvider.notifier).nextQuestion();
        setState(() => _selectedOption = null);
      }
    });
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
      _autoAdvanceTimer?.cancel();
      ref.read(quizSessionProvider.notifier).reset();
      context.go('/favorites');
    }
  }
}

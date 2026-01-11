import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/presentation/providers/study_set_providers.dart';
import '../../data/strategies/multiple_choice_strategy.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';
import '../providers/quiz_session_provider.dart';

/// Screen for the multiple choice quiz mode.
///
/// Displays the definition as a question with 4 answer options.
/// Tapping an option shows immediate feedback with correct/incorrect
/// highlighting, then auto-advances after a delay.
class MultipleChoiceQuizScreen extends ConsumerStatefulWidget {
  const MultipleChoiceQuizScreen({
    super.key,
    required this.studySetId,
  });

  /// The ID of the study set being quizzed.
  final int studySetId;

  @override
  ConsumerState<MultipleChoiceQuizScreen> createState() =>
      _MultipleChoiceQuizScreenState();
}

class _MultipleChoiceQuizScreenState
    extends ConsumerState<MultipleChoiceQuizScreen> {
  bool _isInitialized = false;
  String? _selectedOption;
  Timer? _autoAdvanceTimer;

  /// Cached strategy instance to avoid creating new objects.
  static const _strategy = MultipleChoiceStrategy();

  @override
  void dispose() {
    _autoAdvanceTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(studyItemsProvider(widget.studySetId));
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
      body: itemsAsync.when(
        loading: () => const StuLoading(message: 'Loading quiz...'),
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
            return const StuLoading(message: 'Preparing quiz...');
          }

          if (quizState == null) {
            return const StuLoading(message: 'Preparing quiz...');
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
                    quizType: QuizType.multipleChoice,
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
    final options = currentQuestion.options ?? [];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Progress indicator
            _buildProgressIndicator(context, state),
            const SizedBox(height: 24),

            // Question card
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label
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
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Definition text
                    Text(
                      currentQuestion.definition,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Answer options
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < options.length; i++) ...[
                      _buildOptionButton(
                        context,
                        options[i],
                        currentQuestion.term,
                      ),
                      if (i < options.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                ),
              ),
            ),

            // Next button (only shown after selection)
            if (_selectedOption != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _nextQuestion,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Next'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ],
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
    final isSelected = _selectedOption == option;
    final isCorrectOption = option == correctAnswer;
    final hasAnswered = _selectedOption != null;

    // Determine styling based on state
    Color? backgroundColor;
    Color? borderColor;
    Widget? trailingIcon;

    if (hasAnswered) {
      if (isCorrectOption) {
        // Always show correct answer in green when revealed
        backgroundColor = theme.colorScheme.primaryContainer;
        borderColor = theme.colorScheme.primary;
        trailingIcon = Icon(
          Icons.check_circle,
          color: theme.colorScheme.primary,
          semanticLabel: 'Correct answer',
        );
      } else if (isSelected) {
        // User selected wrong answer - show in red
        backgroundColor = theme.colorScheme.errorContainer;
        borderColor = theme.colorScheme.error;
        trailingIcon = Icon(
          Icons.cancel,
          color: theme.colorScheme.error,
          semanticLabel: 'Incorrect answer',
        );
      }
    }

    return Material(
      color: backgroundColor ?? theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: hasAnswered ? null : () => _selectOption(option, correctAnswer),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor ?? theme.colorScheme.outline,
              width: isSelected || (hasAnswered && isCorrectOption) ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  option,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight:
                        isSelected || (hasAnswered && isCorrectOption)
                            ? FontWeight.w600
                            : FontWeight.normal,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 12),
                trailingIcon,
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(
    BuildContext context,
    QuizSessionState state,
  ) {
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

  void _selectOption(String option, String correctAnswer) {
    // Submit the actual answer to provider (it will validate)
    ref.read(quizSessionProvider.notifier).submitAnswer(option);

    setState(() {
      _selectedOption = option;
    });

    // Start auto-advance timer (1.5 seconds)
    _autoAdvanceTimer?.cancel();
    _autoAdvanceTimer = Timer(const Duration(milliseconds: 1500), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    _autoAdvanceTimer?.cancel();
    final notifier = ref.read(quizSessionProvider.notifier);
    notifier.nextQuestion();

    // Reset state for next question
    setState(() {
      _selectedOption = null;
    });
  }

  Future<void> _showExitConfirmation(BuildContext context) async {
    _autoAdvanceTimer?.cancel();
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

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/domain/models/study_item.dart';
import '../../data/strategies/fill_in_blank_strategy.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';
import '../providers/quiz_session_provider.dart';

/// Screen for fill-in-the-blank quiz using favorited items.
class FavoritesFillInBlankQuizScreen extends ConsumerStatefulWidget {
  const FavoritesFillInBlankQuizScreen({
    super.key,
    required this.items,
  });

  final List<StudyItem> items;

  @override
  ConsumerState<FavoritesFillInBlankQuizScreen> createState() =>
      _FavoritesFillInBlankQuizScreenState();
}

class _FavoritesFillInBlankQuizScreenState
    extends ConsumerState<FavoritesFillInBlankQuizScreen> {
  final _answerController = TextEditingController();
  final _focusNode = FocusNode();
  bool _isInitialized = false;
  bool _hasSubmitted = false;
  bool? _isCorrect;
  bool _hasText = false;

  static const _strategy = FillInBlankStrategy();

  @override
  void initState() {
    super.initState();
    _answerController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    final hasText = _answerController.text.trim().isNotEmpty;
    if (hasText != _hasText) {
      setState(() => _hasText = hasText);
    }
  }

  @override
  void dispose() {
    _answerController.removeListener(_onTextChanged);
    _answerController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizSessionProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fill in the Blank'),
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
              quizType: QuizType.fillInBlank,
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
            // Question card
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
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
                    if (_hasSubmitted && _isCorrect != null)
                      _buildFeedback(context, _isCorrect!, currentQuestion.term),
                    if (_hasSubmitted) const SizedBox(height: 16),
                    if (!_hasSubmitted)
                      TextFormField(
                        controller: _answerController,
                        focusNode: _focusNode,
                        decoration: InputDecoration(
                          labelText: 'Your Answer',
                          hintText: 'Type the term here',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          prefixIcon: const Icon(Icons.edit),
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) {
                          if (_hasText) _submitAnswer();
                        },
                        autofocus: true,
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (!_hasSubmitted)
              FilledButton.icon(
                onPressed: _hasText ? _submitAnswer : null,
                icon: const Icon(Icons.check),
                label: const Text('Submit'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              )
            else
              FilledButton.icon(
                onPressed: _nextQuestion,
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Next'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedback(BuildContext context, bool isCorrect, String correctAnswer) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isCorrect
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isCorrect ? Icons.check_circle : Icons.cancel,
            color: isCorrect ? theme.colorScheme.primary : theme.colorScheme.error,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isCorrect ? 'Correct!' : 'Incorrect',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: isCorrect
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onErrorContainer,
                  ),
                ),
                if (!isCorrect) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Answer: $correctAnswer',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _submitAnswer() {
    final quizState = ref.read(quizSessionProvider);
    if (quizState == null) return;

    final currentQuestion = quizState.currentQuestion;
    if (currentQuestion == null) return;

    final userAnswer = _answerController.text;
    ref.read(quizSessionProvider.notifier).submitAnswer(userAnswer);

    final isCorrect = _strategy.validateAnswer(currentQuestion, userAnswer);
    setState(() {
      _hasSubmitted = true;
      _isCorrect = isCorrect;
    });
  }

  void _nextQuestion() {
    ref.read(quizSessionProvider.notifier).nextQuestion();
    setState(() {
      _hasSubmitted = false;
      _isCorrect = null;
      _hasText = false;
      _answerController.clear();
    });
    _focusNode.requestFocus();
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

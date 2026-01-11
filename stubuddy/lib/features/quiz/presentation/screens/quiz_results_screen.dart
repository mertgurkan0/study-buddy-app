import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_mascot.dart';
import '../../../gamification/domain/use_cases/record_quiz_result.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../domain/models/quiz_answer.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_type.dart';

/// Screen displaying comprehensive quiz results after completion.
///
/// Shows score, percentage accuracy, points earned, wrong items list,
/// and action buttons. Supports all quiz types through the unified
/// [QuizResultsData] model and integrates with the gamification system.
class QuizResultsScreen extends ConsumerStatefulWidget {
  const QuizResultsScreen({
    super.key,
    required this.studySetId,
    required this.resultsData,
  });

  /// The ID of the study set that was quizzed.
  final int studySetId;

  /// The quiz results data containing session state and quiz type.
  final QuizResultsData resultsData;

  @override
  ConsumerState<QuizResultsScreen> createState() => _QuizResultsScreenState();
}

class _QuizResultsScreenState extends ConsumerState<QuizResultsScreen>
    with SingleTickerProviderStateMixin {
  bool _hasRecordedResult = false;
  int? _pointsEarned;
  bool _isPerfectScore = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    // Record the quiz result after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordQuizResult();
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _recordQuizResult() async {
    if (_hasRecordedResult) return;
    _hasRecordedResult = true;

    final state = widget.resultsData.sessionState;
    final correct = state.correctAnswers;
    final total = state.totalQuestions;

    // Calculate if perfect score for bonus display
    _isPerfectScore = correct == total && total > 0;

    try {
      final summary =
          await ref.read(userProgressProvider.notifier).recordQuizResult(
                studySetId: widget.studySetId,
                correctAnswers: correct,
                totalQuestions: total,
              );

      if (mounted) {
        setState(() {
          _pointsEarned = summary.pointsEarned;
        });
        // Start the animation after we have points
        unawaited(_animationController.forward());
      }
    } catch (e) {
      // Handle error silently - don't block results display
      // Still calculate points locally for display
      if (mounted) {
        setState(() {
          _pointsEarned = RecordQuizResult.calculatePoints(correct, total);
        });
        unawaited(_animationController.forward());
      }
      debugPrint('Failed to record quiz result: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.resultsData.sessionState;
    final correct = state.correctAnswers;
    final total = state.totalQuestions;
    final percentage = total > 0 ? (correct / total * 100).toInt() : 0;
    final isGreatScore = percentage >= 80;

    // Get wrong answers with their questions
    final wrongItems = _getWrongItems(state.answers, state.questions);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Complete'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Score section with points
            _buildScoreSection(
              context,
              correct,
              total,
              percentage,
              isGreatScore,
            ),

            // Wrong items section (scrollable)
            Expanded(
              child: wrongItems.isEmpty
                  ? _buildPerfectScoreMessage(context)
                  : _buildWrongItemsList(context, wrongItems),
            ),

            // Action buttons
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  List<_WrongItem> _getWrongItems(
    List<QuizAnswer> answers,
    List<QuizQuestion> questions,
  ) {
    final wrongItems = <_WrongItem>[];

    for (final answer in answers) {
      if (!answer.isCorrect && answer.questionIndex < questions.length) {
        final question = questions[answer.questionIndex];
        wrongItems.add(
          _WrongItem(
            userAnswer: answer.userAnswer,
            correctAnswer: answer.correctAnswer,
            definition: question.definition,
          ),
        );
      }
    }

    return wrongItems;
  }

  Widget _buildScoreSection(
    BuildContext context,
    int correct,
    int total,
    int percentage,
    bool isGreatScore,
  ) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          StuMascot(
            mood:
                isGreatScore ? StuMascotMood.celebrating : StuMascotMood.thinking,
            size: 100,
          ),
          const SizedBox(height: 16),
          Text(
            isGreatScore ? 'Great Job!' : 'Keep Practicing!',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          // Score display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$correct/$total correct',
                style: theme.textTheme.titleLarge?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: isGreatScore
                      ? theme.colorScheme.primaryContainer
                      : theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  '$percentage%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: isGreatScore
                        ? theme.colorScheme.onPrimaryContainer
                        : theme.colorScheme.onErrorContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          // Points earned section
          if (_pointsEarned != null) ...[
            const SizedBox(height: 16),
            _buildPointsEarned(context),
          ],
        ],
      ),
    );
  }

  Widget _buildPointsEarned(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.amber.shade400,
                  width: 2,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.star,
                        color: Colors.amber.shade700,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '+$_pointsEarned XP',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade800,
                        ),
                      ),
                    ],
                  ),
                  if (_isPerfectScore) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Perfect Score Bonus!',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.amber.shade700,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPerfectScoreMessage(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.star,
              size: 64,
              color: theme.colorScheme.primary,
              semanticLabel: 'Perfect score star',
            ),
            const SizedBox(height: 16),
            Text(
              'Perfect! No mistakes!',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'You got every answer correct.',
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

  Widget _buildWrongItemsList(BuildContext context, List<_WrongItem> wrongItems) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            'Items to Review (${wrongItems.length})',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: wrongItems.length,
            itemBuilder: (context, index) {
              return _buildWrongItemCard(context, wrongItems[index]);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWrongItemCard(BuildContext context, _WrongItem item) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // User's wrong answer
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.close,
                  color: theme.colorScheme.error,
                  size: 20,
                  semanticLabel: 'Incorrect',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Your answer: ${item.userAnswer}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Correct answer
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.check,
                  color: theme.colorScheme.primary,
                  size: 20,
                  semanticLabel: 'Correct answer',
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Correct: ${item.correctAnswer}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onErrorContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // Definition for context
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                item.definition,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onErrorContainer,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _handleTryAgain(context),
              icon: const Icon(Icons.replay),
              label: const Text('Try Again'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 56),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _handleDone(context),
              icon: const Icon(Icons.done),
              label: const Text('Done'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 56),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleTryAgain(BuildContext context) {
    // Navigate back to the appropriate quiz screen based on type
    final routeName = _getQuizRouteName(widget.resultsData.quizType);
    context.goNamed(
      routeName,
      pathParameters: {'id': widget.studySetId.toString()},
    );
  }

  void _handleDone(BuildContext context) {
    // Navigate back to study set detail screen
    context.goNamed(
      'study-set-detail',
      pathParameters: {'id': widget.studySetId.toString()},
    );
  }

  String _getQuizRouteName(QuizType type) {
    switch (type) {
      case QuizType.flashcard:
        return 'flashcard-quiz';
      case QuizType.fillInBlank:
        return 'fill-in-blank-quiz';
      case QuizType.multipleChoice:
        return 'multiple-choice-quiz';
      case QuizType.matching:
        return 'matching-quiz';
    }
  }
}

/// Internal class to hold wrong item data for display.
class _WrongItem {
  const _WrongItem({
    required this.userAnswer,
    required this.correctAnswer,
    required this.definition,
  });

  final String userAnswer;
  final String correctAnswer;
  final String definition;
}

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_loading.dart';
import '../../../study_sets/domain/models/study_item.dart';
import '../../../study_sets/presentation/providers/study_set_providers.dart';
import '../../data/strategies/matching_strategy.dart';
import '../../domain/models/quiz_answer.dart';
import '../../domain/models/quiz_question.dart';
import '../../domain/models/quiz_results_data.dart';
import '../../domain/models/quiz_session_state.dart';
import '../../domain/models/quiz_type.dart';

/// Screen for the matching pairs quiz mode.
///
/// Displays terms on the left and definitions on the right.
/// User taps a term then a definition to match them.
/// Correct matches are locked in green, incorrect matches shake and reset.
class MatchingQuizScreen extends ConsumerStatefulWidget {
  const MatchingQuizScreen({
    super.key,
    required this.studySetId,
  });

  /// The ID of the study set being quizzed.
  final int studySetId;

  @override
  ConsumerState<MatchingQuizScreen> createState() => _MatchingQuizScreenState();
}

class _MatchingQuizScreenState extends ConsumerState<MatchingQuizScreen>
    with TickerProviderStateMixin {
  /// Cached strategy instance to avoid creating new objects.
  static const _strategy = MatchingStrategy();

  /// List of pairs to match (generated from study items).
  List<QuizQuestion> _pairs = [];

  /// Shuffled list of terms for left column.
  List<QuizQuestion> _shuffledTerms = [];

  /// Shuffled list of definitions for right column.
  List<QuizQuestion> _shuffledDefinitions = [];

  /// ID of the currently selected term (null if none).
  int? _selectedTermId;

  /// ID of the currently selected definition (null if none).
  int? _selectedDefinitionId;

  /// Set of study item IDs that have been correctly matched.
  final Set<int> _matchedPairIds = {};

  /// Number of total match attempts.
  int _attempts = 0;

  /// Details of wrong attempts for results display.
  final List<_WrongAttemptDetail> _wrongAttemptDetails = [];

  /// Whether the quiz has been initialized.
  bool _isInitialized = false;

  /// Whether the game is complete.
  bool get _isComplete =>
      _pairs.isNotEmpty && _matchedPairIds.length == _pairs.length;

  /// Animation controllers for shake effect (keyed by study item ID).
  final Map<int, AnimationController> _shakeControllers = {};

  /// Animation for shake effect.
  final Map<int, Animation<double>> _shakeAnimations = {};

  /// Whether a specific ID is currently shaking.
  final Set<int> _shakingIds = {};

  @override
  void dispose() {
    for (final controller in _shakeControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeGame(List<StudyItem> items) {
    // Generate pairs from study items
    _pairs = _strategy.generateQuestions(items);

    // Shuffle terms and definitions separately
    _shuffledTerms = List.of(_pairs)..shuffle();
    _shuffledDefinitions = List.of(_pairs)..shuffle();

    // Create shake animation controllers
    for (final pair in _pairs) {
      final controller = AnimationController(
        duration: const Duration(milliseconds: 400),
        vsync: this,
      );
      _shakeControllers[pair.studyItemId] = controller;
      _shakeAnimations[pair.studyItemId] = Tween<double>(begin: 0, end: 1)
          .chain(CurveTween(curve: Curves.elasticIn))
          .animate(controller);
    }

    setState(() => _isInitialized = true);
  }

  void _selectTerm(int termId) {
    if (_matchedPairIds.contains(termId)) return;

    setState(() {
      _selectedTermId = termId;
    });

    // If a definition is also selected, attempt match
    if (_selectedDefinitionId != null) {
      _attemptMatch();
    }
  }

  void _selectDefinition(int definitionId) {
    if (_matchedPairIds.contains(definitionId)) return;

    setState(() {
      _selectedDefinitionId = definitionId;
    });

    // If a term is also selected, attempt match
    if (_selectedTermId != null) {
      _attemptMatch();
    }
  }

  void _attemptMatch() {
    final termId = _selectedTermId;
    final definitionId = _selectedDefinitionId;

    if (termId == null || definitionId == null) return;

    setState(() {
      _attempts++;
    });

    final isMatch = _strategy.validateMatch(termId, definitionId);

    if (isMatch) {
      // Correct match - lock the pair
      setState(() {
        _matchedPairIds.add(termId);
        _selectedTermId = null;
        _selectedDefinitionId = null;
      });
    } else {
      // Wrong match - record details for results, shake and reset
      final selectedTerm = _pairs.firstWhere((p) => p.studyItemId == termId);
      final selectedDef = _pairs.firstWhere((p) => p.studyItemId == definitionId);

      setState(() {
        _wrongAttemptDetails.add(_WrongAttemptDetail(
          selectedTerm: selectedTerm.term,
          selectedDefinition: selectedDef.definition,
          correctDefinition: selectedTerm.definition,
        ));
        _shakingIds.add(termId);
        _shakingIds.add(definitionId);
      });

      // Play shake animation for both
      _shakeControllers[termId]?.forward(from: 0).then((_) {
        if (mounted) {
          setState(() => _shakingIds.remove(termId));
        }
      });
      _shakeControllers[definitionId]?.forward(from: 0).then((_) {
        if (mounted) {
          setState(() => _shakingIds.remove(definitionId));
        }
      });

      // Reset selection after animation
      Future.delayed(const Duration(milliseconds: 400), () {
        if (mounted) {
          setState(() {
            _selectedTermId = null;
            _selectedDefinitionId = null;
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final itemsAsync = ref.watch(studyItemsProvider(widget.studySetId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Matching Pairs'),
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
          // Initialize game on first load
          if (!_isInitialized && items.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              _initializeGame(items);
            });
            return const StuLoading(message: 'Preparing quiz...');
          }

          if (_pairs.isEmpty) {
            return _buildEmptyState(context);
          }

          if (_isComplete) {
            // Navigate to results screen with adapted state
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                // Create QuizSessionState from matching game state
                // Include both correct matches and wrong attempts
                final answers = <QuizAnswer>[];

                // Add correct matches
                for (int i = 0; i < _pairs.length; i++) {
                  final pair = _pairs[i];
                  answers.add(QuizAnswer(
                    questionIndex: i,
                    userAnswer: pair.term,
                    correctAnswer: pair.term,
                    isCorrect: true,
                  ));
                }

                // Add wrong attempts as incorrect answers
                for (int i = 0; i < _wrongAttemptDetails.length; i++) {
                  final wrongAttempt = _wrongAttemptDetails[i];
                  // Create a question for this wrong attempt
                  answers.add(QuizAnswer(
                    questionIndex: _pairs.length + i,
                    userAnswer: wrongAttempt.selectedDefinition,
                    correctAnswer: wrongAttempt.selectedTerm,
                    isCorrect: false,
                  ));
                }

                // Create questions list including placeholders for wrong attempts
                final questions = <QuizQuestion>[
                  ..._pairs,
                  // Add placeholder questions for wrong attempts (for definition display)
                  for (final wrongAttempt in _wrongAttemptDetails)
                    QuizQuestion(
                      studyItemId: -1, // Placeholder ID
                      term: wrongAttempt.selectedTerm,
                      definition: wrongAttempt.correctDefinition,
                      questionType: QuizType.matching,
                    ),
                ];

                final sessionState = QuizSessionState(
                  questions: questions,
                  currentQuestionIndex: questions.length,
                  answers: answers,
                  isComplete: true,
                );

                context.goNamed(
                  'quiz-results',
                  pathParameters: {'id': widget.studySetId.toString()},
                  extra: QuizResultsData(
                    sessionState: sessionState,
                    quizType: QuizType.matching,
                  ),
                );
              }
            });
            return const StuLoading(message: 'Loading results...');
          }

          return _buildGameContent(context);
        },
      ),
    );
  }

  Widget _buildGameContent(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Progress indicator
            _buildProgressIndicator(context),
            const SizedBox(height: 16),

            // Instructions
            Text(
              'Tap a term, then tap its matching definition',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Game board - two columns
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left column - Terms
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildColumnHeader(context, 'TERMS'),
                        const SizedBox(height: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                for (final pair in _shuffledTerms) ...[
                                  _buildTermCard(context, pair),
                                  const SizedBox(height: 8),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Right column - Definitions
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildColumnHeader(context, 'DEFINITIONS'),
                        const SizedBox(height: 8),
                        Expanded(
                          child: SingleChildScrollView(
                            child: Column(
                              children: [
                                for (final pair in _shuffledDefinitions) ...[
                                  _buildDefinitionCard(context, pair),
                                  const SizedBox(height: 8),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildColumnHeader(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }

  Widget _buildTermCard(BuildContext context, QuizQuestion pair) {
    final theme = Theme.of(context);
    final id = pair.studyItemId;
    final isMatched = _matchedPairIds.contains(id);
    final isSelected = _selectedTermId == id;
    final isShaking = _shakingIds.contains(id);

    Color? backgroundColor;
    Color? borderColor;
    Widget? trailingIcon;

    if (isMatched) {
      backgroundColor = theme.colorScheme.primaryContainer;
      borderColor = theme.colorScheme.primary;
      trailingIcon = Icon(
        Icons.check_circle,
        color: theme.colorScheme.primary,
        size: 20,
        semanticLabel: 'Matched',
      );
    } else if (isSelected) {
      backgroundColor = theme.colorScheme.tertiaryContainer;
      borderColor = theme.colorScheme.tertiary;
    }

    Widget card = Material(
      color: backgroundColor ?? theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isMatched ? null : () => _selectTerm(id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor ?? theme.colorScheme.outline,
              width: isSelected || isMatched ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  pair.term,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected || isMatched
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isMatched
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),
              if (trailingIcon != null) ...[
                const SizedBox(width: 8),
                trailingIcon,
              ],
            ],
          ),
        ),
      ),
    );

    // Apply shake animation if shaking
    if (isShaking && _shakeAnimations[id] != null) {
      card = AnimatedBuilder(
        animation: _shakeAnimations[id]!,
        builder: (context, child) {
          final value = _shakeAnimations[id]!.value;
          // Oscillate: 0 -> 10 -> -10 -> 10 -> -10 -> 0
          final offset = math.sin(value * math.pi * 4) * 8;
          return Transform.translate(
            offset: Offset(offset, 0),
            child: child,
          );
        },
        child: card,
      );
    }

    return card;
  }

  Widget _buildDefinitionCard(BuildContext context, QuizQuestion pair) {
    final theme = Theme.of(context);
    final id = pair.studyItemId;
    final isMatched = _matchedPairIds.contains(id);
    final isSelected = _selectedDefinitionId == id;
    final isShaking = _shakingIds.contains(id);

    Color? backgroundColor;
    Color? borderColor;
    Widget? leadingIcon;

    if (isMatched) {
      backgroundColor = theme.colorScheme.primaryContainer;
      borderColor = theme.colorScheme.primary;
      leadingIcon = Icon(
        Icons.check_circle,
        color: theme.colorScheme.primary,
        size: 20,
        semanticLabel: 'Matched',
      );
    } else if (isSelected) {
      backgroundColor = theme.colorScheme.tertiaryContainer;
      borderColor = theme.colorScheme.tertiary;
    }

    Widget card = Material(
      color: backgroundColor ?? theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: isMatched ? null : () => _selectDefinition(id),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: borderColor ?? theme.colorScheme.outline,
              width: isSelected || isMatched ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              if (leadingIcon != null) ...[
                leadingIcon,
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  pair.definition,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: isSelected || isMatched
                        ? FontWeight.w600
                        : FontWeight.normal,
                    color: isMatched
                        ? theme.colorScheme.onPrimaryContainer
                        : null,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // Apply shake animation if shaking
    if (isShaking && _shakeAnimations[id] != null) {
      card = AnimatedBuilder(
        animation: _shakeAnimations[id]!,
        builder: (context, child) {
          final value = _shakeAnimations[id]!.value;
          final offset = math.sin(value * math.pi * 4) * 8;
          return Transform.translate(
            offset: Offset(offset, 0),
            child: child,
          );
        },
        child: card,
      );
    }

    return card;
  }

  Widget _buildProgressIndicator(BuildContext context) {
    final theme = Theme.of(context);
    final matched = _matchedPairIds.length;
    final total = _pairs.length;
    final progress = total > 0 ? matched / total : 0.0;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              '$matched of $total matched',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Attempts: $_attempts',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('No items available for matching'),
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
      context.pop();
    }
  }
}

/// Internal class to track wrong attempt details for results display.
class _WrongAttemptDetail {
  const _WrongAttemptDetail({
    required this.selectedTerm,
    required this.selectedDefinition,
    required this.correctDefinition,
  });

  /// The term the user selected.
  final String selectedTerm;

  /// The definition the user incorrectly matched with the term.
  final String selectedDefinition;

  /// The correct definition for the selected term.
  final String correctDefinition;
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/stu_mascot.dart';
import '../../../gamification/presentation/providers/gamification_providers.dart';
import '../../domain/models/quiz_results_data.dart';

/// Screen displaying quiz results for favorites quiz.
///
/// Shows score, accuracy, and XP earned.
/// Records results to gamification system.
class FavoritesQuizResultsScreen extends ConsumerStatefulWidget {
  const FavoritesQuizResultsScreen({
    super.key,
    required this.resultsData,
  });

  final QuizResultsData resultsData;

  @override
  ConsumerState<FavoritesQuizResultsScreen> createState() =>
      _FavoritesQuizResultsScreenState();
}

class _FavoritesQuizResultsScreenState
    extends ConsumerState<FavoritesQuizResultsScreen> {
  bool _resultsRecorded = false;
  int _xpEarned = 0;

  @override
  void initState() {
    super.initState();
    _recordResults();
  }

  Future<void> _recordResults() async {
    if (_resultsRecorded) return;

    try {
      final sessionState = widget.resultsData.sessionState;
      // Use studySetId 0 for favorites quiz (special marker)
      final summary =
          await ref.read(userProgressProvider.notifier).recordQuizResult(
                studySetId: 0,
                correctAnswers: sessionState.correctAnswers,
                totalQuestions: sessionState.totalQuestions,
              );

      if (mounted) {
        setState(() {
          _resultsRecorded = true;
          _xpEarned = summary.pointsEarned;
        });
      }
    } catch (e) {
      // Silently fail for now - results still show
      if (mounted) {
        setState(() => _resultsRecorded = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sessionState = widget.resultsData.sessionState;
    final accuracy = sessionState.totalQuestions > 0
        ? (sessionState.accuracy * 100).round()
        : 0;

    final isPerfect =
        sessionState.correctAnswers == sessionState.totalQuestions;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Complete'),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Mascot
              StuMascot(
                mood: isPerfect
                    ? StuMascotMood.celebrating
                    : accuracy >= 70
                        ? StuMascotMood.happy
                        : StuMascotMood.thinking,
                size: 120,
              ),
              const SizedBox(height: 24),
              // Title
              Text(
                isPerfect
                    ? 'Perfect Score!'
                    : accuracy >= 70
                        ? 'Great Job!'
                        : 'Keep Practicing!',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 32),
              // Stats cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      context,
                      'Score',
                      '${sessionState.correctAnswers}/${sessionState.totalQuestions}',
                      Icons.check_circle,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      context,
                      'Accuracy',
                      '$accuracy%',
                      Icons.percent,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // XP earned
              if (_xpEarned > 0)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber.shade700,
                          size: 32,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '+$_xpEarned XP',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 32),
              // Quiz type info
              Text(
                'Quiz Type: ${_getQuizTypeName(widget.resultsData.quizType.name)}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(
                'Source: Favorites',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 32),
              // Action buttons
              FilledButton.icon(
                onPressed: () => context.go('/favorites'),
                icon: const Icon(Icons.home),
                label: const Text('Back to Favorites'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 56),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              icon,
              size: 32,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getQuizTypeName(String type) {
    switch (type) {
      case 'flashcard':
        return 'Flashcards';
      case 'fillInBlank':
        return 'Fill in the Blank';
      case 'multipleChoice':
        return 'Multiple Choice';
      case 'matching':
        return 'Matching Pairs';
      default:
        return type;
    }
  }
}

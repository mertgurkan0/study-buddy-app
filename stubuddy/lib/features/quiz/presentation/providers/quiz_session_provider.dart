import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../study_sets/domain/models/study_item.dart';
import '../../data/quiz_engine.dart';
import '../../data/strategies/quiz_strategy.dart';
import '../../domain/models/quiz_answer.dart';
import '../../domain/models/quiz_session_state.dart';

/// Provider for the current quiz session.
///
/// Uses autoDispose to clean up when no longer needed.
/// Returns null when no quiz is in progress.
final quizSessionProvider =
    StateNotifierProvider.autoDispose<QuizSessionNotifier, QuizSessionState?>(
  (ref) => QuizSessionNotifier(),
);

/// Manages the state of an active quiz session.
///
/// Provides methods to start, progress through, and complete a quiz.
class QuizSessionNotifier extends StateNotifier<QuizSessionState?> {
  QuizSessionNotifier() : super(null);

  /// The quiz engine for the current session
  QuizEngine? _engine;

  /// Start a new quiz session.
  ///
  /// [items] - The study items to quiz on
  /// [strategy] - The quiz type strategy to use
  /// [questionLimit] - Optional limit on number of questions
  void start({
    required List<StudyItem> items,
    required QuizStrategy strategy,
    int? questionLimit,
  }) {
    _engine = QuizEngine(strategy: strategy, items: items);
    final questions = _engine!.generateQuestions(limit: questionLimit);

    if (questions.isEmpty) {
      // No questions generated - don't start a session
      state = null;
      return;
    }

    state = QuizSessionState(questions: questions);
  }

  /// Submit an answer for the current question.
  ///
  /// [userAnswer] - The user's response
  ///
  /// Creates a QuizAnswer record and adds it to the session state.
  /// Does nothing if no session is active or engine is unavailable.
  void submitAnswer(String userAnswer) {
    if (state == null || _engine == null) return;

    final question = state!.currentQuestion;
    if (question == null) return;

    final isCorrect = _engine!.validateAnswer(question, userAnswer);
    final answer = QuizAnswer(
      questionIndex: state!.currentQuestionIndex,
      userAnswer: userAnswer,
      correctAnswer: question.term,
      isCorrect: isCorrect,
    );

    state = state!.copyWith(
      answers: [...state!.answers, answer],
    );
  }

  /// Move to the next question in the quiz.
  ///
  /// If there are no more questions, marks the quiz as complete.
  void nextQuestion() {
    if (state == null) return;

    final nextIndex = state!.currentQuestionIndex + 1;

    if (nextIndex >= state!.totalQuestions) {
      // Quiz is complete
      state = state!.copyWith(isComplete: true);
    } else {
      state = state!.copyWith(currentQuestionIndex: nextIndex);
    }
  }

  /// Mark the quiz session as complete.
  ///
  /// Call this when the user finishes the quiz or wants to end early.
  void complete() {
    if (state == null) return;
    state = state!.copyWith(isComplete: true);
  }

  /// Reset the quiz session.
  ///
  /// Clears all state and prepares for a new quiz.
  void reset() {
    _engine = null;
    state = null;
  }
}

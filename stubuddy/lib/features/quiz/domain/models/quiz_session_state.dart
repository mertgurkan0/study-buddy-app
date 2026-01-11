import 'package:flutter/foundation.dart';

import 'quiz_answer.dart';
import 'quiz_question.dart';

/// Represents the state of an active quiz session.
///
/// Tracks the questions, current progress, answers given,
/// and whether the quiz is complete.
@immutable
class QuizSessionState {
  const QuizSessionState({
    required this.questions,
    this.currentQuestionIndex = 0,
    this.answers = const [],
    this.isComplete = false,
  });

  /// All questions in this quiz session
  final List<QuizQuestion> questions;

  /// Index of the current question being shown
  final int currentQuestionIndex;

  /// List of answers given so far
  final List<QuizAnswer> answers;

  /// Whether the quiz has been completed
  final bool isComplete;

  /// Total number of questions in the quiz
  int get totalQuestions => questions.length;

  /// Number of correct answers given
  int get correctAnswers => answers.where((a) => a.isCorrect).length;

  /// Accuracy as a percentage (0.0 to 1.0)
  double get accuracy =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;

  /// The current question, or null if quiz is complete or empty
  QuizQuestion? get currentQuestion =>
      currentQuestionIndex < questions.length
          ? questions[currentQuestionIndex]
          : null;

  /// Whether there are more questions remaining
  bool get hasMoreQuestions => currentQuestionIndex < questions.length - 1;

  /// Create a copy with updated fields
  QuizSessionState copyWith({
    List<QuizQuestion>? questions,
    int? currentQuestionIndex,
    List<QuizAnswer>? answers,
    bool? isComplete,
  }) {
    return QuizSessionState(
      questions: questions ?? this.questions,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answers: answers ?? this.answers,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizSessionState &&
        listEquals(other.questions, questions) &&
        other.currentQuestionIndex == currentQuestionIndex &&
        listEquals(other.answers, answers) &&
        other.isComplete == isComplete;
  }

  @override
  int get hashCode {
    return Object.hash(
      Object.hashAll(questions),
      currentQuestionIndex,
      Object.hashAll(answers),
      isComplete,
    );
  }

  @override
  String toString() {
    return 'QuizSessionState(questions: ${questions.length}, '
        'currentQuestionIndex: $currentQuestionIndex, '
        'answers: ${answers.length}, isComplete: $isComplete)';
  }
}

import 'package:flutter/foundation.dart';

/// Represents a user's answer to a quiz question.
///
/// Tracks what the user answered, what the correct answer was,
/// and whether the answer was correct.
@immutable
class QuizAnswer {
  const QuizAnswer({
    required this.questionIndex,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  /// The index of the question in the quiz session
  final int questionIndex;

  /// What the user answered
  final String userAnswer;

  /// The correct answer
  final String correctAnswer;

  /// Whether the user's answer was correct
  final bool isCorrect;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizAnswer &&
        other.questionIndex == questionIndex &&
        other.userAnswer == userAnswer &&
        other.correctAnswer == correctAnswer &&
        other.isCorrect == isCorrect;
  }

  @override
  int get hashCode {
    return Object.hash(questionIndex, userAnswer, correctAnswer, isCorrect);
  }

  @override
  String toString() {
    return 'QuizAnswer(questionIndex: $questionIndex, userAnswer: $userAnswer, '
        'correctAnswer: $correctAnswer, isCorrect: $isCorrect)';
  }
}

import 'package:flutter/foundation.dart';

import 'quiz_session_state.dart';
import 'quiz_type.dart';

/// Data transfer object for passing quiz results to the results screen.
///
/// Contains the session state snapshot and quiz type information
/// needed to display comprehensive results.
@immutable
class QuizResultsData {
  const QuizResultsData({
    required this.sessionState,
    required this.quizType,
  });

  /// Snapshot of the quiz session state at completion.
  final QuizSessionState sessionState;

  /// The type of quiz that was completed.
  final QuizType quizType;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizResultsData &&
        other.sessionState == sessionState &&
        other.quizType == quizType;
  }

  @override
  int get hashCode => Object.hash(sessionState, quizType);

  @override
  String toString() {
    return 'QuizResultsData(sessionState: $sessionState, quizType: $quizType)';
  }
}

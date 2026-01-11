import 'package:flutter/material.dart';

/// Types of quiz supported by the quiz engine.
///
/// Each quiz type has a different way of presenting questions
/// and validating answers.
enum QuizType {
  /// Flashcard mode - show term, reveal definition
  flashcard,

  /// Fill in the blank - show definition, type the term
  fillInBlank,

  /// Multiple choice - show definition, pick correct term from options
  multipleChoice,

  /// Matching pairs - match terms to definitions
  matching,
}

/// Extension to provide display properties for quiz types.
extension QuizTypeExtension on QuizType {
  /// Human-readable name for the quiz type.
  String get displayName {
    switch (this) {
      case QuizType.flashcard:
        return 'Flashcards';
      case QuizType.fillInBlank:
        return 'Fill in the Blank';
      case QuizType.multipleChoice:
        return 'Multiple Choice';
      case QuizType.matching:
        return 'Matching Pairs';
    }
  }

  /// Brief description of how the quiz type works.
  String get description {
    switch (this) {
      case QuizType.flashcard:
        return 'Flip cards to review';
      case QuizType.fillInBlank:
        return 'Type the answer';
      case QuizType.multipleChoice:
        return 'Choose the correct answer';
      case QuizType.matching:
        return 'Match terms to definitions';
    }
  }

  /// Icon representing the quiz type.
  IconData get icon {
    switch (this) {
      case QuizType.flashcard:
        return Icons.flip;
      case QuizType.fillInBlank:
        return Icons.edit;
      case QuizType.multipleChoice:
        return Icons.radio_button_checked;
      case QuizType.matching:
        return Icons.compare_arrows;
    }
  }
}

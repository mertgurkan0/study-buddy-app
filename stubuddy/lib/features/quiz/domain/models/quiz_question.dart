import 'package:flutter/foundation.dart';

import 'quiz_type.dart';

/// Represents a single question in a quiz session.
///
/// Contains the study item data and question configuration
/// for a specific quiz type.
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.studyItemId,
    required this.term,
    required this.definition,
    required this.questionType,
    this.options,
  });

  /// The ID of the source study item
  final int studyItemId;

  /// The term being quizzed
  final String term;

  /// The definition of the term
  final String definition;

  /// The type of quiz this question is for
  final QuizType questionType;

  /// Answer options for multiple choice questions
  /// Null for other quiz types
  final List<String>? options;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizQuestion &&
        other.studyItemId == studyItemId &&
        other.term == term &&
        other.definition == definition &&
        other.questionType == questionType &&
        listEquals(other.options, options);
  }

  @override
  int get hashCode {
    return Object.hash(
      studyItemId,
      term,
      definition,
      questionType,
      options != null ? Object.hashAll(options!) : null,
    );
  }

  @override
  String toString() {
    return 'QuizQuestion(studyItemId: $studyItemId, term: $term, '
        'definition: $definition, questionType: $questionType, '
        'options: $options)';
  }
}

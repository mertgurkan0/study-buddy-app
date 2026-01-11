import 'package:flutter/foundation.dart';

/// Domain model representing a study item (term/definition pair).
///
/// A study item belongs to a study set and contains a term and its definition
/// that users can study and be quizzed on.
@immutable
class StudyItem {
  const StudyItem({
    required this.id,
    required this.studySetId,
    required this.term,
    required this.definition,
    this.isFavorite = false,
    this.correctCount = 0,
    this.incorrectCount = 0,
  });

  /// Unique identifier for the study item.
  final int id;

  /// ID of the study set this item belongs to.
  final int studySetId;

  /// The term to be learned.
  final String term;

  /// The definition/meaning of the term.
  final String definition;

  /// Whether this item is marked as a favorite.
  final bool isFavorite;

  /// Number of times answered correctly in quizzes.
  final int correctCount;

  /// Number of times answered incorrectly in quizzes.
  final int incorrectCount;

  /// Total number of times this item has been answered.
  int get totalAttempts => correctCount + incorrectCount;

  /// Accuracy percentage for this item (0-100).
  double get accuracy {
    if (totalAttempts == 0) return 0;
    return (correctCount / totalAttempts) * 100;
  }

  /// Creates a copy with the given fields replaced.
  StudyItem copyWith({
    int? id,
    int? studySetId,
    String? term,
    String? definition,
    bool? isFavorite,
    int? correctCount,
    int? incorrectCount,
  }) {
    return StudyItem(
      id: id ?? this.id,
      studySetId: studySetId ?? this.studySetId,
      term: term ?? this.term,
      definition: definition ?? this.definition,
      isFavorite: isFavorite ?? this.isFavorite,
      correctCount: correctCount ?? this.correctCount,
      incorrectCount: incorrectCount ?? this.incorrectCount,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudyItem &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          studySetId == other.studySetId &&
          term == other.term &&
          definition == other.definition &&
          isFavorite == other.isFavorite &&
          correctCount == other.correctCount &&
          incorrectCount == other.incorrectCount;

  @override
  int get hashCode =>
      id.hashCode ^
      studySetId.hashCode ^
      term.hashCode ^
      definition.hashCode ^
      isFavorite.hashCode ^
      correctCount.hashCode ^
      incorrectCount.hashCode;

  @override
  String toString() =>
      'StudyItem(id: $id, term: $term, definition: $definition)';
}

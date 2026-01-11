/// Domain model for a quiz session record.
///
/// Represents a completed quiz session with performance metrics.
/// Maps to the SessionHistory database table.
class SessionRecord {
  const SessionRecord({
    required this.id,
    required this.studySetId,
    required this.completedAt,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  /// Database primary key.
  final int id;

  /// ID of the study set used in this session.
  final int studySetId;

  /// Timestamp when the session was completed.
  final DateTime completedAt;

  /// Number of correct answers in this session.
  final int correctAnswers;

  /// Total number of questions in this session.
  final int totalQuestions;

  /// Calculates the accuracy percentage (0.0 to 1.0).
  double get accuracy =>
      totalQuestions > 0 ? correctAnswers / totalQuestions : 0.0;

  /// Calculates the accuracy as a percentage (0 to 100).
  int get accuracyPercent => (accuracy * 100).round();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SessionRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          studySetId == other.studySetId &&
          completedAt == other.completedAt &&
          correctAnswers == other.correctAnswers &&
          totalQuestions == other.totalQuestions;

  @override
  int get hashCode =>
      id.hashCode ^
      studySetId.hashCode ^
      completedAt.hashCode ^
      correctAnswers.hashCode ^
      totalQuestions.hashCode;

  @override
  String toString() =>
      'SessionRecord(id: $id, studySetId: $studySetId, completedAt: $completedAt, correctAnswers: $correctAnswers, totalQuestions: $totalQuestions)';
}

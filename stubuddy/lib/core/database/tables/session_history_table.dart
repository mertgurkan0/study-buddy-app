import 'package:drift/drift.dart';

import 'study_sets_table.dart';

/// Table definition for quiz session history.
/// Records each completed quiz session for statistics and review.
@TableIndex(name: 'idx_session_history_study_set_id', columns: {#studySetId})
class SessionHistory extends Table {
  /// Primary key - auto-incrementing integer
  IntColumn get id => integer().autoIncrement()();

  /// Foreign key reference to the study set used in this session.
  /// Cascade delete: sessions are deleted when their study set is deleted.
  IntColumn get studySetId => integer().references(
        StudySets,
        #id,
        onDelete: KeyAction.cascade,
      )();

  /// Timestamp when the quiz session was completed
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();

  /// Number of correct answers in this session
  IntColumn get correctAnswers => integer()();

  /// Total number of questions in this session
  IntColumn get totalQuestions => integer()();
}

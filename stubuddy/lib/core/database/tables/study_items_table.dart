import 'package:drift/drift.dart';

import 'study_sets_table.dart';

/// Table definition for study items (term/definition pairs).
/// Each item belongs to a study set and tracks learning progress.
@TableIndex(name: 'idx_study_items_study_set_id', columns: {#studySetId})
class StudyItems extends Table {
  /// Primary key - auto-incrementing integer
  IntColumn get id => integer().autoIncrement()();

  /// Foreign key reference to the parent study set.
  /// Cascade delete: items are deleted when their study set is deleted.
  IntColumn get studySetId => integer().references(
        StudySets,
        #id,
        onDelete: KeyAction.cascade,
      )();

  /// The term to learn (1-200 characters)
  TextColumn get term => text().withLength(min: 1, max: 200)();

  /// The definition/answer for the term (1-500 characters)
  TextColumn get definition => text().withLength(min: 1, max: 500)();

  /// Whether this item is marked as a favorite for focused study
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  /// Count of correct answers during quizzes
  IntColumn get correctCount => integer().withDefault(const Constant(0))();

  /// Count of incorrect answers during quizzes
  IntColumn get incorrectCount => integer().withDefault(const Constant(0))();
}

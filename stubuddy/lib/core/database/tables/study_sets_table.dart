import 'package:drift/drift.dart';

/// Table definition for study sets.
/// Each study set contains a collection of study items (term/definition pairs).
class StudySets extends Table {
  /// Primary key - auto-incrementing integer
  IntColumn get id => integer().autoIncrement()();

  /// Title of the study set (1-100 characters)
  TextColumn get title => text().withLength(min: 1, max: 100)();

  /// Timestamp when the study set was created
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Timestamp when the study set was last updated
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

import 'package:drift/drift.dart';

/// Table definition for user progress tracking.
/// Stores gamification data: points, streaks, and last study date.
/// This table should only have one row per user (single-user app).
class UserProgress extends Table {
  /// Primary key - auto-incrementing integer
  IntColumn get id => integer().autoIncrement()();

  /// Total accumulated points (XP) from quiz performance
  IntColumn get totalPoints => integer().withDefault(const Constant(0))();

  /// Current consecutive days streak
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();

  /// Date of the last completed study session (nullable if never studied)
  DateTimeColumn get lastStudyDate => dateTime().nullable()();
}

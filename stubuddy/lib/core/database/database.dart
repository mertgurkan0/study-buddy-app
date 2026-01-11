import 'package:drift/drift.dart';

import 'connection/connection.dart' as connection;
import 'tables/study_sets_table.dart';
import 'tables/study_items_table.dart';
import 'tables/user_progress_table.dart';
import 'tables/session_history_table.dart';

part 'database.g.dart';

/// Main application database using Drift (SQLite ORM).
///
/// Contains all tables for the StuBuddy app:
/// - [StudySets] - Collections of study items
/// - [StudyItems] - Term/definition pairs within study sets
/// - [UserProgress] - Points, streaks, and gamification data
/// - [SessionHistory] - Quiz session records for statistics
///
/// Supports both native platforms (iOS, Android, Windows) and web
/// via platform-specific database connections.
@DriftDatabase(tables: [StudySets, StudyItems, UserProgress, SessionHistory])
class AppDatabase extends _$AppDatabase {
  /// Creates the database with a platform-appropriate connection.
  AppDatabase() : super(_openConnection());

  /// Creates the database with a custom query executor (for testing).
  AppDatabase.forTesting(super.e);

  /// Schema version - increment when making breaking changes to tables.
  @override
  int get schemaVersion => 1;

  /// Handles schema migrations when upgrading from older versions.
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Add migration logic here when schema changes
      },
    );
  }
}

/// Opens a connection to the database using platform-specific implementation.
///
/// On native platforms: Uses SQLite file in app documents directory.
/// On web: Uses IndexedDB via Drift's WebDatabase.
LazyDatabase _openConnection() {
  return LazyDatabase(() => connection.createDatabaseConnection());
}

# Story 1.2: Set Up Drift Database Schema

Status: done

## Story

As a **developer**,
I want **the Drift database configured with core tables**,
so that **data can be persisted locally**.

## Acceptance Criteria

1. **Given** the Flutter project from Story 1.1
   **When** Drift is configured with database.dart and tables
   **Then** study_sets table exists with columns: id, title, created_at, updated_at

2. **And** study_items table exists with columns: id, study_set_id, term, definition, is_favorite, correct_count, incorrect_count

3. **And** user_progress table exists with columns: id, total_points, current_streak, last_study_date

4. **And** session_history table exists with columns: id, study_set_id, completed_at, correct_answers, total_questions

5. **And** `dart run build_runner build` generates database.g.dart successfully

6. **And** database can be opened and basic CRUD operations work

## Tasks / Subtasks

- [x] Task 1: Create Drift table definitions (AC: 1, 2, 3, 4)
  - [x] 1.1: Create `lib/core/database/tables/study_sets_table.dart`
  - [x] 1.2: Create `lib/core/database/tables/study_items_table.dart`
  - [x] 1.3: Create `lib/core/database/tables/user_progress_table.dart`
  - [x] 1.4: Create `lib/core/database/tables/session_history_table.dart`

- [x] Task 2: Create main database class (AC: 5)
  - [x] 2.1: Create `lib/core/database/database.dart` with @DriftDatabase annotation
  - [x] 2.2: Include all tables in database
  - [x] 2.3: Run `dart run build_runner build` to generate database.g.dart (22 outputs)
  - [x] 2.4: Verify no build errors

- [x] Task 3: Create database provider (AC: 6)
  - [x] 3.1: Create `databaseProvider` in `lib/app/providers.dart`
  - [x] 3.2: Configure database path using path_provider
  - [x] 3.3: Ensure database is singleton instance with onDispose cleanup

- [x] Task 4: Write database tests
  - [x] 4.1: Create `test/core/database/database_test.dart`
  - [x] 4.2: Test database opens successfully
  - [x] 4.3: Test basic insert/query for each table (11 tests)
  - [x] 4.4: Run `flutter test` and verify all tests pass (15 total tests)

- [x] Task 5: Verify integration
  - [x] 5.1: Run `flutter analyze` - no issues
  - [x] 5.2: Run `flutter test` - 15 tests pass
  - [x] 5.3: Verify app still runs after database integration

## Dev Notes

### Architecture Requirements

**Database Location:**
```
lib/core/database/
├── database.dart         # Main database class with @DriftDatabase
├── database.g.dart       # Generated code (do not edit)
└── tables/
    ├── study_sets_table.dart
    ├── study_items_table.dart
    ├── user_progress_table.dart
    └── session_history_table.dart
```

**Drift Table Definition Pattern:**
```dart
// Example table definition - follow this pattern for all tables
import 'package:drift/drift.dart';

class StudySets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 100)();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
```

**Database Class Pattern:**
```dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'database.g.dart';

@DriftDatabase(tables: [StudySets, StudyItems, UserProgress, SessionHistory])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'stubuddy.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
```

### Table Schema Details

**study_sets table:**
| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| title | TEXT | NOT NULL, length 1-100 |
| created_at | DATETIME | DEFAULT CURRENT_TIMESTAMP |
| updated_at | DATETIME | DEFAULT CURRENT_TIMESTAMP |

**study_items table:**
| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| study_set_id | INTEGER | FOREIGN KEY → study_sets.id |
| term | TEXT | NOT NULL, length 1-200 |
| definition | TEXT | NOT NULL, length 1-500 |
| is_favorite | BOOLEAN | DEFAULT FALSE |
| correct_count | INTEGER | DEFAULT 0 |
| incorrect_count | INTEGER | DEFAULT 0 |

**user_progress table:**
| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| total_points | INTEGER | DEFAULT 0 |
| current_streak | INTEGER | DEFAULT 0 |
| last_study_date | DATETIME | NULLABLE |

**session_history table:**
| Column | Type | Constraints |
|--------|------|-------------|
| id | INTEGER | PRIMARY KEY AUTOINCREMENT |
| study_set_id | INTEGER | FOREIGN KEY → study_sets.id |
| completed_at | DATETIME | DEFAULT CURRENT_TIMESTAMP |
| correct_answers | INTEGER | NOT NULL |
| total_questions | INTEGER | NOT NULL |

### Naming Conventions (CRITICAL)

**Tables:** snake_case, plural (e.g., `study_sets`, `study_items`)
**Columns:** snake_case (e.g., `study_set_id`, `created_at`)
**Foreign Keys:** referenced_table_singular_id (e.g., `study_set_id`)
**Dart Classes:** PascalCase (e.g., `StudySets`, `StudyItems`)

### Build Commands

```bash
# Generate database code (run from stubuddy/ directory)
dart run build_runner build

# If conflicts exist, delete and rebuild
dart run build_runner build --delete-conflicting-outputs

# Watch mode for development
dart run build_runner watch
```

### Provider Pattern

```dart
// In lib/app/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/database/database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase();
  ref.onDispose(() => database.close());
  return database;
});
```

### Testing Pattern

```dart
// Use in-memory database for tests
import 'package:drift/native.dart';

AppDatabase createTestDatabase() {
  return AppDatabase.forTesting(NativeDatabase.memory());
}

// Add constructor to database.dart:
AppDatabase.forTesting(QueryExecutor e) : super(e);
```

### Previous Story Intelligence

**From Story 1.1:**
- Dependencies already installed: drift ^2.22.0, drift_dev ^2.22.0, build_runner ^2.4.0
- `lib/core/database/` directory exists with .gitkeep placeholder
- `lib/app/providers.dart` exists with placeholder provider
- Windows development environment - use `cmd.exe` or PowerShell for commands
- Tests run with `flutter test`
- Analysis with `flutter analyze`

**Code Review Learnings:**
- Ensure all files documented in File List
- Run `flutter analyze` to catch any issues before marking complete
- Tests should cover actual functionality, not just placeholders

### Technical Constraints

- **Drift Version:** 2.22.0 (specified in pubspec.yaml)
- **SQLite:** Uses native SQLite via sqlite3_flutter_libs
- **Path Provider:** 2.1.0 for app documents directory
- **Platform:** iOS, Windows, Web (all support SQLite)

### References

- [Source: _bmad-output/architecture.md#Data Architecture]
- [Source: _bmad-output/architecture.md#Database Conventions (Drift)]
- [Source: _bmad-output/architecture.md#Complete Project Directory Structure]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 1.2]
- [Source: _bmad-output/implementation-artifacts/1-1-initialize-flutter-project.md#Dev Agent Record]

## Dev Agent Record

### Agent Model Used

Claude Opus 4.5 (claude-opus-4-5-20251101)

### Debug Log References

- `dart run build_runner build --delete-conflicting-outputs` completed in 15s, generated 22 outputs
- All 4 table definitions follow Drift conventions with proper column types
- Foreign key references properly configured with `.references()` syntax
- In-memory database testing pattern used for fast, isolated tests

### Completion Notes List

- Created 4 Drift table definitions following architecture naming conventions
- Implemented AppDatabase class with schema version 1 and migration strategy
- Added `.forTesting()` constructor for in-memory test database
- Created databaseProvider with proper onDispose cleanup
- Wrote comprehensive test suite with 11 database-specific tests
- All tables support CRUD operations with proper type safety
- Build runner generates all companion classes and data classes automatically

### File List

**Files Created:**
- stubuddy/lib/core/database/database.dart
- stubuddy/lib/core/database/database.g.dart (generated - 586 lines)
- stubuddy/lib/core/database/connection/connection.dart (conditional import)
- stubuddy/lib/core/database/connection/native.dart (native platform connection)
- stubuddy/lib/core/database/connection/web.dart (web platform connection with WASM)
- stubuddy/lib/core/database/tables/study_sets_table.dart
- stubuddy/lib/core/database/tables/study_items_table.dart (with @TableIndex and cascade delete)
- stubuddy/lib/core/database/tables/user_progress_table.dart
- stubuddy/lib/core/database/tables/session_history_table.dart (with @TableIndex and cascade delete)
- stubuddy/test/core/database/database_test.dart
- stubuddy/test/app/providers_test.dart (provider pattern test)

**Files Modified:**
- stubuddy/lib/app/providers.dart (added databaseProvider)

**Files Removed:**
- stubuddy/lib/core/database/.gitkeep (placeholder replaced with actual code)
- stubuddy/test/core/.gitkeep (replaced with actual test directory)

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2025-12-28 | Story created with comprehensive context from architecture and epics | create-story workflow |
| 2025-12-28 | Implemented all 4 Drift tables with proper schema | dev-story workflow |
| 2025-12-28 | Created database class with migration support and testing constructor | dev-story workflow |
| 2025-12-28 | Added databaseProvider to providers.dart | dev-story workflow |
| 2025-12-28 | Created comprehensive test suite (11 database tests), all 15 tests pass | dev-story workflow |
| 2025-12-28 | flutter analyze: no issues, status → review | Claude Opus 4.5 |
| 2025-12-28 | Code review: fixed 5 issues (web support, provider test, cascade delete, indexes), 17 tests pass, status → done | Claude Opus 4.5 |

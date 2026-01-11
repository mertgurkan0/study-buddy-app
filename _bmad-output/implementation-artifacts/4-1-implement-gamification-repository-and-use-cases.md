# Story 4.1: Implement Gamification Repository and Use Cases

Status: done

## Story

As a **developer**,
I want **a domain-driven gamification layer**,
So that **points, streaks, and stats are managed consistently**.

## Acceptance Criteria

1. **Given** the architecture specifies Domain-Driven gamification
   **When** GamificationRepository is implemented
   **Then** GamificationRepository provides: getProgress, updatePoints, updateStreak, recordSession

2. **And** RecordQuizResult use case updates points and streak on quiz completion

3. **And** UpdateStreak use case calculates streak based on last_study_date

4. **And** CalculateStats use case computes accuracy from session history

5. **And** providers expose: pointsProvider, streakProvider, statsProvider

## Tasks / Subtasks

- [ ] Task 1: Create Gamification Domain Models (AC: 1)
  - [ ] 1.1: Create `lib/features/gamification/domain/models/user_progress.dart`
  - [ ] 1.2: Create `lib/features/gamification/domain/models/session_record.dart`
  - [ ] 1.3: Create `lib/features/gamification/domain/models/user_stats.dart`
  - [ ] 1.4: Create barrel export `lib/features/gamification/domain/models/models.dart`

- [ ] Task 2: Create GamificationRepository (AC: 1)
  - [ ] 2.1: Create `lib/features/gamification/data/repositories/gamification_repository.dart`
  - [ ] 2.2: Implement `getProgress()` - returns UserProgress or initializes default
  - [ ] 2.3: Implement `updatePoints(int points)` - adds points to total
  - [ ] 2.4: Implement `updateStreak()` - calculates and updates streak
  - [ ] 2.5: Implement `recordSession(int studySetId, int correct, int total)` - saves to session_history
  - [ ] 2.6: Implement `getSessionHistory({int? limit})` - returns recent sessions
  - [ ] 2.7: Implement `getStats()` - computes accuracy from all sessions
  - [ ] 2.8: Use Result<T> pattern for error handling

- [ ] Task 3: Create Gamification Use Cases (AC: 2, 3, 4)
  - [ ] 3.1: Create `lib/features/gamification/domain/use_cases/record_quiz_result.dart`
  - [ ] 3.2: RecordQuizResult: calculate points, update streak, save session
  - [ ] 3.3: Create `lib/features/gamification/domain/use_cases/update_streak.dart`
  - [ ] 3.4: UpdateStreak: check last_study_date, increment or reset streak
  - [ ] 3.5: Create `lib/features/gamification/domain/use_cases/calculate_stats.dart`
  - [ ] 3.6: CalculateStats: aggregate all session_history for accuracy

- [ ] Task 4: Create Riverpod Providers (AC: 5)
  - [ ] 4.1: Create `lib/features/gamification/presentation/providers/gamification_providers.dart`
  - [ ] 4.2: Create `gamificationRepositoryProvider` - depends on database
  - [ ] 4.3: Create `userProgressProvider` - AsyncNotifier for progress state
  - [ ] 4.4: Create `pointsProvider` - derived provider from userProgress
  - [ ] 4.5: Create `streakProvider` - derived provider from userProgress
  - [ ] 4.6: Create `statsProvider` - AsyncValue for computed stats
  - [ ] 4.7: Create `sessionHistoryProvider` - AsyncValue for recent sessions

- [ ] Task 5: Create Feature Barrel Exports
  - [ ] 5.1: Create `lib/features/gamification/gamification.dart` barrel export
  - [ ] 5.2: Export models, repository, use cases, and providers

- [ ] Task 6: Write Comprehensive Tests
  - [ ] 6.1: Test GamificationRepository CRUD operations
  - [ ] 6.2: Test RecordQuizResult use case logic
  - [ ] 6.3: Test UpdateStreak use case (consecutive days, missed day, same day)
  - [ ] 6.4: Test CalculateStats use case accuracy computation
  - [ ] 6.5: Test providers initialization and state updates
  - [ ] 6.6: Run `flutter test` - all tests pass

## Dev Notes

### Database Tables Already Exist

The database tables are already defined in Epic 1:

**UserProgress table** at `lib/core/database/tables/user_progress_table.dart`:
```dart
class UserProgress extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get totalPoints => integer().withDefault(const Constant(0))();
  IntColumn get currentStreak => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastStudyDate => dateTime().nullable()();
}
```

**SessionHistory table** at `lib/core/database/tables/session_history_table.dart`:
```dart
class SessionHistory extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get studySetId => integer().references(StudySets, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get completedAt => dateTime().withDefault(currentDateAndTime)();
  IntColumn get correctAnswers => integer()();
  IntColumn get totalQuestions => integer()();
}
```

### Repository Pattern Reference

Follow the existing pattern from `lib/features/study_sets/data/repositories/study_set_repository.dart`:
- Constructor takes `AppDatabase` instance
- All methods return `Result<T>` for explicit error handling
- Use Drift query API for database operations
- Map database rows to domain models

### Result Pattern

Use existing `lib/core/utils/result.dart`:
```dart
sealed class Result<T> {
  const Result();
  const factory Result.success(T data) = Success<T>;
  const factory Result.failure(String message) = Failure<T>;
}
```

### Domain Model Patterns

**UserProgress model** (domain layer):
```dart
class UserProgress {
  final int id;
  final int totalPoints;
  final int currentStreak;
  final DateTime? lastStudyDate;

  const UserProgress({
    required this.id,
    required this.totalPoints,
    required this.currentStreak,
    this.lastStudyDate,
  });
}
```

**SessionRecord model** (for session history):
```dart
class SessionRecord {
  final int id;
  final int studySetId;
  final DateTime completedAt;
  final int correctAnswers;
  final int totalQuestions;

  double get accuracy => totalQuestions > 0
      ? correctAnswers / totalQuestions
      : 0.0;
}
```

**UserStats model** (computed statistics):
```dart
class UserStats {
  final int totalSessions;
  final int totalQuestionsAnswered;
  final int totalCorrectAnswers;
  final double overallAccuracy;

  const UserStats({
    required this.totalSessions,
    required this.totalQuestionsAnswered,
    required this.totalCorrectAnswers,
    required this.overallAccuracy,
  });
}
```

### Streak Calculation Logic

```dart
void updateStreak() {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  if (lastStudyDate == null) {
    // First time studying
    currentStreak = 1;
  } else {
    final lastDate = DateTime(
      lastStudyDate!.year,
      lastStudyDate!.month,
      lastStudyDate!.day
    );
    final difference = today.difference(lastDate).inDays;

    if (difference == 0) {
      // Already studied today, no change
    } else if (difference == 1) {
      // Studied yesterday, increment streak
      currentStreak += 1;
    } else {
      // Missed days, reset streak
      currentStreak = 1;
    }
  }

  lastStudyDate = now;
}
```

### Points Calculation

- 10 XP per correct answer
- +5 bonus XP for perfect quiz (100% accuracy)

```dart
int calculatePoints(int correct, int total) {
  int points = correct * 10;
  if (correct == total && total > 0) {
    points += 5; // Perfect score bonus
  }
  return points;
}
```

### Provider Pattern Reference

Follow existing pattern from `lib/features/study_sets/presentation/providers/study_set_providers.dart`:

```dart
// Repository provider
final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  final database = ref.watch(databaseProvider);
  return GamificationRepository(database);
});

// Async notifier for progress
@riverpod
class UserProgressNotifier extends _$UserProgressNotifier {
  @override
  Future<UserProgress> build() async {
    final repo = ref.watch(gamificationRepositoryProvider);
    final result = await repo.getProgress();
    return result.when(
      success: (data) => data,
      failure: (msg) => throw Exception(msg),
    );
  }

  Future<void> addPoints(int points) async { ... }
  Future<void> updateStreak() async { ... }
}

// Derived providers for convenience
final pointsProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(userProgressNotifierProvider).whenData((p) => p.totalPoints);
});
```

### File Structure

```
lib/features/gamification/
├── data/
│   └── repositories/
│       └── gamification_repository.dart
├── domain/
│   ├── models/
│   │   ├── user_progress.dart
│   │   ├── session_record.dart
│   │   ├── user_stats.dart
│   │   └── models.dart (barrel)
│   └── use_cases/
│       ├── record_quiz_result.dart
│       ├── update_streak.dart
│       └── calculate_stats.dart
├── presentation/
│   └── providers/
│       └── gamification_providers.dart
└── gamification.dart (feature barrel)
```

### Testing Patterns

Follow existing test patterns in `test/features/study_sets/`:

```dart
void main() {
  group('GamificationRepository', () {
    late AppDatabase database;
    late GamificationRepository repository;

    setUp(() {
      database = AppDatabase.forTesting(NativeDatabase.memory());
      repository = GamificationRepository(database);
    });

    tearDown(() async {
      await database.close();
    });

    test('getProgress returns default values for new user', () async {
      final result = await repository.getProgress();
      expect(result.isSuccess, isTrue);
      result.when(
        success: (progress) {
          expect(progress.totalPoints, equals(0));
          expect(progress.currentStreak, equals(0));
        },
        failure: (_) => fail('Should not fail'),
      );
    });
  });
}
```

### Integration with Quiz System

After Story 4-1, Story 4-2 will integrate with quiz completion:
- Quiz results screen will call `RecordQuizResult` use case
- Points and streak will update automatically
- Session will be saved to history

### References

- [Source: lib/core/database/database.dart - Database schema]
- [Source: lib/core/database/tables/user_progress_table.dart - Progress table]
- [Source: lib/core/database/tables/session_history_table.dart - History table]
- [Source: lib/features/study_sets/data/repositories/study_set_repository.dart - Repository pattern]
- [Source: lib/core/utils/result.dart - Result pattern]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.1]

## Dev Agent Record / File List

### Files to Create
- `lib/features/gamification/domain/models/user_progress.dart`
- `lib/features/gamification/domain/models/session_record.dart`
- `lib/features/gamification/domain/models/user_stats.dart`
- `lib/features/gamification/domain/models/models.dart`
- `lib/features/gamification/data/repositories/gamification_repository.dart`
- `lib/features/gamification/domain/use_cases/record_quiz_result.dart`
- `lib/features/gamification/domain/use_cases/update_streak.dart`
- `lib/features/gamification/domain/use_cases/calculate_stats.dart`
- `lib/features/gamification/presentation/providers/gamification_providers.dart`
- `lib/features/gamification/gamification.dart`
- `test/features/gamification/data/repositories/gamification_repository_test.dart`
- `test/features/gamification/domain/use_cases/record_quiz_result_test.dart`
- `test/features/gamification/domain/use_cases/update_streak_test.dart`
- `test/features/gamification/domain/use_cases/calculate_stats_test.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

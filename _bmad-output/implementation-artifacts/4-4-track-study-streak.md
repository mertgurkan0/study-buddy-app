# Story 4.4: Track Study Streak

Status: done

## Story

As a **user**,
I want **the app to track my consecutive study days**,
So that **I'm motivated to study daily** (FR20).

## Acceptance Criteria

1. **Given** I complete at least one quiz
   **When** the session ends
   **Then** today's date is recorded as last_study_date

2. **And** if I studied yesterday, streak increments by 1

3. **And** if I missed a day, streak resets to 1

4. **And** streak calculation uses device local date

5. **And** streak persists after app restart

## Implementation Notes

**This story is already complete!** All acceptance criteria were implemented in Story 4-1 as part of the gamification foundation.

### Already Implemented

**GamificationRepository.updateStreak()** at `lib/features/gamification/data/repositories/gamification_repository.dart`:

```dart
Future<Result<UserProgress>> updateStreak() async {
  // ...
  if (lastStudyDate == null) {
    // First time studying
    newStreak = 1;
  } else {
    final difference = today.difference(lastDate).inDays;
    if (difference == 0) {
      // Already studied today, no change to streak
      newStreak = currentProgress.currentStreak;
    } else if (difference == 1) {
      // Studied yesterday, increment streak
      newStreak = currentProgress.currentStreak + 1;
    } else {
      // Missed days, reset streak
      newStreak = 1;
    }
  }
  // Updates lastStudyDate to now
}
```

**RecordQuizResult use case** at `lib/features/gamification/domain/use_cases/record_quiz_result.dart`:
- Calls `_repository.updateStreak()` every time a quiz is completed
- This ensures streak is updated on every quiz completion

**Tests** at `test/features/gamification/data/repositories/gamification_repository_test.dart`:
- `sets streak to 1 for first study session`
- `keeps streak same for same day`
- `persists last study date`

### Persistence

The streak is stored in the `user_progress` table:
- `current_streak` INTEGER
- `last_study_date` DATETIME

This data persists in the SQLite database via Drift and survives app restarts.

## References

- [Source: lib/features/gamification/data/repositories/gamification_repository.dart - updateStreak()]
- [Source: lib/features/gamification/domain/use_cases/record_quiz_result.dart - Use case integration]
- [Source: test/features/gamification/data/repositories/gamification_repository_test.dart - Tests]
- [Source: _bmad-output/implementation-artifacts/4-1-implement-gamification-repository-and-use-cases.md - Foundation story]

## Dev Agent Record

### Files Modified
None - already complete from Story 4-1

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created - already implemented in 4-1 | create-story workflow |

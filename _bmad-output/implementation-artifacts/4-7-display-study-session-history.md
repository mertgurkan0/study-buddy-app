# Story 4.7: Display Study Session History

Status: done

## Story

As a **user**,
I want **to view my study session history**,
So that **I can see my recent activity** (FR23).

## Acceptance Criteria

1. **Given** I have completed quiz sessions
   **When** I view the profile screen or history section
   **Then** I see a list of recent sessions

2. **And** each session shows: date, study set name, score (e.g., "8/10")

3. **And** sessions are sorted by most recent first

4. **And** I can see at least the last 20 sessions

5. **And** tapping a session shows which items were missed (deferred - requires additional data)

## Tasks / Subtasks

- [ ] Task 1: Add Session History to ProfileScreen (AC: 1, 2, 3, 4)
  - [ ] 1.1: Modify `lib/features/gamification/presentation/screens/profile_screen.dart`
  - [ ] 1.2: Watch `recentSessionsProvider(20)` for session history
  - [ ] 1.3: Create session history section widget
  - [ ] 1.4: Display date, score for each session
  - [ ] 1.5: Format date nicely (e.g., "Today", "Yesterday", "Jan 4")
  - [ ] 1.6: Note: Study set name requires joining with study_sets table (future enhancement)

- [ ] Task 2: Write Tests
  - [ ] 2.1: Test session history display
  - [ ] 2.2: Test date formatting
  - [ ] 2.3: Run `flutter test` - all tests pass

## Dev Notes

### Providers Already Implemented

From Story 4-1:

```dart
/// Provider for limited session history (for dashboard display).
final recentSessionsProvider =
    FutureProvider.family<List<SessionRecord>, int>((ref, limit) async {
  final repository = ref.watch(gamificationRepositoryProvider);
  final result = await repository.getSessionHistory(limit: limit);
  return result.when(
    success: (data) => data,
    failure: (error) => throw Exception(error),
  );
});
```

### SessionRecord Model

From `lib/features/gamification/domain/models/session_record.dart`:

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

  int get accuracyPercent => (accuracy * 100).round();
}
```

### Date Formatting

```dart
String _formatDate(DateTime date) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dateOnly = DateTime(date.year, date.month, date.day);

  if (dateOnly == today) return 'Today';
  if (dateOnly == today.subtract(const Duration(days: 1))) return 'Yesterday';

  // Format as "Jan 4" or similar
  return DateFormat.MMMd().format(date);
}
```

### Note on Study Set Name

The SessionRecord only has `studySetId`, not the study set name. To display the name:
1. **Simple approach (MVP)**: Just show "Quiz Session" or similar
2. **Full approach**: Join with study_sets table or pass name when recording session

For MVP, we'll use option 1 and note this as a future enhancement.

### AC 5 (Tapping Session) - Deferred

Tapping a session to show missed items requires:
1. Storing wrong answers with session history
2. Creating a detail screen

This is deferred for a future enhancement since the current session_history table doesn't store individual wrong answers.

### References

- [Source: lib/features/gamification/presentation/providers/gamification_providers.dart - recentSessionsProvider]
- [Source: lib/features/gamification/domain/models/session_record.dart - SessionRecord model]
- [Source: lib/features/gamification/presentation/screens/profile_screen.dart - Profile screen]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.7]

## Dev Agent Record / File List

### Files to Modify
- `lib/features/gamification/presentation/screens/profile_screen.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

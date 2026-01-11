# Story 4.6: Display Quiz Accuracy Statistics

Status: done

## Story

As a **user**,
I want **to view my quiz accuracy statistics**,
So that **I know how well I'm learning** (FR22).

## Acceptance Criteria

1. **Given** I have completed quizzes
   **When** I view the profile screen
   **Then** I see overall accuracy percentage

2. **And** accuracy is calculated from all session_history records

3. **And** I see total questions answered

4. **And** I see total correct answers

5. **And** stats update after each completed quiz

## Tasks / Subtasks

- [ ] Task 1: Update ProfileScreen to display stats (AC: 1, 2, 3, 4, 5)
  - [ ] 1.1: Modify `lib/features/gamification/presentation/screens/profile_screen.dart`
  - [ ] 1.2: Watch `statsProvider` for stats data
  - [ ] 1.3: Display accuracy percentage in the accuracy card (replace hardcoded "0%")
  - [ ] 1.4: Add additional stats section for total questions and correct answers
  - [ ] 1.5: Handle loading and error states

- [ ] Task 2: Write Tests
  - [ ] 2.1: Test accuracy display on profile screen
  - [ ] 2.2: Test stats formatting
  - [ ] 2.3: Run `flutter test` - all tests pass

## Dev Notes

### Providers Already Implemented

From Story 4-1, the stats provider is ready:

```dart
/// Provider for aggregated user statistics.
final statsProvider = AsyncNotifierProvider<StatsNotifier, UserStats>(
  StatsNotifier.new,
);

class StatsNotifier extends AsyncNotifier<UserStats> {
  @override
  Future<UserStats> build() async {
    final repository = ref.watch(gamificationRepositoryProvider);
    final result = await repository.getStats();
    return result.when(
      success: (data) => data,
      failure: (error) => throw Exception(error),
    );
  }
}
```

### UserStats Model

From `lib/features/gamification/domain/models/user_stats.dart`:

```dart
class UserStats {
  final int totalSessions;
  final int totalQuestionsAnswered;
  final int totalCorrectAnswers;
  final double overallAccuracy;

  int get overallAccuracyPercent => (overallAccuracy * 100).round();
}
```

### Integration Pattern

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final pointsAsync = ref.watch(pointsProvider);
  final streakAsync = ref.watch(streakProvider);
  final statsAsync = ref.watch(statsProvider);
  // Combine all or handle separately
}
```

### References

- [Source: lib/features/gamification/presentation/providers/gamification_providers.dart - statsProvider]
- [Source: lib/features/gamification/domain/models/user_stats.dart - UserStats model]
- [Source: lib/features/gamification/presentation/screens/profile_screen.dart - Profile screen]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.6]

## Dev Agent Record / File List

### Files to Modify
- `lib/features/gamification/presentation/screens/profile_screen.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

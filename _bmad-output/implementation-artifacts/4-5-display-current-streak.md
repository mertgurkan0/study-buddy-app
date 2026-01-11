# Story 4.5: Display Current Streak

Status: done

## Story

As a **user**,
I want **to view my current streak count**,
So that **I know how many days I've studied in a row** (FR21).

## Acceptance Criteria

1. **Given** I have a study streak
   **When** I view the profile screen
   **Then** I see my streak displayed prominently (e.g., "7 DAYS")

2. **And** streak shows fire/flame icon or similar visual

3. **And** streak of 0 shows encouraging message to start

4. **And** milestone streaks (7, 30, 100 days) have special visual treatment

## Tasks / Subtasks

- [ ] Task 1: Update ProfileScreen to display streak (AC: 1, 2, 3)
  - [ ] 1.1: Modify `lib/features/gamification/presentation/screens/profile_screen.dart`
  - [ ] 1.2: Watch `streakProvider` for streak data
  - [ ] 1.3: Display streak value in the streak card (replace hardcoded "0 DAYS")
  - [ ] 1.4: Keep fire icon (already present)
  - [ ] 1.5: Show "Start your streak!" message for streak of 0

- [ ] Task 2: Add Milestone Visual Treatment (AC: 4)
  - [ ] 2.1: Create helper function `_getStreakColor(int streak)` for milestone colors
  - [ ] 2.2: 7+ days: primary color glow
  - [ ] 2.3: 30+ days: gold/amber color
  - [ ] 2.4: 100+ days: special purple/legendary color
  - [ ] 2.5: Add celebratory emoji or icon for milestones

- [ ] Task 3: Write Tests
  - [ ] 3.1: Test streak display on profile screen
  - [ ] 3.2: Test zero streak message
  - [ ] 3.3: Test milestone colors
  - [ ] 3.4: Run `flutter test` - all tests pass

## Dev Notes

### Providers Already Implemented

From Story 4-1, these providers are ready to use:

```dart
/// Provider for the user's current streak.
final streakProvider = Provider<AsyncValue<int>>((ref) {
  return ref.watch(userProgressProvider).whenData((p) => p.currentStreak);
});
```

### Current ProfileScreen

Updated in Story 4-3 to use `ConsumerWidget` and watch `pointsProvider`. Now needs to also watch `streakProvider`.

### Integration Pattern

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final pointsAsync = ref.watch(pointsProvider);
  final streakAsync = ref.watch(streakProvider);

  // Combine both async values or handle separately
}
```

### Milestone Color Logic

```dart
Color _getStreakColor(int streak, ThemeData theme) {
  if (streak >= 100) return Colors.purple; // Legendary
  if (streak >= 30) return Colors.amber.shade700; // Gold
  if (streak >= 7) return theme.colorScheme.primary; // Weekly
  return theme.colorScheme.onSurfaceVariant; // Default
}

String _getStreakLabel(int streak) {
  if (streak >= 100) return '$streak DAYS 🔥🔥🔥';
  if (streak >= 30) return '$streak DAYS 🔥🔥';
  if (streak >= 7) return '$streak DAYS 🔥';
  if (streak > 0) return '$streak DAYS';
  return 'Start your streak!';
}
```

### References

- [Source: lib/features/gamification/presentation/providers/gamification_providers.dart - streakProvider]
- [Source: lib/features/gamification/presentation/screens/profile_screen.dart - Profile screen]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.5]
- [Source: _bmad-output/implementation-artifacts/4-3-display-total-points.md - Previous story]

## Dev Agent Record / File List

### Files to Modify
- `lib/features/gamification/presentation/screens/profile_screen.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

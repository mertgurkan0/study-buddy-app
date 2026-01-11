# Story 4.3: Display Total Points

Status: done

## Story

As a **user**,
I want **to view my total accumulated points**,
So that **I can see my overall progress** (FR19).

## Acceptance Criteria

1. **Given** I have earned points
   **When** I view the profile screen
   **Then** I see my total XP prominently displayed

2. **And** points are formatted with thousands separator (e.g., "1,250 XP")

3. **And** points update in real-time after quiz completion

4. **And** mascot reacts to point milestones (e.g., celebrating at 1000 XP)

## Tasks / Subtasks

- [ ] Task 1: Update ProfileScreen to ConsumerWidget (AC: 1, 3)
  - [ ] 1.1: Modify `lib/features/gamification/presentation/screens/profile_screen.dart`
  - [ ] 1.2: Convert from StatelessWidget to ConsumerWidget
  - [ ] 1.3: Import gamification_providers
  - [ ] 1.4: Watch `pointsProvider` for points data
  - [ ] 1.5: Handle loading/error states with AsyncValue pattern

- [ ] Task 2: Display Total XP with Formatting (AC: 1, 2)
  - [ ] 2.1: Create helper function `formatPoints(int points)` for thousands separator
  - [ ] 2.2: Display points prominently in the XP card
  - [ ] 2.3: Use bold styling for XP value
  - [ ] 2.4: Add star icon next to XP for visual appeal

- [ ] Task 3: Add Mascot with Milestone Reactions (AC: 4)
  - [ ] 3.1: Add StuMascot widget to profile screen
  - [ ] 3.2: Determine mascot mood based on total points
  - [ ] 3.3: Mascot shows `celebrating` mood for 1000+ XP
  - [ ] 3.4: Mascot shows `happy` mood otherwise
  - [ ] 3.5: Consider additional milestones (5000, 10000 XP)

- [ ] Task 4: Write Tests
  - [ ] 4.1: Test points display on profile screen
  - [ ] 4.2: Test points formatting (thousands separator)
  - [ ] 4.3: Test mascot mood changes at milestones
  - [ ] 4.4: Run `flutter test` - all tests pass

## Dev Notes

### Story 4-1 Already Implemented

The gamification providers are complete from Story 4-1:

**Providers** at `lib/features/gamification/presentation/providers/gamification_providers.dart`:
- `pointsProvider` - derived provider for easy points access
- `userProgressProvider` - AsyncNotifier with progress data
- `streakProvider` - derived provider for streak (will be used in Story 4-5)
- `statsProvider` - AsyncNotifier for user statistics (will be used in Story 4-6)

### Current Profile Screen State

Located at `lib/features/gamification/presentation/screens/profile_screen.dart`:
- Currently a StatelessWidget placeholder
- Shows hardcoded "0" for Total XP
- Needs to be converted to ConsumerWidget
- Already has the basic card layout structure

### Integration Pattern

```dart
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pointsAsync = ref.watch(pointsProvider);

    return pointsAsync.when(
      data: (points) => _buildProfileContent(context, points),
      loading: () => const Center(child: StuLoading()),
      error: (error, stack) => _buildErrorState(context, error),
    );
  }

  String _formatPoints(int points) {
    // Using intl package NumberFormat or manual formatting
    // For simplicity, manual implementation:
    return points.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}
```

### Mascot Mood Logic

```dart
StuMascotMood _getMascotMood(int points) {
  if (points >= 10000) return StuMascotMood.celebrating;
  if (points >= 5000) return StuMascotMood.celebrating;
  if (points >= 1000) return StuMascotMood.celebrating;
  return StuMascotMood.happy;
}
```

### Points Formatting

For thousands separator, use either:
1. **intl package** (already in Flutter): `NumberFormat.decimalPattern().format(points)`
2. **Manual implementation** (if intl not used):
```dart
String formatPoints(int points) {
  return points.toString().replaceAllMapped(
    RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
    (Match m) => '${m[1]},',
  );
}
```

### StuMascot Widget

Already implemented at `lib/shared/widgets/stu_mascot.dart`:
- Supports moods: `happy`, `thinking`, `celebrating`
- Takes `size` parameter
- Used on quiz results screen for score reactions

### File Structure

```
lib/features/gamification/
├── presentation/
│   ├── screens/
│   │   └── profile_screen.dart  // MODIFY - add points display with provider
│   └── providers/
│       └── gamification_providers.dart  // Already complete from Story 4-1
```

### Testing Pattern

```dart
testWidgets('displays total points from provider', (tester) async {
  // Create ProviderScope with override for pointsProvider
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        userProgressProvider.overrideWith(() => MockUserProgressNotifier()),
      ],
      child: MaterialApp(home: ProfileScreen()),
    ),
  );

  // Verify points displayed with formatting
  expect(find.text('1,250'), findsOneWidget);
  expect(find.text('Total XP'), findsOneWidget);
});

testWidgets('mascot celebrates at 1000 XP milestone', (tester) async {
  // Setup with 1000+ points
  // Verify mascot has celebrating mood
});
```

### References

- [Source: lib/features/gamification/presentation/providers/gamification_providers.dart - Providers]
- [Source: lib/features/gamification/presentation/screens/profile_screen.dart - Profile screen]
- [Source: lib/shared/widgets/stu_mascot.dart - Mascot widget]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.3]
- [Source: _bmad-output/implementation-artifacts/4-1-implement-gamification-repository-and-use-cases.md - Previous story]
- [Source: _bmad-output/implementation-artifacts/4-2-award-points-for-quiz-answers.md - Previous story]

## Dev Agent Record / File List

### Files to Create
- None (all infrastructure exists from Story 4-1)

### Files to Modify
- `lib/features/gamification/presentation/screens/profile_screen.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

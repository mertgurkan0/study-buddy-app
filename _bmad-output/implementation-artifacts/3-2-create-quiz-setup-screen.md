# Story 3.2: Create Quiz Setup Screen

Status: done

## Story

As a **user**,
I want **to configure and start a quiz from my study set**,
So that **I can choose how to study** (FR9).

## Acceptance Criteria

1. **Given** I am viewing a study set with at least 4 items
   **When** I tap "Start Quiz" button
   **Then** I see a quiz setup screen

2. **And** I can select quiz type: Fill-in-the-blank, Matching, Multiple Choice, Flashcards

3. **And** I see the number of items that will be in the quiz

4. **And** tapping "Start" begins the quiz session

5. **And** if study set has fewer than 4 items, show message to add more

## Tasks / Subtasks

- [x] Task 1: Add "Start Quiz" button to StudySetDetailScreen (AC: 1)
  - [x] 1.1: Add "Start Quiz" FilledButton to the StudySetDetailScreen app bar or body
  - [x] 1.2: Button should only be enabled when study set has items
  - [x] 1.3: Tapping navigates to QuizSetupScreen with studySetId parameter

- [x] Task 2: Create QuizSetupScreen widget (AC: 1, 2, 3)
  - [x] 2.1: Create `lib/features/quiz/presentation/screens/quiz_setup_screen.dart`
  - [x] 2.2: Display study set title in app bar
  - [x] 2.3: Show count of items available: "X items available"
  - [x] 2.4: Create quiz type selection with 4 options (radio buttons or cards)
  - [x] 2.5: Show quiz type icons/illustrations for each option

- [x] Task 3: Implement quiz type selection UI (AC: 2)
  - [x] 3.1: Create QuizTypeCard widget for each quiz type
  - [x] 3.2: Display: icon, name, brief description for each type
  - [x] 3.3: Highlight selected quiz type with theme color
  - [x] 3.4: Default selection to first option (Flashcards)

- [x] Task 4: Handle minimum items requirement (AC: 5)
  - [x] 4.1: Check if study set has fewer than 4 items
  - [x] 4.2: Show informative message: "Add at least 4 items to start a quiz"
  - [x] 4.3: Disable Start button when fewer than 4 items
  - [x] 4.4: Show mascot with thinking mood for this state

- [x] Task 5: Create route and navigation (AC: 4)
  - [x] 5.1: Add route `/study-sets/:id/quiz-setup` to go_router
  - [x] 5.2: Implement "Start Quiz" button to navigate to quiz session (placeholder for now)
  - [x] 5.3: Pass selected QuizType to quiz session

- [x] Task 6: Write comprehensive tests
  - [x] 6.1: Test QuizSetupScreen renders with study set info
  - [x] 6.2: Test quiz type selection changes selected type
  - [x] 6.3: Test Start button enabled/disabled based on item count
  - [x] 6.4: Test minimum items message display
  - [x] 6.5: Run `flutter test` - all 278 tests pass

## Dev Notes

### Previous Story Intelligence (Story 3-1)

Story 3-1 established the quiz engine foundation:
- **QuizType enum** at `lib/features/quiz/domain/models/quiz_type.dart` with: flashcard, fillInBlank, multipleChoice, matching
- **QuizStrategy abstract interface** at `lib/features/quiz/data/strategies/quiz_strategy.dart`
- **quizSessionProvider** at `lib/features/quiz/presentation/providers/quiz_session_provider.dart`
- **QuizSessionNotifier** has `start()` method that accepts `items`, `strategy`, and optional `questionLimit`

**Key learnings from Story 3-1:**
- Use `@immutable` annotation on all domain models
- Use `autoDispose` on providers when session-based
- Use `const` constructors where possible
- Follow existing widget patterns (StuCard, StuButton, etc.)

### Architecture Requirements

**File Structure:**
```
lib/features/quiz/
├── presentation/
│   ├── screens/
│   │   └── quiz_setup_screen.dart    # NEW - This story
│   ├── widgets/
│   │   └── quiz_type_card.dart       # NEW - Quiz type selection widget
│   └── providers/
│       └── quiz_session_provider.dart  # EXISTS from 3-1
```

**go_router configuration** (in `lib/app/router.dart`):
```dart
// Add new route for quiz setup
GoRoute(
  path: 'quiz-setup',
  builder: (context, state) {
    final studySetId = int.parse(state.pathParameters['id']!);
    return QuizSetupScreen(studySetId: studySetId);
  },
),
```

### UI Design Patterns

Follow existing patterns from `study_set_detail_screen.dart`:
- Use `Scaffold` with `AppBar`
- Use `ConsumerWidget` for Riverpod integration
- Use `ref.watch()` for reactive data
- Use theme colors from `Theme.of(context).colorScheme`

**Quiz Type Selection Cards:**
```dart
class QuizTypeCard extends StatelessWidget {
  const QuizTypeCard({
    required this.type,
    required this.isSelected,
    required this.onTap,
  });

  final QuizType type;
  final bool isSelected;
  final VoidCallback onTap;
}
```

**Quiz Type Display Names:**
```dart
extension QuizTypeExtension on QuizType {
  String get displayName {
    switch (this) {
      case QuizType.flashcard: return 'Flashcards';
      case QuizType.fillInBlank: return 'Fill in the Blank';
      case QuizType.multipleChoice: return 'Multiple Choice';
      case QuizType.matching: return 'Matching Pairs';
    }
  }

  String get description {
    switch (this) {
      case QuizType.flashcard: return 'Flip cards to review';
      case QuizType.fillInBlank: return 'Type the answer';
      case QuizType.multipleChoice: return 'Choose the correct answer';
      case QuizType.matching: return 'Match terms to definitions';
    }
  }

  IconData get icon {
    switch (this) {
      case QuizType.flashcard: return Icons.flip;
      case QuizType.fillInBlank: return Icons.edit;
      case QuizType.multipleChoice: return Icons.radio_button_checked;
      case QuizType.matching: return Icons.compare_arrows;
    }
  }
}
```

### Provider Integration

Use existing providers from study_sets feature:
```dart
// Get study set details
final studySet = ref.watch(studySetProvider(studySetId));

// Get items for the study set
final items = ref.watch(studyItemsProvider(studySetId));
```

### Minimum Items Check

Require at least 4 items for quiz:
- Multiple choice needs 4 options
- Matching needs at least 4 pairs
- Other types work with 4+ items

### Testing Patterns

Follow existing test patterns from `test/features/study_sets/`:
```dart
testWidgets('QuizSetupScreen displays study set title', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        studySetProvider(1).overrideWith((ref) => AsyncValue.data(testStudySet)),
        studyItemsProvider(1).overrideWith((ref) => AsyncValue.data(testItems)),
      ],
      child: const MaterialApp(
        home: QuizSetupScreen(studySetId: 1),
      ),
    ),
  );

  expect(find.text('Test Study Set'), findsOneWidget);
});
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.2]
- [Source: lib/features/study_sets/presentation/screens/study_set_detail_screen.dart]
- [Source: lib/features/quiz/quiz.dart - barrel export]
- [Source: lib/app/router.dart - routing configuration]

## Dev Agent Record / File List

### Files Created
- `lib/features/quiz/presentation/screens/quiz_setup_screen.dart` - Quiz setup screen with type selection
- `lib/features/quiz/presentation/widgets/quiz_type_card.dart` - Quiz type selection card widget
- `test/features/quiz/presentation/screens/quiz_setup_screen_test.dart` - Screen tests (16 tests)
- `test/features/quiz/presentation/widgets/quiz_type_card_test.dart` - Widget tests (12 tests)

### Files Modified
- `lib/features/quiz/domain/models/quiz_type.dart` - Added QuizTypeExtension with displayName, description, icon
- `lib/features/quiz/quiz.dart` - Updated barrel export with new screen and widget
- `lib/features/study_sets/presentation/screens/study_set_detail_screen.dart` - Added Start Quiz button
- `lib/app/router.dart` - Added quiz-setup route under study-sets/:id

### Test Results
- All 280 tests pass (2 new tests added in review)
- 78 quiz feature tests
- Story implementation verified

## Senior Developer Review (AI)

**Review Date:** 2026-01-03
**Status:** APPROVED

### Issues Found and Fixed
1. **MEDIUM** - Added doc comment explaining `kMinItemsForQuiz` constant rationale
2. **MEDIUM** - Added doc comment for `_startQuiz` method noting Story 3-3 deferred work
3. **MEDIUM** - Added test: "retry button is tappable in error state"
4. **MEDIUM** - Added test: "Go Back button navigates back when tapped"

### Verification
- All acceptance criteria implemented (AC4 placeholder acceptable - deferred to Story 3-3)
- All tasks marked [x] verified as complete
- Test coverage improved from 76 to 78 tests
- All 280 tests passing

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-02 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-02 | Implementation completed - all tasks done | dev-story workflow |
| 2026-01-03 | Code review passed - 4 issues fixed | code-review workflow |

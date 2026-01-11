# Story 3.3: Implement Flashcard Quiz Type

Status: done

## Story

As a **user**,
I want **to review content using flashcard mode**,
So that **I can quickly review terms and definitions** (FR13).

## Acceptance Criteria

1. **Given** I start a Flashcard quiz
   **When** the quiz begins
   **Then** I see a card showing the term

2. **And** tapping the card flips to reveal the definition

3. **And** I can mark the card as "Got it" or "Need practice"

4. **And** swiping or tapping next shows the next card

5. **And** I see progress indicator (e.g., "3 of 10")

6. **And** after all cards, I see results summary (FR15)

## Tasks / Subtasks

- [x] Task 1: Create FlashcardStrategy implementing QuizStrategy (AC: 1)
  - [x] 1.1: Create `lib/features/quiz/data/strategies/flashcard_strategy.dart`
  - [x] 1.2: Implement `name` getter returning 'Flashcards'
  - [x] 1.3: Implement `generateQuestions()` - creates questions from study items
  - [x] 1.4: Implement `_buildQuestion()` - term as prompt, definition as correct answer

- [x] Task 2: Create FlashcardQuizScreen (AC: 1, 2, 4, 5)
  - [x] 2.1: Create `lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart`
  - [x] 2.2: Display current flashcard with term on front
  - [x] 2.3: Implement flip animation using AnimationController
  - [x] 2.4: Show progress indicator "X of Y" with percentage
  - [x] 2.5: Use ConsumerStatefulWidget for state and animation control

- [x] Task 3: Create FlashcardWidget with flip animation (AC: 2)
  - [x] 3.1: Create `lib/features/quiz/presentation/widgets/flashcard_widget.dart`
  - [x] 3.2: Front side shows term prominently with TERM label
  - [x] 3.3: Back side shows definition with DEFINITION label
  - [x] 3.4: Implement 3D flip animation on tap (Transform with Matrix4 perspective)
  - [x] 3.5: Match Material 3 card styling with primary/secondary containers

- [x] Task 4: Implement "Got it" / "Need practice" buttons (AC: 3)
  - [x] 4.1: Add two action buttons below the card
  - [x] 4.2: "Got it" records correct answer via QuizSessionNotifier.submitAnswer()
  - [x] 4.3: "Need practice" records incorrect answer
  - [x] 4.4: Both buttons advance to next card via nextQuestion()
  - [x] 4.5: Buttons only visible after card is flipped

- [x] Task 5: Implement navigation and swipe gestures (AC: 4)
  - [x] 5.1: Skipped swipe gestures (used buttons instead)
  - [x] 5.2: Used Got It/Need Practice buttons for navigation
  - [x] 5.3: When no more questions, shows completion state with results

- [x] Task 6: Connect QuizSetupScreen to FlashcardQuizScreen (AC: 1)
  - [x] 6.1: Update `_startQuiz` in quiz_setup_screen.dart to navigate to FlashcardQuizScreen
  - [x] 6.2: Add route `/study-sets/:id/flashcard-quiz` to go_router
  - [x] 6.3: Pass studySetId to FlashcardQuizScreen
  - [x] 6.4: Initialize quizSessionProvider with FlashcardStrategy on screen mount

- [x] Task 7: Prepare for results screen navigation (AC: 6)
  - [x] 7.1: Built completion state directly into FlashcardQuizScreen
  - [x] 7.2: Shows final score with mascot reaction (Great Job!/Keep Practicing!)
  - [x] 7.3: Added Try Again and Done buttons on completion

- [x] Task 8: Write comprehensive tests
  - [x] 8.1: Test FlashcardStrategy generates questions correctly (15 tests)
  - [x] 8.2: Test FlashcardQuizScreen renders with flashcard (26 tests)
  - [x] 8.3: Test card flip animation triggers on tap
  - [x] 8.4: Test "Got it" / "Need practice" buttons work
  - [x] 8.5: Test progress indicator updates
  - [x] 8.6: Run `flutter test` - all 330 tests pass

## Dev Notes

### Previous Story Intelligence (Story 3-2)

Story 3-2 created the quiz setup screen:
- **QuizSetupScreen** at `lib/features/quiz/presentation/screens/quiz_setup_screen.dart`
- **QuizTypeCard** widget at `lib/features/quiz/presentation/widgets/quiz_type_card.dart`
- **QuizTypeExtension** added to `quiz_type.dart` with displayName, description, icon
- **_startQuiz method** currently shows snackbar - needs to navigate to quiz session
- **Route** `/study-sets/:id/quiz-setup` exists

**Key learnings from Story 3-2:**
- Use `ConsumerStatefulWidget` when needing local state + Riverpod
- Use `ref.watch()` for reactive UI updates
- Use `Theme.of(context).colorScheme` for consistent theming
- Test patterns: Use mock notifiers extending actual notifier classes
- Always use `ensureVisible` for scrolled content in tests

### Story 3-1 Foundation

Story 3-1 established the quiz engine:
- **QuizStrategy abstract class** at `lib/features/quiz/data/strategies/quiz_strategy.dart`:
  ```dart
  abstract class QuizStrategy {
    String get name;
    List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit});
    QuizQuestion buildQuestion(StudyItem item, List<StudyItem> allItems);
  }
  ```
- **QuizEngine** at `lib/features/quiz/data/quiz_engine.dart`
- **quizSessionProvider** at `lib/features/quiz/presentation/providers/quiz_session_provider.dart`:
  ```dart
  // Available methods:
  notifier.start(items: items, strategy: strategy);
  notifier.submitAnswer(answer, isCorrect);
  notifier.nextQuestion();
  notifier.complete();
  notifier.reset();
  ```
- **QuizSessionState** tracks: questions, currentQuestionIndex, answers, isComplete

### Architecture Requirements

**File Structure - Add these files:**
```
lib/features/quiz/
├── data/
│   └── strategies/
│       ├── quiz_strategy.dart       # EXISTS - abstract interface
│       └── flashcard_strategy.dart  # NEW - flashcard implementation
├── presentation/
│   ├── screens/
│   │   ├── quiz_setup_screen.dart   # EXISTS - modify _startQuiz
│   │   └── flashcard_quiz_screen.dart  # NEW - flashcard quiz UI
│   └── widgets/
│       ├── quiz_type_card.dart      # EXISTS
│       └── flashcard_widget.dart    # NEW - flippable card widget
```

### FlashcardStrategy Implementation

```dart
class FlashcardStrategy implements QuizStrategy {
  @override
  String get name => 'Flashcards';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    final shuffled = List.of(items)..shuffle();
    final selected = limit != null ? shuffled.take(limit).toList() : shuffled;
    return selected.map((item) => buildQuestion(item, items)).toList();
  }

  @override
  QuizQuestion buildQuestion(StudyItem item, List<StudyItem> allItems) {
    return QuizQuestion(
      type: QuizType.flashcard,
      studyItemId: item.id,
      prompt: item.term,         // Show term on front
      correctAnswer: item.definition,  // Definition on back
    );
  }
}
```

### Card Flip Animation Pattern

Use Transform with Matrix4 for 3D flip effect:
```dart
class FlashcardWidget extends StatefulWidget {
  final String frontText;  // term
  final String backText;   // definition
  final bool isFlipped;
  final VoidCallback onTap;
}

// Animation approach:
AnimatedBuilder(
  animation: _flipAnimation,
  builder: (context, child) {
    final angle = _flipAnimation.value * pi;
    final transform = Matrix4.identity()
      ..setEntry(3, 2, 0.001)  // perspective
      ..rotateY(angle);

    return Transform(
      transform: transform,
      alignment: Alignment.center,
      child: angle >= pi / 2
          ? _buildBackSide()
          : _buildFrontSide(),
    );
  },
)
```

### Router Configuration

Add quiz session route in `lib/app/router.dart`:
```dart
GoRoute(
  path: 'quiz-session',
  name: 'quiz-session',
  builder: (context, state) {
    final studySetId = int.parse(state.pathParameters['id']!);
    final quizType = state.extra as QuizType? ?? QuizType.flashcard;
    return FlashcardQuizScreen(
      studySetId: studySetId,
      quizType: quizType,
    );
  },
),
```

### Quiz Flow

1. User taps "Start Quiz" on QuizSetupScreen
2. Navigate to FlashcardQuizScreen with studySetId and selected QuizType
3. On screen init:
   - Load study items via studyItemsProvider
   - Create FlashcardStrategy
   - Call quizSessionProvider.notifier.start(items, strategy)
4. Display first card (term side)
5. User taps card → flip animation → show definition
6. User taps "Got it" or "Need practice" → record answer → advance
7. Repeat until all cards done
8. Navigate to results screen (or show placeholder)

### Testing Patterns

Follow patterns from quiz_setup_screen_test.dart:
```dart
testWidgets('FlashcardQuizScreen shows term on card', (tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        studyItemsProvider.overrideWith(() => _MockItemsNotifier(...)),
        quizSessionProvider.overrideWith(...),
      ],
      child: const MaterialApp(
        home: FlashcardQuizScreen(studySetId: 1),
      ),
    ),
  );
  await tester.pumpAndSettle();

  expect(find.text('Test Term'), findsOneWidget);
});
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.3]
- [Source: lib/features/quiz/data/strategies/quiz_strategy.dart]
- [Source: lib/features/quiz/presentation/providers/quiz_session_provider.dart]
- [Source: lib/features/quiz/presentation/screens/quiz_setup_screen.dart]
- [Source: lib/app/router.dart - routing configuration]

## Dev Agent Record / File List

### Files Created
- `lib/features/quiz/data/strategies/flashcard_strategy.dart` - Strategy implementing QuizStrategy for flashcard mode
- `lib/features/quiz/presentation/widgets/flashcard_widget.dart` - 3D flip animation card widget
- `lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart` - Main flashcard quiz screen
- `test/features/quiz/data/strategies/flashcard_strategy_test.dart` - Strategy tests (15 tests)
- `test/features/quiz/presentation/widgets/flashcard_widget_test.dart` - Widget tests (11 tests)
- `test/features/quiz/presentation/screens/flashcard_quiz_screen_test.dart` - Screen tests (26 tests)

### Files Modified
- `lib/app/router.dart` - Added flashcard-quiz route
- `lib/features/quiz/presentation/screens/quiz_setup_screen.dart` - Updated _startQuiz to navigate for flashcard type
- `lib/features/quiz/quiz.dart` - Updated barrel export with new files
- `test/features/quiz/presentation/screens/quiz_setup_screen_test.dart` - Updated test for new navigation behavior

### Test Results
- All 331 tests pass (1 new test added in review)
- 129 quiz feature tests total
- Story implementation verified

## Senior Developer Review (AI)

**Review Date:** 2026-01-03
**Status:** APPROVED

### Issues Found and Fixed
1. **MEDIUM** - Added `const` constructor to `FlashcardStrategy` for efficiency
2. **MEDIUM** - Cached FlashcardStrategy instance in screen to avoid repeated allocations
3. **MEDIUM** - Fixed deprecated `.withValues(alpha:)` → `.withOpacity()` in flashcard_widget.dart
4. **MEDIUM** - Added Go Back button when currentQuestion is null (user escape route)
5. **MEDIUM** - Fixed `_restartQuiz` to invalidate items provider for fresh data
6. **LOW** - Added test for empty items scenario

### Verification
- All acceptance criteria implemented
- All tasks marked [x] verified as complete
- Test coverage improved from 330 to 331 tests
- All 331 tests passing

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-03 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-03 | Implementation completed - all tasks done | dev-story workflow |
| 2026-01-03 | Code review passed - 6 issues fixed | code-review workflow |

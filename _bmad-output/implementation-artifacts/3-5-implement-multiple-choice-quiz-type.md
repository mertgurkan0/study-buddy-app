# Story 3.5: Implement Multiple Choice Quiz Type

Status: done

## Story

As a **user**,
I want **to complete multiple choice exercises**,
So that **I can recognize correct terms** (FR12).

## Acceptance Criteria

1. **Given** I start a Multiple Choice quiz
   **When** a question displays
   **Then** I see the definition as the question

2. **And** I see 4 answer options (1 correct term + 3 random terms from the set)

3. **And** tapping an option shows immediate feedback (FR14)

4. **And** correct answer highlights in green

5. **And** incorrect selection highlights in red with correct answer shown

6. **And** quiz advances after feedback delay

7. **And** questions are generated randomly (FR17)

## Tasks / Subtasks

- [x] Task 1: Create MultipleChoiceStrategy implementing QuizStrategy (AC: 1, 2, 7)
  - [x] 1.1: Create `lib/features/quiz/data/strategies/multiple_choice_strategy.dart`
  - [x] 1.2: Implement `name` getter returning 'Multiple Choice'
  - [x] 1.3: Implement `generateQuestions()` - creates questions with shuffled items
  - [x] 1.4: Implement `_buildQuestion()` with options field containing 4 choices
  - [x] 1.5: Generate 3 distractor terms randomly from other items in the set
  - [x] 1.6: Shuffle the 4 options so correct answer position varies
  - [x] 1.7: Implement `validateAnswer()` - exact term comparison

- [x] Task 2: Create MultipleChoiceQuizScreen (AC: 1, 2, 6)
  - [x] 2.1: Create `lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart`
  - [x] 2.2: Display definition text as the question prompt
  - [x] 2.3: Display 4 option buttons (use OutlinedButton or Card for each)
  - [x] 2.4: Show progress indicator "X of Y" with percentage (reuse pattern)
  - [x] 2.5: Use ConsumerStatefulWidget for state management
  - [x] 2.6: Initialize quiz session with MultipleChoiceStrategy on mount

- [x] Task 3: Implement Option Selection and Feedback (AC: 3, 4, 5)
  - [x] 3.1: Track selected option in local state
  - [x] 3.2: On option tap, validate answer and show feedback immediately
  - [x] 3.3: Correct selection: highlight option in green (primaryContainer)
  - [x] 3.4: Incorrect selection: highlight in red (errorContainer), also show correct answer in green
  - [x] 3.5: Disable all options after selection to prevent multiple taps
  - [x] 3.6: Add accessibility semanticLabels for feedback states

- [x] Task 4: Implement Auto-Advance with Delay (AC: 6)
  - [x] 4.1: After feedback shown, wait 1.5 seconds before auto-advancing
  - [x] 4.2: Show subtle "Next" text or auto-advance indicator
  - [x] 4.3: Allow manual "Next" tap to skip the delay
  - [x] 4.4: Clear selection state on advancing to next question

- [x] Task 5: Connect QuizSetupScreen to MultipleChoiceQuizScreen (AC: 1)
  - [x] 5.1: Update `_startQuiz` in quiz_setup_screen.dart for multipleChoice case
  - [x] 5.2: Add route `/study-sets/:id/multiple-choice-quiz` to go_router
  - [x] 5.3: Pass studySetId to MultipleChoiceQuizScreen

- [x] Task 6: Implement Completion State
  - [x] 6.1: Show completion screen when all questions answered
  - [x] 6.2: Display score with percentage and mascot reaction
  - [x] 6.3: Add Try Again and Done buttons (reuse pattern)

- [x] Task 7: Write Comprehensive Tests
  - [x] 7.1: Test MultipleChoiceStrategy generates questions with 4 options
  - [x] 7.2: Test options include exactly 1 correct answer + 3 distractors
  - [x] 7.3: Test distractors are unique and different from correct answer
  - [x] 7.4: Test options are shuffled (correct answer not always in same position)
  - [x] 7.5: Test MultipleChoiceQuizScreen renders with definition and 4 options
  - [x] 7.6: Test tapping correct option shows green feedback
  - [x] 7.7: Test tapping incorrect option shows red + correct in green
  - [x] 7.8: Test options disabled after selection
  - [x] 7.9: Test progress indicator updates
  - [x] 7.10: Test completion state displays results
  - [x] 7.11: Run `flutter test` - all tests pass (420 tests)

## Dev Notes

### Previous Story Intelligence (Story 3-4)

Story 3-4 created the fill-in-blank quiz type with these patterns:

**Files created:**
- `lib/features/quiz/data/strategies/fill_in_blank_strategy.dart`
- `lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart`

**Key learnings from Story 3-4:**
- Use `const` constructor for strategy classes for efficiency
- Cache strategy instance as `static const` in screen to avoid allocations
- Use `ConsumerStatefulWidget` when needing local state + Riverpod
- Quiz session initialization: call `notifier.start(items, strategy)` in `postFrameCallback`
- Answer submission: `notifier.submitAnswer(answer)` then `notifier.nextQuestion()`
- Progress calculation: `(current + 1) / total` for percentage
- Provide escape route (Go Back button) when no questions available
- Invalidate items provider on restart for fresh data
- Use `_hasText` optimization pattern - only rebuild when state changes
- Add `semanticLabel` to feedback icons for accessibility
- Validate input before keyboard submission

**Code review fixes applied:**
- Keyboard submit guards against empty input
- Optimized `_onTextChanged` to reduce unnecessary rebuilds
- Added accessibility labels to feedback icons

### Story 3-1 Foundation

Story 3-1 established the quiz engine:
- **QuizStrategy abstract class** at `lib/features/quiz/data/strategies/quiz_strategy.dart`
- **QuizQuestion model** at `lib/features/quiz/domain/models/quiz_question.dart` - has `options` field!
- **quizSessionProvider** at `lib/features/quiz/presentation/providers/quiz_session_provider.dart`
- **QuizSessionState** tracks: questions, currentQuestionIndex, answers, isComplete, correctAnswers

### Multiple Choice Specific Requirements

**Options Generation Algorithm:**
```dart
List<String> _generateOptions(StudyItem correct, List<StudyItem> allItems) {
  // 1. Start with correct term
  final options = <String>[correct.term];

  // 2. Get other items (exclude correct)
  final others = allItems.where((item) => item.id != correct.id).toList()..shuffle();

  // 3. Take 3 distractors (or fewer if not enough items)
  final distractors = others.take(3).map((item) => item.term).toList();
  options.addAll(distractors);

  // 4. Shuffle so correct answer position varies
  options.shuffle();

  return options;
}
```

**QuizQuestion.options Field:**
The `QuizQuestion` model already has an `options` field (from Story 3-1):
```dart
class QuizQuestion {
  final int studyItemId;
  final String term;
  final String definition;
  final QuizType questionType;
  final List<String>? options; // <-- Use this for multiple choice!
}
```

**Minimum Items Check:**
Multiple choice requires minimum 4 items in study set to generate proper distractors. If fewer, reuse terms or show warning.

### Architecture Requirements

**File Structure - Add these files:**
```
lib/features/quiz/
├── data/
│   └── strategies/
│       ├── quiz_strategy.dart           # EXISTS - abstract interface
│       ├── flashcard_strategy.dart      # EXISTS - from Story 3-3
│       ├── fill_in_blank_strategy.dart  # EXISTS - from Story 3-4
│       └── multiple_choice_strategy.dart # NEW - multiple choice implementation
├── presentation/
│   ├── screens/
│   │   ├── quiz_setup_screen.dart       # EXISTS - modify _startQuiz
│   │   ├── flashcard_quiz_screen.dart   # EXISTS - from Story 3-3
│   │   ├── fill_in_blank_quiz_screen.dart  # EXISTS - from Story 3-4
│   │   └── multiple_choice_quiz_screen.dart  # NEW - multiple choice quiz UI
│   └── widgets/
│       └── flashcard_widget.dart        # EXISTS - from Story 3-3
```

### UI Design Pattern

**Option Button Design (following Material 3):**
```dart
// Default state
OutlinedButton with Card-like styling

// Selected correct
Container with theme.colorScheme.primaryContainer
Icon: Icons.check_circle with semanticLabel: 'Correct answer'

// Selected incorrect
Container with theme.colorScheme.errorContainer
Icon: Icons.cancel with semanticLabel: 'Incorrect answer'
// Also highlight correct answer in green
```

**Auto-Advance Pattern:**
```dart
Future.delayed(const Duration(milliseconds: 1500), () {
  if (mounted) _nextQuestion();
});
```

### Testing Patterns

**Strategy Test - Options Generation:**
```dart
test('generates exactly 4 options', () {
  final items = [/* 5+ test items */];
  final questions = strategy.generateQuestions(items);
  expect(questions.first.options?.length, 4);
});

test('options contain correct answer', () {
  final question = questions.first;
  expect(question.options, contains(question.term));
});

test('distractors are from other items', () {
  // Verify distractors don't include correct term duplicates
});
```

**Screen Test - Feedback States:**
```dart
testWidgets('tapping correct option shows green feedback', (tester) async {
  // Find correct option button
  // Tap it
  // Verify green background appears
});
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.5]
- [Source: lib/features/quiz/data/strategies/quiz_strategy.dart]
- [Source: lib/features/quiz/domain/models/quiz_question.dart - has options field]
- [Source: lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart - pattern reference]
- [Source: lib/features/quiz/presentation/providers/quiz_session_provider.dart]
- [Source: lib/app/router.dart - routing configuration]
- [Source: _bmad-output/architecture.md - implementation patterns]

## Dev Agent Record / File List

### Files to Create
- `lib/features/quiz/data/strategies/multiple_choice_strategy.dart`
- `lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart`
- `test/features/quiz/data/strategies/multiple_choice_strategy_test.dart`
- `test/features/quiz/presentation/screens/multiple_choice_quiz_screen_test.dart`

### Files to Modify
- `lib/app/router.dart` - Add multiple-choice-quiz route
- `lib/features/quiz/presentation/screens/quiz_setup_screen.dart` - Update _startQuiz
- `lib/features/quiz/quiz.dart` - Update barrel export

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-03 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-03 | Implementation complete - all 7 tasks done, 420 tests pass | dev-story workflow |
| 2026-01-03 | Code review: Fixed 3 issues (M1: unused field, M2: missing test, L1: dead loop), 421 tests pass | code-review workflow |

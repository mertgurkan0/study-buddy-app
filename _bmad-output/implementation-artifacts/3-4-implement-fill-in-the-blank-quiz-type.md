# Story 3.4: Implement Fill-in-the-Blank Quiz Type

Status: done

## Story

As a **user**,
I want **to complete fill-in-the-blank exercises**,
So that **I can actively recall terms** (FR10).

## Acceptance Criteria

1. **Given** I start a Fill-in-the-blank quiz
   **When** a question displays
   **Then** I see the definition with a blank where the term should be

2. **And** I see a text input field to type my answer

3. **And** submitting shows immediate feedback: correct (green) or incorrect (red) (FR14)

4. **And** if incorrect, I see the correct answer

5. **And** quiz advances to next question after feedback

6. **And** progress indicator shows current question number

## Tasks / Subtasks

- [x] Task 1: Create FillInBlankStrategy implementing QuizStrategy (AC: 1)
  - [x] 1.1: Create `lib/features/quiz/data/strategies/fill_in_blank_strategy.dart`
  - [x] 1.2: Implement `name` getter returning 'Fill in the Blank'
  - [x] 1.3: Implement `generateQuestions()` - creates questions from study items
  - [x] 1.4: Implement `_buildQuestion()` - definition as prompt with blank placeholder, term as correct answer
  - [x] 1.5: Implement `validateAnswer()` - case-insensitive comparison with trimming

- [x] Task 2: Create FillInBlankQuizScreen (AC: 1, 2, 5, 6)
  - [x] 2.1: Create `lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart`
  - [x] 2.2: Display definition text with "______" blank placeholder
  - [x] 2.3: Add TextFormField for user input below the question
  - [x] 2.4: Show progress indicator "X of Y" with percentage (reuse pattern from flashcard)
  - [x] 2.5: Use ConsumerStatefulWidget for state management
  - [x] 2.6: Initialize quiz session with FillInBlankStrategy on mount

- [x] Task 3: Implement Answer Submission and Feedback (AC: 3, 4, 5)
  - [x] 3.1: Add "Submit" button that validates answer via strategy
  - [x] 3.2: Show correct feedback: green check icon, "Correct!" text
  - [x] 3.3: Show incorrect feedback: red X icon, "Incorrect" text, display correct answer
  - [x] 3.4: Add "Next" button after feedback shown
  - [x] 3.5: Clear input field and reset feedback state on next question

- [x] Task 4: Connect QuizSetupScreen to FillInBlankQuizScreen (AC: 1)
  - [x] 4.1: Update `_startQuiz` in quiz_setup_screen.dart for fillInBlank case
  - [x] 4.2: Add route `/study-sets/:id/fill-in-blank-quiz` to go_router
  - [x] 4.3: Pass studySetId to FillInBlankQuizScreen

- [x] Task 5: Implement Completion State (AC: 6)
  - [x] 5.1: Show completion screen when all questions answered
  - [x] 5.2: Display score with percentage and mascot reaction
  - [x] 5.3: Add Try Again and Done buttons (reuse pattern from flashcard)

- [x] Task 6: Write Comprehensive Tests
  - [x] 6.1: Test FillInBlankStrategy generates questions correctly (17 tests)
  - [x] 6.2: Test validateAnswer with exact match, case-insensitive, trimmed whitespace
  - [x] 6.3: Test FillInBlankQuizScreen renders with definition and input field (28 tests)
  - [x] 6.4: Test submit shows correct/incorrect feedback
  - [x] 6.5: Test progress indicator updates
  - [x] 6.6: Test completion state displays results
  - [x] 6.7: Run `flutter test` - all 376 tests pass

## Dev Notes

### Previous Story Intelligence (Story 3-3)

Story 3-3 created the flashcard quiz type:
- **FlashcardStrategy** at `lib/features/quiz/data/strategies/flashcard_strategy.dart`
- **FlashcardWidget** at `lib/features/quiz/presentation/widgets/flashcard_widget.dart`
- **FlashcardQuizScreen** at `lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart`
- **Route** `/study-sets/:id/flashcard-quiz` added to router

**Key learnings from Story 3-3:**
- Use `const` constructor for strategy classes for efficiency
- Cache strategy instance as `static const` in screen to avoid allocations
- Use `ConsumerStatefulWidget` when needing local state + Riverpod
- Use `.withOpacity()` instead of deprecated `.withValues(alpha:)`
- Quiz session initialization: call `notifier.start(items, strategy)` in postFrameCallback
- Answer submission: `notifier.submitAnswer(answer)` then `notifier.nextQuestion()`
- Progress calculation: `(current + 1) / total` for percentage
- Provide escape route (Go Back button) when no questions available
- Invalidate items provider on restart for fresh data

### Story 3-1 Foundation

Story 3-1 established the quiz engine:
- **QuizStrategy abstract class** at `lib/features/quiz/data/strategies/quiz_strategy.dart`
- **QuizQuestion model** at `lib/features/quiz/domain/models/quiz_question.dart`
- **quizSessionProvider** at `lib/features/quiz/presentation/providers/quiz_session_provider.dart`
- **QuizSessionState** tracks: questions, currentQuestionIndex, answers, isComplete, correctAnswers

### Architecture Requirements

**File Structure - Add these files:**
```
lib/features/quiz/
├── data/
│   └── strategies/
│       ├── quiz_strategy.dart           # EXISTS - abstract interface
│       ├── flashcard_strategy.dart      # EXISTS - from Story 3-3
│       └── fill_in_blank_strategy.dart  # NEW - fill-in-blank implementation
├── presentation/
│   ├── screens/
│   │   ├── quiz_setup_screen.dart       # EXISTS - modify _startQuiz
│   │   ├── flashcard_quiz_screen.dart   # EXISTS - from Story 3-3
│   │   └── fill_in_blank_quiz_screen.dart  # NEW - fill-in-blank quiz UI
│   └── widgets/
│       └── flashcard_widget.dart        # EXISTS - from Story 3-3
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.4]
- [Source: lib/features/quiz/data/strategies/quiz_strategy.dart]
- [Source: lib/features/quiz/data/strategies/flashcard_strategy.dart]
- [Source: lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart]
- [Source: lib/features/quiz/presentation/providers/quiz_session_provider.dart]
- [Source: lib/app/router.dart - routing configuration]

## Dev Agent Record / File List

### Files Created
- `lib/features/quiz/data/strategies/fill_in_blank_strategy.dart` - Strategy implementing QuizStrategy for fill-in-blank mode
- `lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart` - Main fill-in-blank quiz screen
- `test/features/quiz/data/strategies/fill_in_blank_strategy_test.dart` - Strategy tests (17 tests)
- `test/features/quiz/presentation/screens/fill_in_blank_quiz_screen_test.dart` - Screen tests (28 tests)

### Files Modified
- `lib/app/router.dart` - Added fill-in-blank-quiz route
- `lib/features/quiz/presentation/screens/quiz_setup_screen.dart` - Updated _startQuiz for fillInBlank type
- `lib/features/quiz/quiz.dart` - Updated barrel export with new files

### Test Results
- All 376 tests pass (45 new tests added)
- 157 quiz feature tests total
- Story implementation verified

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-03 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-03 | Implementation completed - all tasks done | dev-story workflow |
| 2026-01-03 | Code review fixes applied (6 issues), all 378 tests pass | code-review workflow |

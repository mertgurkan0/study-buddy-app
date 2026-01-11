# Story 3.7: Quiz Session Results Screen

Status: done

## Story

As a **user**,
I want **to view my session results after completing a quiz**,
So that **I know how well I did** (FR15, FR16).

## Acceptance Criteria

1. **Given** I complete a quiz session
   **When** the results screen displays
   **Then** I see total score (e.g., "8/10 correct")

2. **And** I see percentage accuracy

3. **And** I see a list of items I got wrong (FR16)

4. **And** wrong items show the correct answer

5. **And** I can tap "Try Again" to restart with same settings

6. **And** I can tap "Done" to return to study set

7. **And** mascot shows celebrating mood for good scores (>80%)

## Tasks / Subtasks

- [x] Task 1: Create QuizResultsScreen widget (AC: 1, 2, 7)
  - [x] 1.1: Create `lib/features/quiz/presentation/screens/quiz_results_screen.dart`
  - [x] 1.2: Accept QuizSessionState, studySetId, and quizType as parameters
  - [x] 1.3: Display score as "X/Y correct" prominently
  - [x] 1.4: Display percentage accuracy with visual indicator
  - [x] 1.5: Show StuMascot with celebrating (>=80%) or thinking (<80%) mood
  - [x] 1.6: Display appropriate message: "Great Job!" or "Keep Practicing!"

- [x] Task 2: Display Wrong Items List (AC: 3, 4)
  - [x] 2.1: Filter answers where `isCorrect == false`
  - [x] 2.2: Map wrong answers to their original QuizQuestion
  - [x] 2.3: Create scrollable list of wrong items
  - [x] 2.4: Each item shows: user's answer, correct answer (term), definition
  - [x] 2.5: Use error container styling for wrong items
  - [x] 2.6: Handle empty list (all correct) - show congratulations message

- [x] Task 3: Implement Action Buttons (AC: 5, 6)
  - [x] 3.1: Add "Try Again" OutlinedButton with replay icon
  - [x] 3.2: Add "Done" FilledButton with done icon
  - [x] 3.3: Try Again: reset quiz and navigate back to quiz screen with same type
  - [x] 3.4: Done: pop back to study set detail screen
  - [x] 3.5: Pass quizType to enable restart with same settings

- [x] Task 4: Update Quiz Screens to Navigate to Results (AC: 1-7)
  - [x] 4.1: Update FlashcardQuizScreen to navigate to QuizResultsScreen on complete
  - [x] 4.2: Update FillInBlankQuizScreen to navigate to QuizResultsScreen on complete
  - [x] 4.3: Update MultipleChoiceQuizScreen to navigate to QuizResultsScreen on complete
  - [x] 4.4: Update MatchingQuizScreen to navigate to QuizResultsScreen on complete
  - [x] 4.5: Pass quiz session state snapshot before reset to results screen

- [x] Task 5: Add Route Configuration
  - [x] 5.1: Add `/study-sets/:id/quiz-results` route to go_router
  - [x] 5.2: Pass results data via extra parameter or provider
  - [x] 5.3: Update barrel export in quiz.dart

- [x] Task 6: Write Comprehensive Tests
  - [x] 6.1: Test QuizResultsScreen displays score correctly
  - [x] 6.2: Test percentage accuracy calculation and display
  - [x] 6.3: Test wrong items list renders correctly
  - [x] 6.4: Test correct answers are shown for wrong items
  - [x] 6.5: Test Try Again button restarts quiz
  - [x] 6.6: Test Done button navigates back
  - [x] 6.7: Test mascot mood changes based on score
  - [x] 6.8: Test empty wrong items shows congratulations
  - [x] 6.9: Run `flutter test` - all tests pass (457 tests)

## Dev Notes

### Previous Story Intelligence (Story 3-6)

Story 3-6 implemented matching pairs quiz with these learnings:

**Key patterns:**
- Use `ConsumerStatefulWidget` for local state + Riverpod
- Cache strategy as `static const` to avoid allocations
- Quiz session initialization via `postFrameCallback`
- Semantic labels for accessibility on all icons
- Score calculation with floor at 0

**Current completion state pattern (to be replaced):**
```dart
Widget _buildCompletionState(BuildContext context, QuizSessionState state) {
  final correct = state.correctAnswers;
  final total = state.totalQuestions;
  final percentage = total > 0 ? (correct / total * 100).toInt() : 0;
  final isGreatScore = percentage >= 80;
  // Basic display without wrong items list
}
```

### Story 3-1 Foundation

Quiz engine infrastructure:
- **QuizSessionState** at `lib/features/quiz/domain/models/quiz_session_state.dart`
  - Has `answers` list with `QuizAnswer` objects
  - Has `questions` list with `QuizQuestion` objects
  - Has `correctAnswers` getter counting correct answers
  - Has `accuracy` getter returning percentage as double
- **QuizAnswer** at `lib/features/quiz/domain/models/quiz_answer.dart`
  - `questionIndex` - maps to questions list
  - `userAnswer` - what user typed/selected
  - `correctAnswer` - the correct answer
  - `isCorrect` - boolean result
- **quizSessionProvider** - autoDispose StateNotifier

### Architecture Requirements

**Critical Design Decision: Navigation vs Inline Results**

The current quiz screens have inline `_buildCompletionState` methods. Story 3-7 requires a dedicated results screen. Two approaches:

**Option A: Keep inline + enhance (NOT RECOMMENDED)**
- Would require duplicating wrong items list across 4 screens
- Harder to maintain consistency

**Option B: Dedicated QuizResultsScreen (RECOMMENDED)**
- Single source of truth for results display
- All quiz screens navigate here on completion
- Pass state via go_router `extra` parameter
- Enables future features (share results, save to history)

**Implementation Pattern:**
```dart
// Pass results data when navigating
context.goNamed(
  'quiz-results',
  pathParameters: {'id': studySetId.toString()},
  extra: QuizResultsData(
    sessionState: quizState,  // snapshot before reset
    quizType: QuizType.multipleChoice,
  ),
);
```

**Data Model for Results:**
```dart
class QuizResultsData {
  final QuizSessionState sessionState;
  final QuizType quizType;

  const QuizResultsData({
    required this.sessionState,
    required this.quizType,
  });
}
```

### UI Layout Pattern

```dart
Scaffold(
  appBar: AppBar(title: Text('Quiz Complete')),
  body: Column(
    children: [
      // Score section
      StuMascot(mood: isGreatScore ? celebrating : thinking),
      Text('Great Job!' or 'Keep Practicing!'),
      Text('8/10 correct (80%)'),

      // Wrong items section (scrollable)
      if (wrongItems.isNotEmpty) ...[
        Text('Items to Review:'),
        Expanded(
          child: ListView.builder(
            itemCount: wrongItems.length,
            itemBuilder: (_, i) => _buildWrongItemCard(wrongItems[i]),
          ),
        ),
      ] else ...[
        Text('Perfect! No mistakes!'),
      ],

      // Action buttons
      Row([
        OutlinedButton('Try Again'),
        FilledButton('Done'),
      ]),
    ],
  ),
)
```

### Wrong Item Card Pattern

```dart
Card(
  color: theme.colorScheme.errorContainer,
  child: Padding(
    padding: EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // User's wrong answer
        Row([
          Icon(Icons.close, color: error),
          Text('Your answer: ${answer.userAnswer}'),
        ]),
        SizedBox(height: 8),
        // Correct answer
        Row([
          Icon(Icons.check, color: primary),
          Text('Correct: ${answer.correctAnswer}'),
        ]),
        SizedBox(height: 8),
        // Definition for context
        Text(
          question.definition,
          style: bodySmall.copyWith(color: onErrorContainer),
        ),
      ],
    ),
  ),
)
```

### Integration Points

**Files to modify:**
- `lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/matching_quiz_screen.dart`
- `lib/app/router.dart`
- `lib/features/quiz/quiz.dart`

**Pattern for existing screens:**
Replace `_buildCompletionState` with navigation:
```dart
if (quizState.isComplete) {
  // Navigate to results screen instead of inline display
  WidgetsBinding.instance.addPostFrameCallback((_) {
    context.goNamed(
      'quiz-results',
      pathParameters: {'id': widget.studySetId.toString()},
      extra: QuizResultsData(
        sessionState: quizState,
        quizType: QuizType.flashcard,
      ),
    );
  });
  return const StuLoading(message: 'Loading results...');
}
```

### Matching Quiz Special Case

MatchingQuizScreen doesn't use QuizSessionProvider - it has its own state. Need to:
1. Either convert its completion state to use QuizSessionState
2. Or create adapter to pass matching-specific results

**Recommended approach:** Create QuizResultsData from matching state:
```dart
final sessionState = QuizSessionState(
  questions: _pairs.map((p) => QuizQuestion(
    studyItemId: p.id,
    term: p.term,
    definition: p.definition,
  )).toList(),
  answers: [/* create from attempts */],
  isComplete: true,
);
```

### Testing Patterns

**Results Screen Test:**
```dart
testWidgets('displays score correctly', (tester) async {
  final state = QuizSessionState(
    questions: testQuestions,
    answers: [
      QuizAnswer(questionIndex: 0, isCorrect: true, ...),
      QuizAnswer(questionIndex: 1, isCorrect: false, ...),
    ],
    isComplete: true,
  );

  await tester.pumpWidget(
    MaterialApp(
      home: QuizResultsScreen(
        studySetId: 1,
        resultsData: QuizResultsData(
          sessionState: state,
          quizType: QuizType.multipleChoice,
        ),
      ),
    ),
  );

  expect(find.text('1/2 correct'), findsOneWidget);
  expect(find.text('50%'), findsOneWidget);
});
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.7]
- [Source: lib/features/quiz/domain/models/quiz_session_state.dart]
- [Source: lib/features/quiz/domain/models/quiz_answer.dart]
- [Source: lib/features/quiz/domain/models/quiz_question.dart]
- [Source: lib/features/quiz/presentation/providers/quiz_session_provider.dart]
- [Source: lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart - pattern reference]
- [Source: lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart - pattern reference]
- [Source: lib/features/quiz/presentation/screens/matching_quiz_screen.dart - special case]
- [Source: lib/app/router.dart - routing configuration]

## Dev Agent Record / File List

### Files to Create
- `lib/features/quiz/presentation/screens/quiz_results_screen.dart`
- `lib/features/quiz/domain/models/quiz_results_data.dart`
- `test/features/quiz/presentation/screens/quiz_results_screen_test.dart`

### Files to Modify
- `lib/features/quiz/presentation/screens/flashcard_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart`
- `lib/features/quiz/presentation/screens/matching_quiz_screen.dart`
- `lib/app/router.dart`
- `lib/features/quiz/quiz.dart`
- `lib/features/quiz/domain/models/quiz_type.dart` (if needed for type enum)

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-03 | Story created with comprehensive dev notes | create-story workflow |

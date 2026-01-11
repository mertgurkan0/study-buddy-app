# Story 3.6: Implement Matching Pairs Quiz Type

Status: done

## Story

As a **user**,
I want **to complete matching pair exercises**,
So that **I can connect terms with definitions** (FR11).

## Acceptance Criteria

1. **Given** I start a Matching Pairs quiz
   **When** the game displays
   **Then** I see terms on one side and definitions on the other (shuffled)

2. **And** I can tap a term then tap a definition to match

3. **And** correct matches are visually confirmed and locked (FR14)

4. **And** incorrect matches shake and reset

5. **And** game completes when all pairs are matched

6. **And** time taken is optionally displayed

7. **And** results show how many attempts were needed

## Tasks / Subtasks

- [x] Task 1: Create MatchingStrategy implementing QuizStrategy (AC: 1)
  - [x] 1.1: Create `lib/features/quiz/data/strategies/matching_strategy.dart`
  - [x] 1.2: Implement `name` getter returning 'Matching Pairs'
  - [x] 1.3: Implement `generateQuestions()` - returns single "question" with all pairs
  - [x] 1.4: Store all term/definition pairs for matching in question's data
  - [x] 1.5: Implement `validateAnswer()` - checks if term matches definition

- [x] Task 2: Create MatchingQuizScreen with dual-column layout (AC: 1, 2)
  - [x] 2.1: Create `lib/features/quiz/presentation/screens/matching_quiz_screen.dart`
  - [x] 2.2: Display terms in left column (shuffled order)
  - [x] 2.3: Display definitions in right column (different shuffle order)
  - [x] 2.4: Use ConsumerStatefulWidget for game state management
  - [x] 2.5: Track selected term and selected definition in state

- [x] Task 3: Implement Selection and Matching Logic (AC: 2, 3, 4)
  - [x] 3.1: Tap term -> highlight as selected
  - [x] 3.2: Tap definition -> attempt match with selected term
  - [x] 3.3: Correct match: animate success, lock both items, change color to green
  - [x] 3.4: Incorrect match: shake animation, reset selection
  - [x] 3.5: Track matched pairs in state
  - [x] 3.6: Track attempts count for scoring

- [x] Task 4: Implement Locked State for Matched Pairs (AC: 3)
  - [x] 4.1: Matched pairs show check icon
  - [x] 4.2: Matched pairs are non-interactive (disabled)
  - [x] 4.3: Use green background for matched pairs
  - [x] 4.4: Add semanticLabels for accessibility

- [x] Task 5: Implement Timer and Completion (AC: 5, 6, 7)
  - [x] 5.1: Start timer when quiz begins
  - [x] 5.2: Stop timer when all pairs matched
  - [x] 5.3: Display elapsed time (optional - show on completion)
  - [x] 5.4: Detect completion when all pairs are matched
  - [x] 5.5: Calculate score based on attempts vs perfect score

- [x] Task 6: Connect QuizSetupScreen to MatchingQuizScreen (AC: 1)
  - [x] 6.1: Update `_startQuiz` in quiz_setup_screen.dart for matching case
  - [x] 6.2: Add route `/study-sets/:id/matching-quiz` to go_router
  - [x] 6.3: Pass studySetId to MatchingQuizScreen

- [x] Task 7: Implement Completion Screen (AC: 5, 7)
  - [x] 7.1: Show completion screen when all pairs matched
  - [x] 7.2: Display total attempts and time taken
  - [x] 7.3: Calculate and show "perfect match" bonus if no wrong attempts
  - [x] 7.4: Add Try Again and Done buttons
  - [x] 7.5: Show mascot with appropriate mood

- [x] Task 8: Write Comprehensive Tests
  - [x] 8.1: Test MatchingStrategy generates pairs correctly
  - [x] 8.2: Test MatchingQuizScreen renders terms and definitions
  - [x] 8.3: Test selection highlighting works
  - [x] 8.4: Test correct match locks pairs
  - [x] 8.5: Test incorrect match resets selection
  - [x] 8.6: Test completion detection
  - [x] 8.7: Test attempts counting
  - [x] 8.8: Run `flutter test` - all tests pass (466 tests)

## Dev Notes

### Previous Story Intelligence (Story 3-5)

Story 3-5 created the multiple choice quiz type with these patterns:

**Files created:**
- `lib/features/quiz/data/strategies/multiple_choice_strategy.dart`
- `lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart`

**Key learnings from Story 3-5:**
- Use `const` constructor for strategy classes for efficiency
- Cache strategy instance as `static const` in screen to avoid allocations
- Use `ConsumerStatefulWidget` when needing local state + Riverpod
- Quiz session initialization: call `notifier.start(items, strategy)` in `postFrameCallback`
- Add `semanticLabel` to feedback icons for accessibility
- Avoid unused state variables (caused analyzer warning)
- Options shuffling ensures variety

**Code review fixes applied:**
- Removed unused `_isCorrect` field to avoid analyzer warnings
- Fixed test to find visible options before tapping
- Removed dead while loop in strategy

### Story 3-1 Foundation

Story 3-1 established the quiz engine:
- **QuizStrategy abstract class** at `lib/features/quiz/data/strategies/quiz_strategy.dart`
- **QuizQuestion model** at `lib/features/quiz/domain/models/quiz_question.dart`
- **quizSessionProvider** at `lib/features/quiz/presentation/providers/quiz_session_provider.dart`
- **QuizSessionState** tracks: questions, currentQuestionIndex, answers, isComplete, correctAnswers

### Matching Pairs Specific Requirements

**This quiz type is fundamentally different from others:**
- Not sequential questions - it's a matching game
- All pairs displayed simultaneously
- User interaction: select term -> select definition -> check match
- State tracks: selected term, selected definition, matched pairs, attempts

**Game State Model:**
```dart
class MatchingGameState {
  final List<MatchingPair> pairs;
  final String? selectedTermId;
  final String? selectedDefinitionId;
  final Set<int> matchedPairIds;
  final int attempts;
  final DateTime startTime;

  bool get isComplete => matchedPairIds.length == pairs.length;
}

class MatchingPair {
  final int id;
  final String term;
  final String definition;
}
```

**UI Layout Pattern:**
```dart
Row(
  children: [
    // Left column - Terms
    Expanded(
      child: Column(
        children: terms.map((t) => _buildTermCard(t)).toList(),
      ),
    ),
    const SizedBox(width: 16),
    // Right column - Definitions
    Expanded(
      child: Column(
        children: definitions.map((d) => _buildDefinitionCard(d)).toList(),
      ),
    ),
  ],
)
```

**Selection States:**
```dart
// Default state
Container with theme.colorScheme.surface

// Selected (awaiting match)
Container with theme.colorScheme.primaryContainer
Border with theme.colorScheme.primary

// Matched (locked)
Container with theme.colorScheme.primaryContainer
Icon: Icons.check_circle
Non-interactive (onTap: null)

// Incorrect (shake animation)
Use AnimationController with ShakeAnimation
Reset after animation completes
```

**Shake Animation Pattern:**
```dart
class ShakeAnimation extends StatefulWidget {
  final Widget child;
  final bool shake;

  // Uses AnimationController with Transform.translate
  // Offset oscillates: 0 -> 10 -> -10 -> 10 -> -10 -> 0
  // Duration: ~400ms
}
```

**Timer Pattern:**
```dart
// Start timer in initState
_startTime = DateTime.now();

// Calculate elapsed on completion
final elapsed = DateTime.now().difference(_startTime);
final seconds = elapsed.inSeconds;
final minutes = seconds ~/ 60;
final displayTime = '${minutes}:${(seconds % 60).toString().padLeft(2, '0')}';
```

### Architecture Requirements

**File Structure - Add these files:**
```
lib/features/quiz/
├── data/
│   └── strategies/
│       ├── quiz_strategy.dart           # EXISTS - abstract interface
│       ├── flashcard_strategy.dart      # EXISTS - from Story 3-3
│       ├── fill_in_blank_strategy.dart  # EXISTS - from Story 3-4
│       ├── multiple_choice_strategy.dart # EXISTS - from Story 3-5
│       └── matching_strategy.dart        # NEW - matching pairs implementation
├── presentation/
│   ├── screens/
│   │   ├── quiz_setup_screen.dart       # EXISTS - modify _startQuiz
│   │   ├── flashcard_quiz_screen.dart   # EXISTS - from Story 3-3
│   │   ├── fill_in_blank_quiz_screen.dart  # EXISTS - from Story 3-4
│   │   ├── multiple_choice_quiz_screen.dart  # EXISTS - from Story 3-5
│   │   └── matching_quiz_screen.dart    # NEW - matching pairs quiz UI
│   └── widgets/
│       ├── flashcard_widget.dart        # EXISTS - from Story 3-3
│       └── shake_animation.dart         # NEW - optional helper widget
```

### Scoring Algorithm

```dart
// Perfect score: matched all pairs with no wrong attempts
// Each wrong attempt reduces score

int calculateScore(int totalPairs, int wrongAttempts) {
  // Base points: 10 per correct match
  final basePoints = totalPairs * 10;

  // Penalty: 2 points per wrong attempt
  final penalty = wrongAttempts * 2;

  // Bonus for perfect: +20 points
  final bonus = wrongAttempts == 0 ? 20 : 0;

  return max(0, basePoints - penalty + bonus);
}
```

### Testing Patterns

**Strategy Test:**
```dart
test('generates pairs from study items', () {
  final items = [/* test items */];
  final result = strategy.generateQuestions(items);
  // Verify pairs are created correctly
});
```

**Screen Test - Selection:**
```dart
testWidgets('tapping term selects it', (tester) async {
  await tester.pumpWidget(/* widget */);
  await tester.tap(find.text('Apple'));
  await tester.pump();
  // Verify selected state styling
});

testWidgets('matching correct pair locks both', (tester) async {
  // Tap term, tap correct definition
  // Verify both show matched state
});
```

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.6]
- [Source: lib/features/quiz/data/strategies/quiz_strategy.dart]
- [Source: lib/features/quiz/domain/models/quiz_question.dart]
- [Source: lib/features/quiz/presentation/screens/multiple_choice_quiz_screen.dart - pattern reference]
- [Source: lib/features/quiz/presentation/providers/quiz_session_provider.dart]
- [Source: lib/app/router.dart - routing configuration]
- [Source: _bmad-output/architecture.md - implementation patterns]

## Dev Agent Record / File List

### Files to Create
- `lib/features/quiz/data/strategies/matching_strategy.dart`
- `lib/features/quiz/presentation/screens/matching_quiz_screen.dart`
- `test/features/quiz/data/strategies/matching_strategy_test.dart`
- `test/features/quiz/presentation/screens/matching_quiz_screen_test.dart`

### Files to Modify
- `lib/app/router.dart` - Add matching-quiz route
- `lib/features/quiz/presentation/screens/quiz_setup_screen.dart` - Update _startQuiz
- `lib/features/quiz/quiz.dart` - Update barrel export

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-03 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-03 | Implementation complete - all 8 tasks done, 466 tests pass | dev-story workflow |
| 2026-01-03 | Code review: Fixed 4 issues (M1: missing test, M2: definition-first selection, L1: unused import, M4: score floor test), 469 tests pass | code-review workflow |

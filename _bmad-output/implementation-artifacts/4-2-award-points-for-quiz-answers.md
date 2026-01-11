# Story 4.2: Award Points for Quiz Answers

Status: done

## Story

As a **user**,
I want **to earn points (XP) for correct quiz answers**,
So that **I feel rewarded for studying**.

## Acceptance Criteria

1. **Given** I complete a quiz session
   **When** the quiz results screen displays
   **Then** RecordQuizResult use case is called with correct/total counts

2. **And** I earn 10 XP per correct answer

3. **And** bonus points (+5 XP) are awarded for perfect quiz scores (100% accuracy)

4. **And** points animation shows "+XX XP" briefly on results screen

5. **And** total points are updated in user_progress table via providers

6. **And** points persist after app restart

## Tasks / Subtasks

- [ ] Task 1: Integrate RecordQuizResult with Quiz Results Screen (AC: 1, 2, 3, 5, 6)
  - [ ] 1.1: Modify `lib/features/quiz/presentation/screens/quiz_results_screen.dart`
  - [ ] 1.2: Import gamification providers
  - [ ] 1.3: Call `userProgressNotifier.recordQuizResult()` when results screen loads
  - [ ] 1.4: Pass studySetId, correctAnswers, totalQuestions to use case
  - [ ] 1.5: Store returned pointsEarned for display

- [ ] Task 2: Display Points Earned Animation (AC: 4)
  - [ ] 2.1: Add pointsEarned state to results screen
  - [ ] 2.2: Create animated "+XX XP" widget
  - [ ] 2.3: Show animation when results load
  - [ ] 2.4: Use AnimatedOpacity or similar for fade-in effect

- [ ] Task 3: Update Results Screen UI (AC: 4)
  - [ ] 3.1: Add XP earned section to results display
  - [ ] 3.2: Show breakdown (e.g., "8 correct × 10 XP = 80 XP")
  - [ ] 3.3: Show bonus if perfect score ("+5 XP Perfect Bonus!")
  - [ ] 3.4: Style with celebratory colors (gold/yellow for XP)

- [ ] Task 4: Handle All Quiz Types
  - [ ] 4.1: Ensure multiple choice results call RecordQuizResult
  - [ ] 4.2: Ensure fill-in-blank results call RecordQuizResult
  - [ ] 4.3: Ensure matching pairs results call RecordQuizResult
  - [ ] 4.4: Ensure flashcard results call RecordQuizResult (if applicable)

- [ ] Task 5: Write Tests
  - [ ] 5.1: Test RecordQuizResult integration from results screen
  - [ ] 5.2: Test points display on results screen
  - [ ] 5.3: Test bonus points for perfect score
  - [ ] 5.4: Run `flutter test` - all tests pass

## Dev Notes

### Story 4-1 Already Implemented

The gamification foundation is complete from Story 4-1:

**RecordQuizResult use case** at `lib/features/gamification/domain/use_cases/record_quiz_result.dart`:
- Points calculation: 10 XP per correct, +5 bonus for perfect
- Returns `QuizResultSummary` with `pointsEarned`, `progress`, `session`

**GamificationRepository** at `lib/features/gamification/data/repositories/gamification_repository.dart`:
- `updatePoints(int points)` - adds points to total
- `updateStreak()` - calculates streak
- `recordSession()` - saves session history

**Providers** at `lib/features/gamification/presentation/providers/gamification_providers.dart`:
- `userProgressProvider` - AsyncNotifier with `recordQuizResult()` method
- `pointsProvider` - derived provider for easy points access
- `gamificationRepositoryProvider` - repository access

### Quiz Results Screen Location

The quiz results screen is at `lib/features/quiz/presentation/screens/quiz_results_screen.dart`.

Current navigation flow:
1. Quiz screens (multiple_choice, fill_in_blank, matching, flashcard) complete
2. Navigate to 'quiz-results' route with `QuizResultsData` extra
3. Results screen displays score, wrong answers, etc.

### Integration Pattern

```dart
class _QuizResultsScreenState extends ConsumerState<QuizResultsScreen> {
  int? _pointsEarned;
  bool _hasRecordedResult = false;

  @override
  void initState() {
    super.initState();
    _recordQuizResult();
  }

  Future<void> _recordQuizResult() async {
    if (_hasRecordedResult) return;
    _hasRecordedResult = true;

    final sessionState = widget.resultsData.sessionState;

    try {
      final summary = await ref.read(userProgressProvider.notifier).recordQuizResult(
        studySetId: widget.studySetId,
        correctAnswers: sessionState.correctAnswers,
        totalQuestions: sessionState.totalQuestions,
      );

      setState(() {
        _pointsEarned = summary.pointsEarned;
      });
    } catch (e) {
      // Handle error silently - don't block results display
      debugPrint('Failed to record quiz result: $e');
    }
  }
}
```

### Points Animation Widget

```dart
class PointsEarnedWidget extends StatefulWidget {
  final int points;
  final bool isPerfect;

  const PointsEarnedWidget({
    super.key,
    required this.points,
    this.isPerfect = false,
  });

  @override
  State<PointsEarnedWidget> createState() => _PointsEarnedWidgetState();
}

class _PointsEarnedWidgetState extends State<PointsEarnedWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _fadeAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: Column(
              children: [
                Text(
                  '+${widget.points} XP',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
                if (widget.isPerfect)
                  Text(
                    'Perfect Score Bonus!',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.amber.shade700,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}
```

### QuizResultsData Model

Located at `lib/features/quiz/domain/models/quiz_results_data.dart`:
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

### Flashcard Consideration

For flashcards, the "correct" count is based on self-reported "Got it" vs "Need practice". The results screen should still record the session and award points accordingly.

### File Structure After Changes

```
lib/features/quiz/
├── presentation/
│   ├── screens/
│   │   └── quiz_results_screen.dart  // MODIFY - add gamification integration
│   └── widgets/
│       └── points_earned_widget.dart // CREATE - animated XP display
```

### Testing Pattern

```dart
testWidgets('displays points earned after quiz', (tester) async {
  // Setup mock providers
  // Pump widget with results data
  // Verify "+XX XP" text appears
  // Verify "Perfect Score Bonus!" appears for 100% accuracy
});
```

### References

- [Source: lib/features/gamification/gamification.dart - Feature barrel]
- [Source: lib/features/gamification/presentation/providers/gamification_providers.dart - Providers]
- [Source: lib/features/gamification/domain/use_cases/record_quiz_result.dart - Use case]
- [Source: lib/features/quiz/presentation/screens/quiz_results_screen.dart - Results screen]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 4.2]
- [Source: _bmad-output/implementation-artifacts/4-1-implement-gamification-repository-and-use-cases.md - Previous story]

## Dev Agent Record / File List

### Files to Create
- `lib/features/quiz/presentation/widgets/points_earned_widget.dart`

### Files to Modify
- `lib/features/quiz/presentation/screens/quiz_results_screen.dart`

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created with comprehensive dev notes | create-story workflow |

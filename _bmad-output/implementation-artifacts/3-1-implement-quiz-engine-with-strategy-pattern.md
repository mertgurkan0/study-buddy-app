# Story 3.1: Implement Quiz Engine with Strategy Pattern

Status: done

## Story

As a **developer**,
I want **an extensible quiz engine using Strategy Pattern**,
So that **new quiz types can be added easily**.

## Acceptance Criteria

1. **Given** the architecture requires extensible quiz types
   **When** QuizEngine is implemented
   **Then** QuizType abstract interface defines: name, generateQuestions(), validateAnswer()

2. **And** QuizEngine accepts any QuizType implementation

3. **And** quizSessionProvider is available via Riverpod

4. **And** QuizSessionState tracks: currentQuestionIndex, totalQuestions, correctAnswers, answers list, isComplete

5. **And** QuizSessionNotifier manages quiz flow state (start, answer, next, complete)

## Tasks / Subtasks

- [x] Task 1: Create quiz domain models (AC: 1, 4)
  - [x] 1.1: Create `QuizQuestion` model with term, definition, options (for multiple choice)
  - [x] 1.2: Create `QuizAnswer` model with questionIndex, userAnswer, isCorrect, correctAnswer
  - [x] 1.3: Create `QuizSessionState` with currentQuestionIndex, questions, answers, isComplete
  - [x] 1.4: Create `QuizType` enum (flashcard, fillInBlank, multipleChoice, matching)

- [x] Task 2: Create QuizType abstract interface (AC: 1, 2)
  - [x] 2.1: Create abstract class `QuizStrategy` with name getter, generateQuestions(), validateAnswer()
  - [x] 2.2: Ensure interface supports all 4 quiz types (will be implemented in subsequent stories)

- [x] Task 3: Create QuizEngine class (AC: 2)
  - [x] 3.1: QuizEngine accepts a QuizStrategy and list of StudyItems
  - [x] 3.2: QuizEngine generates questions via strategy.generateQuestions()
  - [x] 3.3: QuizEngine validates answers via strategy.validateAnswer()
  - [x] 3.4: QuizEngine tracks session state

- [x] Task 4: Create Riverpod providers (AC: 3, 5)
  - [x] 4.1: Create `quizSessionProvider` as StateNotifierProvider
  - [x] 4.2: Create `QuizSessionNotifier` with start(), submitAnswer(), nextQuestion(), complete() methods
  - [x] 4.3: Notifier manages QuizSessionState transitions
  - [x] 4.4: Integrate with studyItemsProvider to get items for quiz

- [x] Task 5: Write comprehensive tests
  - [x] 5.1: Test QuizQuestion and QuizAnswer model creation
  - [x] 5.2: Test QuizSessionState initialization and transitions
  - [x] 5.3: Test QuizEngine with mock strategy
  - [x] 5.4: Test QuizSessionNotifier state management
  - [x] 5.5: Run `flutter test` - all 253 tests pass

## Dev Notes

### Architecture Requirements

**File Structure (from architecture.md):**
```
lib/features/quiz/
├── domain/
│   └── models/
│       ├── quiz_question.dart
│       ├── quiz_answer.dart
│       ├── quiz_session_state.dart
│       └── quiz_type.dart
├── data/
│   ├── quiz_engine.dart
│   └── strategies/
│       └── quiz_strategy.dart    # Abstract interface
└── presentation/
    └── providers/
        └── quiz_session_provider.dart
```

**Note:** This story creates the foundation. Individual quiz type strategies (FlashcardStrategy, FillInBlankStrategy, etc.) are implemented in Stories 3-3 through 3-6.

### Strategy Pattern Implementation

The Strategy Pattern allows different quiz behaviors to be selected at runtime:

```dart
/// Abstract strategy interface for quiz types
abstract class QuizStrategy {
  /// Display name for the quiz type
  String get name;

  /// Generate questions from study items
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit});

  /// Validate user's answer against correct answer
  bool validateAnswer(QuizQuestion question, String userAnswer);
}
```

### Quiz Domain Models

**QuizQuestion:**
```dart
@immutable
class QuizQuestion {
  const QuizQuestion({
    required this.studyItemId,
    required this.term,
    required this.definition,
    this.options, // For multiple choice
    required this.questionType,
  });

  final int studyItemId;
  final String term;
  final String definition;
  final List<String>? options;
  final QuizType questionType;
}
```

**QuizAnswer:**
```dart
@immutable
class QuizAnswer {
  const QuizAnswer({
    required this.questionIndex,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  final int questionIndex;
  final String userAnswer;
  final String correctAnswer;
  final bool isCorrect;
}
```

**QuizSessionState:**
```dart
@immutable
class QuizSessionState {
  const QuizSessionState({
    required this.questions,
    this.currentQuestionIndex = 0,
    this.answers = const [],
    this.isComplete = false,
  });

  final List<QuizQuestion> questions;
  final int currentQuestionIndex;
  final List<QuizAnswer> answers;
  final bool isComplete;

  int get totalQuestions => questions.length;
  int get correctAnswers => answers.where((a) => a.isCorrect).length;
  double get accuracy => totalQuestions > 0 ? correctAnswers / totalQuestions : 0;
  QuizQuestion? get currentQuestion =>
      currentQuestionIndex < questions.length ? questions[currentQuestionIndex] : null;

  QuizSessionState copyWith({...});
}
```

**QuizType enum:**
```dart
enum QuizType {
  flashcard,
  fillInBlank,
  multipleChoice,
  matching,
}
```

### QuizEngine Implementation

```dart
class QuizEngine {
  QuizEngine({
    required this.strategy,
    required this.items,
  });

  final QuizStrategy strategy;
  final List<StudyItem> items;

  List<QuizQuestion> generateQuestions({int? limit}) {
    return strategy.generateQuestions(items, limit: limit);
  }

  bool validateAnswer(QuizQuestion question, String userAnswer) {
    return strategy.validateAnswer(question, userAnswer);
  }
}
```

### Provider Pattern

```dart
/// Provider for current quiz session
final quizSessionProvider =
    StateNotifierProvider.autoDispose<QuizSessionNotifier, QuizSessionState?>((ref) {
  return QuizSessionNotifier(ref);
});

class QuizSessionNotifier extends StateNotifier<QuizSessionState?> {
  QuizSessionNotifier(this.ref) : super(null);

  final Ref ref;
  QuizEngine? _engine;

  /// Start a new quiz session
  void start({
    required List<StudyItem> items,
    required QuizStrategy strategy,
    int? questionLimit,
  }) {
    _engine = QuizEngine(strategy: strategy, items: items);
    final questions = _engine!.generateQuestions(limit: questionLimit);
    state = QuizSessionState(questions: questions);
  }

  /// Submit answer for current question
  void submitAnswer(String userAnswer) {
    if (state == null || _engine == null) return;
    final question = state!.currentQuestion;
    if (question == null) return;

    final isCorrect = _engine!.validateAnswer(question, userAnswer);
    final answer = QuizAnswer(
      questionIndex: state!.currentQuestionIndex,
      userAnswer: userAnswer,
      correctAnswer: question.term, // or definition depending on quiz type
      isCorrect: isCorrect,
    );

    state = state!.copyWith(
      answers: [...state!.answers, answer],
    );
  }

  /// Move to next question
  void nextQuestion() {
    if (state == null) return;
    final nextIndex = state!.currentQuestionIndex + 1;

    if (nextIndex >= state!.totalQuestions) {
      state = state!.copyWith(isComplete: true);
    } else {
      state = state!.copyWith(currentQuestionIndex: nextIndex);
    }
  }

  /// Reset the session
  void reset() {
    _engine = null;
    state = null;
  }
}
```

### Testing Approach

Create a mock strategy for testing:

```dart
class MockQuizStrategy implements QuizStrategy {
  @override
  String get name => 'Mock Quiz';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    return items.take(limit ?? items.length).map((item) => QuizQuestion(
      studyItemId: item.id,
      term: item.term,
      definition: item.definition,
      questionType: QuizType.flashcard,
    )).toList();
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    return userAnswer.toLowerCase().trim() == question.term.toLowerCase().trim();
  }
}
```

### Previous Story Learnings (from Epic 2)

- Use `@immutable` annotation on all domain models
- Implement `copyWith` for state classes
- Use `autoDispose` on providers when session-based
- Track state transitions carefully with comprehensive tests
- Use `const` constructors where possible
- Follow Result<T> pattern for repository methods (though not needed here as this is in-memory)

### Dependencies

This story depends on:
- `StudyItem` model from `lib/features/study_sets/domain/models/study_item.dart`

This story enables:
- Story 3-2: Quiz Setup Screen (uses quizSessionProvider)
- Stories 3-3 to 3-6: Individual quiz type implementations

### References

- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 3.1]
- [Source: _bmad-output/architecture.md#Quiz Engine Boundary]
- [Source: _bmad-output/architecture.md#Strategy Pattern]
- [Source: lib/features/study_sets/domain/models/study_item.dart]

## Dev Agent Record

### File List

**Created:**
- `lib/features/quiz/domain/models/quiz_type.dart` - QuizType enum (flashcard, fillInBlank, multipleChoice, matching)
- `lib/features/quiz/domain/models/quiz_question.dart` - QuizQuestion model with term, definition, options
- `lib/features/quiz/domain/models/quiz_answer.dart` - QuizAnswer model for tracking user responses
- `lib/features/quiz/domain/models/quiz_session_state.dart` - QuizSessionState with computed properties
- `lib/features/quiz/data/strategies/quiz_strategy.dart` - Abstract QuizStrategy interface
- `lib/features/quiz/data/quiz_engine.dart` - QuizEngine class using Strategy Pattern
- `lib/features/quiz/presentation/providers/quiz_session_provider.dart` - quizSessionProvider and QuizSessionNotifier
- `lib/features/quiz/quiz.dart` - Barrel export for quiz feature
- `test/features/quiz/domain/models/quiz_models_test.dart` - Tests for domain models
- `test/features/quiz/data/quiz_engine_test.dart` - Tests for QuizEngine
- `test/features/quiz/presentation/providers/quiz_session_provider_test.dart` - Tests for providers

**Modified:**
- None

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2025-12-29 | Story created with comprehensive dev notes | create-story workflow |
| 2026-01-02 | Implementation complete - all 5 tasks done, 253 tests pass | dev-story workflow |
| 2026-01-02 | Code review: Fixed AC3 naming, added File List, added barrel export | code-review workflow |

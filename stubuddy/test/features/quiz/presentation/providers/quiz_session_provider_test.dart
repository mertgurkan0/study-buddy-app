import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/strategies/quiz_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/quiz/presentation/providers/quiz_session_provider.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

/// Mock strategy for testing
class MockQuizStrategy implements QuizStrategy {
  @override
  String get name => 'Mock Quiz';

  @override
  List<QuizQuestion> generateQuestions(List<StudyItem> items, {int? limit}) {
    final itemsToUse = limit != null ? items.take(limit).toList() : items;
    return itemsToUse
        .map(
          (item) => QuizQuestion(
            studyItemId: item.id,
            term: item.term,
            definition: item.definition,
            questionType: QuizType.flashcard,
          ),
        )
        .toList();
  }

  @override
  bool validateAnswer(QuizQuestion question, String userAnswer) {
    return userAnswer.toLowerCase().trim() ==
        question.term.toLowerCase().trim();
  }
}

void main() {
  group('QuizSessionNotifier', () {
    late QuizSessionNotifier notifier;
    late List<StudyItem> testItems;
    late MockQuizStrategy mockStrategy;

    setUp(() {
      notifier = QuizSessionNotifier();
      mockStrategy = MockQuizStrategy();
      testItems = const [
        StudyItem(
          id: 1,
          studySetId: 1,
          term: 'Apple',
          definition: 'A red fruit',
        ),
        StudyItem(
          id: 2,
          studySetId: 1,
          term: 'Banana',
          definition: 'A yellow fruit',
        ),
        StudyItem(
          id: 3,
          studySetId: 1,
          term: 'Orange',
          definition: 'A citrus fruit',
        ),
      ];
    });

    test('initial state is null', () {
      expect(notifier.state, isNull);
    });

    test('start initializes quiz session', () {
      notifier.start(items: testItems, strategy: mockStrategy);

      expect(notifier.state, isNotNull);
      expect(notifier.state!.totalQuestions, 3);
      expect(notifier.state!.currentQuestionIndex, 0);
      expect(notifier.state!.isComplete, false);
    });

    test('start with limit creates limited questions', () {
      notifier.start(
        items: testItems,
        strategy: mockStrategy,
        questionLimit: 2,
      );

      expect(notifier.state!.totalQuestions, 2);
    });

    test('start with empty items does not create session', () {
      notifier.start(items: [], strategy: mockStrategy);

      expect(notifier.state, isNull);
    });

    test('submitAnswer records correct answer', () {
      notifier.start(items: testItems, strategy: mockStrategy);
      notifier.submitAnswer('Apple');

      expect(notifier.state!.answers.length, 1);
      expect(notifier.state!.answers[0].isCorrect, true);
      expect(notifier.state!.answers[0].userAnswer, 'Apple');
      expect(notifier.state!.answers[0].correctAnswer, 'Apple');
    });

    test('submitAnswer records incorrect answer', () {
      notifier.start(items: testItems, strategy: mockStrategy);
      notifier.submitAnswer('Wrong');

      expect(notifier.state!.answers.length, 1);
      expect(notifier.state!.answers[0].isCorrect, false);
      expect(notifier.state!.answers[0].userAnswer, 'Wrong');
    });

    test('submitAnswer does nothing when state is null', () {
      notifier.submitAnswer('Apple');
      expect(notifier.state, isNull);
    });

    test('nextQuestion advances to next question', () {
      notifier.start(items: testItems, strategy: mockStrategy);
      expect(notifier.state!.currentQuestionIndex, 0);

      notifier.nextQuestion();
      expect(notifier.state!.currentQuestionIndex, 1);

      notifier.nextQuestion();
      expect(notifier.state!.currentQuestionIndex, 2);
    });

    test('nextQuestion marks complete when no more questions', () {
      notifier.start(items: testItems, strategy: mockStrategy);

      notifier.nextQuestion(); // 0 -> 1
      notifier.nextQuestion(); // 1 -> 2
      notifier.nextQuestion(); // 2 -> complete

      expect(notifier.state!.isComplete, true);
    });

    test('nextQuestion does nothing when state is null', () {
      notifier.nextQuestion();
      expect(notifier.state, isNull);
    });

    test('complete marks session as complete', () {
      notifier.start(items: testItems, strategy: mockStrategy);
      expect(notifier.state!.isComplete, false);

      notifier.complete();
      expect(notifier.state!.isComplete, true);
    });

    test('complete does nothing when state is null', () {
      notifier.complete();
      expect(notifier.state, isNull);
    });

    test('reset clears the session', () {
      notifier.start(items: testItems, strategy: mockStrategy);
      expect(notifier.state, isNotNull);

      notifier.reset();
      expect(notifier.state, isNull);
    });

    test('full quiz flow works correctly', () {
      // Start quiz
      notifier.start(items: testItems, strategy: mockStrategy);
      expect(notifier.state!.currentQuestion!.term, 'Apple');

      // Answer first question correctly
      notifier.submitAnswer('Apple');
      expect(notifier.state!.correctAnswers, 1);

      // Move to next question
      notifier.nextQuestion();
      expect(notifier.state!.currentQuestion!.term, 'Banana');

      // Answer second question incorrectly
      notifier.submitAnswer('Wrong');
      expect(notifier.state!.correctAnswers, 1);

      // Move to next question
      notifier.nextQuestion();
      expect(notifier.state!.currentQuestion!.term, 'Orange');

      // Answer third question correctly
      notifier.submitAnswer('Orange');
      expect(notifier.state!.correctAnswers, 2);

      // Complete quiz
      notifier.nextQuestion();
      expect(notifier.state!.isComplete, true);
      expect(notifier.state!.answers.length, 3);
      expect(notifier.state!.accuracy, closeTo(0.667, 0.01));
    });
  });

  group('quizSessionProvider', () {
    test('provides QuizSessionNotifier', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final notifier = container.read(quizSessionProvider.notifier);
      expect(notifier, isA<QuizSessionNotifier>());
    });

    test('initial state is null', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final state = container.read(quizSessionProvider);
      expect(state, isNull);
    });

    test('state updates when notifier is used', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      const items = [
        StudyItem(
          id: 1,
          studySetId: 1,
          term: 'Test',
          definition: 'A test',
        ),
      ];

      container
          .read(quizSessionProvider.notifier)
          .start(items: items, strategy: MockQuizStrategy());

      final state = container.read(quizSessionProvider);
      expect(state, isNotNull);
      expect(state!.totalQuestions, 1);
    });
  });
}

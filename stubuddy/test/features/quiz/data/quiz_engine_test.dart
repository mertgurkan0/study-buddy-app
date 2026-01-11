import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/quiz_engine.dart';
import 'package:stubuddy/features/quiz/data/strategies/quiz_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

/// Mock strategy for testing the quiz engine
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
  group('QuizEngine', () {
    late MockQuizStrategy mockStrategy;
    late List<StudyItem> testItems;

    setUp(() {
      mockStrategy = MockQuizStrategy();
      testItems = [
        const StudyItem(
          id: 1,
          studySetId: 1,
          term: 'Apple',
          definition: 'A red fruit',
        ),
        const StudyItem(
          id: 2,
          studySetId: 1,
          term: 'Banana',
          definition: 'A yellow fruit',
        ),
        const StudyItem(
          id: 3,
          studySetId: 1,
          term: 'Orange',
          definition: 'A citrus fruit',
        ),
      ];
    });

    test('creates with strategy and items', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);

      expect(engine.strategy, equals(mockStrategy));
      expect(engine.items, equals(testItems));
    });

    test('generates questions using strategy', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      expect(questions.length, 3);
      expect(questions[0].term, 'Apple');
      expect(questions[1].term, 'Banana');
      expect(questions[2].term, 'Orange');
    });

    test('generates limited questions when limit specified', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions(limit: 2);

      expect(questions.length, 2);
      expect(questions[0].term, 'Apple');
      expect(questions[1].term, 'Banana');
    });

    test('validates correct answer', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      final isCorrect = engine.validateAnswer(questions[0], 'Apple');
      expect(isCorrect, true);
    });

    test('validates incorrect answer', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      final isCorrect = engine.validateAnswer(questions[0], 'Banana');
      expect(isCorrect, false);
    });

    test('validates answer case-insensitively', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      expect(engine.validateAnswer(questions[0], 'apple'), true);
      expect(engine.validateAnswer(questions[0], 'APPLE'), true);
      expect(engine.validateAnswer(questions[0], 'ApPlE'), true);
    });

    test('validates answer with trimmed whitespace', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      expect(engine.validateAnswer(questions[0], '  Apple  '), true);
      expect(engine.validateAnswer(questions[0], '\tApple\n'), true);
    });

    test('generates questions with correct study item IDs', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      expect(questions[0].studyItemId, 1);
      expect(questions[1].studyItemId, 2);
      expect(questions[2].studyItemId, 3);
    });

    test('generates questions with correct definitions', () {
      final engine = QuizEngine(strategy: mockStrategy, items: testItems);
      final questions = engine.generateQuestions();

      expect(questions[0].definition, 'A red fruit');
      expect(questions[1].definition, 'A yellow fruit');
      expect(questions[2].definition, 'A citrus fruit');
    });

    test('returns empty list when no items provided', () {
      final engine = QuizEngine(strategy: mockStrategy, items: []);
      final questions = engine.generateQuestions();

      expect(questions, isEmpty);
    });
  });

  group('MockQuizStrategy', () {
    test('name returns Mock Quiz', () {
      final strategy = MockQuizStrategy();
      expect(strategy.name, 'Mock Quiz');
    });

    test('generates flashcard type questions', () {
      final strategy = MockQuizStrategy();
      const items = [
        StudyItem(
          id: 1,
          studySetId: 1,
          term: 'Test',
          definition: 'A test item',
        ),
      ];

      final questions = strategy.generateQuestions(items);

      expect(questions[0].questionType, QuizType.flashcard);
    });
  });
}

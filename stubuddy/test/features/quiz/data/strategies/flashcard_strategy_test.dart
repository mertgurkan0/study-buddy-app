import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/strategies/flashcard_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

void main() {
  group('FlashcardStrategy', () {
    late FlashcardStrategy strategy;

    setUp(() {
      strategy = FlashcardStrategy();
    });

    const testItems = [
      StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
      StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
      StudyItem(id: 3, studySetId: 1, term: 'Cherry', definition: 'A small red fruit'),
      StudyItem(id: 4, studySetId: 1, term: 'Date', definition: 'A sweet fruit'),
    ];

    test('name returns Flashcards', () {
      expect(strategy.name, 'Flashcards');
    });

    group('generateQuestions', () {
      test('returns empty list for empty items', () {
        final questions = strategy.generateQuestions([]);
        expect(questions, isEmpty);
      });

      test('generates questions for all items', () {
        final questions = strategy.generateQuestions(testItems);
        expect(questions.length, testItems.length);
      });

      test('respects limit parameter', () {
        final questions = strategy.generateQuestions(testItems, limit: 2);
        expect(questions.length, 2);
      });

      test('limit larger than items returns all items', () {
        final questions = strategy.generateQuestions(testItems, limit: 10);
        expect(questions.length, testItems.length);
      });

      test('questions have correct type', () {
        final questions = strategy.generateQuestions(testItems);
        for (final question in questions) {
          expect(question.questionType, QuizType.flashcard);
        }
      });

      test('questions contain term and definition from items', () {
        final questions = strategy.generateQuestions(testItems);

        // Verify all terms and definitions are present (order may be shuffled)
        final terms = questions.map((q) => q.term).toSet();
        final definitions = questions.map((q) => q.definition).toSet();

        for (final item in testItems) {
          expect(terms, contains(item.term));
          expect(definitions, contains(item.definition));
        }
      });

      test('questions have correct studyItemId', () {
        final questions = strategy.generateQuestions(testItems);

        final itemIds = testItems.map((i) => i.id).toSet();
        for (final question in questions) {
          expect(itemIds, contains(question.studyItemId));
        }
      });

      test('questions do not have options (null)', () {
        final questions = strategy.generateQuestions(testItems);
        for (final question in questions) {
          expect(question.options, isNull);
        }
      });
    });

    group('validateAnswer', () {
      late QuizQuestion testQuestion;

      setUp(() {
        testQuestion = const QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.flashcard,
        );
      });

      test('returns true for "correct" answer', () {
        expect(strategy.validateAnswer(testQuestion, 'correct'), isTrue);
      });

      test('returns true for "CORRECT" (case insensitive)', () {
        expect(strategy.validateAnswer(testQuestion, 'CORRECT'), isTrue);
      });

      test('returns true for "Correct" (mixed case)', () {
        expect(strategy.validateAnswer(testQuestion, 'Correct'), isTrue);
      });

      test('returns false for "incorrect" answer', () {
        expect(strategy.validateAnswer(testQuestion, 'incorrect'), isFalse);
      });

      test('returns false for empty answer', () {
        expect(strategy.validateAnswer(testQuestion, ''), isFalse);
      });

      test('returns false for random answer', () {
        expect(strategy.validateAnswer(testQuestion, 'random'), isFalse);
      });
    });
  });
}

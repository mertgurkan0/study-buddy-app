import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/strategies/fill_in_blank_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

void main() {
  group('FillInBlankStrategy', () {
    late FillInBlankStrategy strategy;

    setUp(() {
      strategy = const FillInBlankStrategy();
    });

    group('name', () {
      test('returns "Fill in the Blank"', () {
        expect(strategy.name, equals('Fill in the Blank'));
      });
    });

    group('generateQuestions', () {
      test('returns empty list for empty items', () {
        final questions = strategy.generateQuestions([]);
        expect(questions, isEmpty);
      });

      test('generates questions for all items', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
          StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
          StudyItem(id: 3, studySetId: 1, term: 'Cherry', definition: 'A small red fruit'),
        ];

        final questions = strategy.generateQuestions(items);

        expect(questions.length, equals(3));
      });

      test('applies limit when specified', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
          StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
          StudyItem(id: 3, studySetId: 1, term: 'Cherry', definition: 'A small red fruit'),
          StudyItem(id: 4, studySetId: 1, term: 'Date', definition: 'A sweet fruit'),
        ];

        final questions = strategy.generateQuestions(items, limit: 2);

        expect(questions.length, equals(2));
      });

      test('returns all items when limit exceeds items count', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
          StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
        ];

        final questions = strategy.generateQuestions(items, limit: 10);

        expect(questions.length, equals(2));
      });

      test('shuffles items for randomization', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
          StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
          StudyItem(id: 3, studySetId: 1, term: 'Cherry', definition: 'A small red fruit'),
          StudyItem(id: 4, studySetId: 1, term: 'Date', definition: 'A sweet fruit'),
          StudyItem(id: 5, studySetId: 1, term: 'Elderberry', definition: 'A dark berry'),
        ];

        // Generate multiple times and check if order varies
        final orders = <String>[];
        for (var i = 0; i < 10; i++) {
          final questions = strategy.generateQuestions(items);
          final order = questions.map((q) => q.studyItemId).join(',');
          orders.add(order);
        }

        // With 5 items and 10 runs, we should see some variation
        final uniqueOrders = orders.toSet();
        expect(uniqueOrders.length, greaterThan(1));
      });

      test('generates questions with correct type', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
        ];

        final questions = strategy.generateQuestions(items);

        expect(questions.first.questionType, equals(QuizType.fillInBlank));
      });

      test('sets term as the answer', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
        ];

        final questions = strategy.generateQuestions(items);

        expect(questions.first.term, equals('Apple'));
      });

      test('sets definition as the clue/prompt', () {
        const items = [
          StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
        ];

        final questions = strategy.generateQuestions(items);

        expect(questions.first.definition, equals('A red fruit'));
      });

      test('preserves study item id', () {
        const items = [
          StudyItem(id: 42, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
        ];

        final questions = strategy.generateQuestions(items);

        expect(questions.first.studyItemId, equals(42));
      });
    });

    group('validateAnswer', () {
      test('returns true for exact match', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, 'Apple'), isTrue);
      });

      test('returns true for case-insensitive match', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, 'apple'), isTrue);
        expect(strategy.validateAnswer(question, 'APPLE'), isTrue);
        expect(strategy.validateAnswer(question, 'ApPlE'), isTrue);
      });

      test('returns true with leading/trailing whitespace', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, '  Apple  '), isTrue);
        expect(strategy.validateAnswer(question, '\tApple\n'), isTrue);
      });

      test('returns false for incorrect answer', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, 'Banana'), isFalse);
      });

      test('returns false for partial match', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, 'App'), isFalse);
      });

      test('returns false for empty answer', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A red fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, ''), isFalse);
      });

      test('handles multi-word terms correctly', () {
        const question = QuizQuestion(
          studyItemId: 1,
          term: 'Red Apple',
          definition: 'A type of fruit',
          questionType: QuizType.fillInBlank,
        );

        expect(strategy.validateAnswer(question, 'Red Apple'), isTrue);
        expect(strategy.validateAnswer(question, 'red apple'), isTrue);
        expect(strategy.validateAnswer(question, 'Red'), isFalse);
      });
    });
  });
}

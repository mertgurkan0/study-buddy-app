import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/strategies/matching_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

void main() {
  group('MatchingStrategy', () {
    const strategy = MatchingStrategy();

    final testItems = [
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
        term: 'Cherry',
        definition: 'A small red fruit',
      ),
      const StudyItem(
        id: 4,
        studySetId: 1,
        term: 'Date',
        definition: 'A sweet fruit',
      ),
      const StudyItem(
        id: 5,
        studySetId: 1,
        term: 'Elderberry',
        definition: 'A purple berry',
      ),
    ];

    group('name', () {
      test('returns Matching Pairs', () {
        expect(strategy.name, 'Matching Pairs');
      });
    });

    group('generateQuestions', () {
      test('returns empty list for empty items', () {
        final questions = strategy.generateQuestions([]);
        expect(questions, isEmpty);
      });

      test('generates questions for all items when no limit', () {
        final questions = strategy.generateQuestions(testItems);
        expect(questions.length, testItems.length);
      });

      test('respects limit parameter', () {
        final questions = strategy.generateQuestions(testItems, limit: 3);
        expect(questions.length, 3);
      });

      test('generates questions with matching type', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.questionType, QuizType.matching);
        }
      });

      test('each question contains term and definition', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.term, isNotEmpty);
          expect(q.definition, isNotEmpty);
        }
      });

      test('questions preserve term-definition pairs', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          // Find the original item
          final sourceItem = testItems.firstWhere(
            (i) => i.id == q.studyItemId,
          );
          expect(q.term, sourceItem.term);
          expect(q.definition, sourceItem.definition);
        }
      });

      test('questions have no options (matching does not use options)', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.options, isNull);
        }
      });

      test('questions contain unique study item IDs', () {
        final questions = strategy.generateQuestions(testItems);
        final ids = questions.map((q) => q.studyItemId).toSet();
        expect(ids.length, questions.length);
      });
    });

    group('validateAnswer', () {
      test('returns true for correct definition match', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(
          strategy.validateAnswer(question, question.definition),
          isTrue,
        );
      });

      test('returns false for incorrect definition', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(
          strategy.validateAnswer(question, 'Wrong definition'),
          isFalse,
        );
      });

      test('returns false for empty answer', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(strategy.validateAnswer(question, ''), isFalse);
      });

      test('is case-sensitive for exact matching', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        // Definitions are case-sensitive
        expect(
          strategy.validateAnswer(question, question.definition.toLowerCase()),
          isFalse,
        );
      });
    });

    group('validateMatch', () {
      test('returns true when term and definition IDs match', () {
        expect(strategy.validateMatch(1, 1), isTrue);
        expect(strategy.validateMatch(5, 5), isTrue);
      });

      test('returns false when term and definition IDs differ', () {
        expect(strategy.validateMatch(1, 2), isFalse);
        expect(strategy.validateMatch(3, 5), isFalse);
      });
    });
  });
}

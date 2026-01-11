import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/data/strategies/multiple_choice_strategy.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';

void main() {
  group('MultipleChoiceStrategy', () {
    const strategy = MultipleChoiceStrategy();

    final testItems = [
      const StudyItem(id: 1, studySetId: 1, term: 'Apple', definition: 'A red fruit'),
      const StudyItem(id: 2, studySetId: 1, term: 'Banana', definition: 'A yellow fruit'),
      const StudyItem(id: 3, studySetId: 1, term: 'Cherry', definition: 'A small red fruit'),
      const StudyItem(id: 4, studySetId: 1, term: 'Date', definition: 'A sweet fruit'),
      const StudyItem(id: 5, studySetId: 1, term: 'Elderberry', definition: 'A purple berry'),
    ];

    group('name', () {
      test('returns Multiple Choice', () {
        expect(strategy.name, 'Multiple Choice');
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

      test('generates questions with multipleChoice type', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.questionType, QuizType.multipleChoice);
        }
      });

      test('generates exactly 4 options per question', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.options?.length, 4);
        }
      });

      test('options contain correct answer', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          expect(q.options, contains(q.term));
        }
      });

      test('distractors are unique and different from correct answer', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          final options = q.options!;
          // Check all options are unique
          expect(options.toSet().length, options.length);
          // Check correct answer appears exactly once
          expect(options.where((o) => o == q.term).length, 1);
        }
      });

      test('distractors are from other items in the set', () {
        final questions = strategy.generateQuestions(testItems);
        final allTerms = testItems.map((i) => i.term).toSet();

        for (final q in questions) {
          for (final option in q.options!) {
            expect(allTerms, contains(option));
          }
        }
      });

      test('options are shuffled (correct not always first)', () {
        // Run multiple times and check if correct answer position varies
        var positionZeroCount = 0;
        const runs = 20;

        for (var i = 0; i < runs; i++) {
          final questions = strategy.generateQuestions(testItems);
          for (final q in questions) {
            if (q.options!.first == q.term) {
              positionZeroCount++;
            }
          }
        }

        // With 4 options and random shuffling, correct answer should be
        // at position 0 roughly 25% of the time. With 20 runs * 5 questions = 100 checks,
        // we'd expect ~25 at position 0. If always first, would be 100.
        // Allow some variance but ensure it's not always first
        expect(positionZeroCount, lessThan(runs * testItems.length));
      });

      test('handles fewer than 4 items gracefully', () {
        final fewItems = testItems.take(3).toList();
        final questions = strategy.generateQuestions(fewItems);

        // Should still generate questions
        expect(questions, isNotEmpty);

        // Options may have fewer than 4 distractors
        for (final q in questions) {
          expect(q.options, isNotNull);
          expect(q.options!.length, lessThanOrEqualTo(4));
          expect(q.options, contains(q.term));
        }
      });

      test('question definition matches source item', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          final sourceItem = testItems.firstWhere((i) => i.id == q.studyItemId);
          expect(q.definition, sourceItem.definition);
        }
      });

      test('question term matches source item', () {
        final questions = strategy.generateQuestions(testItems);
        for (final q in questions) {
          final sourceItem = testItems.firstWhere((i) => i.id == q.studyItemId);
          expect(q.term, sourceItem.term);
        }
      });
    });

    group('validateAnswer', () {
      test('returns true for correct answer', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(strategy.validateAnswer(question, question.term), isTrue);
      });

      test('returns false for incorrect answer', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(strategy.validateAnswer(question, 'Wrong Answer'), isFalse);
      });

      test('validates exact match (case-sensitive)', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;

        // Multiple choice uses exact match since user taps a button
        expect(strategy.validateAnswer(question, question.term), isTrue);
        // If term is "Apple", lowercase should fail
        if (question.term != question.term.toLowerCase()) {
          expect(
            strategy.validateAnswer(question, question.term.toLowerCase()),
            isFalse,
          );
        }
      });

      test('returns false for empty answer', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        expect(strategy.validateAnswer(question, ''), isFalse);
      });

      test('returns false for distractor option', () {
        final questions = strategy.generateQuestions(testItems);
        final question = questions.first;
        final distractors = question.options!.where((o) => o != question.term);

        for (final distractor in distractors) {
          expect(strategy.validateAnswer(question, distractor), isFalse);
        }
      });
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_answer.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_session_state.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';

void main() {
  group('QuizType', () {
    test('has all expected values', () {
      expect(QuizType.values.length, 4);
      expect(QuizType.values, contains(QuizType.flashcard));
      expect(QuizType.values, contains(QuizType.fillInBlank));
      expect(QuizType.values, contains(QuizType.multipleChoice));
      expect(QuizType.values, contains(QuizType.matching));
    });
  });

  group('QuizQuestion', () {
    test('creates with required fields', () {
      const question = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      expect(question.studyItemId, 1);
      expect(question.term, 'Apple');
      expect(question.definition, 'A fruit');
      expect(question.questionType, QuizType.flashcard);
      expect(question.options, isNull);
    });

    test('creates with options for multiple choice', () {
      const question = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.multipleChoice,
        options: ['Apple', 'Banana', 'Orange', 'Grape'],
      );

      expect(question.options, isNotNull);
      expect(question.options!.length, 4);
      expect(question.options, contains('Apple'));
    });

    test('equality works correctly', () {
      const question1 = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      const question2 = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      const question3 = QuizQuestion(
        studyItemId: 2,
        term: 'Banana',
        definition: 'A yellow fruit',
        questionType: QuizType.flashcard,
      );

      expect(question1, equals(question2));
      expect(question1, isNot(equals(question3)));
    });

    test('hashCode is consistent with equality', () {
      const question1 = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      const question2 = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      expect(question1.hashCode, equals(question2.hashCode));
    });

    test('toString returns readable format', () {
      const question = QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      );

      expect(question.toString(), contains('studyItemId: 1'));
      expect(question.toString(), contains('term: Apple'));
    });
  });

  group('QuizAnswer', () {
    test('creates with required fields', () {
      const answer = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      expect(answer.questionIndex, 0);
      expect(answer.userAnswer, 'Apple');
      expect(answer.correctAnswer, 'Apple');
      expect(answer.isCorrect, true);
    });

    test('equality works correctly', () {
      const answer1 = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      const answer2 = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      const answer3 = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Banana',
        correctAnswer: 'Apple',
        isCorrect: false,
      );

      expect(answer1, equals(answer2));
      expect(answer1, isNot(equals(answer3)));
    });

    test('hashCode is consistent with equality', () {
      const answer1 = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      const answer2 = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      expect(answer1.hashCode, equals(answer2.hashCode));
    });

    test('toString returns readable format', () {
      const answer = QuizAnswer(
        questionIndex: 0,
        userAnswer: 'Apple',
        correctAnswer: 'Apple',
        isCorrect: true,
      );

      expect(answer.toString(), contains('questionIndex: 0'));
      expect(answer.toString(), contains('isCorrect: true'));
    });
  });

  group('QuizSessionState', () {
    final testQuestions = [
      const QuizQuestion(
        studyItemId: 1,
        term: 'Apple',
        definition: 'A fruit',
        questionType: QuizType.flashcard,
      ),
      const QuizQuestion(
        studyItemId: 2,
        term: 'Banana',
        definition: 'A yellow fruit',
        questionType: QuizType.flashcard,
      ),
      const QuizQuestion(
        studyItemId: 3,
        term: 'Orange',
        definition: 'A citrus fruit',
        questionType: QuizType.flashcard,
      ),
    ];

    test('creates with default values', () {
      final state = QuizSessionState(questions: testQuestions);

      expect(state.questions.length, 3);
      expect(state.currentQuestionIndex, 0);
      expect(state.answers, isEmpty);
      expect(state.isComplete, false);
    });

    test('totalQuestions returns correct count', () {
      final state = QuizSessionState(questions: testQuestions);
      expect(state.totalQuestions, 3);
    });

    test('correctAnswers counts correct answers', () {
      final state = QuizSessionState(
        questions: testQuestions,
        answers: const [
          QuizAnswer(
            questionIndex: 0,
            userAnswer: 'Apple',
            correctAnswer: 'Apple',
            isCorrect: true,
          ),
          QuizAnswer(
            questionIndex: 1,
            userAnswer: 'Orange',
            correctAnswer: 'Banana',
            isCorrect: false,
          ),
          QuizAnswer(
            questionIndex: 2,
            userAnswer: 'Orange',
            correctAnswer: 'Orange',
            isCorrect: true,
          ),
        ],
      );

      expect(state.correctAnswers, 2);
    });

    test('accuracy calculates correct percentage', () {
      final state = QuizSessionState(
        questions: testQuestions,
        answers: const [
          QuizAnswer(
            questionIndex: 0,
            userAnswer: 'Apple',
            correctAnswer: 'Apple',
            isCorrect: true,
          ),
          QuizAnswer(
            questionIndex: 1,
            userAnswer: 'Orange',
            correctAnswer: 'Banana',
            isCorrect: false,
          ),
          QuizAnswer(
            questionIndex: 2,
            userAnswer: 'Orange',
            correctAnswer: 'Orange',
            isCorrect: true,
          ),
        ],
      );

      // 2 correct out of 3 = 66.7%
      expect(state.accuracy, closeTo(0.667, 0.01));
    });

    test('accuracy returns 0 when no questions', () {
      const state = QuizSessionState(questions: []);
      expect(state.accuracy, 0.0);
    });

    test('currentQuestion returns correct question', () {
      final state = QuizSessionState(
        questions: testQuestions,
        currentQuestionIndex: 1,
      );

      expect(state.currentQuestion, equals(testQuestions[1]));
      expect(state.currentQuestion!.term, 'Banana');
    });

    test('currentQuestion returns null when index out of bounds', () {
      final state = QuizSessionState(
        questions: testQuestions,
        currentQuestionIndex: 5,
      );

      expect(state.currentQuestion, isNull);
    });

    test('hasMoreQuestions returns correct value', () {
      final state1 = QuizSessionState(
        questions: testQuestions,
        currentQuestionIndex: 0,
      );
      expect(state1.hasMoreQuestions, true);

      final state2 = QuizSessionState(
        questions: testQuestions,
        currentQuestionIndex: 2,
      );
      expect(state2.hasMoreQuestions, false);
    });

    test('copyWith creates copy with updated fields', () {
      final state = QuizSessionState(questions: testQuestions);

      final updatedState = state.copyWith(
        currentQuestionIndex: 1,
        isComplete: true,
      );

      expect(updatedState.currentQuestionIndex, 1);
      expect(updatedState.isComplete, true);
      expect(updatedState.questions, equals(testQuestions));
    });

    test('copyWith preserves original values when not specified', () {
      final state = QuizSessionState(
        questions: testQuestions,
        currentQuestionIndex: 1,
      );

      final updatedState = state.copyWith(isComplete: true);

      expect(updatedState.currentQuestionIndex, 1);
      expect(updatedState.questions, equals(testQuestions));
    });

    test('equality works correctly', () {
      final state1 = QuizSessionState(questions: testQuestions);
      final state2 = QuizSessionState(questions: testQuestions);

      expect(state1, equals(state2));
    });

    test('toString returns readable format', () {
      final state = QuizSessionState(questions: testQuestions);

      expect(state.toString(), contains('questions: 3'));
      expect(state.toString(), contains('currentQuestionIndex: 0'));
    });
  });
}

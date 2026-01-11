import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_answer.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_question.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_results_data.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_session_state.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/quiz/presentation/screens/quiz_results_screen.dart';
import 'package:stubuddy/shared/widgets/stu_mascot.dart';

void main() {
  group('QuizResultsScreen', () {
    // Helper to create test questions
    List<QuizQuestion> createTestQuestions(int count) {
      return List.generate(
        count,
        (i) => QuizQuestion(
          studyItemId: i + 1,
          term: 'Term ${i + 1}',
          definition: 'Definition ${i + 1}',
          questionType: QuizType.multipleChoice,
        ),
      );
    }

    // Helper to create test answers
    List<QuizAnswer> createTestAnswers({
      required int correctCount,
      required int wrongCount,
    }) {
      final answers = <QuizAnswer>[];

      // Add correct answers
      for (int i = 0; i < correctCount; i++) {
        answers.add(QuizAnswer(
          questionIndex: i,
          userAnswer: 'Term ${i + 1}',
          correctAnswer: 'Term ${i + 1}',
          isCorrect: true,
        ));
      }

      // Add wrong answers
      for (int i = 0; i < wrongCount; i++) {
        final idx = correctCount + i;
        answers.add(QuizAnswer(
          questionIndex: idx,
          userAnswer: 'Wrong Answer',
          correctAnswer: 'Term ${idx + 1}',
          isCorrect: false,
        ));
      }

      return answers;
    }

    Widget buildTestWidget({
      required QuizSessionState sessionState,
      required QuizType quizType,
      int studySetId = 1,
    }) {
      final resultsData = QuizResultsData(
        sessionState: sessionState,
        quizType: quizType,
      );

      return ProviderScope(
        child: MaterialApp.router(
        routerConfig: GoRouter(
          initialLocation: '/quiz-results',
          routes: [
            GoRoute(
              path: '/quiz-results',
              builder: (context, state) => QuizResultsScreen(
                studySetId: studySetId,
                resultsData: resultsData,
              ),
            ),
            GoRoute(
              path: '/study-sets/:id',
              name: 'study-set-detail',
              builder: (context, state) => const Scaffold(
                body: Text('Study Set Detail'),
              ),
            ),
            GoRoute(
              path: '/flashcard-quiz/:id',
              name: 'flashcard-quiz',
              builder: (context, state) => const Scaffold(
                body: Text('Flashcard Quiz'),
              ),
            ),
            GoRoute(
              path: '/fill-in-blank-quiz/:id',
              name: 'fill-in-blank-quiz',
              builder: (context, state) => const Scaffold(
                body: Text('Fill In Blank Quiz'),
              ),
            ),
            GoRoute(
              path: '/multiple-choice-quiz/:id',
              name: 'multiple-choice-quiz',
              builder: (context, state) => const Scaffold(
                body: Text('Multiple Choice Quiz'),
              ),
            ),
            GoRoute(
              path: '/matching-quiz/:id',
              name: 'matching-quiz',
              builder: (context, state) => const Scaffold(
                body: Text('Matching Quiz'),
              ),
            ),
          ],
        ),
        ),
      );
    }

    testWidgets('displays score correctly', (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 8, wrongCount: 2);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      expect(find.text('8/10 correct'), findsOneWidget);
    });

    testWidgets('displays percentage accuracy', (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 8, wrongCount: 2);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      expect(find.text('80%'), findsOneWidget);
    });

    testWidgets('displays wrong items list', (tester) async {
      final questions = createTestQuestions(5);
      final answers = createTestAnswers(correctCount: 3, wrongCount: 2);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 5,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Should show "Items to Review (2)"
      expect(find.text('Items to Review (2)'), findsOneWidget);
    });

    testWidgets('wrong items show correct answer', (tester) async {
      final questions = createTestQuestions(2);
      final answers = [
        const QuizAnswer(
          questionIndex: 0,
          userAnswer: 'My Wrong Answer',
          correctAnswer: 'Term 1',
          isCorrect: false,
        ),
        const QuizAnswer(
          questionIndex: 1,
          userAnswer: 'Term 2',
          correctAnswer: 'Term 2',
          isCorrect: true,
        ),
      ];

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 2,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Should show user's wrong answer
      expect(find.text('Your answer: My Wrong Answer'), findsOneWidget);
      // Should show correct answer
      expect(find.text('Correct: Term 1'), findsOneWidget);
    });

    testWidgets('Try Again button navigates to quiz', (tester) async {
      final questions = createTestQuestions(4);
      final answers = createTestAnswers(correctCount: 4, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 4,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.flashcard,
      ));

      // Tap Try Again button
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // Should navigate to flashcard quiz
      expect(find.text('Flashcard Quiz'), findsOneWidget);
    });

    testWidgets('Done button navigates back', (tester) async {
      final questions = createTestQuestions(4);
      final answers = createTestAnswers(correctCount: 4, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 4,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
        studySetId: 42,
      ));

      // Tap Done button
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();

      // Should navigate to study set detail
      expect(find.text('Study Set Detail'), findsOneWidget);
    });

    testWidgets('mascot shows celebrating mood for good scores (>=80%)',
        (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 8, wrongCount: 2);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Find mascot and verify mood
      final mascot = tester.widget<StuMascot>(find.byType(StuMascot));
      expect(mascot.mood, equals(StuMascotMood.celebrating));
    });

    testWidgets('mascot shows thinking mood for poor scores (<80%)',
        (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 5, wrongCount: 5);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Find mascot and verify mood
      final mascot = tester.widget<StuMascot>(find.byType(StuMascot));
      expect(mascot.mood, equals(StuMascotMood.thinking));
    });

    testWidgets('perfect score shows congratulations message', (tester) async {
      final questions = createTestQuestions(5);
      final answers = createTestAnswers(correctCount: 5, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 5,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Should show perfect score message
      expect(find.text('Perfect! No mistakes!'), findsOneWidget);
      expect(find.text('You got every answer correct.'), findsOneWidget);

      // Should not show "Items to Review"
      expect(find.textContaining('Items to Review'), findsNothing);
    });

    testWidgets('displays Great Job! for high scores', (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 9, wrongCount: 1);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      expect(find.text('Great Job!'), findsOneWidget);
    });

    testWidgets('displays Keep Practicing! for low scores', (tester) async {
      final questions = createTestQuestions(10);
      final answers = createTestAnswers(correctCount: 3, wrongCount: 7);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 10,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      expect(find.text('Keep Practicing!'), findsOneWidget);
    });

    testWidgets('has Quiz Complete title in app bar', (tester) async {
      final questions = createTestQuestions(4);
      final answers = createTestAnswers(correctCount: 4, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 4,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      expect(find.text('Quiz Complete'), findsOneWidget);
    });

    testWidgets('Try Again navigates to correct quiz type for fill-in-blank',
        (tester) async {
      final questions = createTestQuestions(4);
      final answers = createTestAnswers(correctCount: 4, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 4,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.fillInBlank,
      ));

      // Tap Try Again button
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // Should navigate to fill-in-blank quiz
      expect(find.text('Fill In Blank Quiz'), findsOneWidget);
    });

    testWidgets('Try Again navigates to correct quiz type for matching',
        (tester) async {
      final questions = createTestQuestions(4);
      final answers = createTestAnswers(correctCount: 4, wrongCount: 0);

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 4,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.matching,
      ));

      // Tap Try Again button
      await tester.tap(find.text('Try Again'));
      await tester.pumpAndSettle();

      // Should navigate to matching quiz
      expect(find.text('Matching Quiz'), findsOneWidget);
    });

    testWidgets('wrong item card shows definition for context', (tester) async {
      final questions = [
        const QuizQuestion(
          studyItemId: 1,
          term: 'Apple',
          definition: 'A round fruit that is red or green',
          questionType: QuizType.multipleChoice,
        ),
      ];
      final answers = [
        const QuizAnswer(
          questionIndex: 0,
          userAnswer: 'Orange',
          correctAnswer: 'Apple',
          isCorrect: false,
        ),
      ];

      final sessionState = QuizSessionState(
        questions: questions,
        currentQuestionIndex: 1,
        answers: answers,
        isComplete: true,
      );

      await tester.pumpWidget(buildTestWidget(
        sessionState: sessionState,
        quizType: QuizType.multipleChoice,
      ));

      // Should show the definition for context
      expect(find.text('A round fruit that is red or green'), findsOneWidget);
    });
  });
}

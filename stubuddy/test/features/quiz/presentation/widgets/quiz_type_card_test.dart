import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/quiz/presentation/widgets/quiz_type_card.dart';

void main() {
  group('QuizTypeCard', () {
    testWidgets('displays quiz type name', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Flashcards'), findsOneWidget);
    });

    testWidgets('displays quiz type description', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Flip cards to review'), findsOneWidget);
    });

    testWidgets('displays quiz type icon', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.flip), findsOneWidget);
    });

    testWidgets('shows check icon when selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: true,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('does not show check icon when not selected', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.byIcon(Icons.check_circle), findsNothing);
    });

    testWidgets('calls onTap when tapped', (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.flashcard,
              isSelected: false,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      await tester.tap(find.byType(QuizTypeCard));
      expect(tapped, isTrue);
    });

    testWidgets('displays correct info for fill in blank type', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.fillInBlank,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Fill in the Blank'), findsOneWidget);
      expect(find.text('Type the answer'), findsOneWidget);
      expect(find.byIcon(Icons.edit), findsOneWidget);
    });

    testWidgets('displays correct info for multiple choice type', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.multipleChoice,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Multiple Choice'), findsOneWidget);
      expect(find.text('Choose the correct answer'), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
    });

    testWidgets('displays correct info for matching type', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: QuizTypeCard(
              type: QuizType.matching,
              isSelected: false,
              onTap: () {},
            ),
          ),
        ),
      );

      expect(find.text('Matching Pairs'), findsOneWidget);
      expect(find.text('Match terms to definitions'), findsOneWidget);
      expect(find.byIcon(Icons.compare_arrows), findsOneWidget);
    });
  });

  group('QuizTypeExtension', () {
    test('displayName returns correct values', () {
      expect(QuizType.flashcard.displayName, 'Flashcards');
      expect(QuizType.fillInBlank.displayName, 'Fill in the Blank');
      expect(QuizType.multipleChoice.displayName, 'Multiple Choice');
      expect(QuizType.matching.displayName, 'Matching Pairs');
    });

    test('description returns correct values', () {
      expect(QuizType.flashcard.description, 'Flip cards to review');
      expect(QuizType.fillInBlank.description, 'Type the answer');
      expect(QuizType.multipleChoice.description, 'Choose the correct answer');
      expect(QuizType.matching.description, 'Match terms to definitions');
    });

    test('icon returns correct values', () {
      expect(QuizType.flashcard.icon, Icons.flip);
      expect(QuizType.fillInBlank.icon, Icons.edit);
      expect(QuizType.multipleChoice.icon, Icons.radio_button_checked);
      expect(QuizType.matching.icon, Icons.compare_arrows);
    });
  });
}

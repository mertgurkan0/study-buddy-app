import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/presentation/widgets/flashcard_widget.dart';

void main() {
  group('FlashcardWidget', () {
    const testFrontText = 'Apple';
    const testBackText = 'A red fruit';

    Widget buildTestWidget({
      bool isFlipped = false,
      VoidCallback? onFlip,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 300,
              height: 400,
              child: FlashcardWidget(
                frontText: testFrontText,
                backText: testBackText,
                isFlipped: isFlipped,
                onFlip: onFlip,
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('displays front text when not flipped', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text(testFrontText), findsOneWidget);
      expect(find.text('TERM'), findsOneWidget);
    });

    testWidgets('displays TERM label on front', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('TERM'), findsOneWidget);
    });

    testWidgets('displays tap to flip hint on front', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Tap to flip'), findsOneWidget);
    });

    testWidgets('displays back text when flipped', (tester) async {
      await tester.pumpWidget(buildTestWidget(isFlipped: true));
      await tester.pumpAndSettle();

      expect(find.text(testBackText), findsOneWidget);
      expect(find.text('DEFINITION'), findsOneWidget);
    });

    testWidgets('displays DEFINITION label on back', (tester) async {
      await tester.pumpWidget(buildTestWidget(isFlipped: true));
      await tester.pumpAndSettle();

      expect(find.text('DEFINITION'), findsOneWidget);
    });

    testWidgets('displays tap to flip back hint on back', (tester) async {
      await tester.pumpWidget(buildTestWidget(isFlipped: true));
      await tester.pumpAndSettle();

      expect(find.text('Tap to flip back'), findsOneWidget);
    });

    testWidgets('calls onFlip when tapped', (tester) async {
      var flipCalled = false;

      await tester.pumpWidget(
        buildTestWidget(
          onFlip: () => flipCalled = true,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byType(FlashcardWidget));
      await tester.pump();

      expect(flipCalled, isTrue);
    });

    testWidgets('animates flip when isFlipped changes to true', (tester) async {
      await tester.pumpWidget(buildTestWidget(isFlipped: false));
      await tester.pumpAndSettle();

      // Verify front is showing
      expect(find.text(testFrontText), findsOneWidget);

      // Rebuild with flipped state
      await tester.pumpWidget(buildTestWidget(isFlipped: true));

      // Pump partway through animation
      await tester.pump(const Duration(milliseconds: 200));

      // Complete animation
      await tester.pumpAndSettle();

      // Verify back is showing
      expect(find.text(testBackText), findsOneWidget);
    });

    testWidgets('animates flip when isFlipped changes to false', (tester) async {
      await tester.pumpWidget(buildTestWidget(isFlipped: true));
      await tester.pumpAndSettle();

      // Verify back is showing
      expect(find.text(testBackText), findsOneWidget);

      // Rebuild with unflipped state
      await tester.pumpWidget(buildTestWidget(isFlipped: false));

      // Complete animation
      await tester.pumpAndSettle();

      // Verify front is showing
      expect(find.text(testFrontText), findsOneWidget);
    });

    testWidgets('renders Card widget', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(Card), findsOneWidget);
    });

    testWidgets('does not call onFlip during animation', (tester) async {
      var flipCount = 0;

      await tester.pumpWidget(
        buildTestWidget(
          onFlip: () => flipCount++,
        ),
      );
      await tester.pumpAndSettle();

      // First tap starts animation
      await tester.tap(find.byType(FlashcardWidget));
      await tester.pump(const Duration(milliseconds: 100));

      // Tap during animation should be ignored
      await tester.tap(find.byType(FlashcardWidget));
      await tester.pump(const Duration(milliseconds: 100));

      // Only one flip should have been triggered
      expect(flipCount, 1);
    });

    testWidgets('handles long text with scrolling', (tester) async {
      final longText = 'A ' * 100 + 'very long definition that should scroll';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 300,
                height: 400,
                child: FlashcardWidget(
                  frontText: testFrontText,
                  backText: longText,
                  isFlipped: true,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Long text should be present and scrollable
      expect(find.byType(SingleChildScrollView), findsOneWidget);
    });
  });
}

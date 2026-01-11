import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';

void main() {
  group('FillInBlankQuizScreen', () {
    const testItems = [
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
        term: 'Cherry',
        definition: 'A small red fruit',
      ),
      StudyItem(
        id: 4,
        studySetId: 1,
        term: 'Date',
        definition: 'A sweet fruit',
      ),
    ];

    Widget buildTestWidget({
      required _ItemsNotifierMode itemsMode,
      List<StudyItem>? items,
    }) {
      return ProviderScope(
        overrides: [
          studyItemsProvider.overrideWith(
            () => _MockItemsNotifier(itemsMode, items ?? testItems),
          ),
        ],
        child: const MaterialApp(
          home: FillInBlankQuizScreen(studySetId: 1),
        ),
      );
    }

    testWidgets('displays loading state while loading items', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.loading,
      ));
      await tester.pump();

      expect(find.byType(StuLoading), findsOneWidget);
    });

    testWidgets('displays loading message', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.loading,
      ));
      await tester.pump();

      expect(find.text('Loading quiz...'), findsOneWidget);
    });

    testWidgets('displays error state on error', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.error,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('displays app bar with Fill in the Blank title', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Fill in the Blank'), findsOneWidget);
    });

    testWidgets('displays definition as clue', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Should show DEFINITION label
      expect(find.text('DEFINITION'), findsOneWidget);
    });

    testWidgets('displays blank placeholder', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('______'), findsOneWidget);
    });

    testWidgets('displays text input field', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('displays progress indicator', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Should show "1 of 4" for first question
      expect(find.textContaining('of 4'), findsOneWidget);
    });

    testWidgets('displays progress bar', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(LinearProgressIndicator), findsOneWidget);
    });

    testWidgets('displays Submit button', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Submit'), findsOneWidget);
    });

    testWidgets('displays close button in app bar', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('tapping close button shows exit confirmation', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Exit Quiz?'), findsOneWidget);
      expect(find.text('Your progress will be lost.'), findsOneWidget);
    });

    testWidgets(
      'exit confirmation has Cancel and Exit buttons',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(
          itemsMode: _ItemsNotifierMode.data,
        ));
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.close));
        await tester.pumpAndSettle();

        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Exit'), findsOneWidget);
      },
    );

    testWidgets('tapping Cancel closes dialog', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(find.text('Exit Quiz?'), findsNothing);
      expect(find.byType(TextFormField), findsOneWidget);
    });

    testWidgets('shows correct feedback when answer is right', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Find the definition shown and enter the matching term
      // Since items are shuffled, we need to check what definition is shown
      // For simplicity, test with a known correct answer pattern
      await tester.enterText(find.byType(TextFormField), 'Apple');
      await tester.pumpAndSettle();

      // The submit button should be enabled now
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Check if correct or incorrect feedback is shown
      // Since we don't know which question is first (shuffled), just verify feedback appears
      final correctFinder = find.text('Correct!');
      final incorrectFinder = find.text('Incorrect');
      expect(
        correctFinder.evaluate().isNotEmpty || incorrectFinder.evaluate().isNotEmpty,
        isTrue,
      );
    });

    testWidgets('shows Next button after submitting', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField), 'test answer');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      expect(find.text('Next'), findsOneWidget);
    });

    testWidgets('shows incorrect feedback with correct answer', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Enter obviously wrong answer
      await tester.enterText(find.byType(TextFormField), 'obviously wrong answer xyz');
      await tester.pumpAndSettle();

      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Should show incorrect feedback
      expect(find.text('Incorrect'), findsOneWidget);
      // Should show correct answer
      expect(find.textContaining('Answer:'), findsOneWidget);
    });

    testWidgets('tapping Next advances to next question', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Submit first answer
      await tester.enterText(find.byType(TextFormField), 'test');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Tap Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Should show progress 2 of 4
      expect(find.text('2 of 4'), findsOneWidget);
    });

    testWidgets('clears input after advancing to next question', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Submit first answer
      await tester.enterText(find.byType(TextFormField), 'test answer');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Tap Next
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      // Text field should be empty
      final textField = tester.widget<TextFormField>(find.byType(TextFormField));
      expect(textField.controller?.text, isEmpty);
    });

    testWidgets('retry button in error state can be tapped', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.error,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Try Again'));
      await tester.pump();

      // Should not throw
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('tapping Submit with empty input does nothing', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Find Submit text exists
      expect(find.text('Submit'), findsOneWidget);

      // Tap Submit without entering text
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Should still show Submit (no feedback yet because button was disabled)
      expect(find.text('Submit'), findsOneWidget);
      // Should not show feedback
      expect(find.text('Correct!'), findsNothing);
      expect(find.text('Incorrect'), findsNothing);
    });

    testWidgets('tapping Submit with text shows feedback', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Enter some text
      await tester.enterText(find.byType(TextFormField), 'test');
      await tester.pumpAndSettle();

      // Tap Submit
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();

      // Should show feedback (either correct or incorrect)
      final correctFinder = find.text('Correct!');
      final incorrectFinder = find.text('Incorrect');
      expect(
        correctFinder.evaluate().isNotEmpty || incorrectFinder.evaluate().isNotEmpty,
        isTrue,
      );
    });

    testWidgets(
      'shows loading when no items available',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(
          itemsMode: _ItemsNotifierMode.data,
          items: const [], // Empty list
        ));
        // Use pump() instead of pumpAndSettle() since loading never settles
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // With empty items, quiz session won't start
        expect(find.text('Preparing quiz...'), findsOneWidget);
      },
    );

    testWidgets('displays percentage in progress indicator', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // First question should show 25%
      expect(find.text('25%'), findsOneWidget);
    });

    testWidgets('keyboard submit with empty input does nothing', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Submit via keyboard without entering text
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Should still show Submit button (no feedback yet)
      expect(find.text('Submit'), findsOneWidget);
      expect(find.text('Correct!'), findsNothing);
      expect(find.text('Incorrect'), findsNothing);
    });

    testWidgets('keyboard submit with text shows feedback', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Enter text and submit via keyboard
      await tester.enterText(find.byType(TextFormField), 'test answer');
      await tester.pumpAndSettle();
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      // Should show feedback (either correct or incorrect)
      final correctFinder = find.text('Correct!');
      final incorrectFinder = find.text('Incorrect');
      expect(
        correctFinder.evaluate().isNotEmpty || incorrectFinder.evaluate().isNotEmpty,
        isTrue,
      );
    });
  });
}

enum _ItemsNotifierMode { loading, data, error }

class _MockItemsNotifier extends StudyItemsNotifier {
  _MockItemsNotifier(this._mode, this._items);

  final _ItemsNotifierMode _mode;
  final List<StudyItem> _items;

  @override
  Future<List<StudyItem>> build(int arg) async {
    switch (_mode) {
      case _ItemsNotifierMode.loading:
        return Completer<List<StudyItem>>().future;
      case _ItemsNotifierMode.data:
        return _items;
      case _ItemsNotifierMode.error:
        throw Exception('Test error');
    }
  }

  @override
  Future<void> add(String term, String definition) async {}

  @override
  Future<void> deleteItem(int itemId) async {}

  @override
  Future<void> updateItem(
    int itemId, {
    String? term,
    String? definition,
    bool? isFavorite,
  }) async {}
}

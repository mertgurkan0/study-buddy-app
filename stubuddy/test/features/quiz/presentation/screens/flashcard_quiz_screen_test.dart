import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/presentation/screens/flashcard_quiz_screen.dart';
import 'package:stubuddy/features/quiz/presentation/widgets/flashcard_widget.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';

void main() {
  group('FlashcardQuizScreen', () {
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
          home: FlashcardQuizScreen(studySetId: 1),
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

      expect(find.text('Loading flashcards...'), findsOneWidget);
    });

    testWidgets('displays error state on error', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.error,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('displays app bar with Flashcards title', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Flashcards'), findsOneWidget);
    });

    testWidgets('displays flashcard widget when quiz starts', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.byType(FlashcardWidget), findsOneWidget);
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

    testWidgets('displays tap instruction when card not flipped', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('Tap the card to reveal the definition'),
        findsOneWidget,
      );
    });

    testWidgets(
      'does not show action buttons when card not flipped',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(
          itemsMode: _ItemsNotifierMode.data,
        ));
        await tester.pumpAndSettle();

        expect(find.text('Got It'), findsNothing);
        expect(find.text('Need Practice'), findsNothing);
      },
    );

    testWidgets('shows action buttons after card is flipped', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Tap card to flip
      await tester.tap(find.byType(FlashcardWidget));
      await tester.pumpAndSettle();

      expect(find.text('Got It'), findsOneWidget);
      expect(find.text('Need Practice'), findsOneWidget);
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
      expect(find.byType(FlashcardWidget), findsOneWidget);
    });

    testWidgets(
      'tapping Got It advances to next card',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(
          itemsMode: _ItemsNotifierMode.data,
        ));
        await tester.pumpAndSettle();

        // Flip card
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();

        // Tap Got It
        await tester.tap(find.text('Got It'));
        await tester.pumpAndSettle();

        // Should show next card (progress updates)
        expect(find.text('2 of 4'), findsOneWidget);
      },
    );

    testWidgets(
      'tapping Need Practice advances to next card',
      (tester) async {
        await tester.pumpWidget(buildTestWidget(
          itemsMode: _ItemsNotifierMode.data,
        ));
        await tester.pumpAndSettle();

        // Flip card
        await tester.tap(find.byType(FlashcardWidget));
        await tester.pumpAndSettle();

        // Tap Need Practice
        await tester.tap(find.text('Need Practice'));
        await tester.pumpAndSettle();

        // Should show next card (progress updates)
        expect(find.text('2 of 4'), findsOneWidget);
      },
    );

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

    testWidgets('card resets to unflipped after answering', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Flip card
      await tester.tap(find.byType(FlashcardWidget));
      await tester.pumpAndSettle();

      // Tap Got It
      await tester.tap(find.text('Got It'));
      await tester.pumpAndSettle();

      // Next card should not be flipped - instruction visible
      expect(
        find.text('Tap the card to reveal the definition'),
        findsOneWidget,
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
        // Shows loading state since !_isInitialized && items.isEmpty
        expect(find.text('Preparing flashcards...'), findsOneWidget);
      },
    );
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

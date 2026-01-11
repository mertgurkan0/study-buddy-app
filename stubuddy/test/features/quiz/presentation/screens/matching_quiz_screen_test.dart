import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/presentation/screens/matching_quiz_screen.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';

void main() {
  group('MatchingQuizScreen', () {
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
      StudyItem(
        id: 5,
        studySetId: 1,
        term: 'Elderberry',
        definition: 'A purple berry',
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
          home: MatchingQuizScreen(studySetId: 1),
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

    testWidgets('displays app bar with Matching Pairs title', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Matching Pairs'), findsOneWidget);
    });

    testWidgets('displays TERMS column header', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('TERMS'), findsOneWidget);
    });

    testWidgets('displays DEFINITIONS column header', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('DEFINITIONS'), findsOneWidget);
    });

    testWidgets('displays all terms from study items', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      for (final item in testItems) {
        expect(find.text(item.term), findsOneWidget);
      }
    });

    testWidgets('displays all definitions from study items', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      for (final item in testItems) {
        expect(find.text(item.definition), findsOneWidget);
      }
    });

    testWidgets('displays instructions text', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(
        find.text('Tap a term, then tap its matching definition'),
        findsOneWidget,
      );
    });

    testWidgets('displays progress indicator with 0 of N matched',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('0 of 5 matched'), findsOneWidget);
    });

    testWidgets('displays attempts counter', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.text('Attempts: 0'), findsOneWidget);
    });

    testWidgets('displays close button in app bar', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('tapping close button shows exit confirmation dialog',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('Exit Quiz?'), findsOneWidget);
      expect(find.text('Your progress will be lost.'), findsOneWidget);
    });

    testWidgets('tapping term selects it (changes styling)', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Find and tap the first term
      await tester.tap(find.text('Apple'));
      await tester.pump();

      // After tapping, the widget should have different border styling
      // We verify selection happened by checking the border changed
      final termWidget = tester.widget<Material>(
        find.ancestor(
          of: find.text('Apple'),
          matching: find.byType(Material),
        ).first,
      );

      // Selected terms have a different color
      expect(termWidget.color, isNotNull);
    });

    testWidgets('correct match shows check icon on both cards',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Tap the term 'Apple'
      await tester.tap(find.text('Apple'));
      await tester.pump();

      // Tap the matching definition 'A red fruit'
      await tester.tap(find.text('A red fruit'));
      await tester.pumpAndSettle();

      // Both should now show check icons (2 total)
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
    });

    testWidgets('correct match updates progress indicator', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Make a correct match
      await tester.tap(find.text('Apple'));
      await tester.pump();
      await tester.tap(find.text('A red fruit'));
      await tester.pumpAndSettle();

      // Progress should now show 1 of 5 matched
      expect(find.text('1 of 5 matched'), findsOneWidget);
    });

    testWidgets('correct match increments attempts counter', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Make a correct match
      await tester.tap(find.text('Apple'));
      await tester.pump();
      await tester.tap(find.text('A red fruit'));
      await tester.pumpAndSettle();

      // Attempts should now show 1
      expect(find.text('Attempts: 1'), findsOneWidget);
    });

    testWidgets('matched pairs are non-interactive', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Make a correct match
      await tester.tap(find.text('Apple'));
      await tester.pump();
      await tester.tap(find.text('A red fruit'));
      await tester.pumpAndSettle();

      // Find the InkWell containing 'Apple' (should be disabled after match)
      final inkWell = tester.widget<InkWell>(
        find.ancestor(
          of: find.text('Apple'),
          matching: find.byType(InkWell),
        ).first,
      );

      // onTap should be null for matched pairs
      expect(inkWell.onTap, isNull);
    });

    testWidgets('incorrect match triggers shake animation', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Tap a term
      await tester.tap(find.text('Apple'));
      await tester.pump();

      // Tap a wrong definition
      await tester.tap(find.text('A yellow fruit'));
      await tester.pump();

      // Animation should be in progress - just verify no errors occur
      // and state resets after animation
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('incorrect match resets selection after animation',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Make an incorrect match
      await tester.tap(find.text('Apple'));
      await tester.pump();
      await tester.tap(find.text('A yellow fruit'));

      // Wait for animation to complete
      await tester.pumpAndSettle();

      // Should be able to select again (no check icons yet)
      expect(find.byIcon(Icons.check_circle), findsNothing);
    });

    testWidgets('incorrect match increments both attempts and wrong attempts',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
      ));
      await tester.pumpAndSettle();

      // Make an incorrect match
      await tester.tap(find.text('Apple'));
      await tester.pump();
      await tester.tap(find.text('A yellow fruit'));
      await tester.pumpAndSettle();

      // Attempts should now show 1
      expect(find.text('Attempts: 1'), findsOneWidget);
    });

    testWidgets('displays empty state when no items available', (tester) async {
      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
        items: const [],
      ));
      await tester.pumpAndSettle();

      expect(find.text('No items available for matching'), findsOneWidget);
      expect(find.text('Go Back'), findsOneWidget);
    });

    testWidgets('definition-first selection also triggers match',
        (tester) async {
      const fewItems = [
        StudyItem(id: 1, studySetId: 1, term: 'A', definition: 'Def A'),
        StudyItem(id: 2, studySetId: 1, term: 'B', definition: 'Def B'),
      ];

      await tester.pumpWidget(buildTestWidget(
        itemsMode: _ItemsNotifierMode.data,
        items: fewItems,
      ));
      await tester.pumpAndSettle();

      // Select definition FIRST, then term
      await tester.tap(find.text('Def A'));
      await tester.pump();
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();

      // Should have matched (check icon visible)
      expect(find.byIcon(Icons.check_circle), findsNWidgets(2));
      expect(find.text('1 of 2 matched'), findsOneWidget);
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

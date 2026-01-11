import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/quiz/domain/models/quiz_type.dart';
import 'package:stubuddy/features/quiz/presentation/screens/quiz_setup_screen.dart';
import 'package:stubuddy/features/quiz/presentation/widgets/quiz_type_card.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';
import 'package:stubuddy/shared/widgets/stu_mascot.dart';

void main() {
  group('QuizSetupScreen', () {
    const testItemsEnough = [
      StudyItem(id: 1, studySetId: 1, term: 'Term 1', definition: 'Def 1'),
      StudyItem(id: 2, studySetId: 1, term: 'Term 2', definition: 'Def 2'),
      StudyItem(id: 3, studySetId: 1, term: 'Term 3', definition: 'Def 3'),
      StudyItem(id: 4, studySetId: 1, term: 'Term 4', definition: 'Def 4'),
    ];

    const testItemsNotEnough = [
      StudyItem(id: 1, studySetId: 1, term: 'Term 1', definition: 'Def 1'),
      StudyItem(id: 2, studySetId: 1, term: 'Term 2', definition: 'Def 2'),
    ];

    Widget buildTestWidget({
      required _StudySetNotifierMode studySetMode,
      required _ItemsNotifierMode itemsMode,
      List<StudyItem>? items,
    }) {
      return ProviderScope(
        overrides: [
          studySetProvider.overrideWith(
            () => _MockStudySetNotifier(studySetMode),
          ),
          studyItemsProvider.overrideWith(
            () => _MockItemsNotifier(itemsMode, items ?? testItemsEnough),
          ),
        ],
        child: const MaterialApp(
          home: QuizSetupScreen(studySetId: 1),
        ),
      );
    }

    testWidgets('displays study set title in app bar', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Biology 101'), findsOneWidget);
    });

    testWidgets('displays loading state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.loading,
          itemsMode: _ItemsNotifierMode.loading,
        ),
      );

      await tester.pump();

      expect(find.byType(StuLoading), findsOneWidget);
    });

    testWidgets('displays item count when enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          items: testItemsEnough,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('4 items available'), findsOneWidget);
    });

    testWidgets('displays all four quiz type options', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuizTypeCard), findsNWidgets(4));
      expect(find.text('Flashcards'), findsOneWidget);
      expect(find.text('Fill in the Blank'), findsOneWidget);
      expect(find.text('Multiple Choice'), findsOneWidget);
      expect(find.text('Matching Pairs'), findsOneWidget);
    });

    testWidgets('flashcards is selected by default', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Find the QuizTypeCard for flashcards and verify it's selected
      final flashcardCard = tester.widget<QuizTypeCard>(
        find.byWidgetPredicate(
          (widget) => widget is QuizTypeCard && widget.type == QuizType.flashcard,
        ),
      );
      expect(flashcardCard.isSelected, isTrue);
    });

    testWidgets('tapping quiz type card changes selection', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Tap on Multiple Choice card
      await tester.tap(find.text('Multiple Choice'));
      await tester.pumpAndSettle();

      // Verify Multiple Choice is now selected
      final multipleChoiceCard = tester.widget<QuizTypeCard>(
        find.byWidgetPredicate(
          (widget) => widget is QuizTypeCard && widget.type == QuizType.multipleChoice,
        ),
      );
      expect(multipleChoiceCard.isSelected, isTrue);

      // Verify Flashcards is no longer selected
      final flashcardCard = tester.widget<QuizTypeCard>(
        find.byWidgetPredicate(
          (widget) => widget is QuizTypeCard && widget.type == QuizType.flashcard,
        ),
      );
      expect(flashcardCard.isSelected, isFalse);
    });

    testWidgets('displays Start Quiz button when enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Find Start Quiz text
      final startQuizFinder = find.text('Start Quiz');
      expect(startQuizFinder, findsOneWidget);

      // Also find the play_arrow icon which is part of the button
      expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    });

    testWidgets('shows minimum items warning when not enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          items: testItemsNotEnough,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Add at least 4 items to start a quiz'), findsOneWidget);
      expect(find.text('You need 2 more items'), findsOneWidget);
    });

    testWidgets('shows mascot with thinking mood when not enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          items: testItemsNotEnough,
        ),
      );
      await tester.pumpAndSettle();

      final mascot = tester.widget<StuMascot>(find.byType(StuMascot));
      expect(mascot.mood, equals(StuMascotMood.thinking));
    });

    testWidgets('does not show quiz type selection when not enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          items: testItemsNotEnough,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(QuizTypeCard), findsNothing);
      expect(find.text('Start Quiz'), findsNothing);
    });

    testWidgets('shows Go Back button when not enough items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          items: testItemsNotEnough,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Go Back'), findsOneWidget);
    });

    testWidgets('displays error state with retry button', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.error,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('retry button is tappable in error state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.error,
        ),
      );
      await tester.pumpAndSettle();

      // Tap retry button - should not throw
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      // Button should still be present (invalidate triggers rebuild)
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('Go Back button navigates back when tapped', (tester) async {
      // Track if pop was called
      var didPop = false;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            studySetProvider.overrideWith(
              () => _MockStudySetNotifier(_StudySetNotifierMode.data),
            ),
            studyItemsProvider.overrideWith(
              () => _MockItemsNotifier(_ItemsNotifierMode.data, testItemsNotEnough),
            ),
          ],
          child: MaterialApp(
            home: Navigator(
              onPopPage: (route, result) {
                didPop = true;
                return route.didPop(result);
              },
              pages: const [
                MaterialPage(child: Scaffold(body: Text('Previous'))),
                MaterialPage(child: QuizSetupScreen(studySetId: 1)),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap Go Back button
      await tester.tap(find.text('Go Back'));
      await tester.pumpAndSettle();

      expect(didPop, isTrue);
    });

  });
}

enum _StudySetNotifierMode { loading, data, error }
enum _ItemsNotifierMode { loading, data, error }

/// Mock notifier for study set.
class _MockStudySetNotifier extends StudySetNotifier {
  _MockStudySetNotifier(this._mode);

  final _StudySetNotifierMode _mode;

  @override
  Future<StudySet> build(int arg) async {
    switch (_mode) {
      case _StudySetNotifierMode.loading:
        return Completer<StudySet>().future;
      case _StudySetNotifierMode.data:
        return StudySet(
          id: 1,
          title: 'Biology 101',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      case _StudySetNotifierMode.error:
        throw Exception('Test error');
    }
  }
}

/// Mock notifier for study items.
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

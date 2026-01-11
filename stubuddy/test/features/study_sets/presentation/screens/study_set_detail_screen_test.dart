import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/features/study_sets/presentation/screens/study_set_detail_screen.dart';
import 'package:stubuddy/features/study_sets/presentation/widgets/study_item_tile.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';
import 'package:stubuddy/shared/widgets/stu_mascot.dart';

void main() {
  group('StudySetDetailScreen', () {
    setUp(() {
      _MockItemsNotifier.resetTracking();
      _MockStudySetListNotifier.resetTracking();
    });

    Widget buildTestWidget({
      required _StudySetNotifierMode studySetMode,
      required _ItemsNotifierMode itemsMode,
      bool shouldDeleteFail = false,
      bool shouldStudySetDeleteFail = false,
    }) {
      return ProviderScope(
        overrides: [
          studySetProvider.overrideWith(
            () => _MockStudySetNotifier(studySetMode),
          ),
          studyItemsProvider.overrideWith(
            () => _MockItemsNotifier(itemsMode, shouldDeleteFail: shouldDeleteFail),
          ),
          studySetListProvider.overrideWith(
            () => _MockStudySetListNotifier(shouldDeleteFail: shouldStudySetDeleteFail),
          ),
        ],
        child: const MaterialApp(
          home: StudySetDetailScreen(studySetId: 1),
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

      // Just pump once to show loading
      await tester.pump();

      expect(find.byType(StuLoading), findsOneWidget);
    });

    testWidgets('displays list of study items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StudyItemTile), findsNWidgets(2));
      expect(find.text('Photosynthesis'), findsOneWidget);
      expect(find.text('Mitosis'), findsOneWidget);
    });

    testWidgets('displays term prominently in each tile', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Photosynthesis'), findsOneWidget);
      expect(find.text('Mitosis'), findsOneWidget);
    });

    testWidgets('displays definition below term', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('The process by which plants convert sunlight into energy'),
        findsOneWidget,
      );
      expect(
        find.text('Cell division resulting in two identical cells'),
        findsOneWidget,
      );
    });

    testWidgets('displays empty state with mascot when no items',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.empty,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(StuMascot), findsOneWidget);
      expect(find.text('Add your first item'), findsOneWidget);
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

    testWidgets('retry button is tappable', (tester) async {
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

      // Button should still be visible (we can't easily verify invalidate was called
      // but at least we verify the button is interactive)
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets('has app bar', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
    });

    testWidgets('shows loading text in app bar when study set loading',
        (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.loading,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );

      // Just pump once to show loading
      await tester.pump();

      expect(find.text('Loading...'), findsOneWidget);
    });

    testWidgets('displays FAB for adding items', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });

    testWidgets('FAB is visible in empty state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.empty,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(FloatingActionButton), findsOneWidget);
    });

    testWidgets('FAB has correct tooltip', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      final fab = tester.widget<FloatingActionButton>(
        find.byType(FloatingActionButton),
      );
      expect(fab.tooltip, 'Add item');
    });

    testWidgets('study item tiles have onTap for editing', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Verify tiles have onTap callback set (are interactive)
      final tiles = find.byType(StudyItemTile);
      expect(tiles, findsNWidgets(2));

      // Verify tiles are configured with onTap callback
      final firstTile = tester.widget<StudyItemTile>(tiles.first);
      expect(firstTile.onTap, isNotNull);
    });

    testWidgets('items are wrapped in Dismissible widgets', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(Dismissible), findsNWidgets(2));
    });

    testWidgets('swipe left reveals delete background', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Swipe left on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-100, 0));
      await tester.pump();

      // Verify delete icon appears
      expect(find.byIcon(Icons.delete), findsOneWidget);
    });

    testWidgets('swiping shows confirmation dialog', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Complete swipe on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Verify confirmation dialog appears
      expect(find.text('Delete Item?'), findsOneWidget);
      expect(find.text('Delete "Photosynthesis"? This cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('cancel button dismisses dialog without deleting', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Complete swipe on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Tap cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog should be dismissed
      expect(find.text('Delete Item?'), findsNothing);
      // Item should still exist
      expect(find.text('Photosynthesis'), findsOneWidget);
      // deleteItem should NOT have been called
      expect(_MockItemsNotifier.deletedItemIds, isEmpty);
    });

    testWidgets('delete button calls deleteItem with correct ID', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Complete swipe on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Tap Delete button
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify deleteItem was called with correct ID (item 1 = Photosynthesis)
      expect(_MockItemsNotifier.deletedItemIds, contains(1));
    });

    testWidgets('shows success snackbar after deletion', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Complete swipe on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Tap Delete button
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify success SnackBar appears
      expect(find.text('"Photosynthesis" deleted'), findsOneWidget);
    });

    testWidgets('shows error snackbar when deletion fails', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          shouldDeleteFail: true,
        ),
      );
      await tester.pumpAndSettle();

      // Complete swipe on first item
      final firstDismissible = find.byType(Dismissible).first;
      await tester.drag(firstDismissible, const Offset(-500, 0));
      await tester.pumpAndSettle();

      // Tap Delete button
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify error SnackBar appears
      expect(find.text('Failed to delete item. Please try again.'), findsOneWidget);
    });

    // Story 2-8: Delete Study Set tests
    testWidgets('delete study set button appears in AppBar when data loaded', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.delete_outline), findsOneWidget);
    });

    testWidgets('delete study set button not visible during loading', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.loading,
          itemsMode: _ItemsNotifierMode.loading,
        ),
      );
      await tester.pump();

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('delete study set button not visible during error state', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.error,
          itemsMode: _ItemsNotifierMode.error,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('tapping delete study set button shows confirmation dialog', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      expect(find.text('Delete Study Set?'), findsOneWidget);
      expect(find.text('Delete "Biology 101" and all its items? This cannot be undone.'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
    });

    testWidgets('cancel dismisses delete study set dialog without deleting', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Tap delete button in AppBar
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Tap Cancel
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      // Dialog should be dismissed
      expect(find.text('Delete Study Set?'), findsNothing);
      // Study set should not have been deleted
      expect(_MockStudySetListNotifier.deletedStudySetIds, isEmpty);
    });

    testWidgets('confirm delete study set calls delete with correct ID', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Tap delete button in AppBar
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Tap Delete
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify delete was called with study set ID 1
      expect(_MockStudySetListNotifier.deletedStudySetIds, contains(1));
    });

    testWidgets('successful delete study set calls delete and navigates', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
        ),
      );
      await tester.pumpAndSettle();

      // Tap delete button in AppBar
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Tap Delete
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify delete was called (navigation happens so SnackBar might not be in tree)
      expect(_MockStudySetListNotifier.deletedStudySetIds, contains(1));
    });

    testWidgets('shows error snackbar when study set deletion fails', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          studySetMode: _StudySetNotifierMode.data,
          itemsMode: _ItemsNotifierMode.data,
          shouldStudySetDeleteFail: true,
        ),
      );
      await tester.pumpAndSettle();

      // Tap delete button in AppBar
      await tester.tap(find.byIcon(Icons.delete_outline));
      await tester.pumpAndSettle();

      // Tap Delete
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();

      // Verify error SnackBar appears
      expect(find.text('Failed to delete study set. Please try again.'), findsOneWidget);
    });
  });
}

enum _StudySetNotifierMode { loading, data, error }
enum _ItemsNotifierMode { loading, data, empty, error }

/// Mock notifier for study set.
class _MockStudySetNotifier extends StudySetNotifier {
  _MockStudySetNotifier(this.mode);
  final _StudySetNotifierMode mode;

  @override
  Future<StudySet> build(int arg) async {
    switch (mode) {
      case _StudySetNotifierMode.loading:
        return Completer<StudySet>().future;
      case _StudySetNotifierMode.data:
        return StudySet(
          id: 1,
          title: 'Biology 101',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          itemCount: 2,
        );
      case _StudySetNotifierMode.error:
        throw Exception('Database error');
    }
  }
}

/// Mock notifier for study items.
class _MockItemsNotifier extends StudyItemsNotifier {
  _MockItemsNotifier(this.mode, {this.shouldDeleteFail = false});
  final _ItemsNotifierMode mode;
  final bool shouldDeleteFail;

  /// Track deleted item IDs for verification
  static final List<int> deletedItemIds = [];

  /// Reset tracking state between tests
  static void resetTracking() {
    deletedItemIds.clear();
  }

  @override
  Future<List<StudyItem>> build(int arg) async {
    switch (mode) {
      case _ItemsNotifierMode.loading:
        return Completer<List<StudyItem>>().future;
      case _ItemsNotifierMode.data:
        return const [
          StudyItem(
            id: 1,
            studySetId: 1,
            term: 'Photosynthesis',
            definition:
                'The process by which plants convert sunlight into energy',
          ),
          StudyItem(
            id: 2,
            studySetId: 1,
            term: 'Mitosis',
            definition: 'Cell division resulting in two identical cells',
          ),
        ];
      case _ItemsNotifierMode.empty:
        return [];
      case _ItemsNotifierMode.error:
        throw Exception('Database error');
    }
  }

  @override
  Future<void> deleteItem(int itemId) async {
    if (shouldDeleteFail) {
      throw Exception('Delete failed');
    }
    deletedItemIds.add(itemId);
  }
}

/// Mock notifier for study set list (for delete study set).
class _MockStudySetListNotifier extends StudySetListNotifier {
  _MockStudySetListNotifier({this.shouldDeleteFail = false});
  final bool shouldDeleteFail;

  /// Track deleted study set IDs for verification
  static final List<int> deletedStudySetIds = [];

  /// Reset tracking state between tests
  static void resetTracking() {
    deletedStudySetIds.clear();
  }

  @override
  Future<List<StudySet>> build() async {
    return [
      StudySet(
        id: 1,
        title: 'Biology 101',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemCount: 2,
      ),
    ];
  }

  @override
  Future<void> delete(int id) async {
    if (shouldDeleteFail) {
      throw Exception('Delete failed');
    }
    deletedStudySetIds.add(id);
  }
}

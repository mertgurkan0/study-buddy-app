import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/features/study_sets/presentation/screens/edit_study_item_screen.dart';
import 'package:stubuddy/shared/widgets/stu_button.dart';
import 'package:stubuddy/shared/widgets/stu_text_field.dart';

void main() {
  group('EditStudyItemScreen', () {
    late _MockItemsNotifier mockNotifier;

    const testItem = StudyItem(
      id: 1,
      studySetId: 1,
      term: 'Test Term',
      definition: 'Test Definition',
      isFavorite: false,
      correctCount: 0,
      incorrectCount: 0,
    );

    Widget buildTestWidget({
      _ItemsNotifierMode mode = _ItemsNotifierMode.success,
      List<StudyItem>? items,
    }) {
      mockNotifier = _MockItemsNotifier(mode, items ?? [testItem]);

      final router = GoRouter(
        initialLocation: '/study-sets/1/items/1/edit',
        routes: [
          GoRoute(
            path: '/study-sets/:id/items/:itemId/edit',
            builder: (context, state) => const EditStudyItemScreen(
              studySetId: 1,
              itemId: 1,
            ),
          ),
          GoRoute(
            path: '/study-sets/:id',
            builder: (context, state) => const Scaffold(body: Text('Detail')),
          ),
        ],
      );

      return ProviderScope(
        overrides: [
          studyItemsProvider.overrideWith(() => mockNotifier),
        ],
        child: MaterialApp.router(
          routerConfig: router,
        ),
      );
    }

    testWidgets('displays term and definition input fields', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(StuTextField), findsNWidgets(2));
      expect(find.text('Term'), findsOneWidget);
      expect(find.text('Definition'), findsOneWidget);
    });

    testWidgets('pre-fills form with existing term and definition',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.text('Test Term'), findsOneWidget);
      expect(find.text('Test Definition'), findsOneWidget);
    });

    testWidgets('displays Save Changes button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(StuButton), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('has app bar with title and close button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Edit Item'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('validates empty term field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Clear the term field
      final termField =
          find.widgetWithText(TextFormField, 'Test Term');
      await tester.enterText(termField, '');
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a term'), findsOneWidget);
    });

    testWidgets('validates empty definition field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Clear the definition field
      final definitionField =
          find.widgetWithText(TextFormField, 'Test Definition');
      await tester.enterText(definitionField, '');
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a definition'), findsOneWidget);
    });

    testWidgets('term field has maxLength of 200', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final termFields = find.byType(StuTextField);
      expect(termFields, findsNWidgets(2));

      final termWidget = tester.widget<StuTextField>(termFields.first);
      expect(termWidget.maxLength, 200);
    });

    testWidgets('definition field has maxLength of 500', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final fields = find.byType(StuTextField);
      final definitionWidget = tester.widget<StuTextField>(fields.at(1));
      expect(definitionWidget.maxLength, 500);
    });

    testWidgets('definition field supports multiple lines', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final fields = find.byType(StuTextField);
      final definitionWidget = tester.widget<StuTextField>(fields.at(1));
      expect(definitionWidget.maxLines, 4);
      expect(definitionWidget.minLines, 2);
    });

    testWidgets('shows error message when save fails', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.error));
      await tester.pumpAndSettle();

      // Values are already pre-filled, just tap Save
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(
        find.text('Failed to save changes. Please try again.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('calls updateItem with correct parameters', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Modify the term
      final termField = find.byType(TextFormField).first;
      await tester.enterText(termField, 'Updated Term');

      // Modify the definition
      final definitionField = find.byType(TextFormField).at(1);
      await tester.enterText(definitionField, 'Updated Definition');
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(mockNotifier.lastUpdatedItemId, 1);
      expect(mockNotifier.lastUpdatedTerm, 'Updated Term');
      expect(mockNotifier.lastUpdatedDefinition, 'Updated Definition');
    });

    testWidgets('trims whitespace from inputs before saving', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Modify with extra whitespace
      final termField = find.byType(TextFormField).first;
      await tester.enterText(termField, '  Updated Term  ');

      final definitionField = find.byType(TextFormField).at(1);
      await tester.enterText(definitionField, '  Updated Definition  ');
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      expect(mockNotifier.lastUpdatedTerm, 'Updated Term');
      expect(mockNotifier.lastUpdatedDefinition, 'Updated Definition');
    });

    testWidgets('shows not found state when item does not exist',
        (tester) async {
      await tester.pumpWidget(buildTestWidget(items: []));
      await tester.pumpAndSettle();

      expect(find.text('Item not found'), findsOneWidget);
      expect(find.text('This study item may have been deleted.'), findsOneWidget);
      expect(find.byIcon(Icons.search_off), findsOneWidget);
    });

    testWidgets('close button exists with semantic label', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final closeButton = find.byIcon(Icons.close);
      expect(closeButton, findsOneWidget);

      final iconWidget = tester.widget<Icon>(closeButton);
      expect(iconWidget.semanticLabel, 'Close');
    });

    testWidgets('does not autofocus term field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      final termFields = find.byType(StuTextField);
      final termWidget = tester.widget<StuTextField>(termFields.first);
      expect(termWidget.autofocus, isFalse);
    });

    testWidgets('shows error state with retry button when loading fails',
        (tester) async {
      await tester
          .pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.loadError));
      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(
        find.text('Unable to load study item. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });

    testWidgets('retry button is tappable in error state', (tester) async {
      await tester
          .pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.loadError));
      await tester.pumpAndSettle();

      // Tap retry button - should not throw
      await tester.tap(find.text('Try Again'));
      await tester.pump();

      // Button should still be visible
      expect(find.text('Try Again'), findsOneWidget);
    });
  });
}

enum _ItemsNotifierMode { success, error, loadError }

class _MockItemsNotifier extends StudyItemsNotifier {
  _MockItemsNotifier(this.mode, this.items);
  final _ItemsNotifierMode mode;
  final List<StudyItem> items;

  int? lastUpdatedItemId;
  String? lastUpdatedTerm;
  String? lastUpdatedDefinition;

  @override
  Future<List<StudyItem>> build(int arg) async {
    if (mode == _ItemsNotifierMode.loadError) {
      throw Exception('Failed to load items');
    }
    return items;
  }

  @override
  Future<void> updateItem(
    int itemId, {
    String? term,
    String? definition,
    bool? isFavorite,
  }) async {
    lastUpdatedItemId = itemId;
    lastUpdatedTerm = term;
    lastUpdatedDefinition = definition;

    if (mode == _ItemsNotifierMode.error) {
      throw Exception('Failed to save');
    }
  }
}

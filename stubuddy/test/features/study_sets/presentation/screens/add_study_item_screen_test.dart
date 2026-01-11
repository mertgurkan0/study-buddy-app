import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_item.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/features/study_sets/presentation/screens/add_study_item_screen.dart';
import 'package:stubuddy/shared/widgets/stu_button.dart';
import 'package:stubuddy/shared/widgets/stu_text_field.dart';

void main() {
  group('AddStudyItemScreen', () {
    late _MockItemsNotifier mockNotifier;

    Widget buildTestWidget({
      _ItemsNotifierMode mode = _ItemsNotifierMode.success,
    }) {
      mockNotifier = _MockItemsNotifier(mode);

      final router = GoRouter(
        initialLocation: '/study-sets/1/add-item',
        routes: [
          GoRoute(
            path: '/study-sets/:id/add-item',
            builder: (context, state) => const AddStudyItemScreen(studySetId: 1),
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

      // Should find two text fields
      expect(find.byType(StuTextField), findsNWidgets(2));
      expect(find.text('Term'), findsOneWidget);
      expect(find.text('Definition'), findsOneWidget);
    });

    testWidgets('displays Save and Save & Add Another buttons', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(StuButton), findsNWidgets(2));
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Save & Add Another'), findsOneWidget);
    });

    testWidgets('has app bar with title and close button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Add Item'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('validates empty term field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter only definition, not term
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the definition'),
        'Test definition',
      );
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a term'), findsOneWidget);
    });

    testWidgets('validates empty definition field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter only term, not definition
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the term to study'),
        'Test term',
      );
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Please enter a definition'), findsOneWidget);
    });

    testWidgets('term field has maxLength of 200', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find term field and verify maxLength
      final termFields = find.byType(StuTextField);
      expect(termFields, findsNWidgets(2));

      // First field is term
      final termWidget = tester.widget<StuTextField>(termFields.first);
      expect(termWidget.maxLength, 200);
    });

    testWidgets('definition field has maxLength of 500', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find definition field (second one)
      final fields = find.byType(StuTextField);
      final definitionWidget = tester.widget<StuTextField>(fields.at(1));
      expect(definitionWidget.maxLength, 500);
    });

    testWidgets('definition field supports multiple lines', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find definition field (second one)
      final fields = find.byType(StuTextField);
      final definitionWidget = tester.widget<StuTextField>(fields.at(1));
      expect(definitionWidget.maxLines, 4);
      expect(definitionWidget.minLines, 2);
    });

    testWidgets('shows error message when save fails', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.error));
      await tester.pumpAndSettle();

      // Enter valid term and definition
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the term to study'),
        'Test term',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the definition'),
        'Test definition',
      );
      await tester.pump();

      // Tap Save button
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Failed to save item. Please try again.'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('shows success message for Save & Add Another', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Enter valid term and definition
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the term to study'),
        'Test term',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the definition'),
        'Test definition',
      );
      await tester.pump();

      // Tap Save & Add Another button
      await tester.tap(find.text('Save & Add Another'));
      await tester.pumpAndSettle();

      expect(find.text('Item saved successfully!'), findsOneWidget);
      expect(find.byIcon(Icons.check_circle), findsOneWidget);
    });

    testWidgets('clears form after Save & Add Another', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Find the text form fields
      final termTextField = find.byType(TextFormField).first;
      final definitionTextField = find.byType(TextFormField).at(1);

      // Enter valid term and definition
      await tester.enterText(termTextField, 'Test term');
      await tester.enterText(definitionTextField, 'Test definition');
      await tester.pump();

      // Verify values were entered
      expect(find.text('Test term'), findsOneWidget);
      expect(find.text('Test definition'), findsOneWidget);

      // Tap Save & Add Another button
      await tester.tap(find.text('Save & Add Another'));
      await tester.pumpAndSettle();

      // Fields should be cleared - the entered text should no longer be visible
      expect(find.text('Test term'), findsNothing);
      expect(find.text('Test definition'), findsNothing);
    });

    testWidgets('calls add method with correct parameters', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Enter valid term and definition
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the term to study'),
        'Test term',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the definition'),
        'Test definition',
      );
      await tester.pump();

      // Tap Save & Add Another to stay on screen
      await tester.tap(find.text('Save & Add Another'));
      await tester.pumpAndSettle();

      // Verify add was called with correct parameters
      expect(mockNotifier.lastAddedTerm, 'Test term');
      expect(mockNotifier.lastAddedDefinition, 'Test definition');
    });

    testWidgets('trims whitespace from inputs before saving', (tester) async {
      await tester.pumpWidget(buildTestWidget(mode: _ItemsNotifierMode.success));
      await tester.pumpAndSettle();

      // Enter term and definition with extra whitespace
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the term to study'),
        '  Test term  ',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Enter the definition'),
        '  Test definition  ',
      );
      await tester.pump();

      // Tap Save & Add Another to stay on screen
      await tester.tap(find.text('Save & Add Another'));
      await tester.pumpAndSettle();

      // Verify add was called with trimmed values
      expect(mockNotifier.lastAddedTerm, 'Test term');
      expect(mockNotifier.lastAddedDefinition, 'Test definition');
    });

    testWidgets('term field autofocuses', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Find term field and verify autofocus
      final termFields = find.byType(StuTextField);
      final termWidget = tester.widget<StuTextField>(termFields.first);
      expect(termWidget.autofocus, isTrue);
    });

    testWidgets('close button exists with semantic label', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Verify close button exists
      final closeButton = find.byIcon(Icons.close);
      expect(closeButton, findsOneWidget);

      // Verify semantic label for accessibility
      final iconWidget = tester.widget<Icon>(closeButton);
      expect(iconWidget.semanticLabel, 'Close');
    });
  });
}

enum _ItemsNotifierMode { success, error }

class _MockItemsNotifier extends StudyItemsNotifier {
  _MockItemsNotifier(this.mode);
  final _ItemsNotifierMode mode;

  String? lastAddedTerm;
  String? lastAddedDefinition;

  @override
  Future<List<StudyItem>> build(int arg) async {
    return [];
  }

  @override
  Future<void> add(String term, String definition) async {
    lastAddedTerm = term;
    lastAddedDefinition = definition;

    if (mode == _ItemsNotifierMode.error) {
      throw Exception('Failed to save');
    }
  }
}

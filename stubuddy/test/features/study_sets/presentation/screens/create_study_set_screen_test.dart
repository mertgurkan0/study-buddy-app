import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/features/study_sets/presentation/screens/create_study_set_screen.dart';
import 'package:stubuddy/shared/widgets/stu_button.dart';
import 'package:stubuddy/shared/widgets/stu_text_field.dart';

void main() {
  group('CreateStudySetScreen', () {
    Widget buildTestWidget({
      List<Override> overrides = const [],
      bool startAtCreate = true,
    }) {
      final testRouter = GoRouter(
        initialLocation: startAtCreate ? '/study-sets/create' : '/',
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const Scaffold(
              body: Center(child: Text('Home')),
            ),
            routes: [
              GoRoute(
                path: 'study-sets/create',
                builder: (context, state) => const CreateStudySetScreen(),
              ),
            ],
          ),
        ],
      );

      return ProviderScope(
        overrides: [
          studySetListProvider.overrideWith(() => _MockNotifier()),
          ...overrides,
        ],
        child: MaterialApp.router(
          routerConfig: testRouter,
        ),
      );
    }

    testWidgets('displays title input field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(StuTextField), findsOneWidget);
      expect(find.text('Title'), findsOneWidget);
    });

    testWidgets('displays create button', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(StuButton), findsOneWidget);
    });

    testWidgets('displays app bar with title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byType(AppBar), findsOneWidget);
      expect(find.text('Create Study Set'), findsWidgets);
    });

    testWidgets('displays close button in app bar', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.close), findsOneWidget);
    });

    testWidgets('shows validation error when submitting empty title',
        (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Tap the StuButton (not the text, which is ambiguous)
      await tester.tap(find.byType(StuButton));
      await tester.pumpAndSettle();

      // Should show validation error
      expect(find.textContaining('enter a title'), findsOneWidget);
    });

    testWidgets('accepts valid title input', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter a title
      await tester.enterText(find.byType(TextField), 'My Study Set');
      await tester.pumpAndSettle();

      // Title should be visible
      expect(find.text('My Study Set'), findsOneWidget);
    });

    testWidgets('has max length of 100 characters', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // StuTextField should have maxLength of 100
      final stuTextField =
          tester.widget<StuTextField>(find.byType(StuTextField));
      expect(stuTextField.maxLength, 100);
    });

    testWidgets('text field has autofocus enabled', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Check StuTextField has autofocus set
      final stuTextField =
          tester.widget<StuTextField>(find.byType(StuTextField));
      expect(stuTextField.autofocus, isTrue);
    });

    testWidgets('close button calls pop navigation', (tester) async {
      await tester.pumpWidget(buildTestWidget(startAtCreate: false));
      await tester.pumpAndSettle();

      // First navigate to create screen
      expect(find.text('Home'), findsOneWidget);

      // Simulate navigation to /study-sets/create
      final context = tester.element(find.text('Home'));
      unawaited(GoRouter.of(context).push('/study-sets/create'));
      await tester.pumpAndSettle();

      // Now we're at create screen
      expect(find.byType(CreateStudySetScreen), findsOneWidget);

      // Tap close button
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Should navigate back to home
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('creates study set and pops navigation', (tester) async {
      await tester.pumpWidget(buildTestWidget(startAtCreate: false));
      await tester.pumpAndSettle();

      // Navigate to create screen first
      final context = tester.element(find.text('Home'));
      unawaited(GoRouter.of(context).push('/study-sets/create'));
      await tester.pumpAndSettle();

      // Enter a title
      await tester.enterText(find.byType(TextField), 'New Study Set');
      await tester.pumpAndSettle();

      // Tap the StuButton
      await tester.tap(find.byType(StuButton));
      await tester.pumpAndSettle();

      // Should navigate back to home
      expect(find.text('Home'), findsOneWidget);
    });

    testWidgets('shows error for whitespace-only title', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      // Enter whitespace-only title
      await tester.enterText(find.byType(TextField), '   ');
      await tester.pumpAndSettle();

      // Tap the StuButton
      await tester.tap(find.byType(StuButton));
      await tester.pumpAndSettle();

      // Should show validation error (empty after trim)
      expect(find.textContaining('enter a title'), findsOneWidget);
    });

    testWidgets('shows hint text in input field', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pumpAndSettle();

      expect(
        find.text('Enter a name for your study set'),
        findsOneWidget,
      );
    });

    testWidgets('shows error message when creation fails', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _ErrorNotifier()),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // Enter a valid title
      await tester.enterText(find.byType(TextField), 'My Study Set');
      await tester.pumpAndSettle();

      // Tap the StuButton
      await tester.tap(find.byType(StuButton));
      await tester.pumpAndSettle();

      // Should show error message
      expect(find.textContaining('Failed to create'), findsOneWidget);
    });
  });
}

/// Mock notifier for testing.
class _MockNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    return [];
  }

  @override
  Future<void> create(String title) async {
    // Simulate successful creation
    return;
  }
}

/// Mock notifier that throws an error on create.
class _ErrorNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    return [];
  }

  @override
  Future<void> create(String title) async {
    throw Exception('Database error');
  }
}

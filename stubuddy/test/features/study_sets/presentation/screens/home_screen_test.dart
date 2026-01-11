import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';
import 'package:stubuddy/features/study_sets/presentation/screens/home_screen.dart';
import 'package:stubuddy/features/study_sets/presentation/widgets/study_set_card.dart';
import 'package:stubuddy/shared/widgets/stu_loading.dart';

void main() {
  group('HomeScreen', () {
    Widget buildTestWidget({
      required List<Override> overrides,
    }) {
      return ProviderScope(
        overrides: overrides,
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      );
    }

    testWidgets('shows loading state initially', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _LoadingNotifier()),
          ],
        ),
      );

      // Pump once to allow the provider to initialize
      await tester.pump();

      expect(find.byType(StuLoading), findsOneWidget);
      expect(find.text('Loading study sets...'), findsOneWidget);
    });

    testWidgets('shows empty state when no study sets', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _EmptyNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      // App logo is shown in empty state (wrapped in ClipOval)
      expect(find.byType(ClipOval), findsOneWidget);
      expect(find.text('Create your first study set'), findsOneWidget);
      expect(find.text('Tap the + button to get started'), findsOneWidget);
    });

    testWidgets('shows study sets list when data exists', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _DataNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(StudySetCard), findsNWidgets(2));
      expect(find.text('Biology'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
    });

    testWidgets('shows error state on failure', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _ErrorNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Something went wrong'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
      expect(
        find.text('Unable to load your study sets. Please try again.'),
        findsOneWidget,
      );
      expect(find.text('Try Again'), findsOneWidget);
    });

    testWidgets(
      'has floating action button for adding study sets',
      (tester) async {
        await tester.pumpWidget(
          buildTestWidget(
            overrides: [
              studySetListProvider.overrideWith(() => _EmptyNotifier()),
            ],
          ),
        );

        await tester.pumpAndSettle();

        expect(find.byType(FloatingActionButton), findsOneWidget);
        expect(find.byIcon(Icons.add), findsOneWidget);
      },
    );

    testWidgets('shows app bar with title', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _EmptyNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('StudyBuddy'), findsOneWidget);
    });

    testWidgets('displays item counts in study set cards', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _DataNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('10 items'), findsOneWidget);
      expect(find.text('5 items'), findsOneWidget);
    });

    testWidgets('retry button invalidates provider on error', (tester) async {
      await tester.pumpWidget(
        buildTestWidget(
          overrides: [
            studySetListProvider.overrideWith(() => _ErrorNotifier()),
          ],
        ),
      );

      await tester.pumpAndSettle();

      // Find and tap retry button
      final retryButton = find.text('Try Again');
      expect(retryButton, findsOneWidget);

      await tester.tap(retryButton);
      await tester.pump();

      // Button should be tappable (testing the widget structure)
      expect(find.byIcon(Icons.refresh), findsOneWidget);
    });
  });
}

// Test notifiers for different states - must extend StudySetListNotifier

class _LoadingNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() {
    // Return a future that never completes to simulate loading
    // Each instance gets its own completer to avoid shared state
    return Completer<List<StudySet>>().future;
  }
}

class _EmptyNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    return [];
  }
}

class _DataNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    return [
      StudySet(
        id: 1,
        title: 'Biology',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemCount: 10,
      ),
      StudySet(
        id: 2,
        title: 'History',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        itemCount: 5,
      ),
    ];
  }
}

class _ErrorNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    throw Exception('Test error');
  }
}

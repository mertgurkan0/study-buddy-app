import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stubuddy/app/app.dart';
import 'package:stubuddy/app/providers.dart';
import 'package:stubuddy/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';

void main() {
  group('Providers', () {
    test('appInitializedProvider returns true', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final result = container.read(appInitializedProvider);

      expect(result, isTrue);
    });
  });

  group('StuBuddyApp', () {
    late SharedPreferences mockPrefs;

    setUp(() async {
      // Set up mock SharedPreferences with onboarding completed
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
      });
      mockPrefs = await SharedPreferences.getInstance();
    });

    Widget buildTestApp() {
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(mockPrefs),
          studySetListProvider.overrideWith(() => _EmptyNotifier()),
        ],
        child: const StuBuddyApp(),
      );
    }

    testWidgets('displays empty state message on home screen', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestApp());
      // Wait for splash screen to navigate
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();

      // Assert - empty state shows "Create your first study set"
      expect(find.text('Create your first study set'), findsOneWidget);
      expect(
        find.text('Tap the + button to get started'),
        findsOneWidget,
      );
    });

    testWidgets('displays app bar with title', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();

      // Assert
      expect(find.text('StudyBuddy'), findsOneWidget);
    });

    testWidgets('displays logo in empty state', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();

      // Assert - app logo container is displayed in empty state
      // The logo is wrapped in a ClipOval inside a Container with BoxDecoration
      expect(find.byType(ClipOval), findsWidgets);
    });

    testWidgets('displays floating action button', (tester) async {
      // Arrange & Act
      await tester.pumpWidget(buildTestApp());
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();

      // Assert
      expect(find.byType(FloatingActionButton), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
    });
  });
}

/// Mock notifier that returns an empty list of study sets.
class _EmptyNotifier extends StudySetListNotifier {
  @override
  Future<List<StudySet>> build() async {
    return [];
  }
}

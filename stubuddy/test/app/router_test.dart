import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:stubuddy/app/app.dart';
import 'package:stubuddy/features/gamification/domain/models/models.dart';
import 'package:stubuddy/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:stubuddy/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:stubuddy/features/study_sets/domain/models/study_set.dart';
import 'package:stubuddy/features/study_sets/presentation/providers/study_set_providers.dart';

void main() {
  group('Router', () {
    late SharedPreferences mockPrefs;

    setUp(() async {
      // Set up mock SharedPreferences with onboarding completed
      SharedPreferences.setMockInitialValues({
        'onboarding_completed': true,
      });
      mockPrefs = await SharedPreferences.getInstance();
    });

    Widget buildTestApp({List<Override> overrides = const []}) {
      return ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(mockPrefs),
          studySetListProvider.overrideWith(() => _EmptyNotifier()),
          userProgressProvider.overrideWith(() => _MockProgressNotifier()),
          statsProvider.overrideWith(() => _MockStatsNotifier()),
          favoritesWithSetsProvider.overrideWith(
            (ref) async => <FavoriteItemWithSet>[],
          ),
          ...overrides,
        ],
        child: const StuBuddyApp(),
      );
    }

    Future<void> pumpAndWaitForSplash(WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());
      // Wait for splash screen delay
      await tester.pump(const Duration(milliseconds: 2100));
      await tester.pumpAndSettle();
    }

    testWidgets('displays Home tab by default', (tester) async {
      await pumpAndWaitForSplash(tester);

      // Verify bottom navigation is present
      expect(find.byType(NavigationBar), findsOneWidget);

      // Verify Home is selected and content is shown
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('StudyBuddy'), findsOneWidget);
      // Empty state shows "Create your first study set"
      expect(find.text('Create your first study set'), findsOneWidget);
    });

    testWidgets('navigates to Favorites tab', (tester) async {
      await pumpAndWaitForSplash(tester);

      // Tap Favorites tab
      await tester.tap(find.text('Favorites'));
      await tester.pumpAndSettle();

      // Verify Favorites screen content
      expect(find.text('Favorites'), findsNWidgets(2)); // Tab + AppBar
      expect(find.text('No favorites yet'), findsOneWidget);
    });

    testWidgets('navigates to Profile tab', (tester) async {
      await pumpAndWaitForSplash(tester);

      // Tap Profile tab
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();

      // Verify Profile screen content (redesigned with OVERVIEW section)
      expect(find.text('Profile'), findsOneWidget); // Tab label only (no AppBar)
      expect(find.text('OVERVIEW'), findsOneWidget);
      expect(find.textContaining('STREAK'), findsOneWidget);
      expect(find.textContaining('POINTS'), findsOneWidget);
    });

    testWidgets(
      'preserves navigation state when switching tabs',
      (tester) async {
        await pumpAndWaitForSplash(tester);

        // Navigate to Favorites
        await tester.tap(find.text('Favorites'));
        await tester.pumpAndSettle();
        expect(find.text('No favorites yet'), findsOneWidget);

        // Navigate to Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('OVERVIEW'), findsOneWidget);

        // Navigate back to Home
        await tester.tap(find.text('Home'));
        await tester.pumpAndSettle();
        expect(find.text('Create your first study set'), findsOneWidget);

        // Navigate back to Favorites - should still show same content
        await tester.tap(find.text('Favorites'));
        await tester.pumpAndSettle();
        expect(find.text('No favorites yet'), findsOneWidget);
      },
    );

    testWidgets('shows all three navigation destinations', (tester) async {
      await pumpAndWaitForSplash(tester);

      // Verify NavigationBar exists with 3 destinations
      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(3));

      // Verify labels are present (may appear multiple times due to styling)
      expect(find.text('Home'), findsWidgets);
      expect(find.text('Favorites'), findsWidgets);
      expect(find.text('Profile'), findsWidgets);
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

/// Mock notifier for user progress with default values.
class _MockProgressNotifier extends UserProgressNotifier {
  @override
  Future<UserProgress> build() async {
    return const UserProgress(
      id: 1,
      totalPoints: 0,
      currentStreak: 0,
      lastStudyDate: null,
    );
  }
}

/// Mock notifier for user stats with default values.
class _MockStatsNotifier extends StatsNotifier {
  @override
  Future<UserStats> build() async {
    return const UserStats.empty();
  }
}

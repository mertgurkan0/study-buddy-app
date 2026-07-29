// Drives the app through the screens used for the App Store listing and asks
// the host to capture each one. Run it with:
//
//   ./tool/capture_screenshots.sh
//
// This is listing tooling, not a behavioural test — it makes no assertions
// about correctness beyond the screens rendering.

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:stubuddy/app/app.dart';
import 'package:stubuddy/app/providers.dart';
import 'package:stubuddy/app/router.dart';
import 'package:stubuddy/core/database/database.dart';
import 'package:stubuddy/features/onboarding/presentation/providers/onboarding_providers.dart';

/// Demo content for the listing. Deliberately generic subject matter so the
/// screenshots read clearly at App Store thumbnail size.
const _sets = <String, List<(String term, String definition, bool favorite)>>{
  'Biology 101': [
    ('Mitochondria', 'The organelle that produces energy for the cell', true),
    ('Photosynthesis', 'How plants convert light into chemical energy', false),
    ('Osmosis', 'Water moving across a semi-permeable membrane', true),
    ('Enzyme', 'A protein that speeds up a chemical reaction', false),
    ('Nucleus', 'The compartment holding the cell\'s DNA', false),
    ('Ribosome', 'The structure where proteins are assembled', false),
  ],
  'Spanish Vocabulary': [
    ('la biblioteca', 'the library', true),
    ('el atardecer', 'the sunset', false),
    ('agradecer', 'to thank', false),
    ('la madrugada', 'the early hours of the morning', true),
    ('sencillo', 'simple, straightforward', false),
  ],
  'Art History': [
    ('Chiaroscuro', 'Strong contrast between light and dark', false),
    ('Impressionism', 'Movement capturing fleeting light and colour', true),
    ('Fresco', 'Painting applied onto wet plaster', false),
    ('Triptych', 'A work made of three hinged panels', false),
  ],
  'Neurology Terms': [
    ('Synapse', 'The junction where neurons pass signals', false),
    ('Myelin', 'The sheath that insulates a nerve fibre', false),
    ('Cortex', 'The outer layer of the cerebrum', false),
    ('Plasticity', 'The brain\'s ability to reorganise itself', true),
  ],
};

Future<void> _seed(AppDatabase db) async {
  // Start from a clean slate so repeated runs produce identical screenshots.
  await db.delete(db.sessionHistory).go();
  await db.delete(db.studyItems).go();
  await db.delete(db.studySets).go();
  await db.delete(db.userProgress).go();

  final now = DateTime.now();
  var dayOffset = _sets.length;
  final setIds = <int>[];

  for (final entry in _sets.entries) {
    // Stagger updatedAt so the home list has a stable, sensible order.
    final stamp = now.subtract(Duration(days: dayOffset--));
    final setId = await db.into(db.studySets).insert(
          StudySetsCompanion.insert(
            title: entry.key,
            createdAt: Value(stamp),
            updatedAt: Value(stamp),
          ),
        );
    setIds.add(setId);

    for (final (term, definition, favorite) in entry.value) {
      await db.into(db.studyItems).insert(
            StudyItemsCompanion.insert(
              studySetId: setId,
              term: term,
              definition: definition,
              isFavorite: Value(favorite),
              correctCount: Value(favorite ? 2 : 5),
              incorrectCount: Value(favorite ? 3 : 1),
            ),
          );
    }
  }

  // A believable run of recent sessions for the profile screen.
  const results = <(int correct, int total, int daysAgo)>[
    (9, 10, 0),
    (7, 8, 1),
    (10, 10, 2),
    (6, 8, 3),
    (8, 10, 4),
  ];
  for (final (correct, total, daysAgo) in results) {
    await db.into(db.sessionHistory).insert(
          SessionHistoryCompanion.insert(
            studySetId: setIds[daysAgo % setIds.length],
            completedAt: Value(
              now.subtract(Duration(days: daysAgo, hours: 3)),
            ),
            correctAnswers: correct,
            totalQuestions: total,
          ),
        );
  }

  await db.into(db.userProgress).insert(
        UserProgressCompanion.insert(
          totalPoints: const Value(1240),
          currentStreak: const Value(12),
          lastStudyDate: Value(now),
        ),
      );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('capture App Store screenshots', (tester) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});
    final prefs = await SharedPreferences.getInstance();

    final database = AppDatabase();
    await _seed(database);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          databaseProvider.overrideWithValue(database),
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: const StuBuddyApp(),
      ),
    );

    // Let the splash screen finish its 2s timer and route to home.
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    Future<void> shoot(String name) async {
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
      await binding.takeScreenshot(name);
    }

    Future<void> goTo(String location, {Object? extra}) async {
      goRouter.go(location, extra: extra);
      await tester.pumpAndSettle(const Duration(milliseconds: 600));
    }

    final allSets = await database.select(database.studySets).get();
    final firstSetId = allSets.first.id;

    // 1. Home — the study set library.
    await goTo('/');
    await shoot('01_home');

    // 2. A study set opened, showing terms and starred favourites.
    await goTo('/study-sets/$firstSetId');
    await shoot('02_study_set');

    // 3. Quiz setup — the four practice modes.
    await goTo('/study-sets/$firstSetId/quiz-setup');
    await shoot('03_quiz_modes');

    // 4. A multiple choice question mid-quiz.
    await goTo('/study-sets/$firstSetId/multiple-choice-quiz');
    await shoot('04_multiple_choice');

    // 5. Flashcards.
    await goTo('/study-sets/$firstSetId/flashcard-quiz');
    await shoot('05_flashcards');

    // 6. Favourites — focused practice on starred terms.
    await goTo('/favorites');
    await shoot('06_favorites');

    // 7. Profile — points, streak, accuracy and session history.
    await goTo('/profile');
    await shoot('07_profile');

    await database.close();
  }, timeout: const Timeout(Duration(minutes: 5)));
}

import 'package:go_router/go_router.dart';

import 'app_shell.dart';
import '../features/favorites/presentation/screens/favorites_screen.dart';
import '../features/gamification/presentation/screens/profile_screen.dart';
import '../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../features/onboarding/presentation/screens/splash_screen.dart';
import '../features/settings/presentation/screens/notification_settings_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';
import '../features/quiz/domain/models/quiz_results_data.dart';
import '../features/quiz/presentation/screens/favorites_fill_in_blank_quiz_screen.dart';
import '../features/quiz/presentation/screens/favorites_flashcard_quiz_screen.dart';
import '../features/quiz/presentation/screens/favorites_matching_quiz_screen.dart';
import '../features/quiz/presentation/screens/favorites_multiple_choice_quiz_screen.dart';
import '../features/quiz/presentation/screens/favorites_quiz_results_screen.dart';
import '../features/quiz/presentation/screens/favorites_quiz_setup_screen.dart';
import '../features/quiz/presentation/screens/fill_in_blank_quiz_screen.dart';
import '../features/quiz/presentation/screens/flashcard_quiz_screen.dart';
import '../features/quiz/presentation/screens/matching_quiz_screen.dart';
import '../features/quiz/presentation/screens/multiple_choice_quiz_screen.dart';
import '../features/quiz/presentation/screens/quiz_results_screen.dart';
import '../features/quiz/presentation/screens/quiz_setup_screen.dart';
import '../features/study_sets/domain/models/study_item.dart';
import '../features/study_sets/presentation/screens/add_study_item_screen.dart';
import '../features/study_sets/presentation/screens/create_study_set_screen.dart';
import '../features/study_sets/presentation/screens/edit_study_item_screen.dart';
import '../features/study_sets/presentation/screens/home_screen.dart';
import '../features/study_sets/presentation/screens/study_set_detail_screen.dart';

/// Application router configuration using go_router.
///
/// Uses [StatefulShellRoute.indexedStack] to preserve navigation state
/// when switching between bottom navigation tabs.
///
/// Routes:
/// - `/splash` - Splash screen (initial route)
/// - `/onboarding` - Onboarding flow for first-time users
/// - `/` - Home screen (study sets list)
/// - `/study-sets/create` - Create new study set screen
/// - `/study-sets/:id` - Study set detail screen
/// - `/study-sets/:id/add-item` - Add study item screen
/// - `/study-sets/:id/items/:itemId/edit` - Edit study item screen
/// - `/favorites` - Favorites screen
/// - `/profile` - Profile screen
final goRouter = GoRouter(
  initialLocation: '/splash',
  debugLogDiagnostics: true,
  routes: [
    // Splash screen route
    GoRoute(
      path: '/splash',
      name: 'splash',
      builder: (context, state) => const SplashScreen(),
    ),
    // Onboarding route
    GoRoute(
      path: '/onboarding',
      name: 'onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    // Settings routes
    GoRoute(
      path: '/settings',
      name: 'settings',
      builder: (context, state) => const SettingsScreen(),
      routes: [
        GoRoute(
          path: 'notifications',
          name: 'notification-settings',
          builder: (context, state) => const NotificationSettingsScreen(),
        ),
      ],
    ),
    // Main app shell with bottom navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        // Home branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              name: 'home',
              builder: (context, state) => const HomeScreen(),
              routes: [
                // Create study set route (must come before :id to match first)
                GoRoute(
                  path: 'study-sets/create',
                  name: 'create-study-set',
                  builder: (context, state) => const CreateStudySetScreen(),
                ),
                // Nested route for study set detail
                GoRoute(
                  path: 'study-sets/:id',
                  name: 'study-set-detail',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return StudySetDetailScreen(studySetId: id);
                  },
                  routes: [
                    // Add item route
                    GoRoute(
                      path: 'add-item',
                      name: 'add-study-item',
                      builder: (context, state) {
                        final id = int.parse(state.pathParameters['id']!);
                        return AddStudyItemScreen(studySetId: id);
                      },
                    ),
                    // Edit item route
                    GoRoute(
                      path: 'items/:itemId/edit',
                      name: 'edit-study-item',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        final itemId = int.parse(state.pathParameters['itemId']!);
                        return EditStudyItemScreen(
                          studySetId: studySetId,
                          itemId: itemId,
                        );
                      },
                    ),
                    // Quiz setup route
                    GoRoute(
                      path: 'quiz-setup',
                      name: 'quiz-setup',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        return QuizSetupScreen(studySetId: studySetId);
                      },
                    ),
                    // Flashcard quiz session route
                    GoRoute(
                      path: 'flashcard-quiz',
                      name: 'flashcard-quiz',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        return FlashcardQuizScreen(studySetId: studySetId);
                      },
                    ),
                    // Fill-in-the-blank quiz session route
                    GoRoute(
                      path: 'fill-in-blank-quiz',
                      name: 'fill-in-blank-quiz',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        return FillInBlankQuizScreen(studySetId: studySetId);
                      },
                    ),
                    // Multiple choice quiz session route
                    GoRoute(
                      path: 'multiple-choice-quiz',
                      name: 'multiple-choice-quiz',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        return MultipleChoiceQuizScreen(studySetId: studySetId);
                      },
                    ),
                    // Matching pairs quiz session route
                    GoRoute(
                      path: 'matching-quiz',
                      name: 'matching-quiz',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        return MatchingQuizScreen(studySetId: studySetId);
                      },
                    ),
                    // Quiz results screen route
                    GoRoute(
                      path: 'quiz-results',
                      name: 'quiz-results',
                      builder: (context, state) {
                        final studySetId = int.parse(state.pathParameters['id']!);
                        final resultsData = state.extra as QuizResultsData;
                        return QuizResultsScreen(
                          studySetId: studySetId,
                          resultsData: resultsData,
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        // Favorites branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              name: 'favorites',
              builder: (context, state) => const FavoritesScreen(),
              routes: [
                // Favorites quiz setup
                GoRoute(
                  path: 'quiz-setup',
                  name: 'favorites-quiz-setup',
                  builder: (context, state) =>
                      const FavoritesQuizSetupScreen(),
                ),
                // Favorites flashcard quiz
                GoRoute(
                  path: 'flashcard-quiz',
                  name: 'favorites-flashcard-quiz',
                  builder: (context, state) {
                    final items = state.extra as List<StudyItem>;
                    return FavoritesFlashcardQuizScreen(items: items);
                  },
                ),
                // Favorites fill-in-blank quiz
                GoRoute(
                  path: 'fill-in-blank-quiz',
                  name: 'favorites-fill-in-blank-quiz',
                  builder: (context, state) {
                    final items = state.extra as List<StudyItem>;
                    return FavoritesFillInBlankQuizScreen(items: items);
                  },
                ),
                // Favorites multiple choice quiz
                GoRoute(
                  path: 'multiple-choice-quiz',
                  name: 'favorites-multiple-choice-quiz',
                  builder: (context, state) {
                    final items = state.extra as List<StudyItem>;
                    return FavoritesMultipleChoiceQuizScreen(items: items);
                  },
                ),
                // Favorites matching quiz
                GoRoute(
                  path: 'matching-quiz',
                  name: 'favorites-matching-quiz',
                  builder: (context, state) {
                    final items = state.extra as List<StudyItem>;
                    return FavoritesMatchingQuizScreen(items: items);
                  },
                ),
                // Favorites quiz results
                GoRoute(
                  path: 'quiz-results',
                  name: 'favorites-quiz-results',
                  builder: (context, state) {
                    final resultsData = state.extra as QuizResultsData;
                    return FavoritesQuizResultsScreen(resultsData: resultsData);
                  },
                ),
              ],
            ),
          ],
        ),
        // Profile branch
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              name: 'profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);

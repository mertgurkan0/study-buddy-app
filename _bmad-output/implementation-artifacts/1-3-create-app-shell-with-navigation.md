# Story 1.3: Create App Shell with Navigation

Status: done

## Story

As a **user**,
I want **to navigate between main app sections**,
so that **I can access different features of the app**.

## Acceptance Criteria

1. **Given** the app is launched
   **When** the main screen loads
   **Then** bottom navigation displays: Home, Favorites, Profile

2. **And** tapping each tab navigates to the corresponding screen (placeholder screens)

3. **And** go_router is configured with routes: `/`, `/favorites`, `/profile`, `/study-sets/:id`

4. **And** navigation state is preserved when switching tabs

## Tasks / Subtasks

- [ ] Task 1: Create placeholder screens (AC: 1, 2)
  - [ ] 1.1: Create `lib/features/study_sets/presentation/screens/home_screen.dart`
  - [ ] 1.2: Create `lib/features/favorites/presentation/screens/favorites_screen.dart`
  - [ ] 1.3: Create `lib/features/gamification/presentation/screens/profile_screen.dart`
  - [ ] 1.4: Create `lib/features/study_sets/presentation/screens/study_set_detail_screen.dart`

- [ ] Task 2: Configure go_router with ShellRoute (AC: 3, 4)
  - [ ] 2.1: Update `lib/app/router.dart` with StatefulShellRoute for bottom nav
  - [ ] 2.2: Configure branch routes for Home, Favorites, Profile
  - [ ] 2.3: Add nested route for `/study-sets/:id`
  - [ ] 2.4: Add routerProvider in `lib/app/providers.dart`

- [ ] Task 3: Create AppShell with BottomNavigationBar (AC: 1, 4)
  - [ ] 3.1: Create `lib/app/app_shell.dart` with Scaffold + BottomNavigationBar
  - [ ] 3.2: Wire navigation items: Home (house icon), Favorites (heart icon), Profile (person icon)
  - [ ] 3.3: Use maroon color for selected icon (#800020)
  - [ ] 3.4: Implement onDestinationSelected to use go_router navigation

- [ ] Task 4: Update app.dart to use router (AC: 1, 2, 3, 4)
  - [ ] 4.1: Update `lib/app/app.dart` to use MaterialApp.router
  - [ ] 4.2: Connect routerConfig to goRouter
  - [ ] 4.3: Ensure ProviderScope wraps the app

- [ ] Task 5: Write navigation tests
  - [ ] 5.1: Create `test/app/router_test.dart`
  - [ ] 5.2: Test each route resolves to correct screen
  - [ ] 5.3: Test navigation state preservation
  - [ ] 5.4: Run `flutter test` - verify all tests pass

- [ ] Task 6: Verify integration
  - [ ] 6.1: Run `flutter analyze` - no issues
  - [ ] 6.2: Run `flutter test` - all tests pass
  - [ ] 6.3: Run app and manually verify tab navigation works

## Dev Notes

### Architecture Requirements

**Router Location:**
```
lib/app/
├── app.dart           # MaterialApp.router configuration
├── router.dart        # go_router configuration with StatefulShellRoute
├── app_shell.dart     # Scaffold with BottomNavigationBar
└── providers.dart     # routerProvider added here
```

**Feature Screens Location (create directories as needed):**
```
lib/features/
├── study_sets/
│   └── presentation/
│       └── screens/
│           ├── home_screen.dart
│           └── study_set_detail_screen.dart
├── favorites/
│   └── presentation/
│       └── screens/
│           └── favorites_screen.dart
└── gamification/
    └── presentation/
        └── screens/
            └── profile_screen.dart
```

### go_router Configuration Pattern

**StatefulShellRoute for Bottom Navigation:**
```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

final goRouter = GoRouter(
  initialLocation: '/',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return AppShell(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/',
              builder: (context, state) => const HomeScreen(),
              routes: [
                GoRoute(
                  path: 'study-sets/:id',
                  builder: (context, state) {
                    final id = int.parse(state.pathParameters['id']!);
                    return StudySetDetailScreen(studySetId: id);
                  },
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/favorites',
              builder: (context, state) => const FavoritesScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
```

### AppShell Pattern

```dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favorites',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}
```

### Placeholder Screen Pattern

```dart
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StuBuddy'),
      ),
      body: const Center(
        child: Text('Home Screen - Study Sets will appear here'),
      ),
    );
  }
}
```

### Provider Pattern for Router

```dart
// In lib/app/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return goRouter;
});
```

### MaterialApp.router Pattern

```dart
// In lib/app/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';

class StuBuddyApp extends ConsumerWidget {
  const StuBuddyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'StuBuddy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF800020), // Maroon
        ),
        useMaterial3: true,
      ),
      routerConfig: router,
    );
  }
}
```

### Route Naming Conventions (CRITICAL)

| Route | Screen | Description |
|-------|--------|-------------|
| `/` | HomeScreen | Study sets list (default tab) |
| `/favorites` | FavoritesScreen | Favorited items list |
| `/profile` | ProfileScreen | User stats and settings |
| `/study-sets/:id` | StudySetDetailScreen | View study set contents |

**Future routes (not in this story):**
- `/quiz-session` - Quiz in progress
- `/study-sets/:id/quiz-setup` - Quiz configuration
- `/settings` - Settings screen

### Previous Story Intelligence

**From Story 1.2:**
- Database layer complete with 4 tables
- databaseProvider exists in `lib/app/providers.dart`
- Platform-specific database connections (native + web)
- Testing pattern uses in-memory database
- Windows development - use `cmd.exe` for commands
- 17 tests currently passing
- `flutter analyze` shows no issues

**From Story 1.1:**
- Dependencies installed: go_router ^14.6.0
- `lib/app/router.dart` exists with placeholder
- `lib/app/app.dart` exists with basic setup
- Project structure follows architecture

### Technical Constraints

- **go_router Version:** 14.6.0 (specified in pubspec.yaml)
- **Navigation:** StatefulShellRoute preserves state across tab switches
- **Theme Color:** Maroon #800020 for selected navigation items
- **Material 3:** Use NavigationBar (Material 3) not BottomNavigationBar (Material 2)
- **Touch Targets:** Minimum 44x44 points (handled by NavigationBar default)

### Testing Pattern

```dart
// test/app/router_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:stubuddy/app/app.dart';

void main() {
  testWidgets('Home tab shows HomeScreen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: StuBuddyApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('StuBuddy'), findsOneWidget);
  });

  testWidgets('Favorites tab navigates to FavoritesScreen', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: StuBuddyApp()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Favorites'));
    await tester.pumpAndSettle();

    expect(find.text('Favorites Screen'), findsOneWidget);
  });
}
```

### References

- [Source: _bmad-output/architecture.md#Frontend/Mobile Architecture]
- [Source: _bmad-output/architecture.md#Route Paths (go_router)]
- [Source: _bmad-output/architecture.md#Complete Project Directory Structure]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 1.3]
- [Source: _bmad-output/implementation-artifacts/1-2-set-up-drift-database-schema.md#Dev Agent Record]

## Dev Agent Record

### Agent Model Used

(To be filled by dev agent)

### Debug Log References

(To be filled by dev agent)

### Completion Notes List

(To be filled by dev agent)

### File List

**Files to Create:**
- stubuddy/lib/app/app_shell.dart
- stubuddy/lib/features/study_sets/presentation/screens/home_screen.dart
- stubuddy/lib/features/study_sets/presentation/screens/study_set_detail_screen.dart
- stubuddy/lib/features/favorites/presentation/screens/favorites_screen.dart
- stubuddy/lib/features/gamification/presentation/screens/profile_screen.dart
- stubuddy/test/app/router_test.dart

**Files to Modify:**
- stubuddy/lib/app/router.dart (implement full routing)
- stubuddy/lib/app/app.dart (use MaterialApp.router)
- stubuddy/lib/app/providers.dart (add routerProvider)

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2025-12-28 | Story created with comprehensive context from architecture, epics, and previous story learnings | create-story workflow |

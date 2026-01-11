# Story 5.2: View Favorites List

Status: done

## Story

As a **user**,
I want **to view a list of all my favorited items**,
So that **I can see what I need to study most** (FR25).

## Acceptance Criteria

1. **Given** I have marked items as favorites
   **When** I navigate to the Favorites tab
   **Then** I see a list of all favorited items across all study sets

2. **And** each item shows: term, definition, and source study set name

3. **And** items are grouped by study set or shown in a flat list

4. **And** empty state shows "No favorites yet" with helpful message

5. **And** I can tap an item to navigate to its study set

## Tasks / Subtasks

- [ ] Task 1: Create FavoriteItemWithSet model (AC: 2)
  - [ ] 1.1: Create model that includes StudyItem + study set title

- [ ] Task 2: Update FavoritesScreen (AC: 1, 2, 3, 4, 5)
  - [ ] 2.1: Convert to ConsumerWidget
  - [ ] 2.2: Watch favoritesProvider
  - [ ] 2.3: Display list of favorites with study set names
  - [ ] 2.4: Add tap to navigate to study set
  - [ ] 2.5: Keep existing empty state

- [ ] Task 3: Write Tests
  - [ ] 3.1: Run `flutter test` - all tests pass

## Dev Notes

### Existing Infrastructure

- `favoritesProvider` returns `List<StudyItem>` with `studySetId`
- Need to map studySetId to study set title
- Can use `studySetProvider(id)` to get each study set's title

### Implementation Pattern

```dart
// Create enriched provider or fetch study sets on demand
final favoritesWithSetsProvider = FutureProvider<List<(StudyItem, String)>>((ref) async {
  final favorites = await ref.watch(favoritesProvider.future);
  final repository = ref.watch(studySetRepositoryProvider);

  final result = <(StudyItem, String)>[];
  for (final item in favorites) {
    final setResult = await repository.getById(item.studySetId);
    final setName = setResult.when(
      success: (s) => s.title,
      failure: (_) => 'Unknown Set',
    );
    result.add((item, setName));
  }
  return result;
});
```

## References

- [Source: lib/features/favorites/presentation/screens/favorites_screen.dart]
- [Source: lib/features/study_sets/presentation/providers/study_set_providers.dart]

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created | dev workflow |

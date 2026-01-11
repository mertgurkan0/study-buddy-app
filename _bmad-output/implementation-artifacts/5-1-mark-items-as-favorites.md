# Story 5.1: Mark Items as Favorites

Status: done

## Story

As a **user**,
I want **to mark study items as favorites**,
So that **I can flag items I need to focus on** (FR24).

## Acceptance Criteria

1. **Given** I am viewing a study set or taking a quiz
   **When** I tap the heart/favorite icon on an item
   **Then** the item is marked as a favorite

2. **And** the heart icon fills in to indicate favorited state

3. **And** tapping again removes the favorite (toggle) (FR27)

4. **And** favorite status persists after app restart

5. **And** is_favorite column is updated in study_items table

## Tasks / Subtasks

- [ ] Task 1: Add Favorite Toggle to StudyItemTile (AC: 1, 2, 3)
  - [ ] 1.1: Modify `lib/features/study_sets/presentation/widgets/study_item_tile.dart`
  - [ ] 1.2: Add heart icon button (outline when not favorite, filled when favorite)
  - [ ] 1.3: Add `onFavoriteToggle` callback parameter

- [ ] Task 2: Integrate Favorite Toggle in Study Set Detail Screen (AC: 4, 5)
  - [ ] 2.1: Modify `lib/features/study_sets/presentation/screens/study_set_detail_screen.dart`
  - [ ] 2.2: Pass `onFavoriteToggle` callback that calls provider
  - [ ] 2.3: Invalidate `favoritesProvider` when toggling

- [ ] Task 3: Write Tests
  - [ ] 3.1: Test favorite toggle on study item tile
  - [ ] 3.2: Run `flutter test` - all tests pass

## Dev Notes

### Existing Infrastructure

The following already exists:
- `StudyItem.isFavorite` property
- `StudySetRepository.updateItem(itemId, isFavorite: bool)` method
- `studyItemsNotifier.updateItem(itemId, isFavorite: bool)` method
- `favoritesProvider` with `FavoritesNotifier.toggleFavorite()` method

### Implementation Pattern

```dart
// In StudyItemTile - add trailing icon button
IconButton(
  icon: Icon(
    item.isFavorite ? Icons.favorite : Icons.favorite_border,
    color: item.isFavorite ? Colors.red : null,
  ),
  onPressed: onFavoriteToggle,
)

// In StudySetDetailScreen - pass callback
StudyItemTile(
  item: item,
  onTap: () => ...,
  onFavoriteToggle: () async {
    await ref
        .read(studyItemsProvider(studySetId).notifier)
        .updateItem(item.id, isFavorite: !item.isFavorite);
    ref.invalidate(favoritesProvider);
  },
)
```

## References

- [Source: lib/features/study_sets/presentation/widgets/study_item_tile.dart]
- [Source: lib/features/study_sets/presentation/screens/study_set_detail_screen.dart]
- [Source: lib/features/study_sets/presentation/providers/study_set_providers.dart]

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created | dev workflow |

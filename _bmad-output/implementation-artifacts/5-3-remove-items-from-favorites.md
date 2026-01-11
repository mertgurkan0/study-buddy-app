# Story 5.3: Remove Items from Favorites

Status: done

## Story

As a **user**,
I want **to remove items from my favorites list**,
So that **I can manage my focus items** (FR27).

## Acceptance Criteria

1. **Given** I am viewing the Favorites list
   **When** I tap the heart icon on a favorited item
   **Then** the item is removed from favorites

2. **And** the item disappears from the favorites list

3. **And** the item still exists in its original study set

4. **And** I can re-add it to favorites from the study set

## Implementation Notes

This story was implemented as part of Story 5-2 (View Favorites List). The unfavorite functionality is built into the `_FavoriteItemTile` widget in `favorites_screen.dart`:

```dart
onUnfavorite: () async {
  await ref
      .read(favoritesProvider.notifier)
      .toggleFavorite(favorite.item.id, false);
  // Also invalidate study items if viewing that set
  ref.invalidate(studyItemsProvider(favorite.item.studySetId));
},
```

The implementation also correctly invalidates the study items provider so the item's favorite state is updated in the study set detail screen.

## References

- [Source: lib/features/favorites/presentation/screens/favorites_screen.dart]
- [Source: lib/features/study_sets/presentation/providers/study_set_providers.dart - FavoritesNotifier.toggleFavorite]

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story implemented as part of Story 5-2 | dev workflow |

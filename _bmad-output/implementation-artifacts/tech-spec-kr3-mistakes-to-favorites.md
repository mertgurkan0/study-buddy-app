# Tech-Spec: KR3 - Mistakes → Favorites

**Created:** 2026-01-26
**Status:** Ready for Development

## Overview

### Problem Statement

After completing a quiz, users see their mistakes but have no quick way to mark those items for focused review. They would need to manually remember which items they got wrong and navigate to each one individually to mark it as a favorite. This friction reduces the effectiveness of the "favorites" feature for targeted studying.

### Solution

Add the ability to mark incorrect quiz answers as favorites directly from the quiz results screen. Users can either add individual wrong items one by one, or use a "Add All Mistakes" bulk action to favorite all incorrect items at once. This creates a fast path from "I got this wrong" to "I'll study this more."

### Scope

**In Scope:**
- "Add to Favorites" button on each wrong item card in quiz results
- "Add All Mistakes to Favorites" bulk action button
- Visual feedback when items are added (icon change, toast)
- Prevent duplicate additions (item already favorited)

**Out of Scope:**
- Removing from favorites on results screen
- Changing the favorites quiz flow
- Notifications about added favorites

## Context for Development

### Codebase Patterns

1. **Repository Pattern:** `StudySetRepository.updateItem(itemId, isFavorite: true)`
2. **Riverpod Providers:** Use `ref.read()` for mutations, `ref.watch()` for reactive UI
3. **Result Type:** All repository methods return `Result<T>` for error handling
4. **UI Feedback:** Use `ScaffoldMessenger` for snackbars

### Files to Reference

| Purpose | File Path |
|---------|-----------|
| Quiz results screen | `lib/features/quiz/presentation/screens/quiz_results_screen.dart` |
| Study set repository | `lib/features/study_sets/data/repositories/study_set_repository.dart` |
| Study item model | `lib/features/study_sets/domain/models/study_item.dart` |
| Quiz question model | `lib/features/quiz/domain/models/quiz_question.dart` |
| Study set providers | `lib/features/study_sets/presentation/providers/study_set_providers.dart` |

### Technical Decisions

1. **Use existing `studyItemId` from `QuizQuestion`**
   - Already available in `state.questions`
   - Link wrong answers to their source items via question index

2. **Track added state locally in widget**
   - Use `Set<int>` to track which items have been added during this session
   - Prevents duplicate API calls without querying DB

3. **Invalidate favorites provider after bulk add**
   - Ensures favorites list refreshes if user navigates there

## Implementation Plan

### Tasks

- [ ] **Task 1: Extend `_WrongItem` with `studyItemId`**
  - Modify `_WrongItem` class to include `final int studyItemId`
  - Update `_getWrongItems()` to extract `studyItemId` from `questions[answer.questionIndex]`
  - Pass `studyItemId` when creating `_WrongItem` instances

- [ ] **Task 2: Add "Add to Favorites" button to wrong item cards**
  - Add `IconButton` with heart icon to `_buildWrongItemCard()`
  - Track added items in widget state: `final Set<int> _addedToFavorites = {}`
  - On tap: call repository to update `isFavorite: true`
  - Show filled heart icon if already added
  - Show toast: "Added to favorites"

- [ ] **Task 3: Add "Add All Mistakes to Favorites" bulk action**
  - Add button above wrong items list (next to "Items to Review" header)
  - Only show if there are wrong items
  - On tap: iterate through all wrong items, add each to favorites
  - Show toast: "Added X items to favorites"
  - Disable button after use (all items added)

- [ ] **Task 4: Add repository access to results screen**
  - Import `StudySetRepository` and providers
  - Create method `_addToFavorites(int itemId)` that:
    - Calls `repository.updateItem(itemId, isFavorite: true)`
    - Updates local `_addedToFavorites` set
    - Shows success/error feedback

- [ ] **Task 5: Handle edge cases**
  - Item already favorited before quiz: show filled heart, don't re-add
  - Query initial favorite status if needed (or just allow re-add silently)
  - Error handling: show error toast if add fails

- [ ] **Task 6: Apply same pattern to `FavoritesQuizResultsScreen`**
  - Check if favorites quiz results needs same treatment
  - May not need it (user is already studying favorites)

- [ ] **Task 7: Write tests**
  - Unit test: `_getWrongItems` includes `studyItemId`
  - Widget test: tap add to favorites, verify repository called
  - Widget test: bulk add all mistakes
  - Widget test: button disabled after adding

### Acceptance Criteria

- [ ] **AC1:** Given a user on quiz results with wrong answers, when they view a wrong item card, then they see an "Add to Favorites" heart icon button
- [ ] **AC2:** Given a user taps the heart icon on a wrong item, when the action completes, then the item is marked as favorite in the database and the heart icon becomes filled
- [ ] **AC3:** Given a user on quiz results with 3 wrong items, when they tap "Add All Mistakes to Favorites", then all 3 items are added to favorites and a toast shows "Added 3 items to favorites"
- [ ] **AC4:** Given a user has already added an item to favorites, when viewing that item's card, then the heart icon is already filled and tapping it does nothing (or shows "Already in favorites")
- [ ] **AC5:** Given a user adds mistakes to favorites then navigates to the Favorites section, when viewing favorites, then the newly added items appear in the list

## Additional Context

### UI Design

```
┌─────────────────────────────────────────┐
│ Items to Review (3)    [♡ Add All]     │
├─────────────────────────────────────────┤
│ ┌─────────────────────────────────────┐ │
│ │ ✗ Your answer: ephemral        [♡] │ │
│ │ ✓ Correct: ephemeral               │ │
│ │ ┌───────────────────────────────┐  │ │
│ │ │ lasting for a very short time│  │ │
│ │ └───────────────────────────────┘  │ │
│ └─────────────────────────────────────┘ │
│ ┌─────────────────────────────────────┐ │
│ │ ✗ Your answer: abundant        [♥] │ │ ← Already added
│ │ ✓ Correct: ubiquitous              │ │
│ │ ┌───────────────────────────────┐  │ │
│ │ │ present everywhere            │  │ │
│ │ └───────────────────────────────┘  │ │
│ └─────────────────────────────────────┘ │
└─────────────────────────────────────────┘
```

### Dependencies

- No new packages required
- Uses existing: `flutter_riverpod`, Drift database

### Testing Strategy

1. **Unit Tests:** Verify `_WrongItem` now includes `studyItemId`
2. **Widget Tests:** Mock repository, verify favorite toggle calls
3. **Integration (optional):** Full flow from quiz → results → add → check favorites list

### Performance Considerations

- Bulk add: Use single transaction if possible, or accept sequential updates
- Don't block UI during adds - use optimistic updates with local state

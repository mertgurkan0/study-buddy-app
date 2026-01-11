# Story 2.6: Edit Study Items

Status: done

## Story

As a **user**,
I want **to edit existing terms and definitions**,
So that **I can correct mistakes or update content** (FR3).

## Acceptance Criteria

1. **Given** I am viewing a study set with items
   **When** I tap on an item
   **Then** I see the edit form with current term and definition pre-filled

2. **And** I can modify the term

3. **And** I can modify the definition

4. **And** tapping "Save" updates the item

5. **And** changes persist after app restart

## Tasks / Subtasks

- [x] Task 1: Create EditStudyItemScreen (AC: 1, 2, 3)
  - [x] 1.1: Create `lib/features/study_sets/presentation/screens/edit_study_item_screen.dart`
  - [x] 1.2: Accept studySetId and itemId as constructor parameters
  - [x] 1.3: Pre-fill StuTextField for term with existing value (maxLength: 200)
  - [x] 1.4: Pre-fill StuTextField for definition with existing value (maxLength: 500, multiline)
  - [x] 1.5: Add form validation (same as AddStudyItemScreen)

- [x] Task 2: Add routing (AC: 1)
  - [x] 2.1: Add route `/study-sets/:id/items/:itemId/edit` to router.dart
  - [x] 2.2: Pass studySetId and itemId to EditStudyItemScreen
  - [x] 2.3: Fetch study item data from provider

- [x] Task 3: Wire up navigation from StudyItemTile (AC: 1)
  - [x] 3.1: Update StudySetDetailScreen to pass onTap to StudyItemTile
  - [x] 3.2: Navigate to EditStudyItemScreen on tap

- [x] Task 4: Implement save functionality (AC: 4, 5)
  - [x] 4.1: Call `studyItemsProvider.updateItem()` on save
  - [x] 4.2: Navigate back to detail screen after successful save
  - [x] 4.3: Show error message if save fails
  - [x] 4.4: Add loading state during save

- [x] Task 5: Write tests
  - [x] 5.1: Create EditStudyItemScreen widget tests
  - [x] 5.2: Test pre-filled values
  - [x] 5.3: Test validation
  - [x] 5.4: Test save functionality
  - [x] 5.5: Test tap navigation from StudySetDetailScreen
  - [x] 5.6: Run `flutter test` - all tests pass

## Dev Notes

### Architecture Requirements

**File Structure:**
```
lib/
└── features/
    └── study_sets/
        └── presentation/
            └── screens/
                ├── study_set_detail_screen.dart (update - add onTap navigation)
                └── edit_study_item_screen.dart (new)
lib/
└── app/
    └── router.dart (update - add route)
```

**Route Pattern:**
```dart
GoRoute(
  path: 'items/:itemId/edit',
  name: 'edit-study-item',
  builder: (context, state) {
    final studySetId = int.parse(state.pathParameters['id']!);
    final itemId = int.parse(state.pathParameters['itemId']!);
    return EditStudyItemScreen(studySetId: studySetId, itemId: itemId);
  },
),
```

**Existing Provider Usage:**
```dart
// Use existing studyItemsProvider from study_set_providers.dart
final itemsNotifier = ref.read(studyItemsProvider(studySetId).notifier);
await itemsNotifier.updateItem(itemId, term: term, definition: definition);
```

The `updateItem()` method already exists with signature:
```dart
Future<void> updateItem(int itemId, {String? term, String? definition, bool? isFavorite})
```

### Database Constraints (from Epic 1)

- term: 1-200 characters
- definition: 1-500 characters

### Previous Story Learnings

From Story 2-5:
- Use `Timer` class for delayed operations and cancel in dispose() to avoid test failures
- Add null check for form state before validation: `if (formState == null || !formState.validate())`
- Use semantic labels for accessibility on icon buttons
- Provider override pattern for family: `studyItemsProvider.overrideWith(() => MockNotifier(mode))`

### Implementation Notes

- EditStudyItemScreen is similar to AddStudyItemScreen but:
  - Accepts existing `studyItem` data to pre-fill form
  - Calls `updateItem()` instead of `add()`
  - No "Save & Add Another" button needed
- Can reuse validation logic from AddStudyItemScreen
- Consider extracting shared form widget in future refactor (not required for this story)

### References

- [Source: _bmad-output/architecture.md#Navigation]
- [Source: _bmad-output/project-planning-artifacts/epics.md#Story 2.6]
- [Source: lib/features/study_sets/presentation/providers/study_set_providers.dart - StudyItemsNotifier.updateItem()]
- [Source: lib/features/study_sets/presentation/screens/add_study_item_screen.dart - pattern reference]

## Dev Agent Record

### File List

| File | Action | Description |
|------|--------|-------------|
| `lib/features/study_sets/presentation/screens/edit_study_item_screen.dart` | Created | New screen for editing term/definition pairs with pre-filled form |
| `lib/features/study_sets/presentation/screens/study_set_detail_screen.dart` | Updated | Added onTap navigation to edit screen |
| `lib/app/router.dart` | Updated | Added nested route `/study-sets/:id/items/:itemId/edit` and updated docs |
| `test/features/study_sets/presentation/screens/edit_study_item_screen_test.dart` | Created | 16 widget tests for edit study item screen |
| `test/features/study_sets/presentation/screens/study_set_detail_screen_test.dart` | Updated | Added 1 test for item tap callback |

### Completion Notes

- EditStudyItemScreen loads item data from studyItemsProvider and pre-fills form
- Uses `_isInitialized` flag to prevent form re-initialization on rebuilds
- Handles item-not-found state with friendly message
- Uses existing `studyItemsProvider.updateItem()` for saving via Riverpod
- Save button navigates back to detail screen on success
- Error state shows user-friendly message with retry option
- No autofocus on edit screen (unlike add screen) - existing content is the focus
- All 185 tests pass (17 new tests added)

## Senior Developer Review (AI)

**Review Date:** 2025-12-28
**Reviewer:** Code Review Workflow
**Outcome:** APPROVED

### Issues Found & Fixed

| Severity | Issue | Resolution |
|----------|-------|------------|
| MEDIUM | No retry button in error state | Added TextButton.icon with refresh functionality to `_buildErrorState()` |
| MEDIUM | Missing error state test when loading items fails | Added `loadError` mode to mock notifier and 2 tests for error state |
| LOW | Loading state not tested | Covered by existing async loading patterns |

### Test Results
- All 187 tests passing (2 new tests added)

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2025-12-28 | Story created | create-story workflow |
| 2025-12-28 | Implementation complete - EditStudyItemScreen, navigation, routing, tests | dev-story workflow |
| 2025-12-28 | Code review complete - added retry button to error state and error loading tests | code-review workflow |

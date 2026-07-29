# Tech-Spec: KR4 - Per-Item Performance Stats

**Created:** 2026-01-26
**Status:** Ready for Development

## Overview

### Problem Statement

Currently, StudyBuddy shows overall statistics (total sessions, overall accuracy, points) but doesn't show performance at the individual item level. Users can't easily identify which specific terms they're struggling with. Without this visibility, they may repeatedly study items they already know well while neglecting their weak spots.

### Solution

Track accuracy statistics for each study item (correct/incorrect counts per item) and surface this data to users through:
1. Update item-level stats during quiz completion
2. A "Struggling Items" section showing lowest-accuracy items
3. Per-item accuracy indicators in the study set detail view

This enables data-driven studying - users can focus on what they actually need to practice.

### Scope

**In Scope:**
- Update `correctCount`/`incorrectCount` on study items after each quiz
- "Struggling Items" view showing items with lowest accuracy (bottom 5-10)
- Accuracy indicator on study item tiles in study set detail
- Reset stats option (per item or per study set)

**Out of Scope:**
- Spaced repetition algorithm (Phase 2)
- Historical trends / graphs over time
- Predictive "you should study this" recommendations

## Context for Development

### Codebase Patterns

**Already Implemented (Infrastructure Ready!):**
- `StudyItem` model has `correctCount`, `incorrectCount`, `totalAttempts`, `accuracy` properties
- `StudySetRepository.updateItem()` accepts `correctCount`/`incorrectCount` parameters
- `QuizQuestion.studyItemId` links questions to source items

**Not Yet Implemented (Gaps):**
- Quiz completion doesn't update per-item stats
- No UI displays item-level accuracy
- No "struggling items" aggregation

### Files to Reference

| Purpose | File Path |
|---------|-----------|
| Study item model | `lib/features/study_sets/domain/models/study_item.dart` |
| Study set repository | `lib/features/study_sets/data/repositories/study_set_repository.dart` |
| Record quiz result use case | `lib/features/gamification/domain/use_cases/record_quiz_result.dart` |
| Quiz results screen | `lib/features/quiz/presentation/screens/quiz_results_screen.dart` |
| Study set detail screen | `lib/features/study_sets/presentation/screens/study_set_detail_screen.dart` |
| Study item tile widget | `lib/features/study_sets/presentation/widgets/study_item_tile.dart` |
| Profile screen | `lib/features/gamification/presentation/screens/profile_screen.dart` |

### Technical Decisions

1. **Update stats in `RecordQuizResult` use case**
   - Pass item-level answer data to the use case
   - Update each item's counts after recording session
   - Keep existing flow intact, add item updates

2. **Create `ItemAnswerResult` model**
   - Lightweight model: `{studyItemId, isCorrect}`
   - Passed from quiz screens to results recording

3. **Struggling Items Query**
   - Query items where `totalAttempts > 0` and `accuracy < threshold` (e.g., 70%)
   - Order by accuracy ascending (worst first)
   - Limit to 10 items across all study sets

4. **Accuracy Display Format**
   - Show as percentage badge on item tiles
   - Color coding: Red (<50%), Yellow (50-79%), Green (80%+)
   - Only show if `totalAttempts > 0`

## Implementation Plan

### Tasks

- [ ] **Task 1: Create `ItemAnswerResult` model**
  - Create `lib/features/quiz/domain/models/item_answer_result.dart`
  - Fields: `final int studyItemId`, `final bool isCorrect`
  - Simple immutable class

- [ ] **Task 2: Update quiz session state to track item results**
  - Modify `QuizSessionState` to include `List<ItemAnswerResult> itemResults`
  - Update quiz screens to populate `itemResults` when recording answers
  - Map `QuizAnswer` + `QuizQuestion` to `ItemAnswerResult`

- [ ] **Task 3: Extend `RecordQuizResult` to update item stats**
  - Add parameter: `List<ItemAnswerResult> itemResults`
  - After recording session, iterate through `itemResults`
  - For each item: increment `correctCount` or `incorrectCount` via repository
  - Handle errors gracefully (don't fail entire recording if one item fails)

- [ ] **Task 4: Update quiz results screen to pass item results**
  - Build `itemResults` list from `state.answers` and `state.questions`
  - Pass to `userProgressProvider.notifier.recordQuizResult()`
  - Update the provider/use case signature

- [ ] **Task 5: Add accuracy indicator to study item tiles**
  - Modify `StudyItemTile` widget
  - Add accuracy badge (circular or pill-shaped)
  - Show only if `item.totalAttempts > 0`
  - Color: Red (<50%), Amber (50-79%), Green (80%+)
  - Format: "85%" or "3/4"

- [ ] **Task 6: Create "Struggling Items" provider and query**
  - Add method to `StudySetRepository`: `getStrugglingItems(int limit, double maxAccuracy)`
  - Query: `SELECT * FROM study_items WHERE (correctCount + incorrectCount) > 0 AND (correctCount * 100.0 / (correctCount + incorrectCount)) < maxAccuracy ORDER BY accuracy ASC LIMIT limit`
  - Create Riverpod provider: `strugglingItemsProvider`

- [ ] **Task 7: Add "Struggling Items" section to Profile screen**
  - Add new card/section below "Study Statistics"
  - Title: "Items to Review" or "Struggling Items"
  - Show top 5 lowest-accuracy items with term, accuracy, study set name
  - Tap item → navigate to study set detail
  - Empty state: "No struggling items yet - keep studying!"

- [ ] **Task 8: Add "Reset Stats" option**
  - Add method to repository: `resetItemStats(int itemId)` - sets counts to 0
  - Add method: `resetStudySetStats(int studySetId)` - resets all items in set
  - Add UI trigger (long-press on item tile, or in study set options menu)
  - Confirm dialog before reset

- [ ] **Task 9: Write tests**
  - Unit test: `RecordQuizResult` updates item stats correctly
  - Unit test: `getStrugglingItems` returns correct items sorted by accuracy
  - Widget test: Accuracy badge displays correctly based on counts
  - Widget test: Struggling items section shows items
  - Integration: Full quiz flow updates item stats

### Acceptance Criteria

- [ ] **AC1:** Given a user completes a quiz answering "ephemeral" correctly 3 times and incorrectly 1 time, when they view the study item, then it shows 75% accuracy (3/4)
- [ ] **AC2:** Given a user has items with varying accuracy, when viewing the Profile screen, then they see a "Struggling Items" section showing their lowest-accuracy items
- [ ] **AC3:** Given a study item has been answered in quizzes, when viewing that item in the study set detail, then an accuracy indicator badge is visible
- [ ] **AC4:** Given a user has an item at 40% accuracy and another at 90%, when viewing struggling items, then the 40% item appears but the 90% item does not
- [ ] **AC5:** Given a user wants to reset an item's stats, when they use the reset option, then the item's correctCount and incorrectCount return to 0 and accuracy no longer displays
- [ ] **AC6:** Given a user hasn't taken any quizzes yet, when viewing study items, then no accuracy badges are shown (only show after attempts > 0)

## Additional Context

### UI Design - Accuracy Badge on Item Tile

```
┌─────────────────────────────────────────────┐
│ ephemeral                            [75%] │  ← Green badge
│ lasting for a very short time         ♡    │
└─────────────────────────────────────────────┘

┌─────────────────────────────────────────────┐
│ ubiquitous                           [40%] │  ← Red badge
│ present everywhere                    ♡    │
└─────────────────────────────────────────────┘
```

### UI Design - Struggling Items Section (Profile)

```
┌─────────────────────────────────────────────┐
│ 📚 Items to Review                          │
├─────────────────────────────────────────────┤
│ ubiquitous          40%    Vocab Set 1     │
│ ephemeral           45%    Vocab Set 1     │
│ photosynthesis      50%    Biology Terms   │
│ mitochondria        55%    Biology Terms   │
│                                             │
│        [View All Struggling Items]          │
└─────────────────────────────────────────────┘
```

### Dependencies

- No new packages required
- Database schema already supports this (no migration needed)

### Testing Strategy

1. **Unit Tests:**
   - `RecordQuizResult` correctly increments item counts
   - `getStrugglingItems` query logic
   - Accuracy calculation edge cases (0 attempts, all correct, all wrong)

2. **Widget Tests:**
   - Accuracy badge rendering and colors
   - Struggling items list population

3. **Integration Tests:**
   - Full flow: take quiz → check item stats updated → see in struggling items

### Performance Considerations

- Struggling items query: Add index on `(correctCount, incorrectCount)` if slow
- Item stat updates: Batch updates in single transaction during quiz recording
- Cache struggling items provider with appropriate invalidation

### Data Migration

- Existing items have `correctCount = 0`, `incorrectCount = 0`
- No migration needed - they'll start tracking from first quiz after update
- Accuracy badge only shows when `totalAttempts > 0`

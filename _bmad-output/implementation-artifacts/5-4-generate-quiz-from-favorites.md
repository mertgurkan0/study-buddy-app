# Story 5.4: Generate Quiz from Favorites ("Make Me a Test")

Status: done

## Story

As a **user**,
I want **to generate a quiz using only my favorited items**,
So that **I can focus practice on difficult terms** (FR26).

## Acceptance Criteria

1. **Given** I have at least 4 favorited items
   **When** I tap "Make Me a Test" button on Favorites screen
   **Then** I can select quiz type and start a quiz

2. **And** the quiz uses ONLY items marked as favorites

3. **And** all quiz types are available (flashcard, multiple choice, fill-in-blank, matching)

4. **And** minimum 4 items required (matches existing quiz requirements)

5. **And** results are recorded to gamification system

## Tasks / Subtasks

- [x] Task 1: Create FavoritesQuizSetupScreen
  - [x] 1.1: Create `lib/features/quiz/presentation/screens/favorites_quiz_setup_screen.dart`
  - [x] 1.2: Display item count from favorites
  - [x] 1.3: Show quiz type selection
  - [x] 1.4: Handle minimum items requirement

- [x] Task 2: Create Favorites Quiz Screens
  - [x] 2.1: Create route parameters to accept items directly
  - [x] 2.2: Create favorites-specific quiz routes

- [x] Task 3: Add Routes
  - [x] 3.1: Add favorites quiz setup route
  - [x] 3.2: Add favorites quiz screen routes

- [x] Task 4: Update FavoritesScreen
  - [x] 4.1: Add "Make Me a Test" FAB button
  - [x] 4.2: Only show when >= 4 favorites exist

- [x] Task 5: Write Tests
  - [x] 5.1: Run `flutter test` - all tests pass

## Dev Notes

### Implementation Approach

Create a separate quiz flow for favorites that:
1. Uses `favoritesProvider` instead of `studyItemsProvider`
2. Stores items in navigation extra data
3. Passes items directly to quiz session provider

### Routes

```
/favorites/quiz-setup -> FavoritesQuizSetupScreen
/favorites/flashcard-quiz -> FlashcardQuizScreen (with items from extra)
/favorites/fill-in-blank-quiz -> FillInBlankQuizScreen
/favorites/multiple-choice-quiz -> MultipleChoiceQuizScreen
/favorites/matching-quiz -> MatchingQuizScreen
```

## References

- [Source: lib/features/quiz/presentation/screens/quiz_setup_screen.dart]
- [Source: lib/features/favorites/presentation/screens/favorites_screen.dart]

## Change Log

| Date | Change | Author |
|------|--------|--------|
| 2026-01-04 | Story created | dev workflow |

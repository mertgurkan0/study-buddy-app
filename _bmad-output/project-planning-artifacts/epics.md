---
stepsCompleted: [1, 2, 3, 4]
status: complete
completedAt: '2024-12-27'
inputDocuments:
  - _bmad-output/prd.md
  - _bmad-output/architecture.md
workflowType: 'epics-and-stories'
project_name: 'study-buddy-app'
user_name: 'mg'
date: '2024-12-27'
---

# StuBuddy - Epic Breakdown

## Overview

This document provides the complete epic and story breakdown for StuBuddy, decomposing the requirements from the PRD and Architecture into implementable stories.

## Requirements Inventory

### Functional Requirements

**Content Management (FR1-FR8):**
- FR1: User can create a new study set with a title
- FR2: User can add term/definition pairs to a study set
- FR3: User can edit existing terms and definitions
- FR4: User can delete individual study items
- FR5: User can delete an entire study set
- FR6: User can view a list of all study sets
- FR7: User can open a study set to view its contents
- FR8: User can see the count of items in each study set

**Quiz & Learning (FR9-FR17):**
- FR9: User can start a quiz session from any study set
- FR10: User can complete fill-in-the-blank exercises
- FR11: User can complete matching pair exercises
- FR12: User can complete multiple choice exercises
- FR13: User can review content using flashcard mode
- FR14: User can see immediate feedback on correct/incorrect answers
- FR15: User can view session results after completing a quiz
- FR16: User can see which items they got wrong in a session
- FR17: System generates quizzes randomly from study set content

**Gamification & Progress (FR18-FR23):**
- FR18: User earns points (XP) for correct quiz answers
- FR19: User can view their total accumulated points
- FR20: System tracks consecutive days of study (streak)
- FR21: User can view their current streak count
- FR22: User can view their quiz accuracy statistics
- FR23: User can view their study session history

**Favorites & Custom Testing (FR24-FR27):**
- FR24: User can mark/unmark any study item as a favorite
- FR25: User can view a list of all favorited items
- FR26: User can generate a quiz from only their favorited items ("Make me a test")
- FR27: User can remove items from favorites

**Onboarding & User Experience (FR28-FR32):**
- FR28: First-time user sees a welcome/onboarding flow
- FR29: User can skip or complete onboarding
- FR30: User can access app settings
- FR31: User can configure notification preferences
- FR32: User can view a profile/stats summary screen

**Notifications (FR33-FR36):**
- FR33: System can send local streak reminder notifications
- FR34: System can send local study prompt notifications
- FR35: User can enable/disable notifications in settings
- FR36: User can set preferred notification time

**Data & Offline (FR37-FR40):**
- FR37: All user data persists locally on device
- FR38: App functions fully without internet connection
- FR39: User data survives app restart
- FR40: User can use all features offline

### Non-Functional Requirements

**Performance:**
- NFR1: App launch < 2 seconds to interactive
- NFR2: Quiz generation < 500ms
- NFR3: Screen transitions at 60fps animations
- NFR4: Input response < 100ms feedback
- NFR5: Local DB operations < 200ms read/write

**Reliability:**
- NFR6: Zero data loss on app restart
- NFR7: Crash recovery - resume from last state
- NFR8: Support 100+ study sets, 10,000+ items
- NFR9: 100% functionality without network

**Accessibility:**
- NFR10: Touch targets minimum 44x44 points
- NFR11: Color contrast meets WCAG AA (maroon on white)
- NFR12: Respect iOS Dynamic Type settings
- NFR13: Basic VoiceOver support for quiz navigation

**Security:**
- NFR14: iOS standard sandbox protection for local storage
- NFR15: Zero network calls in MVP
- NFR16: No analytics or tracking

### Additional Requirements (from Architecture)

**Project Initialization:**
- Starter template: `flutter create --org com.stubuddy --platforms ios stubuddy`
- Dependencies: Riverpod, Drift, go_router, flutter_local_notifications, logging

**Technical Architecture:**
- Strategy Pattern for extensible quiz engine (QuizType interface)
- Domain-Driven gamification with use cases
- Result<T> sealed class for error handling
- Feature-first project structure with layered organization
- Repository pattern for data access

**Design System:**
- Stu-prefixed custom widgets (StuCard, StuButton, StuMascot)
- Maroon/white theme (#800020 primary)
- Consistent naming patterns (snake_case files, PascalCase classes)

**CI/CD:**
- Codemagic for iOS builds
- TestFlight distribution

### FR Coverage Map

| FR | Epic | Description |
|----|------|-------------|
| FR1 | Epic 2 | Create study set with title |
| FR2 | Epic 2 | Add term/definition pairs |
| FR3 | Epic 2 | Edit terms and definitions |
| FR4 | Epic 2 | Delete individual study items |
| FR5 | Epic 2 | Delete entire study set |
| FR6 | Epic 2 | View list of all study sets |
| FR7 | Epic 2 | Open study set to view contents |
| FR8 | Epic 2 | See count of items in each set |
| FR9 | Epic 3 | Start quiz session from study set |
| FR10 | Epic 3 | Complete fill-in-the-blank exercises |
| FR11 | Epic 3 | Complete matching pair exercises |
| FR12 | Epic 3 | Complete multiple choice exercises |
| FR13 | Epic 3 | Review content using flashcard mode |
| FR14 | Epic 3 | See immediate feedback on answers |
| FR15 | Epic 3 | View session results after quiz |
| FR16 | Epic 3 | See which items were wrong |
| FR17 | Epic 3 | System generates quizzes randomly |
| FR18 | Epic 4 | Earn points (XP) for correct answers |
| FR19 | Epic 4 | View total accumulated points |
| FR20 | Epic 4 | Track consecutive days of study |
| FR21 | Epic 4 | View current streak count |
| FR22 | Epic 4 | View quiz accuracy statistics |
| FR23 | Epic 4 | View study session history |
| FR24 | Epic 5 | Mark/unmark items as favorites |
| FR25 | Epic 5 | View list of all favorited items |
| FR26 | Epic 5 | Generate quiz from favorites |
| FR27 | Epic 5 | Remove items from favorites |
| FR28 | Epic 6 | First-time user sees onboarding |
| FR29 | Epic 6 | Skip or complete onboarding |
| FR30 | Epic 6 | Access app settings |
| FR31 | Epic 6 | Configure notification preferences |
| FR32 | Epic 6 | View profile/stats summary |
| FR33 | Epic 7 | Send local streak reminders |
| FR34 | Epic 7 | Send local study prompts |
| FR35 | Epic 7 | Enable/disable notifications |
| FR36 | Epic 7 | Set preferred notification time |
| FR37 | Epic 2 | All data persists locally |
| FR38 | Epic 2 | App functions fully offline |
| FR39 | Epic 2 | Data survives app restart |
| FR40 | Epic 2 | All features work offline |

## Epic List

### Epic 1: Project Foundation & App Shell
Establish the technical foundation and app navigation structure so users can launch the app and navigate between screens smoothly.

**FRs covered:** Technical foundation (enables FR37-FR40)
**Architecture:** Flutter project setup, Drift database, Riverpod providers, go_router navigation, design system (StuCard, StuButton, StuMascot, StuTheme)

---

### Epic 2: Study Set Management
Users can create and organize their study materials with full CRUD operations and persistent local storage.

**FRs covered:** FR1, FR2, FR3, FR4, FR5, FR6, FR7, FR8, FR37, FR38, FR39, FR40
**User value:** "I can organize all my study materials and they're always saved"

---

### Epic 3: Quiz Engine & Learning Experience
Users can test themselves with four engaging quiz types and see immediate feedback on their progress.

**FRs covered:** FR9, FR10, FR11, FR12, FR13, FR14, FR15, FR16, FR17
**User value:** "I can actively test myself in fun, engaging ways"

---

### Epic 4: Gamification & Progress Tracking
Users stay motivated through visible progress with points, streaks, and statistics.

**FRs covered:** FR18, FR19, FR20, FR21, FR22, FR23
**User value:** "I can see my progress and stay motivated to keep studying"

---

### Epic 5: Favorites & Custom Testing
Users can mark items they struggle with and generate focused tests from their favorites.

**FRs covered:** FR24, FR25, FR26, FR27
**User value:** "I can focus on what I need to study most"

---

### Epic 6: Onboarding & User Experience
First-time users get a welcoming introduction, and all users can customize their experience.

**FRs covered:** FR28, FR29, FR30, FR31, FR32
**User value:** "I understand how to use the app and can customize it"

---

### Epic 7: Notifications
Users receive gentle reminders to maintain their study habits.

**FRs covered:** FR33, FR34, FR35, FR36
**User value:** "The app helps me maintain my study habit"

---

## Epic 1: Project Foundation & App Shell

Establish the technical foundation and app navigation structure so users can launch the app and navigate between screens smoothly.

### Story 1.1: Initialize Flutter Project with Core Dependencies

As a **developer**,
I want **a properly initialized Flutter project with all core dependencies configured**,
So that **I have a solid foundation to build features on**.

**Acceptance Criteria:**

**Given** a fresh development environment
**When** the Flutter project is created with `flutter create --org com.stubuddy --platforms ios stubuddy`
**Then** the project compiles and runs on iOS simulator
**And** pubspec.yaml includes: flutter_riverpod, go_router, drift, sqlite3_flutter_libs, path_provider, path, flutter_local_notifications, logging
**And** the project structure follows the architecture (lib/app, lib/core, lib/features, lib/shared)

---

### Story 1.2: Set Up Drift Database Schema

As a **developer**,
I want **the Drift database configured with core tables**,
So that **data can be persisted locally**.

**Acceptance Criteria:**

**Given** the Flutter project from Story 1.1
**When** Drift is configured with database.dart and tables
**Then** study_sets table exists with columns: id, title, created_at, updated_at
**And** study_items table exists with columns: id, study_set_id, term, definition, is_favorite, correct_count, incorrect_count
**And** user_progress table exists with columns: id, total_points, current_streak, last_study_date
**And** session_history table exists with columns: id, study_set_id, completed_at, correct_answers, total_questions
**And** `dart run build_runner build` generates database.g.dart successfully

---

### Story 1.3: Create App Shell with Navigation

As a **user**,
I want **to navigate between main app sections**,
So that **I can access different features of the app**.

**Acceptance Criteria:**

**Given** the app is launched
**When** the main screen loads
**Then** bottom navigation displays: Home, Favorites, Profile
**And** tapping each tab navigates to the corresponding screen (placeholder screens)
**And** go_router is configured with routes: `/`, `/favorites`, `/profile`, `/study-sets/:id`
**And** navigation state is preserved when switching tabs

---

### Story 1.4: Implement Design System Foundation

As a **developer**,
I want **reusable themed components matching the mockups**,
So that **the app has a consistent look and feel**.

**Acceptance Criteria:**

**Given** the app runs
**When** design system widgets are used
**Then** StuTheme provides maroon primary color (#800020), white background
**And** StuButton renders as pill-shaped button with correct styling
**And** StuCard renders with soft shadows and rounded corners
**And** StuTextField renders with consistent input styling
**And** StuLoading shows a branded loading indicator
**And** all touch targets are minimum 44x44 points

---

### Story 1.5: Create StuMascot Component

As a **user**,
I want **to see a friendly mascot throughout the app**,
So that **the app feels welcoming and engaging**.

**Acceptance Criteria:**

**Given** the StuMascot widget is used
**When** rendered with different moods
**Then** mascot displays correctly for mood: happy
**And** mascot displays correctly for mood: thinking
**And** mascot displays correctly for mood: celebrating
**And** mascot images are loaded from assets/images/

---

## Epic 2: Study Set Management

Users can create and organize their study materials with full CRUD operations and persistent local storage.

### Story 2.1: Create Study Set Repository and Provider

As a **developer**,
I want **a repository layer for study set data access**,
So that **features can interact with study data consistently**.

**Acceptance Criteria:**

**Given** the Drift database from Epic 1
**When** StudySetRepository is implemented
**Then** repository provides: create, getAll, getById, update, delete methods
**And** each method returns Result<T> for explicit error handling
**And** studySetRepositoryProvider is available via Riverpod
**And** studySetListProvider watches repository and provides AsyncValue<List<StudySet>>

---

### Story 2.2: Display Study Sets List

As a **user**,
I want **to see all my study sets on the home screen**,
So that **I can quickly access my study materials** (FR6).

**Acceptance Criteria:**

**Given** I am on the home screen
**When** the screen loads
**Then** I see a list of all my study sets
**And** each study set shows its title
**And** each study set shows the count of items (FR8)
**And** empty state shows mascot with "Create your first study set" message
**And** loading state shows StuLoading indicator

---

### Story 2.3: Create New Study Set

As a **user**,
I want **to create a new study set with a title**,
So that **I can organize my study materials** (FR1).

**Acceptance Criteria:**

**Given** I am on the home screen
**When** I tap the "+" or "Create" button
**Then** I see a form to enter a study set title
**And** I can enter a title up to 100 characters
**And** tapping "Save" creates the study set and returns to home
**And** the new study set appears in my list
**And** data persists after app restart (FR37, FR39)
**And** validation prevents empty titles

---

### Story 2.4: View Study Set Contents

As a **user**,
I want **to open a study set and see its contents**,
So that **I can review what I'm studying** (FR7).

**Acceptance Criteria:**

**Given** I have a study set with items
**When** I tap on the study set from the list
**Then** I navigate to the study set detail screen
**And** I see the study set title
**And** I see a list of all term/definition pairs
**And** each item shows the term prominently
**And** each item shows the definition below the term
**And** empty state shows "Add your first item" prompt

---

### Story 2.5: Add Term/Definition Pairs

As a **user**,
I want **to add term/definition pairs to my study set**,
So that **I can build my study content** (FR2).

**Acceptance Criteria:**

**Given** I am viewing a study set
**When** I tap "Add Item" button
**Then** I see a form with term and definition fields
**And** I can enter a term (up to 200 characters)
**And** I can enter a definition (up to 500 characters)
**And** tapping "Save" adds the item to the study set
**And** the new item appears in the list immediately
**And** I can add multiple items in succession
**And** validation prevents empty term or definition

---

### Story 2.6: Edit Study Items

As a **user**,
I want **to edit existing terms and definitions**,
So that **I can correct mistakes or update content** (FR3).

**Acceptance Criteria:**

**Given** I am viewing a study set with items
**When** I tap on an item or tap an edit button
**Then** I see the edit form with current term and definition pre-filled
**And** I can modify the term
**And** I can modify the definition
**And** tapping "Save" updates the item
**And** changes persist after app restart

---

### Story 2.7: Delete Study Items

As a **user**,
I want **to delete individual study items**,
So that **I can remove content I no longer need** (FR4).

**Acceptance Criteria:**

**Given** I am viewing a study set with items
**When** I swipe left on an item or tap delete
**Then** I see a confirmation prompt
**And** confirming deletes the item from the set
**And** the item is removed from the list immediately
**And** the item count updates accordingly
**And** deletion persists after app restart

---

### Story 2.8: Delete Study Set

As a **user**,
I want **to delete an entire study set**,
So that **I can remove study materials I no longer need** (FR5).

**Acceptance Criteria:**

**Given** I am viewing a study set
**When** I tap the delete/trash button
**Then** I see a confirmation dialog warning this will delete all items
**And** confirming deletes the study set and all its items
**And** I am navigated back to the home screen
**And** the study set no longer appears in my list
**And** deletion persists after app restart

---

## Epic 3: Quiz Engine & Learning Experience

Users can test themselves with four engaging quiz types and see immediate feedback on their progress.

### Story 3.1: Implement Quiz Engine with Strategy Pattern

As a **developer**,
I want **an extensible quiz engine using Strategy Pattern**,
So that **new quiz types can be added easily**.

**Acceptance Criteria:**

**Given** the architecture requires extensible quiz types
**When** QuizEngine is implemented
**Then** QuizType abstract interface defines: name, buildQuestion(), generateQuestions()
**And** QuizEngine accepts any QuizType implementation
**And** quizEngineProvider is available via Riverpod
**And** QuizSessionState tracks: currentQuestion, totalQuestions, correctAnswers, answers list
**And** QuizSessionNotifier manages quiz flow state

---

### Story 3.2: Create Quiz Setup Screen

As a **user**,
I want **to configure and start a quiz from my study set**,
So that **I can choose how to study** (FR9).

**Acceptance Criteria:**

**Given** I am viewing a study set with at least 4 items
**When** I tap "Start Quiz" button
**Then** I see a quiz setup screen
**And** I can select quiz type: Fill-in-the-blank, Matching, Multiple Choice, Flashcards
**And** I see the number of items that will be in the quiz
**And** tapping "Start" begins the quiz session
**And** if study set has fewer than 4 items, show message to add more

---

### Story 3.3: Implement Flashcard Quiz Type

As a **user**,
I want **to review content using flashcard mode**,
So that **I can quickly review terms and definitions** (FR13).

**Acceptance Criteria:**

**Given** I start a Flashcard quiz
**When** the quiz begins
**Then** I see a card showing the term
**And** tapping the card flips to reveal the definition
**And** I can mark the card as "Got it" or "Need practice"
**And** swiping or tapping next shows the next card
**And** I see progress indicator (e.g., "3 of 10")
**And** after all cards, I see results summary (FR15)

---

### Story 3.4: Implement Fill-in-the-Blank Quiz Type

As a **user**,
I want **to complete fill-in-the-blank exercises**,
So that **I can actively recall terms** (FR10).

**Acceptance Criteria:**

**Given** I start a Fill-in-the-blank quiz
**When** a question displays
**Then** I see the definition with a blank where the term should be
**And** I see a text input field to type my answer
**And** submitting shows immediate feedback: correct (green) or incorrect (red) (FR14)
**And** if incorrect, I see the correct answer
**And** quiz advances to next question after feedback
**And** progress indicator shows current question number

---

### Story 3.5: Implement Multiple Choice Quiz Type

As a **user**,
I want **to complete multiple choice exercises**,
So that **I can recognize correct terms** (FR12).

**Acceptance Criteria:**

**Given** I start a Multiple Choice quiz
**When** a question displays
**Then** I see the definition as the question
**And** I see 4 answer options (1 correct term + 3 random terms from the set)
**And** tapping an option shows immediate feedback (FR14)
**And** correct answer highlights in green
**And** incorrect selection highlights in red with correct answer shown
**And** quiz advances after feedback delay
**And** questions are generated randomly (FR17)

---

### Story 3.6: Implement Matching Pairs Quiz Type

As a **user**,
I want **to complete matching pair exercises**,
So that **I can connect terms with definitions** (FR11).

**Acceptance Criteria:**

**Given** I start a Matching Pairs quiz
**When** the game displays
**Then** I see terms on one side and definitions on the other (shuffled)
**And** I can tap a term then tap a definition to match
**And** correct matches are visually confirmed and locked (FR14)
**And** incorrect matches shake and reset
**And** game completes when all pairs are matched
**And** time taken is optionally displayed
**And** results show how many attempts were needed

---

### Story 3.7: Quiz Session Results Screen

As a **user**,
I want **to view my session results after completing a quiz**,
So that **I know how well I did** (FR15, FR16).

**Acceptance Criteria:**

**Given** I complete a quiz session
**When** the results screen displays
**Then** I see total score (e.g., "8/10 correct")
**And** I see percentage accuracy
**And** I see a list of items I got wrong (FR16)
**And** wrong items show the correct answer
**And** I can tap "Try Again" to restart with same settings
**And** I can tap "Done" to return to study set
**And** mascot shows celebrating mood for good scores (>80%)

---

## Epic 4: Gamification & Progress Tracking

Users stay motivated through visible progress with points, streaks, and statistics.

### Story 4.1: Implement Gamification Repository and Use Cases

As a **developer**,
I want **a domain-driven gamification layer**,
So that **points, streaks, and stats are managed consistently**.

**Acceptance Criteria:**

**Given** the architecture specifies Domain-Driven gamification
**When** GamificationRepository and use cases are implemented
**Then** GamificationRepository provides: getProgress, updatePoints, updateStreak, recordSession
**And** RecordQuizResult use case updates points and streak on quiz completion
**And** UpdateStreak use case calculates streak based on last_study_date
**And** CalculateStats use case computes accuracy from session history
**And** providers expose: pointsProvider, streakProvider, statsProvider

---

### Story 4.2: Award Points for Quiz Answers

As a **user**,
I want **to earn points (XP) for correct quiz answers**,
So that **I feel rewarded for studying** (FR18).

**Acceptance Criteria:**

**Given** I complete a quiz question correctly
**When** the answer is submitted
**Then** I earn 10 XP per correct answer
**And** points animation shows "+10 XP" briefly
**And** total points are updated in user_progress table
**And** points persist after app restart
**And** bonus points (e.g., +5) for perfect quiz scores

---

### Story 4.3: Display Total Points

As a **user**,
I want **to view my total accumulated points**,
So that **I can see my overall progress** (FR19).

**Acceptance Criteria:**

**Given** I have earned points
**When** I view the profile screen
**Then** I see my total XP prominently displayed
**And** points are formatted with thousands separator (e.g., "1,250 XP")
**And** points update in real-time after quiz completion
**And** mascot reacts to point milestones (e.g., celebrating at 1000 XP)

---

### Story 4.4: Track Study Streak

As a **user**,
I want **the app to track my consecutive study days**,
So that **I'm motivated to study daily** (FR20).

**Acceptance Criteria:**

**Given** I complete at least one quiz
**When** the session ends
**Then** today's date is recorded as last_study_date
**And** if I studied yesterday, streak increments by 1
**And** if I missed a day, streak resets to 1
**And** streak calculation uses device local date
**And** streak persists after app restart

---

### Story 4.5: Display Current Streak

As a **user**,
I want **to view my current streak count**,
So that **I know how many days I've studied in a row** (FR21).

**Acceptance Criteria:**

**Given** I have a study streak
**When** I view the profile screen
**Then** I see my streak displayed prominently (e.g., "7 DAYS")
**And** streak shows fire/flame icon or similar visual
**And** streak of 0 shows encouraging message to start
**And** milestone streaks (7, 30, 100 days) have special visual treatment

---

### Story 4.6: Display Quiz Accuracy Statistics

As a **user**,
I want **to view my quiz accuracy statistics**,
So that **I know how well I'm learning** (FR22).

**Acceptance Criteria:**

**Given** I have completed quizzes
**When** I view the profile screen
**Then** I see overall accuracy percentage
**And** accuracy is calculated from all session_history records
**And** I see total questions answered
**And** I see total correct answers
**And** stats update after each completed quiz

---

### Story 4.7: Display Study Session History

As a **user**,
I want **to view my study session history**,
So that **I can see my recent activity** (FR23).

**Acceptance Criteria:**

**Given** I have completed quiz sessions
**When** I view the profile screen or history section
**Then** I see a list of recent sessions
**And** each session shows: date, study set name, score (e.g., "8/10")
**And** sessions are sorted by most recent first
**And** I can see at least the last 20 sessions
**And** tapping a session shows which items were missed

---

## Epic 5: Favorites & Custom Testing

Users can mark items they struggle with and generate focused tests from their favorites.

### Story 5.1: Mark Items as Favorites

As a **user**,
I want **to mark study items as favorites**,
So that **I can flag items I need to focus on** (FR24).

**Acceptance Criteria:**

**Given** I am viewing a study set or taking a quiz
**When** I tap the heart/favorite icon on an item
**Then** the item is marked as a favorite
**And** the heart icon fills in to indicate favorited state
**And** tapping again removes the favorite (toggle) (FR27)
**And** favorite status persists after app restart
**And** is_favorite column is updated in study_items table

---

### Story 5.2: View Favorites List

As a **user**,
I want **to view a list of all my favorited items**,
So that **I can see what I need to study most** (FR25).

**Acceptance Criteria:**

**Given** I have marked items as favorites
**When** I navigate to the Favorites tab
**Then** I see a list of all favorited items across all study sets
**And** each item shows: term, definition, and source study set name
**And** items are grouped by study set or shown in a flat list
**And** empty state shows "No favorites yet" with helpful message
**And** I can tap an item to navigate to its study set

---

### Story 5.3: Remove Items from Favorites

As a **user**,
I want **to remove items from my favorites list**,
So that **I can manage my focus items** (FR27).

**Acceptance Criteria:**

**Given** I am viewing the Favorites list
**When** I tap the heart icon on a favorited item
**Then** the item is removed from favorites
**And** the item disappears from the favorites list
**And** the item still exists in its original study set
**And** I can re-add it to favorites from the study set

---

### Story 5.4: Generate Quiz from Favorites ("Make Me a Test")

As a **user**,
I want **to generate a quiz from only my favorited items**,
So that **I can focus on my weak areas** (FR26).

**Acceptance Criteria:**

**Given** I have at least 4 items in my favorites
**When** I tap "Make Me a Test" button on the Favorites screen
**Then** I see the quiz setup screen with favorites as the source
**And** I can select quiz type (Fill-in-blank, Matching, Multiple Choice, Flashcards)
**And** the quiz uses only my favorited items
**And** quiz results track back to the original study items
**And** if fewer than 4 favorites, show message to add more favorites
**And** after quiz, wrong items remain in favorites for continued focus

---

## Epic 6: Onboarding & User Experience

First-time users get a welcoming introduction, and all users can customize their experience.

### Story 6.1: Create Splash Screen

As a **user**,
I want **to see a branded splash screen when the app launches**,
So that **the app feels polished and professional**.

**Acceptance Criteria:**

**Given** I launch the app
**When** the app is loading
**Then** I see the StuBuddy logo and mascot
**And** the splash uses the maroon/white brand colors
**And** splash displays for 1-2 seconds minimum
**And** app transitions smoothly to next screen
**And** splash matches the cover.png mockup design

---

### Story 6.2: Implement Onboarding Flow

As a **first-time user**,
I want **to see a welcome/onboarding flow**,
So that **I understand how to use the app** (FR28).

**Acceptance Criteria:**

**Given** I am opening the app for the first time
**When** the splash screen completes
**Then** I see an onboarding flow with 2-3 pages
**And** page 1: Welcome message with mascot, "Let's get started"
**And** page 2: Brief explanation of creating study sets
**And** page 3: Brief explanation of quizzes and gamification
**And** I can swipe between pages
**And** dots indicator shows current page
**And** onboarding matches transition.png mockup style

---

### Story 6.3: Skip or Complete Onboarding

As a **user**,
I want **to skip or complete the onboarding**,
So that **I can get to studying quickly** (FR29).

**Acceptance Criteria:**

**Given** I am in the onboarding flow
**When** I tap "Skip" button
**Then** onboarding closes and I go to home screen
**And** when I complete the last page and tap "Get Started"
**Then** onboarding closes and I go to home screen
**And** onboarding_completed flag is saved to local storage
**And** onboarding does not show again on subsequent launches

---

### Story 6.4: Create Settings Screen

As a **user**,
I want **to access app settings**,
So that **I can customize my experience** (FR30).

**Acceptance Criteria:**

**Given** I am in the app
**When** I navigate to Profile and tap Settings
**Then** I see a settings screen with options
**And** settings include: Notifications section
**And** settings include: About section (version info)
**And** settings include: Help/Feedback option
**And** settings screen matches settings.png mockup style
**And** each setting navigates to appropriate detail screen

---

### Story 6.5: Notification Preferences in Settings

As a **user**,
I want **to configure notification preferences in settings**,
So that **I control how the app reminds me** (FR31).

**Acceptance Criteria:**

**Given** I am in the Settings screen
**When** I tap on Notifications section
**Then** I see notification preference options
**And** I can toggle streak reminders on/off
**And** I can toggle study prompts on/off
**And** preferences are saved to local storage
**And** preferences persist after app restart
**And** this prepares for Epic 7 notification implementation

---

### Story 6.6: Create Profile/Stats Summary Screen

As a **user**,
I want **to view a profile/stats summary screen**,
So that **I can see my progress at a glance** (FR32).

**Acceptance Criteria:**

**Given** I tap the Profile tab
**When** the profile screen loads
**Then** I see my current streak prominently (e.g., "5 DAYS")
**And** I see my total points (e.g., "1,020 XP")
**And** I see my accuracy percentage
**And** I see the mascot with appropriate mood
**And** I see a "Settings" button/icon
**And** profile screen matches profile.png mockup design
**And** stats pull from gamification providers (Epic 4)

---

## Epic 7: Notifications

Users receive gentle reminders to maintain their study habits.

### Story 7.1: Set Up Local Notifications Service

As a **developer**,
I want **a notification service configured**,
So that **the app can send local notifications**.

**Acceptance Criteria:**

**Given** flutter_local_notifications is in dependencies
**When** NotificationService is implemented
**Then** service initializes on app startup
**And** iOS notification permissions are requested appropriately
**And** service provides: scheduleNotification, cancelNotification, cancelAll methods
**And** notification_service.dart lives in core/services/

---

### Story 7.2: Implement Streak Reminder Notifications

As a **user**,
I want **to receive streak reminder notifications**,
So that **I don't forget to study and break my streak** (FR33).

**Acceptance Criteria:**

**Given** I have streak reminders enabled in settings
**When** the scheduled reminder time arrives
**Then** I receive a local notification
**And** notification shows: "Don't break your X-day streak!"
**And** tapping notification opens the app
**And** notification only fires if I haven't studied today
**And** notification respects user's preferred time (FR36)

---

### Story 7.3: Implement Study Prompt Notifications

As a **user**,
I want **to receive study prompt notifications**,
So that **I'm reminded to practice regularly** (FR34).

**Acceptance Criteria:**

**Given** I have study prompts enabled in settings
**When** the scheduled prompt time arrives
**Then** I receive a local notification
**And** notification shows encouraging message: "Time for a quick quiz?"
**And** tapping notification opens the app
**And** prompts respect a reasonable frequency (max 1/day)
**And** prompts don't fire if user already studied today

---

### Story 7.4: Enable/Disable Notifications

As a **user**,
I want **to enable or disable notifications in settings**,
So that **I control whether the app interrupts me** (FR35).

**Acceptance Criteria:**

**Given** I am in notification settings
**When** I toggle "Streak Reminders" off
**Then** streak reminder notifications are cancelled
**And** when I toggle it back on, notifications are rescheduled
**And** same behavior for "Study Prompts" toggle
**And** toggle states persist after app restart
**And** disabling all notifications cancels all scheduled notifications

---

### Story 7.5: Set Preferred Notification Time

As a **user**,
I want **to set my preferred notification time**,
So that **reminders come at a convenient time** (FR36).

**Acceptance Criteria:**

**Given** I am in notification settings
**When** I tap on "Reminder Time"
**Then** I see a time picker
**And** I can select my preferred time (e.g., 8:00 PM)
**And** saving updates the scheduled notification time
**And** preference persists after app restart
**And** default time is 7:00 PM if not set

---

## Epic 8: Design Polish & Brand Alignment

Align the app's visual identity with Berfin's original designs and establish consistent, professional branding throughout.

**Designer:** Berfin Yildiz (original designs in `/initial-designs/`)
**User value:** "The app looks and feels exactly like what was envisioned - professional, cohesive, delightful"

---

### Story 8.1: Rename App to StudyBuddy

As a **user**,
I want **the app to be named "StudyBuddy"**,
So that **the branding matches the original design vision**.

**Acceptance Criteria:**

**Given** the app is installed on any platform
**When** the user views the app name
**Then** it displays as "StudyBuddy" (not "StuBuddy")
**And** the app bundle/package ID remains `com.stubuddy.stubuddy` for continuity
**And** all user-visible app name references are updated
**And** the app title in the app bar shows "StudyBuddy"

**Reference:** `initial-designs/cover.png` for logo text styling

---

### Story 8.2: Implement Custom App Icon

As a **user**,
I want **the app icon to show the cute dog and cat design**,
So that **the app is instantly recognizable and matches Berfin's vision**.

**Acceptance Criteria:**

**Given** the app is installed
**When** the user views the app icon on their home screen or taskbar
**Then** they see the dog and cat illustration in a maroon circle
**And** the icon matches the design from `initial-designs/cover.png`
**And** icon is properly sized for iOS (15 unique icon files)
**And** icon is properly sized for Windows (ico format for desktop)
**And** web icons are updated for consistent branding (favicon, PWA icons)

**Target Platforms:** iOS, Windows, Web (Android deferred to future phase)

**Assets approach:**
- Extract dog & cat mascot illustration from `initial-designs/cover.png`
- Clean up/isolate the mascot from the composite image
- Generate all required icon sizes from extracted source

**Note:** Using existing PNG asset; high-resolution vector not available. Minor quality loss at extreme sizes acceptable for MVP.

---

### Story 8.3: Add Logo to Key Screens

As a **user**,
I want **to see the StudyBuddy logo on key screens**,
So that **the app feels branded and polished**.

**Acceptance Criteria:**

**Given** the user opens the app
**When** they view the splash screen
**Then** they see the dog & cat logo with "stubuddy" text below
**And** the onboarding screens feature the logo appropriately
**And** the About section in Settings displays the logo
**And** logo styling matches `initial-designs/cover.png`

**Screens to update:**
- Splash screen (primary logo placement)
- Onboarding page 1 (welcome with logo)
- Settings → About section

---

### Story 8.4: Redesign Profile Page

As a **user**,
I want **the profile page to match Berfin's original design**,
So that **I have a visually appealing view of my progress**.

**Acceptance Criteria:**

**Given** I navigate to the Profile tab
**When** the profile screen loads
**Then** I see a maroon header section at the top
**And** the header contains a notification bell icon (top right)
**And** below the header, I see my stats in an "OVERVIEW" section
**And** stats display as pill-shaped rounded buttons:
  - "X DAYS STRIKE" (streak count)
  - "X POINT" (total points)
  - Optionally: "X ROSETTE" (achievements/badges placeholder)
**And** the overall layout matches `initial-designs/profile.png`
**And** existing functionality (points, streak, stats) remains intact

**Design Reference:** `initial-designs/profile.png`

---

### Story 8.5: Redesign Settings Page

As a **user**,
I want **the settings page to use rounded pill buttons**,
So that **the UI matches Berfin's clean, modern design**.

**Acceptance Criteria:**

**Given** I navigate to Settings
**When** the settings screen loads
**Then** I see a vertical list of rounded pill buttons
**And** each button has light grey background with maroon text
**And** buttons have consistent padding and spacing
**And** the button style matches `initial-designs/settings.png`
**And** existing settings functionality remains intact:
  - Notifications (navigates to notification settings)
  - About (shows app info)
  - Help/Feedback option
**And** buttons have appropriate touch feedback

**Design Reference:** `initial-designs/settings.png`

---

## Epic 9: iOS Device Deployment & Validation

Get StudyBuddy running on Berfin's physical iPhone with verified data persistence, enabling real-world testing on the target platform.

**User value:** "I can use StudyBuddy on my iPhone, save my study sets, close the app, and pick up right where I left off"
**Nature:** Primarily setup/configuration/guidance — minimal code changes expected
**Prerequisites:** Mac with Xcode installed (confirmed), Flutter NOT yet installed on Mac

---

### Story 9.1: Set Up Flutter iOS Development Environment on Mac

As a **developer**,
I want **Flutter SDK installed and configured for iOS development on my Mac**,
So that **I can build and deploy StudyBuddy to a physical iPhone**.

**Acceptance Criteria:**

**Given** a Mac with Xcode already installed
**When** the Flutter development environment is set up
**Then** Flutter SDK is installed and available on PATH
**And** `flutter doctor` shows no errors for iOS development
**And** CocoaPods is installed (`sudo gem install cocoapods` or via Homebrew)
**And** Xcode command-line tools are configured (`xcode-select --install`)
**And** iOS simulator launches successfully via `flutter run -d ios`
**And** the StudyBuddy project resolves all dependencies (`cd stubuddy && flutter pub get`)
**And** `cd stubuddy/ios && pod install` completes without errors

**Guidance notes:**
- Install Flutter via official docs or Homebrew (`brew install --cask flutter`)
- Run `flutter doctor -v` to identify any missing components
- Accept Xcode license if prompted (`sudo xcodebuild -license accept`)

---

### Story 9.2: Configure Signing & Build to Physical iPhone

As a **developer**,
I want **to build and install StudyBuddy on Berfin's physical iPhone using a free Apple ID**,
So that **she can use the app on her actual device**.

**Acceptance Criteria:**

**Given** Flutter iOS toolchain is set up (Story 9.1)
**When** building for a physical iPhone
**Then** Xcode is configured with a free Apple ID for signing (Xcode > Preferences > Accounts)
**And** the Runner project's Signing & Capabilities uses the free team/personal team
**And** the Bundle Identifier is unique enough to avoid conflicts (e.g., `com.stubuddy.stubuddy`)
**And** Berfin's iPhone is connected via USB and trusted
**And** `flutter build ios --debug` completes successfully
**And** the app is installed on the physical iPhone via `flutter run -d <device-id>` or Xcode
**And** the app launches and displays the splash screen on the device

**Guidance notes:**
- On the iPhone: Settings > General > VPN & Device Management > trust the developer profile
- Free Apple ID signing limits: app expires after 7 days, max 3 apps, re-deploy to refresh
- If bundle ID conflicts, try a slight variation (e.g., `com.stubuddy.stubuddy.dev`)

---

### Story 9.3: Smoke Test & Validate Persistence on Device

As a **tester (Berfin)**,
I want **to verify all core features work on iPhone with data that persists**,
So that **I can confidently use StudyBuddy as my daily study tool**.

**Acceptance Criteria:**

**Given** StudyBuddy is installed on Berfin's iPhone (Story 9.2)
**When** performing the following test sequence:
1. Create a study set with 5+ term/definition pairs
2. Take a quiz (any type) and complete it
3. Mark 2 items as favorites
4. Force-quit the app (swipe up from app switcher)
5. Reopen the app

**Then** the study set and all items still exist after reopen
**And** quiz history and points are preserved
**And** favorites are preserved
**And** streak data is preserved
**And** all 4 quiz types (flashcard, multiple choice, fill-in-blank, matching) function correctly
**And** UI renders properly on iPhone screen size (no overflow, no clipping)
**And** touch targets are usable on mobile (buttons, navigation, swipe gestures)
**And** keyboard input works correctly for study set creation and fill-in-blank quizzes

---

### Story 9.4: Fix iOS-Specific Issues (Contingency)

As a **developer**,
I want **to address any bugs or UI issues discovered during iPhone testing**,
So that **Berfin has a smooth experience on her device**.

**Acceptance Criteria:**

**Given** issues are discovered during Story 9.3 smoke testing
**When** fixes are applied
**Then** all identified UI issues are resolved (layout, overflow, font scaling)
**And** all identified functional bugs are resolved (crashes, data issues, navigation)
**And** the app is re-deployed to Berfin's iPhone with fixes
**And** Berfin re-validates the previously failing scenarios

**Note:** This is a contingency story. If no issues are found during Story 9.3, this story is marked as done with "no issues found." Specific sub-tasks will be added as issues are discovered.



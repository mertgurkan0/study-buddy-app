---
stepsCompleted: [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11]
status: complete
completedAt: '2024-12-24'
lastStep: 11
inputDocuments:
  - _bmad-output/project-planning-artifacts/product-brief-study-buddy-app-2024-12-24.md
documentCounts:
  briefs: 1
  research: 0
  brainstorming: 0
  projectDocs: 0
workflowType: 'prd'
lastStep: 0
project_name: 'study-buddy-app'
user_name: 'mg'
date: '2024-12-24'
---

# Product Requirements Document - StuBuddy

**Author:** mg
**Date:** 2024-12-24

## Executive Summary

StuBuddy is an iOS mobile application that transforms user-provided study materials into interactive, gamified learning experiences. The app solves a frustrating gap in the market: students must choose between engaging apps like Duolingo (locked to pre-made content) or powerful but complex tools like Anki (steep learning curve, dated UX). StuBuddy delivers the best of both worlds.

**Core Value Proposition:** Your content, gamified.

Users input their own study materials—vocabulary lists, exam notes, terminology—and StuBuddy transforms them into engaging quizzes with points, streaks, and progress tracking. The result: effective active recall studying that users actually enjoy.

**MVP Focus:**
- Manual text entry for term/definition pairs
- Four quiz types: Fill-in-the-blank, Matching, Multiple choice, Flashcards
- Gamification: Points system + streak tracking
- Single-user validation with real exam preparation use case

**Reference Documents:**
- Product Brief: `_bmad-output/project-planning-artifacts/product-brief-study-buddy-app-2024-12-24.md`
- Technical Plan: `_bmad-output/project-planning-artifacts/stubuddy-development-plan.md`

### What Makes This Special

**"Your content, gamified"** - Unlike Duolingo (pre-made only) or Anki (powerful but complex), StuBuddy makes any study material engaging without a learning curve.

| Competitor | Limitation | StuBuddy Advantage |
|------------|------------|-------------------|
| Duolingo | Pre-made content only | Your own materials |
| Quizlet | Basic quiz formats | Duolingo-style gamification |
| Anki | Steep learning curve | Intuitive, delightful UX |
| Note apps | Passive consumption | Active recall quizzes |

**Extensible by design:** Architecture supports adding new quiz types, OCR input, and AI features without refactoring.

## Project Classification

**Technical Type:** Mobile App (iOS via Flutter)
**Domain:** EdTech
**Complexity:** Medium
**Project Context:** Greenfield - new project

**Technical Approach** (from development plan):
- Framework: Flutter (Windows development + Codemagic cloud builds)
- Data: Local-first with Hive/Drift, Repository pattern for future cloud sync
- Architecture: Extensible quiz engine for easy addition of new content types

**Privacy & Compliance:**
- MVP: Not applicable (single-user validation)
- Future: COPPA/FERPA considerations when scaling to broader user base

## Success Criteria

### User Success

*Reference: Product Brief - Success Metrics section*

**Primary Indicator:** Berfin actively uses StuBuddy for her English certification exam preparation and finds it genuinely helpful.

| Metric | Target | Measurement |
|--------|--------|-------------|
| Adoption | First study set in first session | Onboarding completion |
| Utility | 3x weekly usage | Session frequency |
| Value Delivery | "Helps me remember better" | Direct feedback |
| Habit Formation | 7+ day streaks | Streak tracking |
| Exam Readiness | Increased confidence | Pre-exam sentiment |

**KPIs:**
- Study sets created: 5+
- Quiz completion rate: 80%+
- Streak achievement: At least one 7-day streak
- Satisfaction test: "Would be disappointed if app went away" → Yes

### Business Success

**MVP Stage Definition:** Proof of concept validated through real-world usage.

| Indicator | What It Proves |
|-----------|----------------|
| App adoption | User chooses StuBuddy over alternatives |
| App retention | User returns consistently without prompting |
| Concept validation | Gamified custom content approach works |

**Success = Berfin adopts StuBuddy as her primary study tool and retains usage through exam preparation period.**

### Technical Success

| Criteria | Target |
|----------|--------|
| **App Performance** | Responsive, no lag during interactions |
| **Quiz Generation Quality** | Exercises feel polished and engaging |
| **Stability** | No crashes during study sessions |
| **Data Integrity** | User content never lost |

**Quality Bar:** Quizzes/exercises should feel as polished as Duolingo, not like a developer prototype.

### Measurable Outcomes

| Timeframe | Outcome |
|-----------|---------|
| Week 1 | Berfin creates 2+ study sets, completes first quiz session |
| Week 2-4 | Regular usage pattern established (3x/week) |
| Month 1+ | Streak maintained, "Make me a test" used for exam prep |
| Exam Day | Reports feeling more prepared than with previous study methods |

## Product Scope

### MVP - Minimum Viable Product

*Reference: Product Brief - MVP Scope section*

**Content Input:**
- Manual text entry for term/definition pairs
- Organize content into study sets
- Edit and delete study items

**Quiz Types (4):**
| Type | Description |
|------|-------------|
| Fill-in-the-blank | Complete sentence with missing term |
| Matching pairs | Connect terms with definitions |
| Multiple choice | Select correct answer from options |
| Flashcards | Tap-to-reveal review cards |

**Gamification:**
- Points system (XP for correct answers)
- Streak tracking (consecutive study days)
- Basic progress indicators

**Content Management:**
- Multiple study sets
- Favorites list
- "Make me a test" from favorites
- Session history

**UX:**
- Onboarding with mascot
- Maroon/white design theme (per mockups)
- Session results summary

### Growth Features (Post-MVP)

| Feature | Version | Rationale |
|---------|---------|-----------|
| OCR/Photo capture | V2 | The "magic" - validate core first |
| Badges/Rosettes | V1.x | Gamification enhancement |
| Spaced repetition | V2 | Learning optimization |
| Cloud sync | V2 | Multi-device support |
| User accounts | V2 | Required for cloud sync |

### Vision (Future)

**V2 - "The Magic Release":**
- OCR: Photo notes → instant quizzes
- AI-powered study recommendations
- Cloud sync across devices

**V3+ - Platform Evolution:**
- AI-generated supplementary questions
- Learning path management
- Android version
- Social/sharing features
- Monetization implementation

## User Journeys

### Journey 1: Berfin Yildiz - Conquering Her English Certification

Berfin is a university student in her final year, preparing for an English certification exam that will open doors for her career. She's an organized planner who likes to study consistently rather than cram, but she's frustrated. Her prep course gives her dense vocabulary lists and grammar rules, and she's tried everything: re-reading notes (boring), basic flashcard apps (repetitive), and even Duolingo (fun but not *her* material). Late one evening, while procrastinating on Instagram, she searches the App Store for "quiz app from my own notes" and discovers StuBuddy.

**First Session: The "Aha!" Moment**

The next morning, Berfin opens StuBuddy for the first time. A friendly dog-and-cat mascot greets her, and within 30 seconds she's creating her first study set. She types in 15 English-Turkish vocabulary pairs from yesterday's class - words like "eloquent," "perseverance," and "meticulous." She taps "Start Quiz" and suddenly she's playing a matching game, dragging words to their translations. Then fill-in-the-blank: "The speaker's ______ delivery captivated the audience." She gets it wrong, sees the answer, and feels that satisfying click of active learning. Ten minutes later, she's earned 150 points and completed her first session. "This is exactly what I needed," she thinks.

**Building the Habit: Week One**

Over the next few days, Berfin adds more study sets: grammar rules from Chapter 3, idioms from her textbook, phrasal verbs that always confuse her. Each morning on her commute, she does a quick 5-minute vocabulary drill. Each evening, she spends 15 minutes on a focused quiz session. By day 4, she notices the streak counter: "4 days!" A small thing, but she doesn't want to break it. On day 7, she gets a notification: "7-day streak! You're on fire!" She screenshots it and sends it to her boyfriend.

**The Favorites Strategy: Week Three**

Berfin discovers the heart icon. She starts marking words she keeps getting wrong - "albeit," "notwithstanding," "in lieu of." Her favorites list grows to 40 items. Before her practice test, she taps "Make me a test" and StuBuddy generates a comprehensive quiz from just her trouble words. She scores 85%. Two weeks ago, she would have scored 60% on these same words.

**Exam Day Minus One**

The night before her certification exam, Berfin doesn't panic-cram. She opens StuBuddy, looks at her stats: 2,400 points, 34-day streak, 8 study sets, 89% average quiz accuracy. She runs through her favorites one more time - fill-in-the-blank, multiple choice, matching - and closes the app feeling genuinely prepared. "I actually know these words," she realizes. "I didn't just read them. I tested myself on them hundreds of times."

**After the Exam**

Berfin passes her English certification with a score higher than expected. The vocabulary section, which she'd always struggled with, felt almost easy. She doesn't delete StuBuddy. Instead, she creates a new study set for her upcoming Business English course. When her classmate asks how she prepared, Berfin shows her the app. "It's like Duolingo," she explains, "but for YOUR stuff."

---

### Journey 2: Berfin's Rough Day - Error Recovery & Edge Cases

It's week two, and Berfin accidentally deletes a study set she spent 20 minutes creating. She panics, checks for an undo button, doesn't find one. She's frustrated but notices the set is still in "Recently Deleted" (if implemented) or has to recreate it. She learns to be more careful.

Another day, she's on the subway with spotty signal. She opens StuBuddy worried it won't work - but everything loads fine because it's all local. She completes her quiz offline without issues. "Smart," she thinks.

One evening, she enters a term incorrectly: "elequent" instead of "eloquent." During a quiz, she keeps getting it "right" with the wrong spelling. She notices, edits the study item, and continues. She wishes the app had flagged the typo, but it's easy enough to fix.

---

### Journey Requirements Summary

**Berfin's journey reveals these capability requirements:**

| Journey Moment | Required Capability |
|----------------|---------------------|
| First session (30 sec to value) | Fast onboarding, immediate study set creation |
| Adding vocabulary pairs | Simple term/definition input interface |
| Playing matching game | Matching pairs quiz type |
| Fill-in-the-blank quiz | Fill-in-the-blank quiz type |
| Earning points | Points system with visible XP |
| Streak tracking | Daily streak counter with notifications |
| Marking favorites | Heart/favorite toggle on items |
| "Make me a test" | Generate quiz from favorites subset |
| Viewing progress | Stats display (points, streak, accuracy) |
| Offline usage | Local-first data architecture |
| Editing mistakes | Edit/delete study items |
| Multiple study sets | Study set organization |

**Critical UX Moments:**
- Onboarding must feel instant (< 2 min to first quiz)
- Quiz transitions must feel snappy and game-like
- Streak notifications must feel rewarding, not annoying
- Progress stats must be satisfying to view

## Mobile App Specific Requirements

### Project-Type Overview

StuBuddy is a cross-platform mobile application built with Flutter, targeting iOS as the primary platform. The app follows a local-first architecture with no backend dependencies for MVP, enabling full offline functionality.

**Technical Stack** (from development plan):
- Framework: Flutter/Dart
- Development: Windows + Codemagic cloud builds
- Data: Hive/Drift local storage with Repository pattern
- Target: iOS 15+ (~95% device coverage)

### Platform Requirements

| Requirement | Specification |
|-------------|---------------|
| **Primary Platform** | iOS |
| **Minimum Version** | iOS 15.0 |
| **Framework** | Flutter 3.x |
| **Language** | Dart |
| **Build Pipeline** | Codemagic CI/CD |
| **Distribution** | TestFlight → App Store |

**Future Platform:**
- Android support enabled by Flutter choice
- Same codebase, minimal platform-specific code expected

### Device Permissions

| Permission | MVP Status | Usage |
|------------|------------|-------|
| **Local Storage** | Required | Study sets, user progress, app settings |
| **Notifications** | Required | Local streak reminders, study prompts |
| **Camera** | V2 | OCR photo capture |
| **Haptic Feedback** | Optional | Tactile response on quiz interactions |

**Privacy-Friendly Design:**
- No network permissions required for MVP
- No location, contacts, or sensitive data access
- All data stored locally on device
- No analytics or tracking in MVP

### Offline Mode

**Offline-First Architecture:**

| Capability | Implementation |
|------------|----------------|
| Study set creation | Fully offline |
| Quiz sessions | Fully offline |
| Progress tracking | Local storage |
| Streak calculation | Device date/time |
| Data sync | N/A for MVP (V2 feature) |

**Benefits:**
- Works on subway, airplane, anywhere
- No loading spinners or connection errors
- Fast, responsive experience
- Battery efficient (no network calls)

### Notification Strategy

**Local Notifications Only (MVP):**

| Notification Type | Trigger | Purpose |
|-------------------|---------|---------|
| Streak reminder | Daily at user-preferred time | "Don't break your 7-day streak!" |
| Study prompt | Configurable intervals | "Time for a quick quiz?" |
| Achievement | On milestone completion | "You earned 1000 points!" |

**Implementation:**
- Flutter `flutter_local_notifications` package
- No push notification server required
- User controls notification preferences in Settings
- Respectful defaults (1 reminder/day max)

### App Store Compliance

**iOS App Store Requirements:**

| Requirement | StuBuddy Approach |
|-------------|-------------------|
| **Privacy Policy** | Required - simple policy (no data collection) |
| **Age Rating** | 4+ (educational, no objectionable content) |
| **Content** | User-generated study content only |
| **In-App Purchases** | None for MVP |
| **Subscriptions** | None for MVP |
| **Data Collection** | None - local only |

**App Store Optimization (ASO):**
- Category: Education
- Keywords: flashcards, quiz, study, vocabulary, exam prep
- Screenshots: Onboarding, quiz in action, streak achievement

### Implementation Considerations

**Performance Targets:**

| Metric | Target |
|--------|--------|
| App launch | < 2 seconds to interactive |
| Quiz generation | < 500ms |
| Screen transitions | 60fps animations |
| Storage per study set | < 1MB typical |

**Quality Assurance:**
- Test on iPhone SE (smallest screen) to iPhone Pro Max
- Test with 100+ study sets to verify performance
- Test offline scenarios thoroughly
- Validate local notification delivery

**Accessibility (Good Practice):**
- VoiceOver support for quiz navigation
- Dynamic Type support for text sizing
- Sufficient color contrast (maroon on white)
- Touch targets minimum 44x44 points

## Project Scoping & Phased Development

### MVP Strategy & Philosophy

**MVP Approach:** Problem-Solving MVP
- Focus: Validate that "your content, gamified" solves real study pain
- Success Metric: Single-user adoption (Berfin uses it for exam prep)
- Timeline Driver: Berfin's English certification exam schedule

**Resource Requirements:**
- Team: Solo developer (mg)
- Development: Windows + Codemagic for iOS builds
- No backend infrastructure needed for MVP

### MVP Feature Set (Phase 1)

**Core User Journey Supported:** Berfin's complete study workflow

**Must-Have Capabilities:**

| Category | Features |
|----------|----------|
| **Content Input** | Manual term/definition entry, study set organization, edit/delete |
| **Quiz Types** | Fill-in-the-blank, Matching pairs, Multiple choice, Flashcards |
| **Gamification** | Points (XP), Streak tracking, Progress display |
| **Content Mgmt** | Favorites list, "Make me a test" from favorites |
| **UX** | Onboarding flow, Session results, Settings |

**Explicitly Excluded from MVP:**
- OCR/photo capture
- Cloud sync / user accounts
- Badges/rosettes
- Spaced repetition algorithm
- Push notifications (local only)
- Analytics/tracking

### Post-MVP Features

**Phase 1.x (Quick Wins):**
- Badges/rosettes achievement system
- Additional celebration animations
- UX polish based on Berfin's feedback

**Phase 2 (The "Magic" Release):**
| Feature | Value Added |
|---------|-------------|
| OCR photo capture | "Photo your notes → instant quiz" |
| Cloud sync | Multi-device access |
| User accounts | Required for sync |
| Spaced repetition | Optimized learning intervals |

**Phase 3+ (Platform Expansion):**
- AI-powered study recommendations
- AI-generated supplementary questions
- Android version
- Social features / study groups
- Monetization (subscriptions, premium features)

### Risk Mitigation Strategy

**Technical Risks:**

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| Flutter learning curve | Low | mg is experienced developer; extensive docs |
| iOS build issues on Windows | Medium | Codemagic handles builds; Mac available if needed |
| Quiz generation performance | Low | Simple algorithms; local data only |

**Market Risks:**

| Risk | Likelihood | Mitigation |
|------|------------|------------|
| User doesn't adopt | Medium | Single-user validation allows fast iteration |
| Better competitor emerges | Low | Speed to market + personal use case |
| Feature creep | Medium | Strict MVP scope defined; defer to V2 |

**Resource Risks:**

| Risk | Mitigation |
|------|------------|
| Less time than expected | MVP scope is minimal; can launch with 3 quiz types if needed |
| Technical blockers | No dependencies on external services; all local |
| Scope creep | Product Brief + PRD define clear boundaries |

### Scope Lock

**MVP scope is LOCKED. Any new feature requests go to V2+ backlog.**

Exceptions only for:
- Critical bugs blocking core functionality
- Berfin feedback revealing missing essential feature

## Functional Requirements

### Content Management

- FR1: User can create a new study set with a title
- FR2: User can add term/definition pairs to a study set
- FR3: User can edit existing terms and definitions
- FR4: User can delete individual study items
- FR5: User can delete an entire study set
- FR6: User can view a list of all study sets
- FR7: User can open a study set to view its contents
- FR8: User can see the count of items in each study set

### Quiz & Learning

- FR9: User can start a quiz session from any study set
- FR10: User can complete fill-in-the-blank exercises
- FR11: User can complete matching pair exercises
- FR12: User can complete multiple choice exercises
- FR13: User can review content using flashcard mode
- FR14: User can see immediate feedback on correct/incorrect answers
- FR15: User can view session results after completing a quiz
- FR16: User can see which items they got wrong in a session
- FR17: System generates quizzes randomly from study set content

### Gamification & Progress

- FR18: User earns points (XP) for correct quiz answers
- FR19: User can view their total accumulated points
- FR20: System tracks consecutive days of study (streak)
- FR21: User can view their current streak count
- FR22: User can view their quiz accuracy statistics
- FR23: User can view their study session history

### Favorites & Custom Testing

- FR24: User can mark/unmark any study item as a favorite
- FR25: User can view a list of all favorited items
- FR26: User can generate a quiz from only their favorited items ("Make me a test")
- FR27: User can remove items from favorites

### Onboarding & User Experience

- FR28: First-time user sees a welcome/onboarding flow
- FR29: User can skip or complete onboarding
- FR30: User can access app settings
- FR31: User can configure notification preferences
- FR32: User can view a profile/stats summary screen

### Notifications

- FR33: System can send local streak reminder notifications
- FR34: System can send local study prompt notifications
- FR35: User can enable/disable notifications in settings
- FR36: User can set preferred notification time

### Data & Offline

- FR37: All user data persists locally on device
- FR38: App functions fully without internet connection
- FR39: User data survives app restart
- FR40: User can use all features offline

## Non-Functional Requirements

### Performance

| Requirement | Specification | Rationale |
|-------------|---------------|-----------|
| **App Launch** | < 2 seconds to interactive | First impression matters |
| **Quiz Generation** | < 500ms | Must feel instant |
| **Screen Transitions** | 60fps animations | Game-like polish |
| **Input Response** | < 100ms feedback | Responsive feel |
| **Local DB Operations** | < 200ms read/write | No perceptible delay |

**Performance Priority:**
Quiz interactions are the core experience - they must feel as polished as Duolingo, not like a developer prototype.

### Reliability

| Requirement | Specification | Rationale |
|-------------|---------------|-----------|
| **Data Persistence** | Zero data loss on app restart | User's study content is irreplaceable |
| **Crash Recovery** | Resume from last state | Don't lose quiz progress |
| **Storage Limits** | Support 100+ study sets, 10,000+ items | Room to grow |
| **Offline Stability** | 100% functionality without network | Core design principle |

**Data Integrity:**
User-created study content represents significant time investment. Data loss would be catastrophic for user trust.

### Accessibility (Good Practice)

| Requirement | Specification | Priority |
|-------------|---------------|----------|
| **Touch Targets** | Minimum 44x44 points | Required |
| **Color Contrast** | Maroon on white meets WCAG AA | Required |
| **Dynamic Type** | Respect iOS text size settings | Recommended |
| **VoiceOver** | Basic quiz navigation | Recommended |

**Accessibility Approach:**
MVP focuses on fundamentals (touch targets, contrast). Enhanced accessibility (full VoiceOver) can be added based on user feedback.

### Security (Minimal for MVP)

| Requirement | Specification | Rationale |
|-------------|---------------|-----------|
| **Local Storage** | iOS standard sandbox protection | No custom encryption needed |
| **No Data Transmission** | Zero network calls in MVP | Nothing to intercept |
| **Privacy** | No analytics, no tracking | User data stays on device |

**Security Approach:**
MVP has minimal attack surface - all data is local, no network, no user accounts. V2 with cloud sync will require security review.

### Not Applicable for MVP

The following NFR categories are explicitly **not required** for MVP:

- **Scalability**: Single user, no server
- **Integration**: No external systems
- **Compliance**: No regulated data (HIPAA, GDPR, etc.)
- **High Availability**: Local app, no uptime requirements

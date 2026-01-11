# StuBuddy - Application Development Plan

## Executive Summary

**StuBuddy** is an iOS mobile application that transforms user-provided study materials into interactive, gamified learning experiences. Inspired by Duolingo's engaging approach, the app converts notes, textbooks, and vocabulary lists into quizzes and exercises that make studying more effective and enjoyable.

---

## 1. Product Vision

### Problem Statement
Students often struggle to create effective study materials from their notes and textbooks. Traditional studying methods (re-reading, highlighting) are passive and less effective for retention than active recall through quizzing.

### Solution
StuBuddy acts as an intelligent study companion that:
- Accepts study material through **image capture** (OCR) or **text input**
- Automatically generates **interactive quizzes** and exercises
- Uses **gamification** (streaks, points, achievements) to maintain motivation
- Provides a **Duolingo-style** learning experience customized to the user's own content

### Target Users
- Students (high school, university, professional certifications)
- Language learners creating vocabulary lists
- Anyone who needs to memorize facts, terms, or concepts

---

## 2. Core Features (MVP Scope)

### 2.1 Content Input Methods

| Method | Description | Technical Requirement |
|--------|-------------|----------------------|
| **Image Capture** | User photographs notebook/textbook pages | Camera integration + OCR processing |
| **Text Input** | Manual entry of term/definition pairs | Simple form interface |

### 2.2 Quiz & Exercise Types (Duolingo-Inspired)

Based on your designs and text-only requirement:

1. **Fill-in-the-Blank** (shown in your "studying screen" design)
   - "First electronic computer is ____. Invented in 1940."

2. **Matching Pairs**
   - Connect terms with their definitions/translations

3. **Multiple Choice**
   - Select correct answer from options

4. **True/False**
   - Quick binary assessment questions

5. **Flashcard Mode**
   - Simple flip-card review

### 2.3 Gamification System

From your profile design, implement:

| Element | Description |
|---------|-------------|
| **Day Streaks** | Consecutive days of study (e.g., "5 DAYS STRIKE") |
| **Points** | XP earned per correct answer (e.g., "1020 POINT") |
| **Rosettes/Badges** | Achievement unlocks (e.g., "2 ROSETTE") |

### 2.4 Content Management

- **Favorites/Saved Words** - "favorite words page" for starred items
- **"Make Me a Test"** button - Generate quiz from favorites
- **Study Sessions** - Date-stamped learning activities

### 2.5 User Account Features

From your settings design:
- User profiles with avatars
- Preferences
- Notification settings
- Security settings
- Help center
- Feedback submission
- Account deletion

---

## 3. Design System Analysis

### Color Palette (extracted from your designs)
```
Primary:     #800020 (Dark Maroon/Burgundy)
Background:  #FFFFFF (White)
Secondary:   #F5F5F5 (Light Gray)
Text:        #333333 (Dark Gray)
Accent:      #C41E3A (Red - for hearts/favorites)
```

### UI Components
- **Buttons**: Rounded pill-shaped (20-30px border radius)
- **Cards**: Soft shadows, rounded corners
- **Typography**: Clean sans-serif, lowercase preference
- **Icons**: Minimal line-style icons

### Mascot
- Dog and cat characters in maroon circular frame
- Used for branding, loading states, celebrations

---

## 4. Technical Guidance for iOS Development

Since you're new to mobile development, here's my recommended path:

### 4.1 Development Approach Options

| Option | Pros | Cons | Recommendation |
|--------|------|------|----------------|
| **Swift + SwiftUI** (Native) | Best performance, Apple's official, great documentation | iOS only, steeper learning curve | Best for iOS-exclusive apps |
| **React Native** | JavaScript-based, large community, cross-platform potential | Requires native bridges for OCR | Good if you know JavaScript |
| **Flutter** | Beautiful UI, fast development, cross-platform | Dart language learning curve | Excellent choice overall |

### My Recommendation: **Flutter**

**Why Flutter for StuBuddy:**
1. **Beginner-friendly** - Hot reload for instant feedback
2. **Beautiful UI** - Your designs can be replicated precisely
3. **OCR Support** - `google_ml_kit` package handles image text extraction
4. **Cross-platform** - Start iOS, expand to Android later
5. **Growing job market** - Valuable skill to learn

### 4.2 Technology Stack Recommendation

```
┌─────────────────────────────────────────────────────────┐
│                   FRONTEND                               │
│  Flutter (Dart) + Material/Cupertino Widgets            │
├─────────────────────────────────────────────────────────┤
│                    STATE                                 │
│  Riverpod (modern, testable, scales well)               │
├─────────────────────────────────────────────────────────┤
│                  LOCAL DATA                              │
│  Hive (fast NoSQL) + Drift (SQLite - for complex        │
│  queries). Repository pattern for future cloud sync.    │
├─────────────────────────────────────────────────────────┤
│                    OCR                                   │
│  Google ML Kit (on-device, free, no API costs)          │
├─────────────────────────────────────────────────────────┤
│         BACKEND (Phase 2 - When Ready for Sync)         │
│  Supabase (recommended - open source, generous free     │
│  tier, PostgreSQL, real-time sync, auth built-in)       │
│  OR Firebase (if prefer Google ecosystem)               │
├─────────────────────────────────────────────────────────┤
│         MONETIZATION-READY ARCHITECTURE                  │
│  Abstract payment layer ready for:                       │
│  - In-app purchases (premium features)                   │
│  - Subscriptions (via RevenueCat)                        │
│  - Ads (AdMob) - if desired later                        │
└─────────────────────────────────────────────────────────┘
```

### Architecture Decisions Based on Your Input

| Decision | Choice | Rationale |
|----------|--------|-----------|
| **Development Platform** | Windows + Cloud CI | Your preference; Codemagic handles iOS builds |
| **Data Storage** | Local-first with Repository pattern | Easy to add cloud sync later without refactoring |
| **Cloud Sync** | Deferred to Phase 2 | Keeps MVP simple; architecture ready when needed |
| **Monetization** | Abstracted | No lock-in; can add subscriptions/ads when decided |

### 4.3 Key Flutter Packages

| Purpose | Package | Notes |
|---------|---------|-------|
| OCR | `google_mlkit_text_recognition` | On-device, no API costs |
| Database | `hive` or `sqflite` | Local storage for study sets |
| State | `flutter_riverpod` | Modern, testable state management |
| Auth | `firebase_auth` | If adding cloud sync |
| Images | `image_picker` | Camera/gallery access |
| Animations | `lottie` | Celebration animations |

### 4.4 Development Environment Setup (Windows-First)

Since you prefer Windows development, here's the optimized setup:

**On Your Windows Machine:**
1. **Flutter SDK** - https://flutter.dev/docs/get-started/install/windows
2. **VS Code** - With Flutter & Dart extensions
3. **Android Studio** - For Android emulator (useful for testing)
4. **Git** - For version control and CI/CD triggers

**For iOS Builds (Cloud-Based):**
- **Codemagic** (https://codemagic.io) - Recommended for Flutter
  - Free tier: 500 build minutes/month
  - Handles iOS signing automatically
  - Direct TestFlight deployment
- **Alternative:** GitHub Actions with macos-latest runner

**Development Workflow:**
```
Windows (daily coding) → Git Push → Codemagic (iOS build) → TestFlight (testing)
```

**When You Need Your Mac:**
- Initial Apple Developer account setup
- Creating iOS certificates (one-time, can then use in cloud)
- Final App Store submission review (can also do via web)

**Note:** 95% of development happens on Windows. Mac needed only for occasional Apple-specific tasks.

---

## 5. Application Architecture

### 5.1 Screen Flow

```
┌──────────────┐
│   Splash     │ (cover.png)
│   Screen     │
└──────┬───────┘
       │
       ▼
┌──────────────┐
│  Onboarding  │ (transition.png)
│   "Let's     │
│ get started" │
└──────┬───────┘
       │
       ▼
┌──────────────┐     ┌──────────────┐
│    Login/    │────▶│    Home      │
│   Sign Up    │     │  Dashboard   │
└──────────────┘     └──────┬───────┘
                            │
       ┌────────────────────┼────────────────────┐
       │                    │                    │
       ▼                    ▼                    ▼
┌──────────────┐     ┌──────────────┐     ┌──────────────┐
│   Add New    │     │   Study      │     │   Profile    │
│   Content    │     │  Session     │     │   Screen     │
│  (OCR/Text)  │     │  (Quizzes)   │     │  (profile.png)
└──────────────┘     └──────────────┘     └──────────────┘
                            │
                            ▼
                     ┌──────────────┐
                     │  Favorites   │
                     │    List      │
                     │(favorite words)
                     └──────────────┘
```

### 5.2 Data Models

```dart
// Core data structures (conceptual)

StudySet {
  id: String
  title: String
  createdAt: DateTime
  items: List<StudyItem>
  source: 'ocr' | 'manual'
}

StudyItem {
  id: String
  term: String
  definition: String
  isFavorite: bool
  correctCount: int
  incorrectCount: int
}

UserProgress {
  currentStreak: int
  totalPoints: int
  badges: List<Badge>
  lastStudyDate: DateTime
}
```

---

## 6. Phased Development Plan

### Phase 1: Foundation (MVP Core)
- [ ] Project setup (Flutter + iOS configuration)
- [ ] Implement design system (colors, typography, components)
- [ ] Splash screen + onboarding flow
- [ ] Basic navigation structure
- [ ] Manual text input for term/definition pairs
- [ ] Local storage for study sets
- [ ] Simple flashcard review mode

### Phase 2: Core Quiz Experience
- [ ] Fill-in-the-blank quiz type
- [ ] Multiple choice quiz generator
- [ ] Matching pairs exercise
- [ ] True/false questions
- [ ] Session completion screen with results

### Phase 3: OCR Integration
- [ ] Camera capture implementation
- [ ] Google ML Kit OCR integration
- [ ] Text extraction and parsing
- [ ] Smart content detection (Q&A, definitions, lists)

### Phase 4: Gamification
- [ ] Points system implementation
- [ ] Streak tracking (daily check-ins)
- [ ] Badge/rosette unlocking
- [ ] Progress animations and celebrations

### Phase 5: User Features
- [ ] User profile screen
- [ ] Favorites management
- [ ] "Make me a test" from favorites
- [ ] Notifications (study reminders)
- [ ] Settings and preferences

### Phase 6: Polish & Launch
- [ ] UI refinement to match designs exactly
- [ ] Performance optimization
- [ ] App Store assets preparation
- [ ] TestFlight beta testing
- [ ] App Store submission

---

## 7. OCR Implementation Strategy

### How OCR Content Becomes Quizzes

```
┌─────────────────┐
│  User captures  │
│  photo of notes │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   ML Kit OCR    │
│  extracts text  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Text parsing   │
│  algorithms     │
│  detect:        │
│  - Definitions  │
│  - Q&A format   │
│  - Lists        │
│  - Key terms    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  Generate quiz  │
│  items from     │
│  parsed content │
└─────────────────┘
```

### Content Parsing Approaches

1. **Definition Detection**
   - Pattern: "Term: Definition" or "Term - Definition"
   - Pattern: "Term = Definition"

2. **Question-Answer Detection**
   - Pattern: Text ending with "?" followed by answer

3. **Bullet/Numbered Lists**
   - Each item becomes a potential quiz term

4. **Bold/Highlighted Text**
   - Often indicates key terms

---

## 8. Estimated Complexity & Considerations

### Technical Challenges

| Challenge | Difficulty | Mitigation |
|-----------|------------|------------|
| OCR accuracy on handwriting | Medium-High | Focus on printed text initially; add handwriting support later |
| Smart content parsing | Medium | Start with structured formats (term: definition) |
| Quiz generation algorithms | Medium | Begin with simple randomization, add spaced repetition later |
| Offline functionality | Low | Use local database from start |

### What You'll Need to Learn

1. **Dart programming basics** (1-2 weeks)
2. **Flutter widgets and layouts** (2-3 weeks)
3. **State management patterns** (1 week)
4. **iOS deployment process** (as needed)

### Recommended Learning Resources

- **Flutter Official Docs**: https://flutter.dev/docs
- **Flutter Codelabs**: https://docs.flutter.dev/codelabs
- **Dart Language Tour**: https://dart.dev/language
- **Angela Yu's Flutter Course** (Udemy) - Excellent for beginners

---

## 9. Next Steps

To move forward with StuBuddy development, I recommend:

1. **Validate this plan** - Review and confirm the features/approach
2. **Set up development environment** - Install Flutter, Xcode, etc.
3. **Create detailed PRD** - Expand requirements with user stories
4. **Design system documentation** - Formalize colors, components
5. **Architecture decision document** - Lock in technical choices
6. **Begin Phase 1 development** - Start with foundation

---

## Clarification Questions - RESOLVED

| Question | Answer | Impact on Plan |
|----------|--------|----------------|
| **Mac access?** | Yes, but prefers Windows | Windows-first dev + Codemagic for iOS builds |
| **Programming experience?** | Yes, software developer | Can move faster, more technical documentation appropriate |
| **Cloud sync?** | Defer to later phase | Local-first architecture with Repository pattern for easy migration |
| **Monetization?** | Open-minded, not immediate | Abstract payment layer, no lock-in |

---

## Recommended Next Steps

Now that we've clarified the approach, here's the path forward:

1. **Create Product Brief** - Formalize vision, target users, success metrics
2. **Create PRD** - Detailed requirements with user stories
3. **Architecture Document** - Lock in technical decisions
4. **Create Epics & Stories** - Break down into implementable chunks
5. **Begin Development** - Phase 1 foundation work

Would you like me to proceed with creating the **Product Brief** to formalize these ideas? This would be the recommended next step in the BMAD workflow.

---

*Document prepared by Mary, Business Analyst*
*StuBuddy Project - December 2024*

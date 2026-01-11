---
stepsCompleted: [1, 2, 3, 4, 5, 6]
status: complete
completedAt: '2024-12-24'
inputDocuments:
  - inital-notes.txt
  - initial-designs/cover.png
  - initial-designs/transition.png
  - initial-designs/profile.png
  - initial-designs/studying screen.png
  - initial-designs/favorite words page.png
  - initial-designs/notifications.png
  - initial-designs/settings.png
  - _bmad-output/project-planning-artifacts/stubuddy-development-plan.md
workflowType: 'product-brief'
lastStep: 0
project_name: 'study-buddy-app'
user_name: 'mg'
date: '2024-12-24'
---

# Product Brief: StuBuddy (study-buddy-app)

## Executive Summary

StuBuddy is an iOS mobile application that transforms user-provided study materials into interactive, gamified learning experiences. By combining OCR-powered content capture with Duolingo-style exercises and AI-driven learning management, StuBuddy bridges the gap between rigid pre-made learning apps and powerful-but-complex flashcard tools.

The app targets students and lifelong learners who want control over *what* they learn while enjoying *how* they learn it. StuBuddy's unique value lies in making any content—from photographed lecture notes to vocabulary lists—instantly engaging and intelligently organized.

---

## Core Vision

### Problem Statement

Students today face a frustrating choice: use beautifully gamified apps like Duolingo that only offer pre-made content, or struggle with powerful but unintuitive tools like Anki to study their own materials. There's no solution that combines the engagement of gamified learning with the flexibility of custom content.

The result? Students either abandon their own study materials for generic content, or they grind through passive note-reading because making it interactive is too much work.

### Problem Impact

- **Reduced retention**: Passive studying (re-reading notes) is far less effective than active recall through quizzing
- **Lost motivation**: Without gamification elements, students struggle to maintain consistent study habits
- **Wasted effort**: Students spend time organizing notes but never transform them into effective study tools
- **One-size-fits-none**: Pre-made content rarely aligns with specific curriculum, textbooks, or exam requirements

### Why Existing Solutions Fall Short

| Solution | Limitation |
|----------|------------|
| **Duolingo** | Engaging but locked to pre-made language content |
| **Quizlet** | Accepts custom content but offers limited, repetitive quiz formats |
| **Anki** | Powerful spaced repetition but steep learning curve and dated UX |
| **Note-taking apps** | Great for capture, zero support for active learning |

No existing solution combines: (1) easy content capture, (2) delightful gamified exercises, and (3) intelligent learning path management—all in one cohesive experience.

### Proposed Solution

StuBuddy enables students to:

1. **Capture content effortlessly** - Photograph notes/textbooks (OCR extraction) or manually enter term-definition pairs
2. **Learn through play** - Transform any content into Duolingo-style exercises: fill-in-the-blank, matching, multiple choice, true/false
3. **Stay motivated** - Earn points, maintain streaks, unlock achievements (rosettes)
4. **Learn smarter** - AI analyzes performance to suggest optimal study sequences AND generates supplementary questions to deepen understanding

### Key Differentiators

1. **Dual-input flexibility**: OCR from photos + manual text entry means any content becomes interactive
2. **Gamification on YOUR content**: Not just pre-made courses—your actual study materials become the game
3. **AI-powered learning paths**: Intelligent sequencing based on performance, plus AI-generated supplementary content
4. **Balanced UX philosophy**: Simpler than Anki, more powerful than Duolingo—the sweet spot for serious learners who value their time

---

## Target Users

### Primary Users

**Persona: Berfin - The Certification Exam Preparer**

| Attribute | Details |
|-----------|---------|
| **Profile** | University student preparing for English certification exam |
| **Goal** | Pass certification exam through consistent, effective study |
| **Study Style** | Organized planner who studies throughout the preparation period, with occasional intensive sessions before key milestones |
| **Tech Comfort** | Comfortable with mobile apps, expects modern, intuitive UX |

**Content Sources Berfin Uses:**
- Lecture slides and notes from prep courses
- Textbook chapters and practice materials
- Handwritten notes from study sessions
- Vocabulary and terminology lists (English words, phrases, grammar rules)

**Berfin's Current Frustrations:**
- Certification prep materials are dense and passive to review
- Vocabulary lists are boring to memorize through repetition
- Existing apps don't let her quiz herself on *her specific* course materials
- Hard to track what she's mastered vs. what needs more work

**What Success Looks Like:**
- Photograph her English notes → instant interactive quiz
- Build vocabulary through engaging match/fill-in exercises
- See her streak grow and feel motivated to study daily
- Confidence going into the exam knowing she's actively tested herself

### Secondary Users

N/A for MVP - keeping focused on individual learners like Berfin.

### User Journey

**Berfin's StuBuddy Journey:**

| Stage | Experience |
|-------|------------|
| **Discovery** | Searches for "custom quiz app" or "make flashcards from photos" in App Store |
| **Onboarding** | Downloads app, greeted by friendly mascot, creates first study set in under 2 minutes |
| **First Value** | Photographs a page of English vocabulary → sees it transformed into a matching game → "This is exactly what I needed!" |
| **Daily Usage** | Morning commute: 5-min vocabulary drill. Evening: 15-min quiz session on new material |
| **Habit Formation** | Streak counter motivates daily return. Points accumulate. First rosette unlocked after 7-day streak |
| **Exam Prep** | "Make me a test" from favorites creates comprehensive review quiz. Feels prepared and confident |
| **Success** | Passes English certification. Continues using StuBuddy for future learning goals |

---

## Success Metrics

### MVP Success Criteria

**Primary Success Indicator:** Berfin actively uses StuBuddy for her English certification exam preparation and finds it genuinely helpful.

### User Success Metrics

| Metric | Success Indicator | How We'll Know |
|--------|-------------------|----------------|
| **Adoption** | Berfin creates her first study set within first session | Completes onboarding and captures/enters content |
| **Utility** | App becomes part of regular study routine | Used at least 3x per week during exam prep |
| **Value Delivery** | Quizzes feel more effective than passive review | Direct feedback: "this helps me remember better" |
| **Habit Formation** | Streak feature motivates consistent usage | Maintains 7+ day streaks |
| **Exam Readiness** | Feels more prepared for certification | Confidence increase, uses "Make me a test" before exam |

### Qualitative Success Signals

- Berfin voluntarily chooses StuBuddy over other study methods
- She recommends it to classmates or friends
- She requests new features (sign of engagement and investment)
- She continues using it after the certification exam for other learning

### Business Objectives

N/A for MVP phase - focus is purely on user value validation.

### Key Performance Indicators

**For MVP (Single User Validation):**

| KPI | Target |
|-----|--------|
| Study sets created | 5+ sets covering exam material |
| Weekly active sessions | 3+ sessions per week |
| Quiz completion rate | 80%+ of started quizzes completed |
| Streak achievement | At least one 7-day streak |
| User satisfaction | "Would you be disappointed if this app went away?" → Yes |

### Future Metrics (Post-MVP)

Once single-user validation is complete, expand to:
- User acquisition and retention rates
- Content creation volume across users
- Feature adoption rates
- App Store ratings and reviews
- Monetization metrics (when applicable)

---

## MVP Scope

### Core Features

**Content Input (MVP):**
- Manual text entry for term/definition pairs
- Organize content into study sets
- Edit and delete study items

**Quiz Types (MVP - Extensible Architecture):**
| Type | Description |
|------|-------------|
| Fill-in-the-blank | Complete the sentence with missing term |
| Matching pairs | Connect terms with definitions |
| Multiple choice | Select correct answer from options |
| Flashcards | Tap-to-reveal review cards |

*Architecture Note: Design quiz engine to easily add new quiz types (True/False, audio-based, etc.) in future versions.*

**Gamification (MVP):**
- Points system - earn XP for correct answers
- Streak tracking - consecutive days of study
- Basic progress indicators

**Content Management (MVP):**
- Create and manage multiple study sets
- Mark items as favorites
- "Make me a test" - generate quiz from favorites
- Basic study session history

**User Experience (MVP):**
- Onboarding flow with mascot introduction
- Clean UI matching provided designs (maroon/white theme)
- Session results summary

### Out of Scope for MVP

| Feature | Rationale | Target Version |
|---------|-----------|----------------|
| **OCR/Photo capture** | Adds significant complexity; validate core quiz experience first | V2 |
| **AI learning paths** | Requires usage data and ML infrastructure | V2 |
| **AI-generated questions** | Focus on user-provided content first | V2 |
| **Badges/Rosettes** | Gamification enhancement; core loop works without it | V1.x (anytime) |
| **Cloud sync** | Local-first approach; add when multi-device needed | V2 |
| **User accounts/Auth** | Not needed for single-user validation | V2 |
| **Social features** | Beyond MVP scope | V3+ |
| **Spaced repetition algorithm** | Enhancement to learning engine | V2 |

### MVP Success Criteria

MVP is successful when:
1. Berfin can create study sets from her English certification materials
2. She actively uses quizzes for exam preparation (3x/week)
3. The streak system motivates consistent study habits
4. She reports feeling more prepared than passive studying
5. She would be disappointed if the app disappeared

### Future Vision

**V2 - The "Magic" Release:**
- OCR: Photo notes → instant quizzes (the wow factor)
- AI-powered study recommendations based on performance
- Cloud sync for multi-device access
- Spaced repetition for optimized retention

**V3+ - Platform Expansion:**
- AI-generated supplementary questions
- Study groups and shared content
- Teacher/tutor tools
- Premium features and monetization
- Android version
- Additional quiz types (audio, drawing, etc.)

**Long-term Vision:**
StuBuddy evolves from a personal quiz tool into an AI-powered learning companion that understands what you're studying, adapts to how you learn, and grows with you through any educational journey.

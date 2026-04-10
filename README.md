# StudyBuddy

A friendly study companion app that transforms your notes into interactive quizzes.

## Features

- Create study sets with terms and definitions
- Quiz yourself with 4 quiz types:
  - Flashcards
  - Multiple Choice
  - Fill-in-the-Blank
  - Matching Pairs
- Track your progress with points and streaks
- Mark favorites for focused practice
- Study reminders via notifications

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0 or higher)
- Xcode (for macOS/iOS)

### Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/mertgurkan0/study-buddy-app.git
   cd study-buddy-app
   ```

2. Navigate to the Flutter project:
   ```bash
   cd stubuddy
   ```

3. Install dependencies:
   ```bash
   flutter pub get
   ```

4. Run the app:
   ```bash
   flutter run
   ```

### Running on macOS

```bash
cd stubuddy
flutter run -d macos
```

### Running on iOS Simulator

```bash
cd stubuddy
flutter run -d ios
```

### Running Tests

```bash
cd stubuddy
flutter test
```

## Tech Stack

- Flutter & Dart
- Riverpod (state management)
- Drift (local database)
- go_router (navigation)

## Project Structure

```
stubuddy/
├── lib/
│   ├── app/           # App configuration, router
│   ├── features/      # Feature modules
│   │   ├── study_sets/    # Study set management
│   │   ├── quiz/          # Quiz engine
│   │   ├── gamification/  # Points, streaks, stats
│   │   ├── favorites/     # Favorites system
│   │   ├── onboarding/    # Splash & onboarding
│   │   ├── settings/      # App settings
│   │   └── notifications/ # Local notifications
│   └── shared/        # Shared widgets, theme, utils
└── test/              # 503 tests
```

## License

MIT


## Privacy Policy                                                                                                                                                                                                                                                                                                       
Studybuddyapp does not collect, store, or share any personal data.

# Tech-Spec: KR2 - Local Profile & Personalization

**Created:** 2026-01-26
**Status:** Ready for Development

## Overview

### Problem Statement

Berfin wants the app to feel like *hers* - currently, the profile shows generic placeholder text ("Study Champion", "@studybuddy_user") and the same mascot image for everyone. Users need a sense of ownership and identity within the app to feel emotionally invested in their learning journey.

### Solution

Add a 4th onboarding page that captures the user's name and allows them to select an avatar from 6-8 animal-themed options. The dog & cat mascot remains as the app's brand identity AND serves as the default user avatar. The user's name and avatar are displayed throughout the app (profile screen, home greeting) and can be edited later from Settings.

### Scope

**In Scope:**
- New onboarding page (page 4) for name entry + avatar selection
- 6-8 animal avatar options (including dog & cat as default)
- Profile screen displays user's chosen name and avatar
- Home screen greets user by name ("Welcome back, {name}!")
- Settings screen allows editing name and avatar
- Data persisted locally via SharedPreferences

**Out of Scope:**
- User accounts / authentication
- Cloud sync
- Custom avatar uploads
- Social features / sharing profiles

## Context for Development

### Codebase Patterns

1. **State Management:** Riverpod providers with Notifier pattern
2. **Preferences Storage:** SharedPreferences (see `onboarding_providers.dart`)
3. **Navigation:** go_router with `context.push()` / `context.go()`
4. **UI Components:** Stu* prefixed widgets, StuColors for theming
5. **Feature Structure:** `features/{name}/presentation/{screens,providers,widgets}/`

### Files to Reference

| Purpose | File Path |
|---------|-----------|
| Onboarding flow | `lib/features/onboarding/presentation/screens/onboarding_screen.dart` |
| Onboarding state | `lib/features/onboarding/presentation/providers/onboarding_providers.dart` |
| Profile screen | `lib/features/gamification/presentation/screens/profile_screen.dart` |
| Home screen | `lib/features/study_sets/presentation/screens/home_screen.dart` |
| Settings screen | `lib/features/settings/presentation/screens/settings_screen.dart` |
| App colors | `lib/shared/theme/stu_colors.dart` |
| Mascot asset | `assets/icon/app_icon_source.png` |

### Technical Decisions

1. **Storage: SharedPreferences** (not Drift database)
   - Rationale: Consistent with existing onboarding pattern, avoids DB migration, simpler implementation
   - Keys: `user_name`, `user_avatar_id`

2. **Avatar System: Enum + Asset Mapping**
   - Define `UserAvatar` enum with ~8 options
   - Default = `UserAvatar.dogCat` (existing mascot)
   - Each enum maps to an asset path

3. **Default Behavior:**
   - Name: Empty string → display "Study Champion" as fallback
   - Avatar: `dogCat` (ID 0) → uses existing `app_icon_source.png`

4. **Onboarding Flow:**
   - Page 4 is optional-feel but always shown
   - User can skip (uses defaults) or complete
   - Both paths call `completeOnboarding()`

## Implementation Plan

### Tasks

- [ ] **Task 1: Create Avatar Assets & Model**
  - Create `lib/features/profile/domain/models/user_avatar.dart`
  - Define `UserAvatar` enum with 8 options: `dogCat` (default), `cat`, `dog`, `rabbit`, `fox`, `owl`, `bear`, `panda`
  - Create asset mapping function `String getAvatarAssetPath(UserAvatar avatar)`
  - Add placeholder avatar images to `assets/avatars/` (or use existing mascot + emoji fallbacks initially)

- [ ] **Task 2: Create User Profile Provider**
  - Create `lib/features/profile/presentation/providers/user_profile_providers.dart`
  - Implement `UserProfileNotifier` extending `Notifier<UserProfile>`
  - Store/retrieve from SharedPreferences: `user_name`, `user_avatar_id`
  - Methods: `setUserName(String)`, `setUserAvatar(UserAvatar)`, `getUserName()`, `getUserAvatar()`
  - Handle defaults: empty name → "Study Champion", null avatar → `dogCat`

- [ ] **Task 3: Add Onboarding Page 4 - Profile Setup**
  - Modify `onboarding_screen.dart`
  - Add 4th `OnboardingPage` with `showProfileSetup: true` flag
  - Build profile setup UI:
    - Text field for name (with hint "What should we call you?")
    - Avatar grid (2 rows × 4 columns) with selection highlight
    - Dog & cat mascot pre-selected as default
  - On "Get Started": save name/avatar via `UserProfileNotifier`, then `completeOnboarding()`

- [ ] **Task 4: Update Profile Screen**
  - Modify `profile_screen.dart`
  - Watch `userProfileProvider` for name and avatar
  - Replace hardcoded "Study Champion" with user's name (or fallback)
  - Replace hardcoded "@studybuddy_user" with "@{name}" lowercase or remove
  - Replace avatar image with user's selected avatar asset

- [ ] **Task 5: Update Home Screen Greeting**
  - Modify `home_screen.dart`
  - Watch `userProfileProvider` for name
  - Update AppBar title: "Welcome, {name}!" (or "StudyBuddy" if no name)
  - Keep greeting friendly and short

- [ ] **Task 6: Add Edit Profile to Settings**
  - Modify `settings_screen.dart`
  - Add "edit profile" pill button at top of list
  - Create `EditProfileScreen` or modal bottom sheet
  - Allow changing name (text field) and avatar (grid selection)
  - Save changes via `UserProfileNotifier`

- [ ] **Task 7: Write Tests**
  - Unit tests for `UserProfileNotifier` (save/load/defaults)
  - Widget tests for onboarding page 4 (name entry, avatar selection)
  - Widget tests for profile screen (displays correct name/avatar)
  - Widget tests for settings edit profile flow

### Acceptance Criteria

- [ ] **AC1:** Given a first-time user completing onboarding, when they reach page 4, then they see a name input field and avatar selection grid with dog & cat pre-selected
- [ ] **AC2:** Given a user enters their name "Berfin" and selects the owl avatar, when they tap "Get Started", then their profile is saved and they see "Welcome, Berfin!" on the home screen
- [ ] **AC3:** Given a user skips name entry (leaves blank), when viewing their profile, then "Study Champion" is displayed as the fallback name
- [ ] **AC4:** Given a user doesn't change the avatar selection, when viewing their profile, then the dog & cat mascot is displayed as their avatar
- [ ] **AC5:** Given a user on the profile screen, when viewing the header, then their chosen name and avatar are displayed (not hardcoded placeholders)
- [ ] **AC6:** Given a user in Settings, when they tap "edit profile", then they can modify their name and avatar, and changes persist after saving
- [ ] **AC7:** Given the app restarts after profile setup, when the user opens the app, then their name and avatar are still displayed correctly (persistence works)

## Additional Context

### Dependencies

- No new packages required
- Uses existing: `shared_preferences`, `flutter_riverpod`

### Avatar Assets Strategy

**Option A (Recommended for MVP):** Use existing mascot for default + Material Icons as placeholders for other avatars
- Faster to implement, can replace with custom art later
- Icons: `Icons.pets` (default), `Icons.cruelty_free` (rabbit), etc.

**Option B (Polish):** Commission/create 8 animal avatar images
- More polished look
- Can be done as follow-up enhancement

### Testing Strategy

1. **Unit Tests:** Provider logic (save/load, defaults, edge cases)
2. **Widget Tests:** UI interactions (onboarding flow, edit profile)
3. **Integration Test (optional):** Full onboarding → profile display flow

### UI/UX Notes

- Avatar grid: 2×4 layout, circular images with selection ring (maroon border when selected)
- Name field: Simple text input, max 20 characters, no special validation needed
- Keep the dog & cat mascot visible as app branding in other places (splash, settings footer)
- Profile screen: User avatar replaces the current mascot in the header circle

### Migration Consideration

Existing users (if any) who completed onboarding before this feature:
- They will have no `user_name` or `user_avatar_id` in SharedPreferences
- Provider returns defaults: name = "Study Champion", avatar = dog & cat
- They can set their profile via Settings → Edit Profile

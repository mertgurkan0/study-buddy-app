# StudyBuddy — App Store Submission Checklist

**Prepared:** 2026-07-28 · **Submitted:** 2026-07-29
**App:** StudyBuddy: Quiz & Flashcards · `com.stubuddy.stubuddy` · v1.0 build 3
**Team:** 449LY59K2G · Apple ID `meertgurkan@gmail.com`

> **Status: SUBMITTED — `WAITING_FOR_REVIEW` as of 2026-07-29.**
> Free, all territories. Design credit to Berfin in the description and release notes.
> Check progress any time with `cd stubuddy/ios && fastlane status`.

---

## 1. Blockers

All blockers are cleared as of 2026-07-29. History kept for the record:

### 1.1 Program License Agreement + Xcode login — RESOLVED

Export originally failed with `PLA Update available`, then with
`Unable to log in with account 'meertgurkan@gmail.com'`. Accepting the updated
agreement and re-authenticating Xcode fixed both. A distribution certificate now
exists and the IPA is signed with
`Apple Distribution: MERT GURKAN (449LY59K2G)`.

### 1.2 "Share coming soon!" placeholder — FIXED

The placeholder share button was removed from
`lib/features/gamification/presentation/screens/profile_screen.dart`.
No "coming soon" string remains in `lib/`, and the screenshots were re-captured
without the icon.

### 1.3 integration_test bundled into the release IPA — FIXED

Adding `integration_test` for the screenshot harness leaked it into the shipping
binary: Flutter bundles plugin frameworks with native code into release builds
regardless of `dev_dependencies`. The first IPA was 45.2 MB and contained
`integration_test.framework`.

It is now kept out of `pubspec.yaml`; `tool/capture_screenshots.sh` adds it for
the capture run and restores the manifest on exit via a trap.
`integration_test/**` and `test_driver/**` are excluded in
`analysis_options.yaml`, since those imports only resolve during a capture.

The current IPA is 22.6 MB and bundles only App, Flutter, and the five real
plugin frameworks.

**If you ever add a plugin for tooling purposes, check what ends up in the IPA:**

```bash
unzip -o -q build/ios/ipa/StudyBuddy.ipa -d /tmp/ipacheck
ls /tmp/ipacheck/Payload/Runner.app/Frameworks/
```

---

## 2. Risks worth fixing before you submit

None of these is a certain rejection, but 2.3 and 2.4 are the kind of thing a
reviewer notices. They are all still open.

| # | Where | Issue |
|---|---|---|
| 2.1 | `settings_screen.dart:211` | Shipping copy reads *"StudyBuddy is designed for students like Berfin"* — an internal persona name leaked into the user-facing Feedback dialog. |
| 2.2 | `settings_screen.dart:205` | The Feedback dialog invites users to "share your thoughts" but offers no way to do so. Point it at the support URL instead. |
| 2.3 | `profile_screen.dart:185` | Profile shows hardcoded `Study Champion` / `@studybuddy_user` for every user. Looks like placeholder content to a reviewer. The KR2 tech-spec addresses this properly. |
| 2.4 | `profile_screen.dart` | The **0 ROSETTES** stat is always zero — achievements were never implemented. Consider hiding the pill until the feature exists. |
| 2.5 | `Info.plist` | Landscape orientations are enabled on iPhone but the UI was only ever designed and tested in portrait. Either verify landscape looks right or restrict to portrait. |

---

## 3. Ready and verified

| Item | State |
|---|---|
| Release IPA | `build/ios/ipa/StudyBuddy.ipa`, 22.6 MB, **signed for App Store** |
| Signature | `Apple Distribution: MERT GURKAN (449LY59K2G)` |
| Version in binary | `1.0.0` build `3` (Xcode auto-manages the build number) |
| Device family | iPhone-only — IPA reports `UIDeviceFamily [1]` (was `[1,2]`) |
| Bundled frameworks | App, Flutter, flutter_local_notifications, path_provider, shared_preferences, sqlite3, sqlite3_flutter_libs — no test code |
| App icon | All slots present; compiled `Assets.car` is opaque at every size incl. 1024, so no ITMS-90717 |
| Export compliance | `ITSAppUsesNonExemptEncryption = false` already in `Info.plist` |
| Static analysis | `flutter analyze` — 0 errors, 0 warnings (158 info, mostly `avoid_print` in the dev-only icon script) |
| Tests | 501–502 of 503 pass. 1–2 flaky failures that pass in isolation — test timing, not app behaviour |
| Privacy policy | <https://mertgurkan0.github.io/study-buddy-app/privacy.html> — live |
| Support page | <https://mertgurkan0.github.io/study-buddy-app/support.html> — live |
| Screenshots | 7 × 1320×2868, no alpha, in `stubuddy/ios/fastlane/screenshots/en-US/` |
| Listing copy | `stubuddy/ios/fastlane/metadata/` — all fields within Apple's character limits |

---

## 4. App Store Connect form answers

### App Privacy — "Data Not Collected"

Answer **No** to "Do you or your third-party partners collect data from this app?"

This is defensible and verified: there is no networking code anywhere in `lib/`,
no analytics SDK, no crash reporter, no ad framework, and no third-party service.
Everything is local Drift/SQLite plus SharedPreferences.

### Age rating

Declare **None** for every content category. Expected result: **4+**.

### Export compliance

Uses encryption: **No**. Already declared in `Info.plist`, so App Store Connect
should not prompt at all.

### Content rights

Contains third-party content: **No**. All content is user-generated.

### Advertising identifier (IDFA)

**No.**

### Sign-in / demo account

Not required. Leave the demo account fields empty and make sure
"Sign-in required" is unchecked.

### Category

Primary **Education**, secondary **Productivity**.

---

## 5. Remaining steps, in order

1. ~~Accept the Program License Agreement~~ — done 2026-07-29.
2. ~~Remove the "Share coming soon!" button~~ — done. §2.1–2.5 remain optional.
3. ~~Confirm the App Store Connect record exists~~ — done. Bundle ID
   `com.stubuddy.stubuddy` is registered and an app record exists, currently
   named **StudyBuddyApplication**.

   **Rename it to `StudyBuddy: Quiz & Flashcards`** (29/30 chars, matches
   `metadata/en-US/name.txt`): App Store Connect → the app → **App Information**
   → *Localizable Information* → **Name**. Alternatively `fastlane metadata`
   will set it from `name.txt`. The name can only be changed while the version
   is editable, so do it before submitting.
4. **Confirm the copyright line.** `metadata/copyright.txt` currently reads
   `2026 Mert Gurkan`. Correct the spelling if you want it to differ.
5. ~~Rebuild~~ — done. A signed, iPhone-only IPA is sitting in `build/ios/ipa/`.
6. **Re-capture screenshots** if you change any UI: `./tool/capture_screenshots.sh`
7. **Upload.** Either Xcode Organizer → Distribute App, or with fastlane (§6).

   ⚠️ Organizer lists archives from `~/Library/Developer/Xcode/Archives`, which
   holds only four **stale April builds** — all universal `[1,2]` and containing
   the removed share button. Flutter writes its archive to the project instead,
   so load the right one explicitly before distributing:

   ```bash
   open stubuddy/build/ios/archive/Runner.xcarchive
   ```

   Or sidestep the ambiguity entirely and drag `build/ios/ipa/StudyBuddy.ipa`
   into the Transporter app.

8. **Attach the build to the App Store version.** Uploading a build makes it
   appear in TestFlight automatically but does *not* attach it to the store
   listing. Go to the version page → **Build** section → **Add Build** → pick
   the newly processed build → **Save**.

   This is also what populates the app icon on the App Store page. There is no
   icon upload field anywhere in App Store Connect — the product page reads the
   1024×1024 "marketing" entry out of the attached binary, which is verified
   present and opaque in the current build. An empty icon means no build is
   attached yet.
9. **Fill the review-information contact fields** in App Store Connect
   (first name, last name, phone, email) — these are not in the local metadata.
10. **Submit for review.**

### Loose ends

- `pubspec.yaml` says `version: 1.0.0+2` but the built IPA carries build `3`,
  because `ExportOptions.plist` has `manageAppVersionAndBuildNumber: true` and
  Xcode bumps it. Harmless, but set pubspec to `1.0.0+3` if you want the repo to
  match what you ship.
- `flutter build ipa` warns that the launch image is still Flutter's default
  placeholder. Apple does not require a custom one and it will not block review —
  users just see a blank screen for a moment before your own splash screen. Worth
  replacing at some point.
- The test suite is flaky: 499–502 of 503 pass, the failing ones vary between
  runs and pass in isolation. This predates the App Store work. Fix before
  relying on it as a release gate.

---

## 5b. Live listing state (verified 2026-07-29 via the App Store Connect API)

| Field | Value |
|---|---|
| Name | StudyBuddy: Quiz & Flashcards |
| Subtitle | Turn your notes into quizzes |
| Version / state | 1.0 · PREPARE_FOR_SUBMISSION |
| Build | **3 · VALID · attached** |
| Description | 2275 chars |
| Keywords | 100/100 chars |
| Promo text | 155 chars |
| Privacy URL | https://mertgurkan0.github.io/study-buddy-app/privacy.html |
| Support URL | https://mertgurkan0.github.io/study-buddy-app/support.html |
| Marketing URL | https://mertgurkan0.github.io/study-buddy-app/ |
| Screenshots | 7 · APP_IPHONE_67 |

Still to do by hand in App Store Connect: **age rating**, **App Privacy**
("Data Not Collected" — see §4), and the **App Review contact fields**.

### Two fastlane traps found the hard way

Both caused fastlane to report success while doing nothing. Run
`fastlane status` after any `fastlane metadata` — it reads the listing back from
the API instead of trusting the log.

1. **Relative paths in `Deliverfile` silently resolve to nothing.** `__dir__`
   does not behave there the way it does in `Fastfile`. `metadata_path("./metadata")`
   pointed at `stubuddy/ios/metadata`, which does not exist — deliver treated the
   empty directory as "nothing to upload" and printed
   *"Successfully uploaded metadata"*. The lane now computes absolute paths in
   the Fastfile, passes them explicitly, and asserts `description.txt` exists.

2. **deliver uploads the screenshot batch twice per run.** Apple caps a device
   class at 10, so 7 local files landed as 7 plus the first 3 again. The
   `metadata` lane now prunes duplicates by filename and asserts the remote
   count matches the local folder. `sync_screenshots` would also fix this but is
   a flagged beta feature, so it is deliberately not used.

---

## 6. Using the fastlane scaffold

Everything lives in `stubuddy/ios/fastlane/`.

Create an App Store Connect API key at *Users and Access → Integrations →
App Store Connect API* with the **App Manager** role, download the `.p8`, store it
outside the repo, then:

```bash
export ASC_KEY_ID="XXXXXXXXXX"
export ASC_ISSUER_ID="xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
export ASC_KEY_PATH="$HOME/.appstoreconnect/AuthKey_XXXXXXXXXX.p8"

cd stubuddy/ios
fastlane status            # read the live listing back from the API
fastlane check             # validate metadata locally + via precheck, uploads nothing
fastlane metadata          # push listing text + screenshots, then dedupe and verify
fastlane clear_screenshots # delete every screenshot on the listing
fastlane verify_binary     # validate the built IPA without uploading it
fastlane beta              # push the build to TestFlight
fastlane release           # push everything and submit for review
```

Run `fastlane check` first — it validates character limits and screenshot
dimensions against Apple's rules before anything is sent. Run `fastlane status`
after any upload: fastlane's own success messages are not trustworthy (see §5b).

The `.p8` is a credential with write access to the developer account. It is
already covered by `ios/.gitignore`; keep it out of the repo.

---

## 7. How the screenshots are produced

`stubuddy/tool/capture_screenshots.sh` boots an iPhone 17 Pro Max simulator,
seeds a demo database, drives the app through seven screens with
`integration_test`, and writes PNGs straight into the fastlane screenshots folder.

- The 6.9" display class at 1320×2868 is the only iPhone size Apple requires;
  it scales that source down for every smaller device.
- `tool/flatten_screenshots.dart` strips the alpha channel simctl adds, because
  App Store Connect rejects screenshots that carry one.
- The script fails loudly if any file is the wrong size or still has alpha.

Captured screens: home, study set detail, quiz mode picker, multiple choice,
flashcards, favorites, profile.

The screenshots are raw device captures with no marketing frames or caption
text. That is perfectly acceptable to Apple. Adding framed screenshots with
captions typically improves conversion, and is worth doing later.

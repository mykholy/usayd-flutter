# Firebase: Crashlytics & Performance (USYD-82 / USYD-T0083)

Crash reporting and performance monitoring for the three flavors, built for
privacy: off by default, gated per flavor, and sanitized before anything
leaves the device.

## Firebase apps

Firebase project: `usayd-academy`. Each flavor is a separate Firebase app, so
reports never mix between environments.

| Flavor | Android package / iOS bundle ID | Firebase apps |
|---|---|---|
| dev | `academy.usayd.learner.dev` | Usayd Dev (Android), Usayd Dev (iOS) |
| staging | `academy.usayd.learner.stg` | Usayd Staging (Android), Usayd Staging (iOS) |
| prod | `academy.usayd.learner` | Usayd (Android), Usayd (iOS) |

Moving prod to its own Firebase project later only means re-running the
fetch script against that project (`FIREBASE_PROJECT=<id>`); no code change.

## Local setup

The client config files contain API keys, so they are **git-ignored** (the
PR review gate blocks `AIza…` keys). They live in the local `config/` folder
with the other files that are never committed (see
[config/README.md](../config/README.md)). Fetch them once with the Firebase CLI:

```bash
firebase login           # account with access to usayd-academy
make firebase-config     # all flavors; or: bash scripts/firebase/fetch_config.sh dev staging
make config-check        # what is present per flavor
```

This writes:

- `config/<flavor>/google-services.json`: Gradle points the Google Services
  task at this file (`android/app/build.gradle.kts`).
- `config/<flavor>/GoogleService-Info.plist`: copied into the app by the iOS
  "Copy Firebase config" build phase.

Builds without these files still compile, which is exactly what CI does:

- Gradle only warns (`missingGoogleServicesStrategy = WARN`).
- The iOS "Copy Firebase config" phase prints a warning.
- The app starts with Firebase off (`connectFirebaseTelemetry` returns null, so
  the sinks are no-ops).

The old locations (`android/app/src/<flavor>/`, `ios/config/<flavor>/`) are no
longer read.

Store builds need the files present. The store release workflow writes them
from the `release` environment's secrets (see
[RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md)). With a config:

- Android release builds upload the R8 mapping file to Crashlytics.
- On iOS, the "Upload Crashlytics symbols" phase uploads dSYMs for Profile and
  Release builds.

Without one, Gradle skips the mapping upload, so a release build still
completes (the PR release-signing check depends on this).

## When data is sent

`telemetryCollectionAllowed` in `lib/core/telemetry/telemetry.dart` decides for
both Crashlytics and Performance Monitoring:

| Flavor | Debug run (`flutter run`) | Profile / release |
|---|---|---|
| dev, staging | off, unless `--dart-define=USAYD_TELEMETRY_IN_DEBUG=true` | on (internal builds) |
| prod | off | **off until user consent** |

Native collection starts off on both platforms
(`firebase_crashlytics_collection_enabled` and
`firebase_performance_collection_enabled` in AndroidManifest.xml;
`FirebaseCrashlyticsCollectionEnabled` and
`firebase_performance_collection_enabled` in Info.plist), so nothing is sent
before Dart applies this policy on startup. The native Performance SDK
persists the setting and applies it to its automatic traces from the next
app start; custom traces and request metrics follow it immediately.

**Open owner decision:** prod needs a consent capture (copy, placement, and
guardian consent for minors under `guardian_consent_v1`). Until then prod
passes `userConsented: false` and stays off.

## What a report contains

- Uncaught framework errors (`FlutterError.onError`), uncaught async/platform
  errors (`PlatformDispatcher.onError`) and `reportUnexpectedError` calls.
- Only a `SanitizedError` (original type name + sanitized message), the stack
  trace, and Crashlytics device metadata. Never the Flutter diagnostics tree
  (it holds widget text), never a user ID or custom keys.
- `sanitizeTelemetryText` redacts Arabic script (Quran text, names), URLs,
  audio file references, e-mails, tokens and long numbers, and truncates to
  1000 characters. Breadcrumbs (`Telemetry.log`) go through the same filter.

## Performance Monitoring

- **Automatic (native SDK):** app start, foreground/background and screen
  rendering traces.
- **`flutter_first_frame`** (custom trace, `lib/bootstrap.dart`): from
  Firebase being ready until the first Flutter frame is on screen.
- **API requests** (`PerformanceHttpClient`, used by `ApiClient` in staging
  and prod): one network metric per request, from send until the body is
  read, with status code, sizes and content type. Requests from Dart are not
  seen by Firebase's native network monitoring, so the Android Performance
  Gradle plugin is not used.
- `sanitizeMetricUrl` sends scheme, host, port and path only (no user info,
  query or fragment). Path segments that are not plain lowercase words
  become `{id}`: `/api/v1/students/8812/recordings/f1c2…` →
  `/api/v1/students/{id}/recordings/{id}`.
- No custom attributes. Add new traces with `Telemetry.startTrace('<name>')`
  (constant name, at most 100 characters, no leading underscore) and
  `stop()` when the work is done. Never put user content in a name.

Console: Firebase → Performance → choose the flavor's app. Data can take
up to a few hours to appear the first time.

## Verify on a device

1. Fetch the config, then run the dev flavor in profile mode (or debug with
   `--dart-define=USAYD_TELEMETRY_IN_DEBUG=true`).
2. Dev menu (gear) → **Crash reporting** → *Send test error* (non-fatal) or
   *Force test crash* (fatal; relaunch the app so the report uploads).
3. Firebase console → Crashlytics → *Usayd Dev* app. The first report can
   take a few minutes to appear.

On the iOS Simulator use `flutter run` (or a build without `--no-codesign`):
unsigned builds have no keychain access, so Firebase Installations fails with
`SecItemCopyMatching (-34018)` and nothing is uploaded.

Unit tests use a fake reporter (`test/unit/telemetry/`); they prove the
policy and sanitizing, not delivery to Firebase.

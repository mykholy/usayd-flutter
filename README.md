# Usayd Academy — Mobile Application (Flutter)

Independent Flutter mobile application for **أكاديمية أُسَيْد (Usayd Academy)** supporting Android and iOS with age-adaptive interfaces (Kids, Pro) and offline-first synchronization.

---

## Features
- **Multi-Environment Flavors**: Separate configurations for `dev`, `staging`, and `prod`.
- **Age-Adaptive Interfaces**:
  - `kids` (6–12 years): Gamified, high-contrast, playful rewards.
  - `pro` (13–59 years): Advanced tajweed analysis, detailed progress, dark/light modes.
  - `simple` (60+ years): High legibility, large touch targets, simplified flows.
- **RTL Arabic First**: Deep Arabic RTL integration with authentic typography and diacritics.
- **Contract-Driven**: Aligned with versioned OpenAPI 3.1 contracts from `usayd-api`.

---

## Local Development & Running

### Prerequisites
- Flutter version pinned in `.fvmrc` (run `fvm install` / `fvm use` or install the matching SDK)
- Dart SDK ^3.10.7
- Android Studio / Xcode configured

### Run by Flavor
```bash
# Development flavor
flutter run -t lib/main_dev.dart --flavor dev

# Staging flavor
flutter run -t lib/main_staging.dart --flavor staging

# Production flavor
flutter run -t lib/main_prod.dart --flavor prod
```

All three flavors have distinct Android and iOS application identifiers. Use an explicit `--flavor` for release builds. For physical development devices, supply `--dart-define=DEV_API_BASE_URL=https://your-dev-host/api/v1`. See the flavor guide for signing and Firebase prerequisites.

### Quality & Test Suite
```bash
# Format code
dart format .

# Check formatting without modifying
dart format --output=none --set-exit-if-changed .

# Static analysis
flutter analyze

# Run all unit and widget tests
flutter test
```

### Make shortcuts
The `Makefile` wraps the commands above and the CI build steps. Run `make` to list every target.
```bash
make ci                                       # pub get, format check, analyze, tests (same order as CI)
make run FLAVOR=staging DEVICE=<device-id>    # flutter run for a flavor (default FLAVOR=dev)
make apk FLAVOR=prod                          # Android debug APK, as CI builds it
make ios-sim FLAVOR=dev                       # unsigned iOS simulator app, as CI builds it
make review                                   # PR review gate (size and secret checks) on your commits
make setup                                    # packages + Firebase config into config/ (needs `firebase login`)
make config-check                             # which local config files are present per flavor
```
Files that must never be committed (Firebase config, dart-defines, release signing) live in the git-ignored `config/` folder; see [config/README.md](config/README.md). Before adding any key or secret, read [docs/SECRETS.md](docs/SECRETS.md).
`make` uses the Dart bundled with Flutter, not the `dart` on `PATH`, because a different Dart version can format code differently from CI.

---

## Documentation
- [Flutter Bootstrap & Flavors Guide](docs/FLUTTER_BOOTSTRAP_AND_FLAVORS.md)
- [Secrets and keys: what goes where, CI secrets, leak response](docs/SECRETS.md)
- [Store releases: signing, approvals and the release checklist](docs/RELEASE_CHECKLIST.md)
- [Design Tokens & Asset Architecture](docs/FLUTTER_DESIGN_TOKENS_AND_ASSETS.md)
- [RTL/LTR Localization & Theme Architecture](docs/FLUTTER_LOCALIZATION_AND_THEMES.md)
- [Responsive Mobile Shell & Navigation](docs/FLUTTER_RESPONSIVE_SHELL.md)
- [Mobile layout, screen readers and low-end devices (FR-MOB-005)](docs/MOBILE_LAYOUT_AND_ACCESSIBILITY.md)
- [Connection status: the offline strip, checks and automatic reloads](docs/CONNECTION_STATUS.md)
- [App status gate: maintenance, force update and optional update](docs/APP_STATUS_GATE.md)
- [Learner–teacher chat: inbox, realtime port and the proposed Socket.IO contract](docs/CHAT.md)
- [Loading skeletons and the shimmer](docs/SKELETON_LOADING.md)
- [Toasts: short animated messages that replace SnackBar](docs/TOAST.md)
- [Architecture & Governance](AGENTS.md)

## Developer handoff
- [Start here: engineering foundation and feature template](docs/architecture/DEVELOPER_HANDOFF.md)
- [Automated architecture boundary test](test/architecture/dependency_boundaries_test.dart)

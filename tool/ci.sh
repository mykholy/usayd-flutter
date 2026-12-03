#!/usr/bin/env bash
# Local quality gate mirroring .github/workflows/ci.yml plus the golden pass.
set -euo pipefail

flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test --exclude-tags golden
flutter test --tags golden

#!/usr/bin/env bash
# Downloads the Firebase client config for every flavor into the git-ignored
# config folder at the repo root (see config/README.md):
#   config/<flavor>/google-services.json
#   config/<flavor>/GoogleService-Info.plist
#
# Requires the Firebase CLI, signed in with an account that can read the
# project (`firebase login`). Builds without these files still compile, but
# Firebase stays off at runtime. See docs/FIREBASE_CRASHLYTICS.md.
#
# Usage: scripts/firebase/fetch_config.sh [flavor ...]   (default: all three)
# Env:   FIREBASE_PROJECT (default: usayd-academy)
set -euo pipefail

PROJECT="${FIREBASE_PROJECT:-usayd-academy}"
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"

command -v firebase >/dev/null || {
  echo "error: Firebase CLI not found (npm i -g firebase-tools)" >&2
  exit 1
}

app_id_for() { # platform identifier -> Firebase app ID (empty if missing)
  firebase apps:list "$1" --project "$PROJECT" --json 2>/dev/null |
    python3 -I -c '
import json, sys
apps = json.load(sys.stdin).get("result", [])
ids = [a["appId"] for a in apps if a.get("state") == "ACTIVE" and sys.argv[1] in
       (a.get("namespace"), a.get("packageName"), a.get("bundleId"))]
print(ids[0] if len(ids) == 1 else "")
' "$2"
}

fetch() { # platform identifier out
  local id
  id="$(app_id_for "$1" "$2")"
  if [ -z "$id" ]; then
    echo "error: no unique active $1 app for $2 in $PROJECT" >&2
    return 1
  fi
  mkdir -p "$(dirname "$3")"
  firebase apps:sdkconfig "$1" "$id" --project "$PROJECT" --out "$3" >/dev/null
  echo "  $1 $2 -> ${3#"$ROOT"/}"
}

flavors=("$@")
[ ${#flavors[@]} -eq 0 ] && flavors=(dev staging prod)

for flavor in "${flavors[@]}"; do
  case "$flavor" in
    dev) id=academy.usayd.learner.dev ;;
    staging) id=academy.usayd.learner.stg ;;
    prod) id=academy.usayd.learner ;;
    *) echo "error: unknown flavor '$flavor' (dev|staging|prod)" >&2; exit 1 ;;
  esac
  echo "$flavor ($id):"
  fetch ANDROID "$id" "$ROOT/config/$flavor/google-services.json"
  fetch IOS "$id" "$ROOT/config/$flavor/GoogleService-Info.plist"
  # Builds no longer read the old locations (before config/).
  for old in "android/app/src/$flavor/google-services.json" "ios/config/$flavor/GoogleService-Info.plist"; do
    if [ -f "$ROOT/$old" ]; then echo "  note: $old is no longer used; you can delete it"; fi
  done
done

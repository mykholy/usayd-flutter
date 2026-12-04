#!/usr/bin/env bash
# Checks how an Android App Bundle (.aab) is signed. Used by the release
# workflow and by the PR release-signing job. See docs/RELEASE_CHECKLIST.md.
#
#   tool/verify_release_signing.sh <app.aab> --expect-sha256 <fingerprint>
#       The bundle verifies and is signed by exactly this certificate
#       (SHA-256, with or without colons, any case).
#   tool/verify_release_signing.sh <app.aab> --expect-unsigned
#       The bundle carries no signature at all.
#
# Either way it fails when the bundle is signed with an Android debug key.
# Needs keytool and jarsigner (any JDK). Prints certificate owners and
# fingerprints only: both are public.
set -euo pipefail

usage() {
  echo "usage: $0 <app.aab> (--expect-sha256 <fingerprint> | --expect-unsigned)" >&2
  exit 2
}

[ $# -ge 2 ] || usage
bundle=$1
mode=$2
expected=${3:-}
case "$mode" in
  --expect-unsigned) [ $# -eq 2 ] || usage ;;
  --expect-sha256) [ $# -eq 3 ] && [ -n "$expected" ] || usage ;;
  *) usage ;;
esac
[ -f "$bundle" ] || { echo "error: $bundle not found" >&2; exit 1; }

normalize() { tr -d ': \n' | tr '[:lower:]' '[:upper:]'; }

certs=$(keytool -printcert -jarfile "$bundle" 2>&1 || true)

if grep -q 'CN=Android Debug' <<<"$certs"; then
  echo "error: $bundle is signed with an Android debug key" >&2
  exit 1
fi

if [ "$mode" = --expect-unsigned ]; then
  if grep -q 'Not a signed jar file' <<<"$certs"; then
    echo "ok: $bundle is unsigned"
    exit 0
  fi
  echo "error: $bundle is signed, but no signing values were given:" >&2
  grep -E '^(Owner|Signer|[[:space:]]*SHA256):' <<<"$certs" >&2 || true
  exit 1
fi

if grep -q 'Not a signed jar file' <<<"$certs"; then
  echo "error: $bundle is unsigned" >&2
  exit 1
fi

verify=$(jarsigner -verify "$bundle" 2>&1 || true)
if ! grep -q '^jar verified\.' <<<"$verify"; then
  echo "error: $bundle does not verify (jarsigner -verify)" >&2
  exit 1
fi

actual=$(sed -n 's/^[[:space:]]*SHA256:[[:space:]]*//p' <<<"$certs" | sort -u)
if [ -z "$actual" ]; then
  echo "error: no certificate fingerprint found in $bundle" >&2
  exit 1
fi
if [ "$(wc -l <<<"$actual" | tr -d ' ')" != 1 ]; then
  echo "error: $bundle has more than one signing certificate:" >&2
  echo "$actual" >&2
  exit 1
fi

if [ "$(normalize <<<"$actual")" != "$(normalize <<<"$expected")" ]; then
  echo "error: $bundle is signed by an unexpected certificate" >&2
  echo "  expected SHA-256: $expected" >&2
  echo "  actual SHA-256:   $actual" >&2
  exit 1
fi

owner=$(sed -n 's/^Owner: //p' <<<"$certs" | head -1)
echo "ok: $bundle is signed by $owner"
echo "    SHA-256 $actual"

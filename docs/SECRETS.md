# Secrets and keys (USYD-750)

How the Flutter app handles base URLs, client keys, server secrets, user tokens and
signing material. Read this before you add any key, token or credential.

## The two facts everything follows from

1. **This repository is public.** Every commit, branch and CI artifact can be
   read by anyone, permanently. Deleting a file or rewriting history afterwards
   does not take it back: forks, caches and clones keep it.
2. **Anything inside the app can be extracted from the APK or IPA.** That covers
   Dart code, `--dart-define` values, assets and native config files.
   Obfuscation slows this down but does not prevent it.

So: **no real secret goes into git, and no real secret goes into the app.**

## Where each kind of value lives

| Kind | Example | Locally | CI | Ships in the app? |
|---|---|---|---|---|
| Staging/prod API URL | `https://api.usayd.academy/api/v1` | `lib/core/config/environment.dart` (code) | — | Yes; it is not a secret |
| Dev API URL | `DEV_API_BASE_URL` | `config/dev/dart_defines.json` | Not needed | Yes (dev builds only) |
| Public client key | Firebase API key, a future Maps key | `config/<flavor>/` | Release workflow only, from GitHub Secrets | Yes, **restricted** at the provider (see below) |
| Server secret | Payment secret key, AI provider key, SMTP, service account, JWT signing key | **Never in this repo**; it belongs in the backend's environment | The backend's secret store | **Never** |
| User session | Access/refresh tokens after login | Created at runtime | — | Stored at runtime in Keychain/Keystore |
| Release signing | Upload keystore and its passwords | `config/signing/` plus the team password manager | Release workflow only, from GitHub Secrets | No; it only signs the build |

The local `config/` folder is git-ignored. Only its README and `example/` are
tracked; see [config/README.md](../config/README.md).

## What the app does today

- **API URLs.**
  - Staging and prod URLs are constants in `environment.dart`.
  - The dev URL comes from `DEV_API_BASE_URL`. It is validated, and the app refuses to start if it points at the staging or prod hosts.
- **Firebase.**
  - Each flavor's `google-services.json` and `GoogleService-Info.plist` live in `config/<flavor>/`.
  - Builds without them still succeed, with Firebase off.
- **User tokens.**
  - `SecureAuthTokenStorage` (`lib/core/network/token_storage.dart`) keeps them in `flutter_secure_storage` (Keychain on iOS, Keystore on Android).
  - They are sent only as `Authorization: Bearer` to our API.
- **Offline data.**
  - The AES key (`usayd_offline_aes_key`) is generated on the device and kept in `flutter_secure_storage`.
- **Crash and performance reports.**
  - `sanitizeTelemetryText` replaces JWTs, `Bearer` values, URLs, e-mails, long numbers and Arabic text before anything leaves the device.
  - `sanitizeMetricUrl` drops queries and replaces ID-like path segments.
- **Release signing.**
  - Signing values are read first from `config/signing/key.properties`, then the older `android/key.properties`, then the `USAYD_KEYSTORE_*` environment variables.
  - Without any of them, release builds stay unsigned; debug keys are never used for release.

## Adding a new key or secret

1. **Does the app need it at all, or does the backend?** If the value would let someone act as us (charge money, call a paid API, send e-mail, read other users' data), it is a server secret.
   - Keep it in the backend.
   - Add or use an API endpoint that the app calls.
   - Example: the AI coach calls our `post__learning_plans_suggestions` endpoint, never an AI provider directly.
2. **If it is a public client key** (designed to ship in apps, such as a Firebase or Maps key):
   - Put the real value in `config/<flavor>/dart_defines.json`, or in the provider's config file in `config/<flavor>/`, and read it with `String.fromEnvironment`.
   - Add the key name with a placeholder value to `config/example/dart_defines.json`, and describe it in `config/README.md`.
   - Restrict the key at the provider: app restriction (package name with SHA-1, bundle ID) and API restriction (only the APIs the app uses).
3. **If CI needs it:**
   - Ask a repository admin to add it as a GitHub Secret (see below).
   - Never paste it into a workflow file, a PR description, Jira or chat.
4. **Before you push,** run `make review`. The review gate blocks:
   - private keys
   - Google API keys (`AIza…`)
   - GitHub tokens
   - `sk-…` keys
   - `password`, `api_key` or `secret_key` assignments with long literal values

## CI and GitHub Secrets

- **Pull-request CI needs no secrets to build.**
  - `ci.yml` runs format, analyze and tests with fakes.
  - The flavor build workflows build debug apps without `config/`, so Firebase is off.
  - The `android-release-signing` job builds a prod release bundle with a throwaway keystore made on the runner. It uploads nothing.
- **Two workflows read secrets.**
  - `release.yml` reads the secrets of the `release` environment (below).
  - `ai-review.yml` reads `GEMINI_API_KEY`. It is used only when the repository variable `ALLOW_EXTERNAL_AI_REVIEW` is `yes`, and only for branches of this repository.
  - `test/architecture/release_pipeline_test.dart` fails if any other workflow reads a secret.
- **Do not inject config into pull-request builds.** CI artifacts (the APKs and simulator apps) of a public repository can be downloaded by any GitHub user, so any key inside them becomes public.
- **Only repository admins can add secrets.** Secrets are not passed to workflows triggered by pull requests from forks. Anyone with write access can still change a workflow on a branch to print one, so review every change under `.github/` carefully.
- **`pull_request_target` workflows run with this repository's token, even for fork PRs.** Today these are `automated-quality-gate.yml` and `safe-automerge.yml`, and they only call the GitHub API. Keep it that way: never add a checkout of the PR head, or any step that runs PR code, to a `pull_request_target` workflow.

The store release workflow (`release.yml`, see [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md)) follows this pattern, and any new release workflow must too:

- It is started by hand from `main`, never by `pull_request` or a push.
- It uses the GitHub Environment `release` with required reviewers, so its secrets reach only approved runs.
- It publishes to the stores, not as public workflow artifacts.
- Every action it uses is pinned to a commit.

Secret names in the `release` environment (files are stored base64-encoded):

| Secret | Contents |
|---|---|
| `CONFIG_PROD_GOOGLE_SERVICES_JSON_B64` | `config/prod/google-services.json` |
| `CONFIG_PROD_GOOGLE_SERVICE_INFO_PLIST_B64` | `config/prod/GoogleService-Info.plist` |
| `USAYD_KEYSTORE_B64` | The upload keystore file |
| `USAYD_KEYSTORE_PASSWORD`, `USAYD_KEY_ALIAS`, `USAYD_KEY_PASSWORD` | Read directly by `android/app/build.gradle.kts` |
| `PLAY_SERVICE_ACCOUNT_JSON` | The JSON key of the service account that uploads to Google Play |

`CONFIG_PROD_GOOGLE_SERVICE_INFO_PLIST_B64` is for the future TestFlight job. The environment also holds the variable (not a secret) `USAYD_UPLOAD_CERT_SHA256`: the upload certificate's fingerprint, which the workflow checks before uploading.

Use the same names with `STAGING` for a staging release workflow.

How an admin adds them, without the value ever appearing in shell history (the full list is in [RELEASE_CHECKLIST.md](RELEASE_CHECKLIST.md#2-environment-secrets-and-variable)):

```bash
base64 -i config/prod/google-services.json | gh secret set CONFIG_PROD_GOOGLE_SERVICES_JSON_B64 --env release -R mykholy/usayd-flutter
gh secret set USAYD_KEYSTORE_PASSWORD --env release -R mykholy/usayd-flutter   # prompts for the value
```

The release job writes the files into `config/` and `$RUNNER_TEMP` before building, and deletes them at the end. See the step "Write the Firebase config and the upload keystore" in `release.yml`.

## Restricting the Firebase API keys (admin, Google Cloud Console)

Firebase client keys are meant to ship in apps, so their protection comes from
restrictions, not from secrecy. In Google Cloud Console → APIs & Services →
Credentials, for project `usayd-academy`:

- **Android key.** Application restriction "Android apps": add each package name (`academy.usayd.learner`, `.dev`, `.stg`) with the SHA-1 of every certificate that signs it:
  - the Play upload key and the Play app-signing key
  - each developer's debug key (`keytool -list -v -keystore ~/.android/debug.keystore`)

  A missing SHA-1 breaks Firebase for that build.
- **iOS key.** Application restriction "iOS apps": the three bundle IDs.
- **Both keys.** API restrictions: allow only the APIs the key already calls (Google Cloud lists them in the key's usage metrics). Build and run each flavor afterwards: a missing API silently turns that Firebase feature off.
- **Later:** add Firebase App Check, so only genuine app builds can call Firebase.

## If a secret is committed or leaked

Because the repository is public, treat the secret as compromised the moment it is pushed:

1. **Rotate or revoke it at the provider first.** Create a new key, deploy it, then disable the old one. This is the only real fix.
2. Remove it from the code in a normal PR. Rewriting history is optional cleanup; it does not undo the exposure.
3. Record what leaked, when, and when it was rotated in the Jira ticket. Tell the team lead.

## Guards

In place:

- The review gate (`automation/pr_review.py`, also run by `make review`) blocks the patterns listed above.
- `.gitignore` ignores `config/` (except its README and examples), the old Firebase file locations, and keystores, certificates, App Store Connect keys and provisioning profiles anywhere in the repository.
- `test/architecture/release_pipeline_test.dart` checks the workflows:
  - only `release.yml` reads signing secrets, and only behind the `release` environment;
  - nothing it builds is uploaded as an artifact;
  - release builds never use a debug key.
- Branches created before `config/` existed lack those ignore rules. Protect a local clone with the same patterns in `.git/info/exclude`, which is local and applies to every branch:

  ```
  /config/*
  !/config/README.md
  !/config/example/
  android/app/src/*/google-services.json
  ios/config/*/GoogleService-Info.plist
  ```

Recommended for a repository admin:

- Turn on GitHub **secret scanning** with **push protection** (Settings → Code security), so a push that contains a known secret format is rejected before it becomes public.

## History audit

On 2026-12-04, all 175 commits on all branches were scanned for Google API keys, private keys, GitHub/Slack/Stripe/AWS token formats and committed keystore or Firebase files. Nothing was found. The token-like strings in the history (`new-access-token`, `rotated-refresh-token`) are test fixtures.

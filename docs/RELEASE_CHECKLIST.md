# Store releases: signing, approvals, checklist (USYD-83)

How the prod app gets from `main` to Google Play: who sets it up, what each
release needs, and what stops a bad or unapproved build. For where keys and
secrets live, see [SECRETS.md](SECRETS.md).

Turning on paid subscriptions is a separate list:
[SUBSCRIPTION_RELEASE_CHECKLIST.md](SUBSCRIPTION_RELEASE_CHECKLIST.md).

## How a release flows

1. Changes reach `main` through the promotion PRs (`dev` → `staging` → `main`;
   see [BRANCH_RELEASE_FLOW.md](BRANCH_RELEASE_FLOW.md)).
2. Someone starts **Actions → Store release → Run workflow** on `main`.
3. The **preflight** job checks three things:
   - the run is on `main`;
   - a production release is uploaded as a draft;
   - the `release` environment requires a reviewer.
4. A **required reviewer** approves the run. Only then does the Android job
   start and read the `release` environment's secrets.
5. The job builds the prod app bundle, signs it with the upload key, checks the
   signature against the registered upload certificate, and uploads it to the
   chosen Play track. Google Play re-signs it with the app-signing key (Play App
   Signing).
6. The build is reviewed and rolled out in Play Console.

The workflow file is [`.github/workflows/release.yml`](../.github/workflows/release.yml).

## What protects a release

| Risk | Guard | Checked by |
|---|---|---|
| A pull request (or a fork) reads the signing secrets | The secrets exist only in the `release` environment. `release.yml` starts only by hand (`workflow_dispatch`). | `test/architecture/release_pipeline_test.dart` |
| A release runs without approval | The environment's required reviewers. The preflight job refuses to run while the environment has none. | GitHub; the preflight job |
| A release from the wrong branch | The preflight job (`main` only), and the environment's branch rule | The preflight job; GitHub |
| A debug-signed or wrong-key build reaches Play | Gradle never uses debug keys for release; without signing values the bundle stays unsigned. `tool/verify_release_signing.sh` compares the signing certificate with `USAYD_UPLOAD_CERT_SHA256` before the upload. | The PR job `android-release-signing` (unsigned build, throwaway-key build, both checked); the guard test |
| A signed build becomes downloadable by anyone | No workflow artifact is uploaded. The repository is public. | The guard test |
| A third-party action steals the secrets | Every action in `release.yml` is pinned to a commit | The guard test |
| A keystore or certificate is committed | `.gitignore` covers `*.jks`, `*.keystore`, `*.p12`, `*.p8`, `*.mobileprovision`, `config/`. The review gate blocks private keys. | The guard test; `make review` |
| A build goes straight to every user | Production uploads are drafts only. Rollout happens in Play Console. | The preflight job |

Pull requests never touch real keys. The `android-release-signing` job in
`flavor-builds.yml` creates a throwaway keystore on the runner. It proves that
release builds are unsigned without signing values and signed by exactly the
configured key with them. It uploads nothing.

## One-time setup (repository owner)

This repository belongs to a personal account, so only its owner can create
environments and secrets.

### 1. GitHub environment `release`

Settings → Environments → **New environment** → `release`:

- **Required reviewers.** Add the people who may approve store releases.
  Consider **Prevent self-review**, so the person who starts a run cannot be
  the only one who approves it.
- **Deployment branches and tags.** Choose "Selected branches and tags" and add
  `main`.

### 2. Environment secrets and variable

Set them from a machine that has the files, so the values never appear in a
terminal or shell history:

```bash
R=mykholy/usayd-flutter
base64 -i config/prod/google-services.json | gh secret set CONFIG_PROD_GOOGLE_SERVICES_JSON_B64 --env release -R $R
base64 -i config/signing/upload-keystore.jks | gh secret set USAYD_KEYSTORE_B64 --env release -R $R
gh secret set USAYD_KEYSTORE_PASSWORD --env release -R $R   # prompts for the value
gh secret set USAYD_KEY_ALIAS --env release -R $R
gh secret set USAYD_KEY_PASSWORD --env release -R $R
gh secret set PLAY_SERVICE_ACCOUNT_JSON --env release -R $R < path/to/play-service-account.json
gh variable set USAYD_UPLOAD_CERT_SHA256 --env release -R $R --body '<SHA-256 of the upload certificate>'
```

| Name | Kind | Contents |
|---|---|---|
| `CONFIG_PROD_GOOGLE_SERVICES_JSON_B64` | secret | `config/prod/google-services.json`, base64. The job checks it is the `academy.usayd.learner` app. |
| `USAYD_KEYSTORE_B64` | secret | The upload keystore, base64 |
| `USAYD_KEYSTORE_PASSWORD`, `USAYD_KEY_ALIAS`, `USAYD_KEY_PASSWORD` | secret | As in `config/signing/key.properties` |
| `PLAY_SERVICE_ACCOUNT_JSON` | secret | The JSON key of the Play service account (step 3) |
| `USAYD_UPLOAD_CERT_SHA256` | variable | The upload certificate fingerprint. It is public; the job refuses a bundle signed by any other certificate. |

To read the fingerprint, run
`keytool -list -v -keystore config/signing/upload-keystore.jks -alias <alias>`
and copy the `SHA256:` line. Play Console → App integrity shows the same value
as the upload key certificate.

A run stops before building, and names what is missing, if any of these is
absent.

### 3. Google Play

- Create the app `academy.usayd.learner` in Play Console and enroll in **Play
  App Signing**, with the upload key above as the upload key.
- **Upload the first bundle by hand** in Play Console. The Play API cannot
  upload to an app that has never had a build.
- Create a Google Cloud service account with a JSON key. Invite its e-mail in
  Play Console → Users and permissions, with permission to release this app to
  testing tracks. Add production only if the workflow should create production
  drafts.
- Add the SHA-1 of the Play app-signing key to the Firebase Android key's
  restrictions (see [SECRETS.md](SECRETS.md)).

## Every release

- [ ] **Version.** In a ticket PR to `dev`, raise `version:` in `pubspec.yaml`
      (`x.y.z+N`). `N` is the Android version code: it must be higher than any
      build already uploaded, or Play rejects it.
- [ ] **Promote.**
  - `dev` → `staging` (merge commit), then QA on the staging build.
  - `staging` → `main` (merge commit). Wait for `main` CI to pass.
- [ ] **Run.** Actions → Store release → Run workflow, with branch `main`,
      track `internal` and status `draft`.
- [ ] **Approve.** The reviewer opens the run and chooses Review deployments.
  - Check that the commit is the merged promotion PR.
  - Check that the version is the expected one.
  - Approve.
- [ ] **Check the log.**
  - Preflight is green.
  - The signature step prints `ok: … is signed by …` with the upload
    certificate's SHA-256.
  - The upload step is green.
- [ ] **Play Console.**
  - Review the draft on the internal track and roll it out to testers.
  - Install the app from Play on a phone and smoke-test it: sign in, home,
    schedule, join a lesson, settings.
- [ ] **Production.** When the product owner decides, promote the tested release
      in Play Console with a staged rollout. A run with track `production`
      only creates a draft there.
- [ ] **Record** the version, the commit and the run link in the Jira ticket.

## If something goes wrong

| Message or symptom | Meaning |
|---|---|
| `Store releases run from main only` | The workflow was started on another branch |
| `The release environment is missing or has no required reviewers` | Do setup step 1 |
| `Missing in the release environment: …` | Do setup step 2 for the names listed |
| `… is not the prod google-services.json` | The secret holds another flavor's file |
| `signed by an unexpected certificate` | The keystore secret and `USAYD_UPLOAD_CERT_SHA256` disagree. Compare both with the upload key in Play Console. Never change the variable just to make the check pass. |
| Play: version code already used | Raise `N` in `pubspec.yaml` |
| Play: package not found | The first bundle has not been uploaded by hand yet |
| The upload key is lost or leaked | Ask Google for an upload key reset (Play Console → App integrity). Then replace the keystore secrets and the variable, and follow the leak steps in [SECRETS.md](SECRETS.md). |

To check a bundle locally:

Release builds need JDK 21: with AGP 9, Android lint crashes on JDK 17.
Flutter uses Android Studio's bundled JDK (21) when it finds one; check with
`flutter doctor -v`.

```bash
flutter build appbundle --release --flavor prod -t lib/main_prod.dart   # signs with config/signing/
tool/verify_release_signing.sh build/app/outputs/bundle/prodRelease/app-prod-release.aab --expect-sha256 '<fingerprint>'
```

## iOS (TestFlight): not automated yet

The Xcode project has no Apple development team set, and there is no App Store
Connect API key, so `release.yml` has no iOS job. Until the owner provides
these, upload by hand from a Mac that belongs to the team:

1. Put `config/prod/GoogleService-Info.plist` in place (`make firebase-config`).
2. `flutter build ipa --release --flavor prod -t lib/main_prod.dart`
3. Upload `build/ios/ipa/*.ipa` with Apple's Transporter app or the Xcode
   Organizer. Then release it to testers in App Store Connect.

A TestFlight job needs:

- the team ID;
- an App Store Connect API key (role App Manager);
- `CONFIG_PROD_GOOGLE_SERVICE_INFO_PLIST_B64`;

all in the `release` environment.

## Open owner decisions

1. **iOS/TestFlight automation**: the Apple team and API key above.
2. **Who approves releases**: the required reviewers list, and whether to turn
   on Prevent self-review.
3. **Production from CI**: today the workflow only creates production drafts.
4. **Dart obfuscation** (`--obfuscate --split-debug-info`): off. Turning it on
   also needs the symbols uploaded to Crashlytics, or Dart stack traces become
   unreadable.

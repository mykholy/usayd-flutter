# Local config (never committed)

Before adding any key or secret, read [docs/SECRETS.md](../docs/SECRETS.md): it explains what may live here and what must stay in the backend.

This folder holds the per-environment files that must not reach git:

- Firebase client config. It contains API keys, and the PR review gate blocks them.
- dart-defines.
- Android release signing.

Git ignores everything here except this README and `example/`.

```
config/
├── README.md                      committed
├── example/                       committed: templates without real values
│   ├── dart_defines.json
│   └── key.properties
├── dev/ · staging/ · prod/        one folder per flavor
│   ├── google-services.json       Android Firebase app (make firebase-config)
│   ├── GoogleService-Info.plist   iOS Firebase app (make firebase-config)
│   └── dart_defines.json          optional, see below
└── signing/                       optional, Android release signing
    ├── key.properties
    └── upload-keystore.jks        any name; set by storeFile in key.properties
```

## Filling it

- **New clone or worktree:** run `make setup`. It installs packages and downloads the Firebase files, and needs `firebase login` with an account that can read the `usayd-academy` project. You can also copy a teammate's `config/` folder as it is.
- **Checking:** `make config-check` shows what is present for each flavor.
- **Signing files:** these cannot be downloaded from anywhere. Keep them in the team password manager, never in chat or on a shared drive.

Switching branches leaves `config/` in place, because git ignores it.

## What reads each file

| File | Read by | Without it |
|---|---|---|
| `<flavor>/google-services.json` | Gradle (Google Services task) | Builds; Firebase is off on Android |
| `<flavor>/GoogleService-Info.plist` | iOS build phase "Copy Firebase config" | Builds; Firebase is off on iOS |
| `<flavor>/dart_defines.json` | `make run`, `make apk` and `make ios-sim`, through `--dart-define-from-file` | The defaults in code are used |
| `signing/key.properties` | Gradle release signing | Release builds stay unsigned |

When you run from an IDE, the native build picks up the Firebase files automatically. For dart-defines, add `--dart-define-from-file=config/dev/dart_defines.json` to the run arguments.

## dart_defines.json

Copy `example/dart_defines.json` into a flavor folder and keep only the keys you need:

- `DEV_API_BASE_URL`: the API URL for the **dev** flavor, for example a reachable host for a physical device. Staging and prod ignore it.
- `USAYD_TELEMETRY_IN_DEBUG`: set it to `"true"` to let **debug** builds of dev and staging send Crashlytics and Performance data. Prod never sends data without user consent.

The values are compiled into the app and can be read from the APK or IPA, so never put secrets such as server keys or tokens here.

## signing/key.properties

See `example/key.properties`. A relative `storeFile` is resolved against `config/signing/`.

Gradle looks for signing settings in this order:

1. `config/signing/key.properties`.
2. The older `android/key.properties`. Its `storeFile` is still resolved against `android/app/`.
3. The `USAYD_KEYSTORE_*` environment variables, which CI uses.

## Old locations

Before this folder existed, the Firebase files lived in `android/app/src/<flavor>/` and `ios/config/<flavor>/`. Builds no longer read them, and `make firebase-config` tells you about any that are left so you can delete them. They are still git-ignored.

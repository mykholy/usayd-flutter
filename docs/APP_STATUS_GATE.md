# App status gate: maintenance, force update, optional update (USYD-755)

The dashboard can close the app for maintenance, require a newer version, or
offer a newer version. The app reads this from one status call. A request that
the server refuses for one of these reasons also closes the app at once. This
page covers what the user sees, how the app decides, the proposed contract and
how to test it.

## What the user sees

| Gate | Screen | Action | Leaves when |
|---|---|---|---|
| **Maintenance** | Full screen: “We’ll be back soon” · «سنعود قريبًا», the dashboard message or the default text, “Expected back by …” when the dashboard set an end time | Retry | the status says it ended. The app checks every 60 s and opens by itself. |
| **Force update** | Full screen: “Update to continue” · «حدِّث التطبيق للمتابعة», “Your version 1.3.0” and “Required 1.4.0”, What’s new | Update now (opens the store) | the user installs the new version |
| **Optional update** | Bottom sheet over the app: “A new version is available” · «يتوفر إصدار جديد», the version, What’s new | Update now · Later | Later or closing the sheet: hidden for this version for 3 days |
| Open | nothing | | |

- **Order.** Maintenance comes first, then the force update, then the
  optional update.
- **Blocking.** Maintenance and the force update are the `/app-gate` route.
  While either is on, the router sends **every** route there: signed-in,
  signed-out, deep links, the shells, exams. Android back does nothing.
- **Splash.** At start-up the splash waits for the status, for up to **4 s**.
  After that the app opens. If the status arrives later and blocks, the gate
  closes the app then.
- **The optional sheet waits.** It never covers the splash, the gate, an
  exam (`/exam/…`) or a live lesson (`/lesson/…`). It appears when the user
  leaves them. It is offered once per version per session. After
  “Update now” it returns at the next start if the app is still old.
- **Design.** The full screens use the Night surface of the splash: the
  mark, a lamp arch with the gate’s icon, a heading, glass pills and the
  glass “What’s new” card. Kids gets the green Night. Light and dark look
  the same, as the splash does. Versions are always left-to-right, also in
  Arabic.
- **Accessibility.** The heading is a header and a live region. Large text
  scrolls instead of overflowing; this was checked at 360 px and 200 % text.
  The buttons meet the mode’s touch target.
- **Store link.** The dashboard’s `https` store link is used first. Without
  one, Android opens the Google Play page for this application id. iOS has
  no fallback, because an App Store link needs the app’s numeric id. The
  button is then disabled and says to open the store.

## When the app checks

| Moment | How |
|---|---|
| Start-up | before the splash leaves, at most 4 s |
| Back to the foreground | at once |
| While in use | every 15 min |
| During maintenance | every 60 s |
| Retry | at once, with progress on the button |
| A request answered `426 APP_UPDATE_REQUIRED` | at once; the force update stays on for the session |
| A request answered `503 MAINTENANCE` | at once; maintenance shows until the status says it ended or, if no status can be read, until Retry |

## Failing safe

- **Fail open.** If the status cannot be read (offline, timeout, server
  error, `proposed_api_v1` off), nobody is blocked.
- **One exception: the minimum version.** The app stores the last minimum
  version it saw. Offline, that minimum still applies, so an old app cannot
  get past a force update by turning off the network. A status without a
  minimum clears it.
- **One request at a time.** Checks that overlap share one request.

## Contract (PROPOSED, USYD-752)

Nothing here is an approved API. The call is marked `@ProposedApi` and is
sent only when `proposed_api_v1` is on. With it off the gate stays open.

```
GET /api/v1/app/status?platform=android&version=1.3.0&build=7
Accept: application/json        (no token: the gate runs before sign-in)

200 {
  "maintenance": {
    "active": true,
    "message": { "ar": "…", "en": "…" },          // optional
    "endsAt": "2026-12-05T03:00:00Z"                // optional, UTC
  },
  "update": {
    "minimumVersion": "1.4.0",                      // below: force update
    "latestVersion": "1.5.0",                       // below: optional update
    "storeUrl": "https://play.google.com/…",        // optional, https only
    "releaseNotes": { "ar": "…", "en": "…" }        // optional
  }
}
```

- The answer may also come wrapped in `data`.
- Fields of the wrong type are ignored rather than failing the call.
- A missing language falls back to the other.
- Versions are `major.minor.patch`. `1.4` reads as `1.4.0`, and a build
  (`+42`) or pre-release (`-beta`) suffix is ignored.

Every API request carries two headers so the server can refuse old apps:

```
X-Usayd-App-Version: 1.3.0+7
X-Usayd-Platform: android
```

The server can then answer any request in one of two ways:

- `426` with `{"code":"APP_UPDATE_REQUIRED"}`;
- `503` with `{"code":"MAINTENANCE"}`.

Other 426 or 503 answers are ordinary errors. The dashboard screens for
these settings are USYD-753 (backend and dashboard).

## Code map

| Piece | File |
|---|---|
| Version, status, gate decision | `lib/features/app_status/domain/entities/` |
| Status call, payload parsing | `lib/features/app_status/data/datasources/app_status_remote_data_source.dart` |
| Stored minimum and “Later” | `lib/features/app_status/data/datasources/app_status_local_store.dart` (secure storage) |
| Checks, timers, signals | `lib/features/app_status/presentation/cubits/app_gate_cubit.dart` |
| Screens and sheet | `lib/features/app_status/presentation/app_gate_screen.dart` and `items/` |
| Start/stop, resume, the sheet’s timing | `lib/features/app_status/presentation/app_gate_host.dart` |
| Router rule | `RouteGuard.gate` in `lib/app/router/route_guard.dart` |
| Headers and 426/503 signals | `lib/core/app_info/app_gate_http_client.dart` |
| Version of this build | `lib/core/app_info/app_build_info.dart` (`package_info_plus`) |
| Store page | `lib/core/app_info/store_launcher.dart` (`url_launcher`) |

## Testing

- **Dev menu → App status (dashboard).** Choose Normal, Optional update,
  Force update or Maintenance. These are sample answers, no request is sent,
  and the versions are relative to the running build.
- **Tests.**
  - `test/unit/app_status/` covers versions, the decision, payload
    parsing, headers and signals, the cubit’s timers and failures (with
    `fake_async`), and the router rule.
  - `test/widget/app_gate_test.dart` covers both screens in AR/EN ×
    Pro/Kids, back and every route held, the store link, Retry, the
    optional sheet’s Later, Update and waiting during an exam.

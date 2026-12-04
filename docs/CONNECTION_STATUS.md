# Connection status: the strip, checks and reloads (USYD-754)

When the connection goes, a strip appears at the very top of the app. Screens
that failed for lack of connection reload by themselves when it comes back.
This page covers what the user sees, how the app decides it is offline, and
how to test it.

## What the user sees

| State | Strip | Tone | Action |
|---|---|---|---|
| No network on the device (Wi-Fi and mobile data off, airplane mode) | “No internet connection” · «لا يوجد اتصال بالإنترنت» | offline (`lockBg` / `lock`) | Retry |
| A network, but the server does not answer (no internet behind the Wi-Fi, a sign-in page, server down) | “Can’t connect right now” · «تعذّر الاتصال الآن» | offline | Retry |
| A check the user asked for or will expect: Retry, the network coming back, the app reopened | “Connecting…” · «جارٍ الاتصال…» | offline | progress |
| The connection came back | “Back online” · «عاد الاتصال», for 2.5 s, then hides | success (`okBg` / `ok`) | none |
| Online | nothing | | |

- **Position.** The strip sits above every screen, sheet and dialog. It fills
  the status-bar area too, so the app below does not pad for the status bar a
  second time. It **pushes the app down** and never covers content. While it
  slides in, the status-bar inset moves over smoothly.
- **Layout.** Direction follows the language: in Arabic the icon is at the
  right and Retry at the left. The height is at least the mode's touch target
  (44 px Pro, 56 px Kids). With large text the title wraps to two lines.
- **Accessibility.** The strip is a live region, so screen readers announce
  each change. Retry is a 44 px (Kids 56 px) link. With reduce motion, the
  strip appears and hides without animation.
- **The screen below.** Screens keep their own offline state, the cached copy
  with the offline banner or the offline panel (`ScreenStateView`). The strip
  is about the connection; the screen says what still works.

The copy is marked `COPY-PENDING (USYD-754)` in `app_en.arb`. It is not in the
approved design exports and needs copy review.

## How the app decides

`ConnectionCubit` (`lib/core/connection/`) is app-wide and provided in
`main_app.dart`. `ConnectionFrame` (`lib/shared/connection/`) starts it, shows
the strip, and stops it when the app is disposed.

- **No network** from the operating system (`connectivity_plus`) is trusted at
  once.
- **“There is a network”** is only a hint. Before the app says it is back, it
  sends **one `HEAD` request to the API base URL**. Any HTTP answer, even an
  error status, counts as reachable; only a transport failure (DNS, no route,
  TLS, a 6 s timeout) counts as unreachable. The request carries no
  credentials and no personal data, and it calls no API operation.
- **Nothing is sent at start-up or while online.** A check runs only when:
  - a screen shows its offline state (`ReconnectListener` reports the failed
    request);
  - the network comes back;
  - the user taps Retry;
  - the app returns to the foreground while offline;
  - the backoff fires while offline: 2, 4, 8, 16, then every 30 s. These
    checks are silent: the strip does not flicker, and screen readers hear
    nothing until the result changes.
- **Reloads.** Every screen that shows its offline state through
  `ScreenStateView` runs its own retry when the connection returns. Nothing to
  add per screen.

| Flavor | Network signal | Server check |
|---|---|---|
| staging, prod | `PlatformNetworkInterfaces` | `HttpServerReachability(apiBaseUrl)` |
| dev | the real device signal, plus the dev menu | none: sample data needs no server |
| tests | always connected, plus the fixture scenario | none |

On 2026-12-04 the staging and production API hosts had no DNS record yet. Until they do, a staging or prod build that fails a request shows
“Can’t connect right now”, which is accurate: the server cannot be reached.

## Testing it

- **On a phone (dev build):** turn on airplane mode. The strip appears at
  once. Turn it off: “Back online”, and an offline screen reloads.
- **Dev menu:**
  - the `offline` state simulates no network;
  - **Server unreachable** simulates a network without a server.
- **Tests:**
  - `test/unit/connection_cubit_test.dart`: the rules above, with fake time;
  - `test/unit/platform_network_test.dart`: the OS mapping and the `HEAD`
    check;
  - `test/widget/design_system/connection_strip_test.dart`: the four faces in
    Arabic and English, targets, tones, live region;
  - `test/widget/connection_flow_test.dart`: the whole app, including the
    status-bar handoff and the automatic reload.

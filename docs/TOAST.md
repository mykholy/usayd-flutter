# Toasts: short animated messages (USYD-758)

A toast tells the user that something happened: a report was published, a
message could not be sent, a note was deleted. It drops in at the top of the
screen, stays a few seconds and leaves by itself. It replaces Material
`SnackBar` everywhere in the app. Do not add new `SnackBar`s.

## Showing one

From a widget:

```dart
context.toast.success(l10n.reportPublished);
context.toast.error(l10n.stateErrorTitle, message: l10n.stateErrorBody(code));
```

From code without a context (a cubit, the chat socket), use the app's
controller: `sl<ToastController>().info(...)`.

With an action (Undo, Retry):

```dart
context.toast.show(
  ToastMessage(
    tone: ToastTone.info,
    title: l10n.noteDeleted,
    actionLabel: l10n.undo,
    onAction: cubit.restore,
  ),
);
```

| Tone | Use it for | Icon | Haptic |
|---|---|---|---|
| `success` | the action worked | circle check | light |
| `info` | neutral news, an action that can be undone | info | selection click |
| `warning` | something needs attention but nothing failed | triangle | medium |
| `error` | the action failed | circle x | heavy |

Write the title as the outcome (“Report published”, not “Success”). The
optional message adds one short sentence. Every string comes from the ARB
files.

## How it behaves

- **One at a time.** Toasts queue in order. The same tone, title and message
  is never queued twice, so a retry loop cannot stack ten copies.
- **Time on screen.** 4 s, or 6 s with an action. `ToastMessage.duration`
  overrides both.
- **Screen readers.** The toast is a live region, announced once as
  “{tone}: {title}. {message}”. Close and the action are separate buttons.
  With a screen reader on, a toast with an action stays until it is closed,
  so there is time to reach the action.
- **Gestures.** Swipe up or sideways to dismiss. A small drag springs back.
  Pressing the toast holds the countdown. Releasing it finishes the time
  that was left.
- **Motion.** It drops in on a spring (a little bouncier in Kids), the tone
  icon pops, and a thin line along the bottom edge shows the time left. With
  reduced motion it appears and leaves without movement, and the line is
  hidden.
- **Placement.** Above every screen, sheet and dialog, under the status bar
  and the connection strip, at most 520 pt wide (centred on tablets).
- **Lifetime.** The toasts belong to the `ToastHost`. If the host goes away
  (the app gate replaces the app), the queue goes with it.

## Design

Night glass in both themes, so it reads the same on light and dark screens:
the Night brand surface (Kids: Kids Night) at 93 %, an 18 px backdrop blur,
the tone colour on the icon tile, the edge and a soft glow underneath. Pro
uses a 20 pt radius and a 36 pt square tile. Kids uses a 28 pt radius, a
44 pt round tile, the larger title style and 56 pt touch targets. Colours
come from `UsaydColors.dark` and `UsaydPalette`, never hex.

## Where the code is

| File | What it does |
|---|---|
| `lib/core/design_system/components/toast/toast_message.dart` | `ToastMessage`, `ToastTone` |
| `…/toast/toast_controller.dart` | queue, timing, pause, dedupe, `clear()` |
| `…/toast/toast_host.dart` | the overlay, `ToastScope`, `context.toast` |
| `…/toast/items/toast_motion.dart` | spring, exit, swipe, press-to-hold |
| `…/toast/items/toast_card.dart` | the glass pill, tone tile, buttons |
| `…/toast/items/toast_countdown.dart` | the time-left line |

The host sits in `lib/core/base/items/app_scopes.dart`, inside
`ConnectionFrame`. The controller is a lazy singleton in DI.

## Testing

- `test/unit/toast_controller_test.dart`: order, dedupe, durations, screen
  reader, pause and resume, the action. Uses `fakeAsync` with an injected
  clock (`ToastController(now: ...)`), because `Stopwatch` ignores fake time.
- `test/widget/design_system/toast_test.dart`: both locales and modes, RTL,
  auto-dismiss, buttons and touch targets, swipe, press-to-hold, spring,
  reduced motion, text ×2 at 360 pt, and placement under the connection
  strip in the full app.
- `TestHarness.pumpUsaydWidget` wraps the app in a `ToastHost`, so widget
  tests can show toasts. Animation tests pass `motion: true`. Pump once to
  start a ticker before pumping a duration. Avoid `pumpAndSettle` while a
  countdown runs.
- Try every tone on a device from the dev menu (**Toasts** section).

# Mobile layout, screen readers and low-end devices (FR-MOB-005)

USYD-259 / USYD-T0224. Requirement: *mobile layout RTL/LTR, screen readers and
responsiveness on low-performance devices.* Mapped screens: UX-MOBILE-005
(Memory map) and UX-MOBILE-K05 (Kids · My path). The checks below cover every
implemented mobile screen. This is app-side behaviour only, with no API change.

## What the tests guarantee

| Area | Test | What it checks |
|---|---|---|
| Layout | `test/widget/a11y/layout_matrix_test.dart` | Every screen (learner, Kids, teacher, signed out) at 320 / 390 / 768 / 1440 px, AR (RTL) and EN (LTR), light and dark, plus text ×1.3 and ×2.0 at 320 and 390 px. It loads real fonts and scrolls every list and rail end to end, then fails on any overflow or build error. |
| Screen readers | `test/widget/a11y/screen_reader_test.dart` | On every screen, at 320 and 390 px, in AR/EN and light/dark, at the top of each screen and after every scroll step: every button and link has a tap action, every tap target has a label, and every target meets the mode minimum (`UsaydMode.minTarget`: Professional 44 px, Kids 56 px). Negative cases prove that each check catches a broken control. |
| Contrast | `test/unit/design_system/contrast_tokens_test.dart` | 24 text/background token pairs meet WCAG AA (4.5 : 1) in the light, dark and both high-contrast sets. The high-contrast sets never lower a pair. |
| Controls | `test/widget/design_system/touch_targets_test.dart` | Screen-reader activation of `UsaydButton`, `GlassIconButton` and the tab bar; the 44 px target of `sm` buttons and the 48/56 px target of the glass header circles; Kids tabs at 56 px; the lantern week in a 246 px row. |
| Low-end devices | `test/widget/a11y/low_end_device_test.dart` | With reduce motion on, no screen keeps a frame scheduled once it settles. The night-header photo is decoded at screen width. |

Run them with `make test`, or `flutter test test/widget/a11y` for the matrix alone.
The shared viewports, screen lists and the scroll sweep live in
`test/helpers/a11y_matrix.dart`. **A new screen must be added to `matrixScreens`
there.**

## Rules for components

- **`Semantics(excludeSemantics: true)` around a tappable child must repeat the
  callback as `onTap`.** Excluding the child also removes the InkWell's tap
  action: TalkBack then announces "button", but a double tap does nothing.
  Flutter's tap-target guidelines skip such nodes, so
  `ButtonsHaveTapActionGuideline` checks it.
- **A control drawn smaller than its target pads its hit area, not its
  visual.** `UsaydButton` makes its whole `minTarget` box (44 / 56 px) one node
  and one hit area, so the 36 px `sm` buttons stay 36 px tall. `GlassIconButton`
  keeps its 44 px circle inside a 48 px target (56 px in Kids).
- **Rows of fixed-size items must be able to shrink.** For example, the seven
  36 px lanterns need 252 px but get 246 px on a 320 px phone, so they scale
  down instead of overflowing.
- **Links next to growing text get a maximum width so they can wrap.** For
  example, "Forgot password?" at text ×2.0.
- **Wrap a link in `MergeSemantics`.** `UsaydLink` is one node that is a link
  and a button, with its label and tap action. A bare `Semantics(link:)` left
  an empty extra node.
- **Every animation reads `context.motion`,** which is `UsaydMotion.reduced`
  when the OS asks for reduced motion. Page transitions are shortened by
  Flutter itself.
- **Decode large photos at display size** (`ResizeImage`).

## Why contrast is checked on tokens

Flutter's `textContrastGuideline` samples screenshot pixels: it takes the most
common light and dark colours inside a text node. For short labels over the
gradient night header ("أنا", "يومي"), over the tab pill, or inside the dashed
"Sample data" tag, those colours come from the background or the border, so it
reports ratios like 1.1 : 1. The actual pairs are 5.9–18.4 : 1. The token test
measures the real colours.

## Not covered by automated tests

- **Manual pass with TalkBack (Android) and VoiceOver (iOS) on a device.**
  Check the reading order of each screen, and that headers are announced
  (`NightHeader` marks them).
- **Frame timing on a real low-end Android device** (`flutter run --profile`).
  Widget tests cannot measure jank.

## Open owner decisions

1. **Android's 48 dp minimum versus the design's 44 px for Professional
   controls.** These are `UsaydButton` md, the auth and age segments, and list
   actions; Google's Accessibility Scanner flags anything under 48 dp. Only
   the header circles are padded to 48 here. The rest follow the approved 44 px
   until the owner decides.
2. **Windows golden baselines need regenerating** (`make goldens-update` on
   Windows). Kids now has a 70 px tab bar and a 56 px header row, and the
   Professional header circles sit 4 px further apart.

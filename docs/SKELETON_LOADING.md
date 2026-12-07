# Loading skeletons and the shimmer (USYD-759)

While a screen loads, it shows a skeleton in the shape of its real layout,
lit by one shimmer. When the content arrives, the skeleton cross-fades into
it in place. This page covers how it looks, how to use it and how to test
it.

## How it looks

- **One wave per skeleton.** A single `Shimmer` drives every block under it.
  The highlight is measured across the whole skeleton, so the blocks shine
  as one continuous wave instead of each on its own.
- **Reading direction.** The wave starts at the reading start: the left in
  English, the right in Arabic.
- **Rhythm.** A soft band tilted about 18° eases across (ease-in-out sine),
  then rests. The cycle is 1.6 s, with 70 % sweeping. Kids uses a slower
  1.9 s cycle.
- **Colours per surface.**

  | Surface | Block | Highlight |
  |---|---|---|
  | Light | between `bgSubtle` and `bgSunken` | a lighter step of the block |
  | Dark | `bgSubtle` | `bgSubtle` lifted toward `tx` |
  | Night header (`SkeletonTone.night`) | `glassFillStrong` | `glassHighlight` |

  Kids adds a warm `lamp` glint to the highlight. A lit block never turns
  the card's own colour, so it keeps its shape.
- **Reveal.** The skeleton fades and settles away as the content fades in
  over it, in the same constraints. A refresh that keeps the old content
  (`ScreenLoading(previous)`) shows no skeleton.
- **Reduced motion.** The blocks are flat and still, nothing ticks, and
  content swaps in at once.
- **Screen readers.** A skeleton is one node, announced once as
  “Loading…” · «جارٍ التحميل…». The blocks are hidden from screen readers.

## Using it

Screens built on `CubitStateView` or `ScreenStateView` pick a shape:

```dart
CubitStateView<ScheduleView>(
  cubit: viewModel.schedule,
  skeleton: SkeletonLayout.rows,
  ...
)
```

| `SkeletonLayout` | Shape | Used by |
|---|---|---|
| `cards` (default) | cards with a label and 2–3 lines | coach, classroom, exam, competition, report, Kids path and mission |
| `rows` | a title, then rows in one card (avatar, two lines, a chip) | schedule, region, teacher's day; inbox and notifications next |
| `today` | four shortcuts, the start-here card, the wird list | Today |
| `profile` | avatar, name, chips, settings rows | account |
| `grid` | two-column tiles | memory map, Kids stars |

Kids makes avatars and lines 25 % bigger and uses its rounder card radius.

To build a custom skeleton, put the primitives under one `Shimmer`:

| Primitive | What it is |
|---|---|
| `SkeletonBlock` | a line or block (`width` null fills the space) |
| `SkeletonBlock.circle` | an avatar or icon |
| `SkeletonBlock.chip` | a pill |
| `SkeletonText` | n lines, the last one shorter |
| `SkeletonCard` | the real card's surface, edge and radius |
| `SkeletonRow` | avatar or icon tile, two lines, an optional chip |
| `SkeletonRowsCard` | rows in one card with hairlines |

A `SkeletonBlock` with no `Shimmer` above it brings its own. Today's Night
hero is an example: `_TodayHeroSkeleton` uses `Shimmer(tone:
SkeletonTone.night)` and stays silent, because the body's skeleton already
says “Loading…”.

## How it works

`ShimmerState` owns one `AnimationController` and exposes `crest`, the eased
position of the wave, which is null while it rests. Each block is a small
render object that listens to that clock and repaints only. Nothing
rebuilds, and while the wave rests a flat block skips its repaint. It
paints its rounded shape with a linear gradient positioned in the shimmer's
box (`localToGlobal(ancestor:)`), which is why neighbouring blocks show the
band at the same place. The shimmer is a repaint boundary, so the rest of
the screen does not repaint with it.

## Testing

- `test/widget/design_system/skeleton_test.dart`:
  - the painted pixels show the start block lit first, in English and
    Arabic;
  - the wave rests and sweeps again;
  - reduced motion is flat and has no scheduled frame;
  - one shimmer per skeleton;
  - every layout in Pro and Kids fits 360 pt and is announced once;
  - Kids sizes;
  - the reveal: a cross-fade in place, a refresh without a skeleton, an
    instant swap with reduced motion;
  - Today in the app: its own shape plus the Night hero.
- To see a skeleton on a device, pick the `loading` sample state in the
  dev menu.

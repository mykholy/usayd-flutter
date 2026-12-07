import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import 'shimmer.dart';
import 'skeleton_block.dart';
import 'skeleton_shapes.dart';

part 'items/skeleton_card.dart';
part 'items/skeleton_presets.dart';

/// The shape a loading screen takes, close to its real layout.
enum SkeletonLayout {
  /// Content cards (the default).
  cards,

  /// A titled list in one card: schedule, inbox, notifications.
  rows,

  /// The learner's Today: shortcuts, the start-here card, the wird list.
  today,

  /// Profile and account: avatar, name, chips and settings rows.
  profile,

  /// Two-column tiles: stars, the memory map.
  grid,
}

/// A loading skeleton in the shape of [layout], lit by one [Shimmer] and
/// announced once as “Loading…”. Keeps the final layout, so nothing jumps
/// when the content arrives.
class SkeletonView extends StatelessWidget {
  const SkeletonView({
    super.key,
    this.layout = SkeletonLayout.cards,
    this.count = 3,
  });

  final SkeletonLayout layout;

  /// Cards, or rows of tiles, where the layout repeats.
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.stateLoading,
    liveRegion: true,
    container: true,
    excludeSemantics: true,
    child: Shimmer(
      child: switch (layout) {
        SkeletonLayout.cards => _SkeletonCards(count: count),
        SkeletonLayout.rows => _SkeletonRows(count: count * 2),
        SkeletonLayout.today => const _SkeletonToday(),
        SkeletonLayout.profile => const _SkeletonProfile(),
        SkeletonLayout.grid => _SkeletonGrid(rows: count),
      },
    ),
  );
}

/// [count] card-shaped skeletons ([SkeletonLayout.cards]).
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => SkeletonView(count: count);
}

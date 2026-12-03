import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import 'skeleton_block.dart';

part 'items/skeleton_card.dart';

/// Loading layout: [count] card-shaped skeletons that keep the final layout
/// (no shift). Announced once as “Loading…”.
class SkeletonList extends StatelessWidget {
  const SkeletonList({super.key, this.count = 3});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.stateLoading,
    liveRegion: true,
    container: true,
    excludeSemantics: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        for (var i = 0; i < count; i++) _SkeletonCard(lines: i.isEven ? 3 : 2),
      ],
    ),
  );
}

import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import 'skeleton_block.dart';

/// A card placeholder: the real card's surface, edge and radius, so the
/// content lands in the same place when it loads.
class SkeletonCard extends StatelessWidget {
  const SkeletonCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(UsaydSpace.s20),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(context.mode.cardRadius),
        border: Border.all(color: c.line),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

/// A list row placeholder: avatar, two lines and an optional trailing chip.
/// Bigger in Kids.
class SkeletonRow extends StatelessWidget {
  const SkeletonRow({super.key, this.trailing = true, this.square = false});

  /// Shows a chip at the end (a time, a status).
  final bool trailing;

  /// A rounded-square icon tile instead of a round avatar (settings rows).
  final bool square;

  @override
  Widget build(BuildContext context) {
    final k = context.mode.isKids ? 1.25 : 1.0;
    final lead = 40 * k;
    return Row(
      spacing: UsaydSpace.s12,
      children: [
        if (square)
          SkeletonBlock(width: lead, height: lead, radius: UsaydRadius.ico)
        else
          SkeletonBlock.circle(size: lead),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s8,
            children: [
              FractionallySizedBox(
                widthFactor: 0.62,
                child: SkeletonBlock(height: 14 * k, radius: 7 * k),
              ),
              FractionallySizedBox(
                widthFactor: 0.4,
                child: SkeletonBlock(height: 11 * k, radius: 5.5 * k),
              ),
            ],
          ),
        ),
        if (trailing) SkeletonBlock.chip(width: 52 * k, height: 24 * k),
      ],
    );
  }
}

/// [count] rows in one card, divided by hairlines (schedule, inbox,
/// settings).
class SkeletonRowsCard extends StatelessWidget {
  const SkeletonRowsCard({
    super.key,
    this.count = 3,
    this.trailing = true,
    this.square = false,
  });

  final int count;
  final bool trailing;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final line = context.tokens.line;
    return SkeletonCard(
      padding: const EdgeInsets.symmetric(
        horizontal: UsaydSpace.s16,
        vertical: UsaydSpace.s4,
      ),
      child: Column(
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: line),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
              child: SkeletonRow(trailing: trailing, square: square),
            ),
          ],
        ],
      ),
    );
  }
}

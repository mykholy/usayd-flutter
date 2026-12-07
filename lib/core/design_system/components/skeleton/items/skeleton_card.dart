part of '../skeleton_list.dart';

/// Content cards: a label, then two or three lines.
class _SkeletonCards extends StatelessWidget {
  const _SkeletonCards({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s16,
    children: [
      for (var i = 0; i < count; i++)
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s14,
            children: [
              Row(
                spacing: UsaydSpace.s10,
                children: [
                  SkeletonBlock.circle(size: context.mode.isKids ? 32 : 24),
                  const SkeletonBlock(width: 120, height: 12, radius: 6),
                ],
              ),
              SkeletonText(lines: i.isEven ? 3 : 2, lineHeight: 14),
            ],
          ),
        ),
    ],
  );
}

/// A titled list in one card.
class _SkeletonRows extends StatelessWidget {
  const _SkeletonRows({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: UsaydSpace.s12,
    children: [
      const SkeletonBlock(width: 140, height: 16, radius: 8),
      SkeletonRowsCard(count: count),
    ],
  );
}

/// Two-column tiles: an icon, a value and a caption.
class _SkeletonGrid extends StatelessWidget {
  const _SkeletonGrid({required this.rows});

  final int rows;

  @override
  Widget build(BuildContext context) {
    final k = context.mode.isKids ? 1.25 : 1.0;
    final tile = SkeletonCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s12,
        children: [
          SkeletonBlock.circle(size: 40 * k),
          FractionallySizedBox(
            widthFactor: 0.7,
            child: SkeletonBlock(height: 16 * k, radius: 8 * k),
          ),
          FractionallySizedBox(
            widthFactor: 0.45,
            child: SkeletonBlock(height: 11 * k, radius: 5.5 * k),
          ),
        ],
      ),
    );
    return Column(
      spacing: UsaydSpace.s12,
      children: [
        for (var i = 0; i < rows; i++)
          Row(
            spacing: UsaydSpace.s12,
            children: [
              Expanded(child: tile),
              Expanded(child: tile),
            ],
          ),
      ],
    );
  }
}

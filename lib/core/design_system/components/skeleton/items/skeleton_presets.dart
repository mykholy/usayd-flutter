part of '../skeleton_list.dart';

/// Today: the shortcuts, the start-here card and the wird list.
class _SkeletonToday extends StatelessWidget {
  const _SkeletonToday();

  @override
  Widget build(BuildContext context) {
    final k = context.mode.isKids ? 1.25 : 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s24,
      children: [
        Row(
          spacing: UsaydSpace.s12,
          children: [
            for (var i = 0; i < 4; i++)
              Expanded(
                child: SkeletonCard(
                  padding: const EdgeInsets.symmetric(
                    vertical: UsaydSpace.s14,
                    horizontal: UsaydSpace.s8,
                  ),
                  child: Column(
                    spacing: UsaydSpace.s10,
                    children: [
                      SkeletonBlock.circle(size: 36 * k),
                      SkeletonBlock(width: 44 * k, height: 10, radius: 5),
                    ],
                  ),
                ),
              ),
          ],
        ),
        SkeletonCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s16,
            children: [
              const SkeletonRow(trailing: false),
              const SkeletonBlock(height: 8, radius: UsaydRadius.full),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SkeletonBlock.chip(width: 132, height: 40 * k),
              ),
            ],
          ),
        ),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s12,
          children: [
            SkeletonBlock(width: 120, height: 16, radius: 8),
            SkeletonRowsCard(),
          ],
        ),
      ],
    );
  }
}

/// Profile: the avatar, name and chips, then settings rows.
class _SkeletonProfile extends StatelessWidget {
  const _SkeletonProfile();

  @override
  Widget build(BuildContext context) {
    final k = context.mode.isKids ? 1.25 : 1.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s24,
      children: [
        Column(
          spacing: UsaydSpace.s10,
          children: [
            SkeletonBlock.circle(size: 80 * k),
            const SizedBox(height: UsaydSpace.s4),
            SkeletonBlock(width: 160, height: 18 * k, radius: 9 * k),
            SkeletonBlock(width: 110, height: 12 * k, radius: 6 * k),
            const SizedBox(height: UsaydSpace.s4),
            const Wrap(
              alignment: WrapAlignment.center,
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s8,
              children: [
                SkeletonBlock.chip(width: 76),
                SkeletonBlock.chip(width: 64),
                SkeletonBlock.chip(width: 88),
              ],
            ),
          ],
        ),
        const SkeletonRowsCard(count: 4, trailing: false, square: true),
      ],
    );
  }
}

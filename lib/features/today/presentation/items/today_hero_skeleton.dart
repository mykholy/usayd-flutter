part of '../today_screen.dart';

/// The Night hero while Today loads: the ring, the greeting, the next
/// lesson and the slide track as glass blocks under one shimmer. The body's
/// skeleton announces “Loading…”, so this one stays silent.
class _TodayHeroSkeleton extends StatelessWidget {
  const _TodayHeroSkeleton();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Shimmer(
      tone: SkeletonTone.night,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s14,
        children: [
          const Row(
            spacing: UsaydSpace.s14,
            children: [
              SkeletonBlock.circle(size: 64),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s10,
                  children: [
                    FractionallySizedBox(
                      widthFactor: 0.72,
                      child: SkeletonBlock(height: 22, radius: 11),
                    ),
                    FractionallySizedBox(
                      widthFactor: 0.5,
                      child: SkeletonBlock(height: 12, radius: 6),
                    ),
                  ],
                ),
              ),
            ],
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              color: UsaydPalette.glassFill,
              borderRadius: BorderRadius.circular(UsaydRadius.lg),
              border: Border.all(color: UsaydPalette.glassBorderSoft),
            ),
            child: const Padding(
              padding: EdgeInsets.all(UsaydSpace.s16),
              child: Column(
                spacing: UsaydSpace.s16,
                children: [
                  SkeletonRow(square: true),
                  SkeletonBlock(height: 52, radius: UsaydRadius.full),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

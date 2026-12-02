part of '../skeleton_list.dart';

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard({required this.lines});

  final int lines;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s20),
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(context.mode.cardRadius),
        border: Border.all(color: c.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s12,
        children: [
          const SkeletonBlock(width: 120, height: 12),
          for (var i = 0; i < lines; i++)
            FractionallySizedBox(
              widthFactor: i == lines - 1 ? 0.6 : 1,
              child: const SkeletonBlock(height: 16),
            ),
        ],
      ),
    );
  }
}

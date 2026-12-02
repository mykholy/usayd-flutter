part of '../memory_map_screen.dart';

/// “Juz 27 · review due” + Review now.
class _ReviewDueCard extends StatelessWidget {
  const _ReviewDueCard({required this.juz, required this.onReview});

  final int juz;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) => UsaydCard(
    variant: UsaydCardVariant.featured,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Text(
          context.l10n.memoryHighlight(context.fmt.count(juz)),
          style: context.type.title,
        ),
        UsaydButton(
          label: context.l10n.memoryReviewNow,
          expand: true,
          onPressed: onReview,
        ),
      ],
    ),
  );
}

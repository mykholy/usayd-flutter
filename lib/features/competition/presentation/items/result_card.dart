part of '../competition_screen.dart';

/// “Provisional · Your score: n — private” + Request review (appeal).
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.result});

  final CompetitionResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s8,
        children: [
          if (result.provisional)
            StatusChip(label: l10n.compProvisional, tone: ChipTone.warn),
          Text(
            l10n.compScore(context.fmt.digits('${result.score}')),
            style: context.type.title,
          ),
          UsaydButton(
            label: l10n.compRequestReview,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () =>
                context.push(AppRoute.web(WebDestination.competitionAppeal)),
          ),
        ],
      ),
    );
  }
}

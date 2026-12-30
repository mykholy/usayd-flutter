part of '../competition_screen.dart';

/// “Matches your level · Juz 29 contest · Round 1 starts …” + Details.
class _CompetitionCardView extends StatelessWidget {
  const _CompetitionCardView({required this.card});

  final CompetitionCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s8,
        children: [
          if (card.matchesLevel)
            StatusChip(label: l10n.compMatches, tone: ChipTone.ok),
          Text(context.loc(card.title), style: context.type.title),
          Text(
            context.loc(card.schedule),
            style: context.type.caption.copyWith(color: context.tokens.tx2),
          ),
          UsaydButton(
            label: l10n.compDetails,
            expand: true,
            onPressed: () => context.push(
              sl<FeatureFlags>().competitionNativeV1
                  ? AppRoute.competitionDetail(card.competition.id)
                  : AppRoute.web(WebDestination.competitionDetail),
            ),
          ),
        ],
      ),
    );
  }
}

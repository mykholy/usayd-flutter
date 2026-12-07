part of '../competition_screen.dart';

class _CompetitionBody extends StatelessWidget {
  const _CompetitionBody({required this.view});

  final CompetitionView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final result = view.result;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        NightBanner(
          title: l10n.compBannerTitle,
          body: l10n.compBannerBody,
          illustration: UsaydAssets.spotCompetition,
          panel: context.tokens.okBg,
        ),
        const SampleDataTag(),
        for (final card in view.cards) _CompetitionCardView(card: card),
        if (result != null) _ResultCard(result: result),
      ],
    );
  }
}

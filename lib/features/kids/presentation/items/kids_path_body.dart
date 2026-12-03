part of '../kids_path_screen.dart';

/// The winding road of stations; “Continue this station” lives in the
/// current station's card and the road ends at the finish treasure.
class _KidsPathBody extends StatelessWidget {
  const _KidsPathBody({required this.view});

  final KidsPathView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        const SampleDataTag(),
        KidsPath(
          semanticLabel: l10n.kidsPathStations,
          currentAction: UsaydButton(
            label: l10n.kidsPathContinue,
            variant: UsaydButtonVariant.accent,
            expand: true,
            onPressed: () => context.go(AppRoute.kidsToday),
          ),
          finish: Column(
            spacing: UsaydSpace.s8,
            children: [
              const UsaydIllustration(UsaydAssets.kidsFinish, width: 132),
              Text(
                l10n.kidsPathFinish(context.loc(view.finishBadge)),
                textAlign: TextAlign.center,
                style: context.type.body,
              ),
            ],
          ),
          stations: [
            for (final s in view.stations)
              KidsStation(
                title: s.kind == KidsStationKind.surahReview
                    ? l10n.kidsPathSurahReview
                    : l10n.kidsPathAyat(
                        fmt.count(s.fromAyah),
                        fmt.count(s.toAyah),
                      ),
                subtitle: switch (s.status) {
                  KidsStationStatus.mastered => l10n.kidsPathMastered,
                  KidsStationStatus.current => l10n.kidsPathHere,
                  KidsStationStatus.upcoming => l10n.kidsPathComing,
                },
                state: switch (s.status) {
                  KidsStationStatus.mastered => KidsStationState.mastered,
                  KidsStationStatus.current => KidsStationState.current,
                  KidsStationStatus.upcoming => KidsStationState.upcoming,
                },
              ),
          ],
        ),
      ],
    );
  }
}

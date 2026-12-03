part of '../kids_stars_screen.dart';

/// “My stars and badges · 24 stars · 3 badges”.
class _KidsStarsHero extends StatelessWidget {
  const _KidsStarsHero({required this.viewModel});

  final KidsStarsViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<KidsStarsView?>,
        GenericCubitState<KidsStarsView?>
      >(
        bloc: viewModel.stars,
        builder: (context, state) {
          final v = state.data;
          final l10n = context.l10n;
          final fmt = context.fmt;
          return KidsHero(
            title: l10n.kidsStarsTitle,
            chipLabel: v == null
                ? null
                : [
                    l10n.kidsStars(v.stars, fmt.count(v.stars)),
                    l10n.kidsBadges(v.earnedCount, fmt.count(v.earnedCount)),
                  ].join(l10n.commonSeparator),
          );
        },
      );
}

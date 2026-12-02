part of '../kids_mission_screen.dart';

/// Painted star garland over the greeting, stars chip and night scene.
class _KidsMissionHero extends StatelessWidget {
  const _KidsMissionHero({required this.viewModel});

  final KidsMissionViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<KidsMissionView?>,
        GenericCubitState<KidsMissionView?>
      >(
        bloc: viewModel.mission,
        builder: (context, state) {
          final v = state.data;
          final l10n = context.l10n;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StarGarland(),
              KidsHero(
                title: l10n.kidsHi(firstName(v?.learnerName ?? '')),
                chipLabel: v == null
                    ? null
                    : l10n.kidsStars(v.stars, context.fmt.count(v.stars)),
                showScene: true,
              ),
            ],
          );
        },
      );
}

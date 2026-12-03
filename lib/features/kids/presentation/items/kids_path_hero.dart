part of '../kids_path_screen.dart';

/// “The Al-Mulk path · 3 of 7 stations” + progress.
class _KidsPathHero extends StatelessWidget {
  const _KidsPathHero({required this.viewModel});

  final KidsPathViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<KidsPathView?>,
        GenericCubitState<KidsPathView?>
      >(
        bloc: viewModel.path,
        builder: (context, state) {
          final v = state.data;
          final l10n = context.l10n;
          final fmt = context.fmt;
          if (v == null) return KidsHero(title: l10n.tabKidsPath);
          final total = v.stations.length;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const StarGarland(),
              KidsHero(
                title: l10n.kidsPathTitle(context.loc(v.surah)),
                chipLabel: l10n.kidsPathProgress(
                  fmt.count(v.done),
                  fmt.count(total),
                ),
                footer: ProgressBar(
                  value: total == 0 ? 0 : v.done / total,
                  label: l10n.commonProgress,
                  ok: true,
                  onNight: true,
                ),
              ),
            ],
          );
        },
      );
}

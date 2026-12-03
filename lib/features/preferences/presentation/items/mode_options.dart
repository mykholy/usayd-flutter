part of '../app_style_screen.dart';

/// The two style cards (Kids, Professional); “Suggested for your age” follows the sign-up
/// age band (D-35 ranges from remote config).
class _ModeOptions extends StatelessWidget {
  const _ModeOptions({required this.viewModel});

  final AppStyleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    const bands = AgeBandConfig();
    return BlocBuilder<GenericCubit<AgeBand?>, GenericCubitState<AgeBand?>>(
      bloc: viewModel.ageBand,
      builder: (context, band) =>
          BlocBuilder<
            GenericCubit<InterfaceMode?>,
            GenericCubitState<InterfaceMode?>
          >(
            bloc: viewModel.selected,
            builder: (context, selected) {
              final suggested = band.data == null
                  ? null
                  : AppStyleViewModel.suggestedFor(band.data);
              ModeOptionCard card(
                InterfaceMode m,
                String title,
                String age,
                String body,
                ModePreviewKind k,
              ) => ModeOptionCard(
                title: title,
                ageLabel: age,
                description: body,
                preview: k,
                selected: selected.data == m,
                suggestedLabel: suggested == m ? l10n.styleSuggested : null,
                onTap: () => viewModel.select(m),
              );
              return Semantics(
                label: l10n.styleTitle,
                container: true,
                child: Column(
                  spacing: UsaydSpace.s12,
                  children: [
                    card(
                      InterfaceMode.kids,
                      l10n.styleKidsTitle,
                      l10n.styleAgeRange(
                        fmt.count(bands.kidsFrom),
                        fmt.count(bands.kidsTo),
                      ),
                      l10n.styleKidsBody,
                      ModePreviewKind.kids,
                    ),
                    card(
                      InterfaceMode.pro,
                      l10n.styleProTitle,
                      l10n.styleAgeFrom(fmt.count(bands.proFrom)),
                      l10n.styleProBody,
                      ModePreviewKind.pro,
                    ),
                  ],
                ),
              );
            },
          ),
    );
  }
}

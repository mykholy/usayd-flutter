part of '../kids_me_screen.dart';

class _KidsMeBody extends StatelessWidget {
  const _KidsMeBody({required this.viewModel, required this.settings});

  final KidsMeViewModel viewModel;
  final KidsMeSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        UsaydCard(
          title: l10n.kidsLanternTitle,
          child: LanternPicker<LanternColor>(
            selected: settings.lantern,
            onChanged: (c) => viewModel.update(settings.copyWith(lantern: c)),
            options: [
              LanternOption(
                value: LanternColor.gold,
                label: l10n.kidsLanternGold,
                asset: UsaydAssets.kidsLanternGold,
              ),
              LanternOption(
                value: LanternColor.mint,
                label: l10n.kidsLanternMint,
                asset: UsaydAssets.kidsLanternMint,
              ),
              LanternOption(
                value: LanternColor.sky,
                label: l10n.kidsLanternSky,
                asset: UsaydAssets.kidsLanternSky,
              ),
              LanternOption(
                value: LanternColor.coral,
                label: l10n.kidsLanternCoral,
                asset: UsaydAssets.kidsLanternCoral,
              ),
            ],
          ),
        ),
        _KidsToggles(viewModel: viewModel, settings: settings),
        UsaydCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              ListRow(
                leadingIcon: UsaydIcons.lockKeyhole,
                title: l10n.kidsGuardianTitle,
                subtitle: l10n.kidsGuardianBody,
                showDivider: false,
              ),
              UsaydButton(
                label: l10n.kidsGuardianOpen,
                variant: UsaydButtonVariant.secondary,
                expand: true,
                onPressed: () async {
                  if (await GuardianPinDialog.show(context) &&
                      context.mounted) {
                    await context.push(AppRoute.appStyle);
                  }
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

part of '../account_screen.dart';

/// Auto (device) / Light / Dark — saved on this device (account sync needs
/// a schema field; Preference has none).
class _AppearanceCard extends StatelessWidget {
  const _AppearanceCard();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final prefs = context.read<AppPreferencesCubit>();
    return UsaydCard(
      title: l10n.accountAppearance,
      icon: UsaydIcons.sunMoon,
      child:
          BlocBuilder<
            GenericCubit<UserPreferences>,
            GenericCubitState<UserPreferences>
          >(
            bloc: prefs,
            builder: (context, state) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s8,
              children: [
                SegmentedControl<ThemeMode>(
                  options: [
                    SegmentOption(
                      value: ThemeMode.system,
                      label: l10n.accountThemeAuto,
                    ),
                    SegmentOption(
                      value: ThemeMode.light,
                      label: l10n.accountThemeLight,
                    ),
                    SegmentOption(
                      value: ThemeMode.dark,
                      label: l10n.accountThemeDark,
                    ),
                  ],
                  selected: state.data.themeMode,
                  onChanged: prefs.setThemeMode,
                ),
                Text(
                  l10n.accountThemeNote,
                  style: context.type.caption.copyWith(
                    color: context.tokens.tx2,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}

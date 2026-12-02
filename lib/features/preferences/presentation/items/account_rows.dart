part of '../account_screen.dart';

/// Region & language (live summary), notifications, device permissions,
/// privacy & consents.
class _AccountRows extends StatelessWidget {
  const _AccountRows();

  static String regionSummary(BuildContext context, UserPreferences p) {
    final l10n = AppLocalizations.of(context);
    final language = p.locale.isRtl
        ? l10n.languageArabic
        : l10n.languageEnglish;
    final country = switch (p.marketCountry) {
      'SA' => l10n.countrySaShort,
      'EG' => l10n.countryEg,
      final other => other,
    };
    return [
      language,
      country,
      context.cityFor(p.timezone),
    ].join(l10n.commonSeparator);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child:
          BlocBuilder<
            GenericCubit<UserPreferences>,
            GenericCubitState<UserPreferences>
          >(
            bloc: context.read<AppPreferencesCubit>(),
            builder: (context, state) => Column(
              children: [
                ListRow(
                  leadingIcon: UsaydIcons.languages,
                  title: l10n.accountRegion,
                  subtitle: regionSummary(context, state.data),
                  trailing: UsaydLink(
                    label: l10n.commonEdit,
                    onPressed: () => context.push(AppRoute.region),
                  ),
                ),
                ListRow(
                  leadingIcon: UsaydIcons.bell,
                  title: l10n.accountNotifications,
                  subtitle: l10n.accountNotificationsSub,
                ),
                ListRow(
                  leadingIcon: UsaydIcons.mic,
                  title: l10n.accountPermissions,
                ),
                ListRow(
                  leadingIcon: UsaydIcons.shieldCheck,
                  title: l10n.accountPrivacy,
                  showDivider: false,
                ),
              ],
            ),
          ),
    );
  }
}

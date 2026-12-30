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
    final c = context.tokens;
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
                  leading: DoodleBadge(
                    icon: UsaydIcons.languages,
                    blob: c.okBg,
                    size: 48,
                  ),
                  title: l10n.accountRegion,
                  subtitle: regionSummary(context, state.data),
                  trailing: UsaydLink(
                    label: l10n.commonEdit,
                    onPressed: () => context.push(AppRoute.region),
                  ),
                ),
                ListRow(
                  leading: DoodleBadge(
                    icon: UsaydIcons.bell,
                    blob: c.warnBg,
                    size: 48,
                  ),
                  title: l10n.accountNotifications,
                  subtitle: l10n.accountNotificationsSub,
                  showChevron: sl<FeatureFlags>().notificationsV1,
                  onTap: sl<FeatureFlags>().notificationsV1
                      ? () => context.push(AppRoute.notificationSettings)
                      : null,
                ),
                ListRow(
                  leading: DoodleBadge(
                    icon: UsaydIcons.mic,
                    blob: c.infoBg,
                    size: 48,
                  ),
                  title: l10n.accountPermissions,
                  showChevron: sl<FeatureFlags>().privacySettingsV1,
                  onTap: sl<FeatureFlags>().privacySettingsV1
                      ? () => context.push(AppRoute.permissions)
                      : null,
                ),
                ListRow(
                  leading: DoodleBadge(
                    icon: UsaydIcons.shieldCheck,
                    blob: c.clayBg,
                    size: 48,
                  ),
                  title: l10n.accountPrivacy,
                  showChevron: sl<FeatureFlags>().privacySettingsV1,
                  onTap: sl<FeatureFlags>().privacySettingsV1
                      ? () => context.push(AppRoute.privacy)
                      : null,
                  showDivider: false,
                ),
              ],
            ),
          ),
    );
  }
}

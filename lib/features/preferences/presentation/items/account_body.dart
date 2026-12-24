part of '../account_screen.dart';

class _AccountBody extends StatelessWidget {
  const _AccountBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final styles =
        sl<FeatureFlags>().kidsMode &&
        !context.read<SessionCubit>().state.data.isTeacher;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        if (styles)
          UsaydCard(
            variant: UsaydCardVariant.featured,
            child: Row(
              spacing: UsaydSpace.s12,
              children: [
                DoodleBadge(
                  icon: UsaydIcons.sparkles,
                  blob: context.tokens.lamp.withValues(alpha: 0.5),
                  size: 48,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.accountAppStyle, style: context.type.title),
                      Text(
                        l10n.accountAppStyleModes,
                        style: context.type.caption.copyWith(
                          color: context.tokens.tx2,
                        ),
                      ),
                    ],
                  ),
                ),
                UsaydLink(
                  label: l10n.commonChange,
                  onPressed: () => context.push(AppRoute.appStyle),
                ),
              ],
            ),
          ),
        const _AppearanceCard(),
        if (sl<FeatureFlags>().checkoutV1 &&
            !context.read<SessionCubit>().state.data.isTeacher &&
            !context.isChildAccount)
          const _SubscriptionRow(),
        if (sl<FeatureFlags>().guardianConsentV1 &&
            !context.read<SessionCubit>().state.data.isTeacher &&
            !context.isChildAccount)
          const _FamilyRow(),
        const _AccountRows(),
        const _LogoutButton(),
      ],
    );
  }
}

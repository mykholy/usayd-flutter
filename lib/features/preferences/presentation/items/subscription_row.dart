part of '../account_screen.dart';

/// Profile and settings → Subscription (USYD-779). Shown only while checkout
/// is on, and never to teachers.
class _SubscriptionRow extends StatelessWidget {
  const _SubscriptionRow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child: ListRow(
        key: const ValueKey('account-subscription'),
        leading: DoodleBadge(
          icon: UsaydIcons.wallet,
          blob: context.tokens.okBg,
          size: 48,
        ),
        title: l10n.accountSubscription,
        subtitle: l10n.accountSubscriptionSub,
        showChevron: true,
        showDivider: false,
        onTap: () => unawaited(context.push(AppRoute.billing)),
      ),
    );
  }
}

part of '../account_screen.dart';

/// Profile and settings → My children (USYD-783): what a guardian agreed to,
/// and withdrawing it. Only while guardian consent is on, and never to a
/// teacher or a child.
class _FamilyRow extends StatelessWidget {
  const _FamilyRow();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child: ListRow(
        key: const ValueKey('account-family'),
        leading: DoodleBadge(
          icon: UsaydIcons.user,
          blob: context.tokens.okBg,
          size: 48,
        ),
        title: l10n.familyTitle,
        showChevron: true,
        showDivider: false,
        onTap: () => unawaited(context.push(AppRoute.guardianChildren)),
      ),
    );
  }
}

part of '../billing_screen.dart';

/// Change or cancel the plan. The owner has not decided whether the app
/// does this itself (USYD-770 D5, D6), so the learner is sent to support
/// and no operation is called.
class _ChangePlan extends StatelessWidget {
  const _ChangePlan({required this.readOnly});

  final bool readOnly;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      key: const ValueKey('billing-change'),
      title: l10n.billingChangeTitle,
      icon: UsaydIcons.lifeBuoy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Text(l10n.billingChangeBody, style: context.type.body),
          UsaydButton(
            label: l10n.billingContactSupport,
            variant: UsaydButtonVariant.secondary,
            onPressed: readOnly
                ? null
                : () => unawaited(
                    context.push(AppRoute.web(WebDestination.support)),
                  ),
            disabledReason: readOnly ? l10n.stateOfflineTitle : null,
            expand: true,
          ),
        ],
      ),
    );
  }
}

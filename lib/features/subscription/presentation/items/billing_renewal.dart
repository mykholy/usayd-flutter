part of '../billing_screen.dart';

/// Renewal under the status card (USYD-780): auto-renew, who completes the
/// renewal, the end of the grace period and when unused credits expire. Every
/// value is the server's. The switch moves only after the server confirms.
class _RenewalCard extends StatelessWidget {
  const _RenewalCard({
    required this.renewal,
    required this.zone,
    required this.readOnly,
    required this.onChanged,
    required this.learner,
    required this.canBuy,
  });

  final RenewalState renewal;
  final String zone;
  final bool readOnly;
  final Future<void> Function() onChanged;
  final LearnerRef? learner;
  final bool canBuy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final c = context.tokens;
    final grace = renewal.graceEndsUtc;
    final expires = renewal.creditsExpireUtc;
    final muted = context.type.bodyS.copyWith(color: c.tx2);
    final shows =
        renewal.canToggle ||
        grace != null ||
        expires != null ||
        renewal.charge != null;
    if (!shows) return const SizedBox.shrink();
    return UsaydCard(
      key: const ValueKey('billing-renewal'),
      title: l10n.renewalAutoRenew,
      icon: UsaydIcons.calendarClock,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          Text(
            renewal.autoRenew ? l10n.commonOn : l10n.commonOff,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          if (renewal.autoRenew && renewal.charge == RenewalCharge.server)
            Text(l10n.renewalServerCharges, style: muted),
          if (renewal.charge == RenewalCharge.learner)
            Text(l10n.renewalLearnerCharges, style: muted),
          if (grace != null)
            Text(
              l10n.renewalGraceEnds(fmt.longDate(grace, zone)),
              style: context.type.body,
            ),
          if (expires != null)
            Text(
              l10n.renewalCreditsExpire(fmt.longDate(expires, zone)),
              style: context.type.body,
            ),
          if (renewal.canToggle && (renewal.autoRenew || canBuy))
            UsaydButton(
              key: const ValueKey('renewal-toggle'),
              label: renewal.autoRenew
                  ? l10n.renewalOffConfirm
                  : l10n.renewalOnConfirm,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: readOnly ? null : () => toggle(context),
              disabledReason: readOnly ? l10n.stateOfflineTitle : null,
            ),
        ],
      ),
    );
  }

  void toggle(BuildContext context) => unawaited(
    showAutoRenewSheet(
      context,
      subscriptionId: renewal.subscriptionId,
      enable: !renewal.autoRenew,
      onChanged: onChanged,
      learner: learner,
    ),
  );
}

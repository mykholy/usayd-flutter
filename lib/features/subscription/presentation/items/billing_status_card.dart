part of '../billing_screen.dart';

/// One card per state. The main action opens the screen that owns it; the
/// pay and confirm screens are a later step (USYD-777), so those actions say
/// so for now.
class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.summary,
    required this.zone,
    required this.readOnly,
    required this.onChanged,
    this.renewal,
  });

  final SubscriptionSummary summary;
  final String zone;
  final bool readOnly;
  final RenewalState? renewal;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final s = summary;
    final next = s.nextChargeUtc;
    final amount = s.nextCharge;
    final plan = s.planName;
    final term = s.term;
    final (title, label, action) = _copy(context);
    return UsaydCard(
      key: ValueKey('billing-status-${s.status.name}'),
      variant: UsaydCardVariant.featured,
      title: title,
      icon: UsaydIcons.sparkles,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          if (s.status == BillingStatus.none)
            Text(l10n.billingNoneBody, style: context.type.body),
          if (s.status == BillingStatus.pendingPayment)
            Text(l10n.billingPendingBody, style: context.type.body),
          if (plan != null && term != null)
            Text(
              l10n.billingPlanLine(context.loc(plan), term.label(context)),
              style: context.type.label,
            ),
          if (next != null && amount != null)
            Text(
              l10n.billingRenewsOn(
                fmt.longDate(next, zone),
                amount.text(context),
              ),
              style: context.type.body,
            ),
          if (s.status == BillingStatus.active ||
              s.status == BillingStatus.renewalDueSoon)
            Text(
              (renewal?.autoRenew ?? s.autoRenews)
                  ? l10n.billingAutoRenewOn
                  : l10n.billingAutoRenewOff,
              style: context.type.caption.copyWith(color: c.tx2),
            ),
          _note(context, s.priceChange, AlertTone.warn),
          _note(context, s.issue, AlertTone.err),
          _note(context, s.atRisk, AlertTone.warn),
          if (s.status == BillingStatus.cancelled && s.endsAtUtc != null)
            Text(
              l10n.billingEndsOn(fmt.longDate(s.endsAtUtc!, zone)),
              style: context.type.body,
            ),
          if (s.status == BillingStatus.expired && s.endsAtUtc != null)
            Text(
              l10n.billingEndedOn(fmt.longDate(s.endsAtUtc!, zone)),
              style: context.type.body,
            ),
          _note(context, s.unusedCreditsNote, AlertTone.info),
          if (label != null)
            UsaydButton(
              key: const ValueKey('billing-status-action'),
              label: label,
              onPressed: readOnly ? null : action,
              disabledReason: readOnly ? l10n.stateOfflineTitle : null,
              expand: true,
            ),
        ],
      ),
    );
  }

  Widget _note(BuildContext context, LocalizedText? text, AlertTone tone) =>
      text == null
      ? const SizedBox.shrink()
      : InlineAlert(title: context.loc(text), tone: tone);

  /// The title, the action label (null: no action) and what
  /// the action does.
  (String, String?, VoidCallback?) _copy(BuildContext context) {
    final l10n = context.l10n;
    void later() => context.toast.info(l10n.billingNextStep);
    void plans() => unawaited(context.push(AppRoute.plans));
    // The server's offer fills the plan, the teacher and, when those times are
    // still free, the weekly pattern; without an offer the learner picks again.
    void resubscribe() {
      final offer = renewal?.resubscribe;
      if (offer == null) return plans();
      prefillResubscribe(sl<SubscribeDraft>(), offer);
      unawaited(context.push(AppRoute.subscribeSchedule));
    }

    return switch (summary.status) {
      BillingStatus.none => (
        l10n.billingNoneTitle,
        l10n.billingSeePlans,
        plans,
      ),
      // The server confirms the payment on its own; this opens what it made.
      BillingStatus.pendingPayment => (
        l10n.billingPendingTitle,
        l10n.billingPendingAction,
        () => unawaited(context.push(AppRoute.subscribeWelcome)),
      ),
      BillingStatus.active => (
        l10n.billingPlanTitle,
        l10n.billingManageRenewal,
        renewal?.canToggle == true
            ? () => unawaited(
                showAutoRenewSheet(
                  context,
                  subscriptionId: renewal!.subscriptionId,
                  enable: !renewal!.autoRenew,
                  onChanged: onChanged,
                ),
              )
            : later,
      ),
      BillingStatus.renewalDueSoon => (
        l10n.billingDueSoonTitle,
        l10n.billingReviewRenewal,
        renewal?.priceChange != null
            ? () => unawaited(
                showPriceChangeSheet(
                  context,
                  notice: renewal!.priceChange!,
                  zone: zone,
                  onChanged: onChanged,
                ),
              )
            // The learner completes this renewal: the server's quote (G6).
            : renewal?.charge == RenewalCharge.learner
            ? () => unawaited(showRenewNowSheet(context, zone: zone))
            : later,
      ),
      BillingStatus.pastDue => (
        l10n.billingPastDueTitle,
        l10n.billingPayNow,
        () => unawaited(showRenewNowSheet(context, zone: zone)),
      ),
      BillingStatus.cancelled => (
        l10n.billingCancelledTitle,
        summary.canResubscribe ? l10n.billingResubscribe : null,
        resubscribe,
      ),
      BillingStatus.expired => (
        l10n.billingExpiredTitle,
        summary.canResubscribe ? l10n.billingResubscribe : null,
        resubscribe,
      ),
    };
  }
}

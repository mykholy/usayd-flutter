part of '../billing_screen.dart';

/// The payments list and one payment's detail. The method is the label the
/// server wrote: the app has no card number to show.
class _Payments extends StatelessWidget {
  const _Payments({
    required this.payments,
    required this.refunds,
    required this.zone,
    required this.readOnly,
    required this.onChanged,
    required this.learner,
  });

  final List<PaymentRecord> payments;

  /// Where each refund request is, by payment id (USYD-782).
  final Map<String, RefundRequest> refunds;
  final String zone;
  final bool readOnly;
  final Future<void> Function() onChanged;
  final LearnerRef? learner;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      key: const ValueKey('billing-payments'),
      title: l10n.billingPaymentsTitle,
      icon: UsaydIcons.creditCard,
      child: payments.isEmpty
          ? Text(l10n.billingPaymentsEmpty, style: context.type.body)
          : Column(
              children: [
                for (final (i, p) in payments.indexed)
                  ListRow(
                    key: ValueKey('billing-payment-${p.id}'),
                    title: p.amount.text(context),
                    subtitle: [
                      context.fmt.longDate(p.atUtc, zone),
                      if (refunds[p.id] case final r?)
                        l10n.refundChip(refundStatusLabel(context, r.status)),
                    ].join(' · '),
                    showChevron: true,
                    showDivider: i != payments.length - 1,
                    trailing: StatusChip(
                      label: _statusLabel(context, p.status),
                      tone: _statusTone(p.status),
                    ),
                    onTap: () => unawaited(
                      showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        useSafeArea: true,
                        backgroundColor: Colors.transparent,
                        builder: (sheet) => _PaymentSheet(
                          payment: p,
                          refund: refunds[p.id],
                          zone: zone,
                          readOnly: readOnly,
                          onRefund: () {
                            Navigator.of(sheet).pop();
                            unawaited(
                              showRefundSheet(
                                context,
                                paymentId: p.id,
                                zone: zone,
                                onChanged: onChanged,
                                learner: learner,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

String _statusLabel(BuildContext context, PaymentStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    PaymentStatus.succeeded => l10n.billingPaymentPaid,
    PaymentStatus.pending => l10n.billingPaymentPending,
    PaymentStatus.failed => l10n.billingPaymentFailed,
    PaymentStatus.refunded => l10n.billingPaymentRefunded,
  };
}

ChipTone _statusTone(PaymentStatus s) => switch (s) {
  PaymentStatus.succeeded => ChipTone.ok,
  PaymentStatus.pending => ChipTone.info,
  PaymentStatus.failed => ChipTone.err,
  PaymentStatus.refunded => ChipTone.neutral,
};

class _PaymentSheet extends StatelessWidget {
  const _PaymentSheet({
    required this.payment,
    required this.refund,
    required this.zone,
    required this.readOnly,
    required this.onRefund,
  });

  final PaymentRecord payment;
  final RefundRequest? refund;
  final String zone;
  final bool readOnly;
  final VoidCallback onRefund;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final method = payment.methodLabel;
    final ref = payment.providerReference;
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            key: const ValueKey('billing-payment-detail'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s8,
            children: [
              Text(l10n.billingPaymentDetail, style: context.type.title),
              StatusChip(
                label: _statusLabel(context, payment.status),
                tone: _statusTone(payment.status),
              ),
              _Row(
                l10n.billingPaymentDate,
                context.fmt.longDate(payment.atUtc, zone),
              ),
              if (method != null)
                _Row(l10n.billingPaymentMethod, context.loc(method)),
              if (ref != null)
                _Row(l10n.billingPaymentReference, UsaydFormat.ltr(ref)),
              for (final line in payment.lines)
                _Row(context.loc(line.label), line.amount.text(context)),
              _Row(
                l10n.reviewTotal,
                payment.amount.text(context),
                strong: true,
              ),
              if (refund case final r?)
                RefundTracking(request: r, zone: zone)
              else if (payment.refundEligible)
                UsaydButton(
                  key: const ValueKey('billing-refund'),
                  label: l10n.billingRefundRequest,
                  variant: UsaydButtonVariant.secondary,
                  onPressed: readOnly ? null : onRefund,
                  disabledReason: readOnly ? l10n.stateOfflineTitle : null,
                  expand: true,
                )
              else if (payment.status == PaymentStatus.succeeded)
                // The server says why not, and where to ask (USYD-782).
                UsaydButton(
                  key: const ValueKey('billing-refund-why'),
                  label: l10n.refundWhyNot,
                  variant: UsaydButtonVariant.ghost,
                  onPressed: readOnly ? null : onRefund,
                  disabledReason: readOnly ? l10n.stateOfflineTitle : null,
                  expand: true,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final style = strong ? context.type.label : context.type.body;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s12,
      children: [
        Expanded(
          child: Text(
            label,
            style: style.copyWith(color: strong ? null : context.tokens.tx2),
          ),
        ),
        Flexible(
          child: Text(value, style: style, textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

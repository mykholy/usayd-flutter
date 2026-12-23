import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/refund_entities.dart';
import 'plan_money.dart';

String refundStatusLabel(BuildContext context, RefundStatus s) {
  final l10n = context.l10n;
  return switch (s) {
    RefundStatus.requested => l10n.refundStatusRequested,
    RefundStatus.underReview => l10n.refundStatusUnderReview,
    RefundStatus.approved => l10n.refundStatusApproved,
    RefundStatus.rejected => l10n.refundStatusRejected,
    RefundStatus.paidOut => l10n.refundStatusPaidOut,
  };
}

ChipTone refundStatusTone(RefundStatus s) => switch (s) {
  RefundStatus.requested || RefundStatus.underReview => ChipTone.info,
  RefundStatus.approved || RefundStatus.paidOut => ChipTone.ok,
  RefundStatus.rejected => ChipTone.err,
};

/// Where one refund request is. Every word, date and amount is the server's.
class RefundTracking extends StatelessWidget {
  const RefundTracking({super.key, required this.request, required this.zone});

  final RefundRequest request;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final r = request;
    final why = r.rejectionReason;
    final paid = r.paidOutUtc;
    final method = r.methodLabel;
    final amount = r.amount;
    return Column(
      key: const ValueKey('refund-tracking'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.refundTrackingTitle,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: StatusChip(
            key: const ValueKey('refund-status'),
            label: refundStatusLabel(context, r.status),
            tone: refundStatusTone(r.status),
          ),
        ),
        Text(
          l10n.refundRequestedOn(fmt.longDate(r.requestedUtc, zone)),
          style: context.type.body,
        ),
        if (amount != null)
          Text(
            l10n.refundPreviewAmount(amount.text(context)),
            style: context.type.body,
          ),
        if (r.status == RefundStatus.rejected && why != null)
          InlineAlert(
            title: l10n.refundRejectedWhy(context.loc(why)),
            tone: AlertTone.err,
          ),
        if (r.status == RefundStatus.paidOut && paid != null)
          Text(
            l10n.refundPaidOn(fmt.longDate(paid, zone)),
            style: context.type.body,
          ),
        if (r.status == RefundStatus.paidOut && method != null)
          Text(
            l10n.refundPaidTo(context.loc(method)),
            style: context.type.body,
          ),
      ],
    );
  }
}

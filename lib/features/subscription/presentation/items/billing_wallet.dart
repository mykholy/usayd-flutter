part of '../billing_screen.dart';

/// The credit balances and the history with each reason (FR-PAY-008). Whole
/// lessons from the server: “expiring soon” and its date are not worked out
/// here.
class _Wallet extends StatelessWidget {
  const _Wallet({required this.wallet, required this.zone});

  final CreditWallet wallet;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final b = wallet.balance;
    final fmt = context.fmt;
    final soon = b.expiringOnUtc;
    return UsaydCard(
      key: const ValueKey('billing-wallet'),
      title: l10n.billingWalletTitle,
      icon: UsaydIcons.wallet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Wrap(
            spacing: UsaydSpace.s12,
            runSpacing: UsaydSpace.s12,
            children: [
              _Tile(l10n.billingCreditAvailable, b.available, strong: true),
              _Tile(l10n.billingCreditReserved, b.reserved),
              _Tile(l10n.billingCreditConsumed, b.consumed),
              _Tile(l10n.billingCreditReturned, b.returned),
              _Tile(l10n.billingCreditExpired, b.expired),
              if (b.expiringSoon > 0)
                _Tile(
                  l10n.billingCreditExpiringSoon,
                  b.expiringSoon,
                  note: soon == null
                      ? null
                      : l10n.billingExpiringOn(fmt.longDate(soon, zone)),
                ),
            ],
          ),
          Text(l10n.billingHistoryTitle, style: context.type.label),
          if (wallet.history.isEmpty)
            Text(l10n.billingHistoryEmpty, style: context.type.body)
          else
            for (final (i, e) in wallet.history.indexed)
              _HistoryRow(
                entry: e,
                zone: zone,
                showDivider: i != wallet.history.length - 1,
              ),
        ],
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile(this.label, this.count, {this.strong = false, this.note});

  final String label;
  final int count;
  final bool strong;
  final String? note;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      container: true,
      label: '$label: ${context.fmt.count(count)}',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minWidth: 96),
        padding: const EdgeInsets.all(UsaydSpace.s12),
        decoration: BoxDecoration(
          color: strong ? c.okBg : c.bgSunken,
          borderRadius: BorderRadius.circular(UsaydRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.fmt.count(count), style: context.type.title),
            Text(label, style: context.type.caption.copyWith(color: c.tx2)),
            if (note != null)
              Text(note!, style: context.type.caption.copyWith(color: c.tx2)),
          ],
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.entry,
    required this.zone,
    required this.showDivider,
  });

  final CreditEntry entry;
  final String zone;
  final bool showDivider;

  String _reason(BuildContext context) {
    final l10n = context.l10n;
    return switch (entry.reason) {
      CreditReason.booked => l10n.billingReasonBooked,
      CreditReason.done => l10n.billingReasonDone,
      CreditReason.cancelledInTime => l10n.billingReasonCancelledInTime,
      CreditReason.lateCancel => l10n.billingReasonLateCancel,
      CreditReason.teacherAbsence => l10n.billingReasonTeacherAbsence,
      CreditReason.expired => l10n.billingReasonExpired,
      CreditReason.refund => l10n.billingReasonRefund,
      CreditReason.renewal => l10n.billingReasonRenewal,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final up = entry.change > 0;
    final n = fmt.count(entry.change.abs());
    return ListRow(
      key: ValueKey('billing-credit-${entry.id}'),
      title: _reason(context),
      subtitle: fmt.shortDate(entry.atUtc, zone),
      showDivider: showDivider,
      trailing: Semantics(
        label: up ? l10n.billingCreditUp(n) : l10n.billingCreditDown(n),
        excludeSemantics: true,
        child: StatusChip(
          label: '${up ? '+' : '−'}$n',
          tone: up ? ChipTone.ok : ChipTone.neutral,
        ),
      ),
    );
  }
}

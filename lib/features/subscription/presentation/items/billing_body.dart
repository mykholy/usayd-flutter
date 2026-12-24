part of '../billing_screen.dart';

class _Body extends StatelessWidget {
  const _Body({
    required this.viewModel,
    required this.renewal,
    required this.refunds,
    required this.onChanged,
    required this.snapshot,
    required this.readOnly,
    required this.learner,
    required this.canBuy,
  });

  final BillingViewModel viewModel;
  final RenewalViewModel renewal;
  final RefundsViewModel refunds;
  final Future<void> Function() onChanged;
  final BillingSnapshot snapshot;

  /// Offline: the view is the last good one and nothing can be started.
  final bool readOnly;
  final LearnerRef? learner;

  /// False for a child without an approved lessons consent.
  final bool canBuy;

  @override
  Widget build(BuildContext context) {
    final zone = context.read<AppPreferencesCubit>().state.data.timezone;
    final status = snapshot.summary.status;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        if (readOnly)
          InlineAlert(
            key: const ValueKey('billing-as-of'),
            title: context.l10n.billingAsOf(
              '${context.fmt.shortDate(snapshot.fetchedAtUtc, zone)} · '
              '${context.fmt.time(snapshot.fetchedAtUtc, zone)}',
            ),
            tone: AlertTone.offline,
          ),
        BlocBuilder<
          GenericCubit<RenewalState?>,
          GenericCubitState<RenewalState?>
        >(
          bloc: renewal.renewal,
          builder: (context, r) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s16,
            children: [
              _StatusCard(
                summary: snapshot.summary,
                zone: zone,
                readOnly: readOnly,
                renewal: r.data,
                onChanged: onChanged,
                learner: learner,
                canBuy: canBuy,
              ),
              if (r.data case final state?)
                _RenewalCard(
                  renewal: state,
                  zone: zone,
                  readOnly: readOnly,
                  onChanged: onChanged,
                  learner: learner,
                  canBuy: canBuy,
                ),
            ],
          ),
        ),
        _Wallet(wallet: snapshot.wallet, zone: zone),
        BlocBuilder<
          GenericCubit<Map<String, RefundRequest>>,
          GenericCubitState<Map<String, RefundRequest>>
        >(
          bloc: refunds.byPayment,
          builder: (context, r) => _Payments(
            payments: snapshot.payments,
            refunds: r.data,
            zone: zone,
            readOnly: readOnly,
            onChanged: onChanged,
            learner: learner,
          ),
        ),
        _Invoices(
          viewModel: viewModel,
          invoices: snapshot.invoices,
          zone: zone,
          readOnly: readOnly,
        ),
        if (_canChange(status)) _ChangePlan(readOnly: readOnly),
      ],
    );
  }

  /// Change or cancel goes to support while the owner has not decided D5 and
  /// D6 (USYD-770): no change or cancel operation is wired.
  static bool _canChange(BillingStatus s) => switch (s) {
    BillingStatus.active ||
    BillingStatus.renewalDueSoon ||
    BillingStatus.pastDue => true,
    _ => false,
  };
}

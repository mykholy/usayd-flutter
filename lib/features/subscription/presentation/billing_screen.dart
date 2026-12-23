import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/connection/connection_cubit.dart';
import '../../../core/contracts/api_contract.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/usayd_format.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/billing_entities.dart';
import '../domain/entities/refund_entities.dart';
import '../domain/entities/renewal_entities.dart';
import 'auto_renew_sheet.dart';
import 'plan_money.dart';
import 'price_change_view.dart';
import 'refund_sheet.dart';
import 'refund_tracking.dart';
import 'renew_now_sheet.dart';
import 'view_models/billing_view_model.dart';
import 'view_models/plan_sheet_view_model.dart';
import 'view_models/refunds_view_model.dart';
import 'view_models/renewal_view_model.dart';
import 'view_models/resubscribe_prefill.dart';

part 'items/billing_change.dart';
part 'items/billing_invoices.dart';
part 'items/billing_payments.dart';
part 'items/billing_renewal.dart';
part 'items/billing_status_card.dart';
part 'items/billing_wallet.dart';

/// UX-LEARNER-029 · “My subscription”: the status, the lesson credits, the
/// payments and the invoices. Read-only. Every number, date and state is the
/// server's; offline shows the last good view and turns every action off.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  final viewModel = sl<BillingViewModel>();
  final renewal = sl<RenewalViewModel>();
  final refunds = sl<RefundsViewModel>();

  Future<void> _load() =>
      Future.wait([viewModel.load(), renewal.load(), refunds.load()]);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    renewal.dispose();
    refunds.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocked = !sl<FeatureFlags>().checkoutV1 || context.mode.isKids;
    final deviceOffline = context.watch<ConnectionCubit>().state.data.isOffline;
    return UsaydMobileScaffold(
      screenId: 'UX-LEARNER-029',
      onRefresh: blocked ? null : _load,
      header: NightHeader(
        title: l10n.billingTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.settings),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
      ),
      body: blocked
          ? InlineAlert(
              title: context.mode.isKids
                  ? l10n.planGuardianTitle
                  : l10n.planSoonTitle,
              body: context.mode.isKids
                  ? l10n.planGuardianBody
                  : l10n.planSoonBody,
              tone: AlertTone.lock,
            )
          : BlocBuilder<
              GenericCubit<BillingSnapshot?>,
              GenericCubitState<BillingSnapshot?>
            >(
              bloc: viewModel.snapshot,
              builder: (context, state) {
                final failedOffline =
                    state is GenericErrorState<BillingSnapshot?> &&
                    state.responseError?.kind == FailureKind.offline;
                return CubitStateView<BillingSnapshot>(
                  cubit: viewModel.snapshot,
                  skeleton: SkeletonLayout.cards,
                  onRetry: _load,
                  data: (s) => _Body(
                    viewModel: viewModel,
                    renewal: renewal,
                    refunds: refunds,
                    onChanged: _load,
                    snapshot: s,
                    readOnly: deviceOffline || failedOffline,
                  ),
                );
              },
            ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.viewModel,
    required this.renewal,
    required this.refunds,
    required this.onChanged,
    required this.snapshot,
    required this.readOnly,
  });

  final BillingViewModel viewModel;
  final RenewalViewModel renewal;
  final RefundsViewModel refunds;
  final Future<void> Function() onChanged;
  final BillingSnapshot snapshot;

  /// Offline: the view is the last good one and nothing can be started.
  final bool readOnly;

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
              ),
              if (r.data case final state?)
                _RenewalCard(
                  renewal: state,
                  zone: zone,
                  readOnly: readOnly,
                  onChanged: onChanged,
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

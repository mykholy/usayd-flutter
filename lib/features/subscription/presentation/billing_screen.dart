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
import '../../auth/presentation/cubits/session_cubit.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/entities/billing_entities.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/refund_entities.dart';
import '../domain/entities/renewal_entities.dart';
import 'auto_renew_sheet.dart';
import 'billing_learner_switcher.dart';
import 'plan_money.dart';
import 'price_change_view.dart';
import 'refund_sheet.dart';
import 'refund_tracking.dart';
import 'renew_now_sheet.dart';
import 'view_models/billing_learner_view_model.dart';
import 'view_models/billing_view_model.dart';
import 'view_models/plan_sheet_view_model.dart';
import 'view_models/refunds_view_model.dart';
import 'view_models/renewal_view_model.dart';
import 'view_models/resubscribe_prefill.dart';

part 'items/billing_body.dart';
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
  final learners = sl<BillingLearnerViewModel>();

  /// The child being viewed, or null for one's own subscription.
  LearnerRef? learner;
  late var viewModel = sl<BillingViewModel>();
  late var renewal = sl<RenewalViewModel>();
  late var refunds = sl<RefundsViewModel>();

  Future<void> _load() async {
    // A sheet closed late may ask after the screen is gone.
    if (!mounted) return;
    await Future.wait([
      learners.load(),
      viewModel.load(),
      renewal.load(),
      refunds.load(),
    ]);
    if (!mounted || learners.failed.state.data) return;
    final id = learner?.id;
    if (id != null && !learners.children.state.data.any((c) => c.id == id)) {
      _select(null);
    }
  }

  /// Each learner gets their own view models, so a late answer for the one
  /// left behind lands nowhere.
  void _select(LearnerRef? next) {
    if (next?.id == learner?.id) return;
    _disposeViews();
    setState(() {
      learner = next;
      viewModel = sl<BillingViewModel>(param1: next?.id);
      renewal = sl<RenewalViewModel>(param1: next?.id);
      refunds = sl<RefundsViewModel>(param1: next?.id);
    });
    unawaited(Future.wait([viewModel.load(), renewal.load(), refunds.load()]));
  }

  void _disposeViews() {
    viewModel.dispose();
    renewal.dispose();
    refunds.dispose();
  }

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    learners.dispose();
    _disposeViews();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocked = !sl<FeatureFlags>().checkoutV1;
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
              title: l10n.planSoonTitle,
              body: l10n.planSoonBody,
              tone: AlertTone.lock,
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!context.read<SessionCubit>().state.data.isTeacher)
                  BillingLearnerSwitcher(
                    viewModel: learners,
                    chosen: learner,
                    enabled: !deviceOffline,
                    onChanged: _select,
                  ),
                KeyedSubtree(
                  key: ValueKey('billing-of-${learner?.id}'),
                  child: _view(context, deviceOffline),
                ),
              ],
            ),
    );
  }

  Widget _view(BuildContext context, bool deviceOffline) =>
      BlocBuilder<
        GenericCubit<List<GuardianChild>>,
        GenericCubitState<List<GuardianChild>>
      >(
        bloc: learners.children,
        builder: (context, children) =>
            BlocBuilder<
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
                    learner: learner,
                    // Proposed rule (O-04): nothing is bought for a child
                    // without an approved lessons consent.
                    canBuy:
                        learner == null ||
                        children.data.any(
                          (c) => c.id == learner!.id && c.canEnrol,
                        ),
                  ),
                );
              },
            ),
      );
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/consultation_entities.dart';
import 'consultation_format.dart';
import 'view_models/consultation_pay_view_model.dart';

part 'items/pay_summary.dart';

/// UX-MOBILE-019 · /consultation/pay: review the held slot and pay. The hold
/// arrives as the route's `extra`; without it (cold link) the screen says so.
/// Sample payment only: the real method waits on owner decision D1.
class ConsultationPayScreen extends StatefulWidget {
  const ConsultationPayScreen({super.key, required this.hold});

  final ConsultationHold? hold;

  @override
  State<ConsultationPayScreen> createState() => _ConsultationPayScreenState();
}

class _ConsultationPayScreenState extends State<ConsultationPayScreen> {
  final viewModel = ConsultationPayViewModel(repository: sl());

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _pay(ConsultationHold hold) async {
    await viewModel.pay(hold.id);
    final booked = viewModel.booked.state.data;
    if (booked != null && mounted) {
      context.go(AppRoute.consultationDone, extra: booked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hold = widget.hold;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-019-PAY',
      header: NightHeader(
        title: l10n.consultationSummaryTitle,
        onBack: () => context.canPop()
            ? context.pop()
            : context.go(AppRoute.consultation),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
      ),
      body: hold == null
          ? StatePanel(
              kind: StatePanelKind.error,
              title: l10n.stateErrorTitle,
              body: l10n.stateErrorBody('HOLD_NOT_FOUND'),
            )
          : _PaySummary(hold: hold, viewModel: viewModel),
      stickyCta: hold == null
          ? null
          : BlocBuilder<
              GenericCubit<PayOutcome>,
              GenericCubitState<PayOutcome>
            >(
              bloc: viewModel.outcome,
              builder: (context, out) => UsaydButton(
                label: l10n.consultationPay(
                  consultationMoney(context, hold.price),
                ),
                trailingIcon: UsaydIcons.arrowRight,
                size: UsaydButtonSize.lg,
                expand: true,
                loading: out.data == PayOutcome.paying,
                onPressed: out.data == PayOutcome.expired
                    ? null
                    : () => unawaited(_pay(hold)),
              ),
            ),
    );
  }
}

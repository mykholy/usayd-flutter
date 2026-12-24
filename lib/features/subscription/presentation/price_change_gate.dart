import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/interface_mode.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../auth/presentation/child_account.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/renewal_entities.dart';
import 'price_change_view.dart';
import 'view_models/price_gate_view_model.dart';

/// Who the notice is for: a signed-in learner who is not a teacher and not a
/// child (Kids mode, or a minor in limited mode).
bool priceNoticeApplies(SessionValue session, {required bool kids}) =>
    session.status == SessionStatus.signedIn &&
    !session.isTeacher &&
    !isChildAccount(session, kids ? InterfaceMode.kids : InterfaceMode.pro);

/// Wraps the learner tabs. When the app opens it asks the server whether a
/// renewal price change is waiting for an answer, and if so shows the notice
/// over everything: no barrier tap, back button or swipe closes it. An
/// unanswered notice returns on every launch (USYD-780, UX-GLOB-007). Never
/// for Kids, teachers or a child in limited mode, and only with `checkout_v1`.
class PriceChangeGate extends StatefulWidget {
  const PriceChangeGate({super.key, required this.child});

  final Widget child;

  @override
  State<PriceChangeGate> createState() => _PriceChangeGateState();
}

class _PriceChangeGateState extends State<PriceChangeGate> {
  final viewModel = sl<PriceGateViewModel>();
  var _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final session = context.read<SessionCubit>().state.data;
    unawaited(
      viewModel.check(
        eligible: priceNoticeApplies(session, kids: context.mode.isKids),
      ),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _show(PriceChange notice) {
    final zone = context.read<AppPreferencesCubit>().state.data.timezone;
    final router = GoRouter.of(context);
    unawaited(
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierLabel: '',
        pageBuilder: (dialog, _, _) => PopScope(
          canPop: false,
          child: UsaydMobileScaffold(
            screenId: 'UX-GLOB-007',
            header: NightHeader(title: context.l10n.billingTitle),
            body: PriceChangeView(
              notice: notice,
              zone: zone,
              blocking: true,
              learner: null,
              canAccept: true,
              onFinished: ({required answered}) {
                Navigator.of(dialog).pop();
                viewModel.answered();
              },
              onChangePlan: () {
                Navigator.of(dialog).pop();
                viewModel.answered();
                unawaited(router.push(AppRoute.web(WebDestination.support)));
              },
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<GenericCubit<PriceChange?>, GenericCubitState<PriceChange?>>(
        bloc: viewModel.pending,
        listenWhen: (a, b) => a.data == null && b.data != null,
        listener: (context, state) => _show(state.data!),
        child: widget.child,
      );
}

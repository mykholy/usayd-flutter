import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/usayd_format.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/consultation_entities.dart';
import 'consultation_format.dart';
import 'view_models/consultation_booking_view_model.dart';

part 'items/booking_day_strip.dart';
part 'items/booking_hours.dart';
part 'items/booking_lengths.dart';

/// UX-MOBILE-019 · /consultation/:teacherId: pick the length, the day and
/// the hour, add an optional question, then hold the slot and go to pay.
class ConsultationBookingScreen extends StatefulWidget {
  const ConsultationBookingScreen({super.key, required this.teacherId});

  final String teacherId;

  @override
  State<ConsultationBookingScreen> createState() =>
      _ConsultationBookingScreenState();
}

class _ConsultationBookingScreenState extends State<ConsultationBookingScreen> {
  late final viewModel = ConsultationBookingViewModel(
    repository: sl(),
    clock: sl(),
    teacherId: widget.teacherId,
  );
  final _question = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    _question.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    await viewModel.holdSelected(_question.text);
    final hold = viewModel.hold.state.data;
    if (hold != null && mounted) {
      viewModel.hold.onUpdateData(null);
      unawaited(context.push(AppRoute.consultationPay, extra: hold));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<
      GenericCubit<BookingOutcome>,
      GenericCubitState<BookingOutcome>
    >(
      bloc: viewModel.outcome,
      listener: (_, _) {},
      child: UsaydMobileScaffold(
        screenId: 'UX-MOBILE-019-BOOK',
        onRefresh: viewModel.load,
        header: NightHeader(
          title: l10n.consultationBook,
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
        body: CubitStateView<BookingSetup>(
          cubit: viewModel.setup,
          onRetry: viewModel.load,
          data: (setup) => _BookingBody(
            setup: setup,
            viewModel: viewModel,
            question: _question,
          ),
        ),
        stickyCta: _ContinueButton(viewModel: viewModel, onTap: _continue),
      ),
    );
  }
}

/// “Continue to payment”, enabled once an hour is chosen.
class _ContinueButton extends StatelessWidget {
  const _ContinueButton({required this.viewModel, required this.onTap});

  final ConsultationBookingViewModel viewModel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<BookingSelection>,
        GenericCubitState<BookingSelection>
      >(
        bloc: viewModel.selection,
        builder: (context, sel) =>
            BlocBuilder<
              GenericCubit<BookingOutcome>,
              GenericCubitState<BookingOutcome>
            >(
              bloc: viewModel.outcome,
              builder: (context, out) => UsaydButton(
                label: context.l10n.consultationContinue,
                trailingIcon: UsaydIcons.arrowRight,
                size: UsaydButtonSize.lg,
                expand: true,
                loading: out.data == BookingOutcome.holding,
                onPressed: sel.data.slot == null ? null : onTap,
              ),
            ),
      );
}

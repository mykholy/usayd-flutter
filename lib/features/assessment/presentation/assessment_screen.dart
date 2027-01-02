import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/clock.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/choice_pill.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../../subscription/domain/repositories/lesson_calendar.dart';
import '../../subscription/presentation/view_models/plan_sheet_view_model.dart';
import '../domain/assessment_entities.dart';
import 'view_models/assessment_view_model.dart';

part 'items/assessment_about.dart';
part 'items/assessment_after.dart';
part 'items/assessment_time.dart';

/// UX-LEARNER-004 · the free first assessment (USYD-774, `booking_v1`). No
/// payment anywhere in it.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key, this.teacherId});

  final String? teacherId;

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  late final viewModel = AssessmentViewModel(
    repository: sl(),
    clock: sl(),
    teacherId: widget.teacherId,
  );

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoute.home);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = context.isChildAccount;
    return BlocBuilder<
      GenericCubit<AssessmentState>,
      GenericCubitState<AssessmentState>
    >(
      bloc: viewModel.state,
      builder: (context, state) {
        final now = state.data;
        final inSteps =
            now.step == AssessmentStep.time ||
            now.step == AssessmentStep.contact ||
            now.step == AssessmentStep.confirm;
        return PopScope(
          canPop: !inSteps,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) viewModel.back();
          },
          child: UsaydMobileScaffold(
            screenId: 'UX-LEARNER-004',
            onRefresh: child ? null : viewModel.load,
            header: NightHeader(
              title: l10n.assessTitle,
              onBack: () {
                if (now.step == AssessmentStep.booked || !viewModel.back()) {
                  _leave();
                }
              },
            ),
            body: child
                ? InlineAlert(title: l10n.assessGuardian, tone: AlertTone.lock)
                : CubitStateView<AssessmentStatus>(
                    cubit: viewModel.status,
                    onRetry: viewModel.load,
                    data: (status) => _body(status, now),
                  ),
          ),
        );
      },
    );
  }

  Widget _body(AssessmentStatus status, AssessmentState now) {
    if (now.booking case final booking?) return _Booked(booking);
    return switch (status) {
      AssessmentBooked(:final booking) => _Booked(booking),
      AssessmentDone(:final result) => _Result(result),
      AssessmentAvailable(:final form) => switch (now.step) {
        AssessmentStep.about => _About(viewModel, form, now),
        AssessmentStep.time => _Time(viewModel, form, now),
        _ => _Confirm(viewModel, form, now),
      },
    };
  }
}

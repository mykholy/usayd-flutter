import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/schedule_entities.dart';
import 'view_models/plan_sheet_view_model.dart';
import 'view_models/schedule_builder_view_model.dart';

part 'items/schedule_pattern.dart';
part 'items/schedule_preview.dart';

/// UX-MOBILE-018-SCHEDULE · pick the weekdays and times of the plan and see
/// every date of the first cycle, in the learner's time and the teacher's.
/// The plan decides how many days; the teacher's free times are the
/// server's. Nothing is invented here.
class ScheduleBuilderScreen extends StatefulWidget {
  const ScheduleBuilderScreen({super.key});

  @override
  State<ScheduleBuilderScreen> createState() => _ScheduleBuilderScreenState();
}

class _ScheduleBuilderScreenState extends State<ScheduleBuilderScreen> {
  final viewModel = sl<ScheduleBuilderViewModel>();
  final draft = sl<SubscribeDraft>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  Future<void> _load() => viewModel.load();

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-018-SCHEDULE',
      onRefresh: _load,
      header: NightHeader(
        title: l10n.scheduleTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.plans),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
      ),
      body: draft.teacherId == null
          ? StatePanel(
              kind: StatePanelKind.empty,
              title: l10n.scheduleNoTeacher,
              actionLabel: l10n.scheduleOtherTeacher,
              onAction: () => context.go(AppRoute.teachers),
            )
          : CubitStateView<ScheduleSetup>(
              cubit: viewModel.setup,
              onRetry: _load,
              data: (setup) => _Builder(viewModel: viewModel, setup: setup),
            ),
      stickyCta:
          BlocBuilder<
            GenericCubit<ScheduleView?>,
            GenericCubitState<ScheduleView?>
          >(
            bloc: viewModel.view,
            builder: (context, _) => UsaydButton(
              label: l10n.scheduleContinue,
              size: UsaydButtonSize.lg,
              expand: true,
              onPressed: viewModel.canContinue
                  ? () {
                      viewModel.save();
                      unawaited(context.push(AppRoute.subscribeReview));
                    }
                  : null,
            ),
          ),
    );
  }
}

class _Builder extends StatelessWidget {
  const _Builder({required this.viewModel, required this.setup});

  final ScheduleBuilderViewModel viewModel;
  final ScheduleSetup setup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<ScheduleView?>,
      GenericCubitState<ScheduleView?>
    >(
      bloc: viewModel.view,
      builder: (context, state) {
        final view = state.data;
        if (view == null) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            const SampleDataTag(),
            Text(
              l10n.scheduleIntro(
                context.fmt.count(setup.perWeek),
                context.fmt.count(setup.lessonsPerMonth),
              ),
              style: context.type.body,
            ),
            _Pattern(viewModel: viewModel, setup: setup, view: view),
            _Preview(viewModel: viewModel, setup: setup, view: view),
          ],
        );
      },
    );
  }
}

/// Weekday names, in the app's language.
String weekdayName(BuildContext context, int weekday) => DateFormat(
  'EEE',
  context.languageCode,
).format(DateTime.utc(2026, 12, 6 + weekday));

/// “7:00 PM” for a minute of the day.
String minuteLabel(BuildContext context, int minuteOfDay) => context.fmt.digits(
  DateFormat.jm(
    context.languageCode,
  ).format(DateTime.utc(2026, 1, 1, minuteOfDay ~/ 60, minuteOfDay % 60)),
);

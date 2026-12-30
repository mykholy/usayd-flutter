import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/clock.dart';
import '../../../core/common/join_window.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/contracts/learning_models.dart';
import '../../../core/contracts/session_models.dart';
import '../../../core/contracts/shared_views.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../../shared/widgets/next_lesson_summary.dart';
import '../domain/entities/schedule_entities.dart';
import 'change/credits_left_card.dart';
import 'change/lesson_manage_sheet.dart';
import 'view_models/schedule_view_model.dart';

part 'items/date_leaf.dart';
part 'items/lesson_card.dart';
part 'items/lesson_card_footer.dart';
part 'items/schedule_body.dart';
part 'items/schedule_hero.dart';

/// UX-MOBILE-004 · /schedule · get_bookings. Booking is online-only.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  final viewModel = sl<ScheduleViewModel>();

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

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    // A booking starts from a teacher (USYD-761).
    void book() => context.push(
      sl<FeatureFlags>().bookingV1
          ? AppRoute.teachers
          : AppRoute.web(WebDestination.booking),
    );
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-004',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.tabLessons,
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
        hero: _ScheduleHero(viewModel: viewModel),
      ),
      body: CubitStateView<ScheduleView>(
        cubit: viewModel.schedule,
        skeleton: SkeletonLayout.rows,
        onRetry: viewModel.load,
        isEmpty: (v) => v.upcoming.isEmpty && v.past.isEmpty,
        emptyTitle: l10n.scheduleEmpty,
        emptyActionLabel: l10n.scheduleBook,
        onEmptyAction: book,
        data: (view) =>
            _ScheduleBody(view: view, viewModel: viewModel, onBook: book),
      ),
    );
  }
}

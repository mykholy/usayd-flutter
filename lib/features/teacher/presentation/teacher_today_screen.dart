import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/common/clock.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../chat/presentation/widgets/messages_button.dart';
import '../../consultation/presentation/view_models/teacher_consultations_view_model.dart';
import '../../consultation/presentation/widgets/teacher_requests_section.dart';
import '../domain/entities/teacher_entities.dart';
import 'view_models/teacher_today_view_model.dart';

part 'items/learners_summary_card.dart';
part 'items/pending_report_card.dart';
part 'items/teacher_day_body.dart';
part 'items/teacher_lesson_row.dart';

/// UX-MOBILE-009 · /teacher · get_bookings (teacher role).
class TeacherTodayScreen extends StatefulWidget {
  const TeacherTodayScreen({super.key});

  @override
  State<TeacherTodayScreen> createState() => _TeacherTodayScreenState();
}

class _TeacherTodayScreenState extends State<TeacherTodayScreen> {
  final viewModel = sl<TeacherTodayViewModel>();
  final requests = sl<TeacherConsultationsViewModel>();
  final _consultations = sl<FeatureFlags>().fiqhConsultationV1;

  Future<void> _load() =>
      Future.wait([viewModel.load(), if (_consultations) requests.load()]);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    requests.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-009',
      onRefresh: _load,
      header: NightHeader(
        title: l10n.teacherTitle,
        titleIsScreenHeading: false,
        actions: [
          if (sl<FeatureFlags>().chatV1) const MessagesButton(),
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.teacherSettings,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_consultations) TeacherRequestsSection(viewModel: requests),
          CubitStateView<TeacherDayView>(
            cubit: viewModel.day,
            skeleton: SkeletonLayout.rows,
            onRetry: viewModel.load,
            isHome: true,
            isEmpty: (v) => v.lessons.isEmpty && v.pendingReports.isEmpty,
            data: (view) => _TeacherDayBody(view: view, viewModel: viewModel),
          ),
        ],
      ),
    );
  }
}

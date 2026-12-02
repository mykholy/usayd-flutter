import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/teacher_entities.dart';
import 'view_models/teacher_report_view_model.dart';

part 'items/report_form.dart';
part 'items/report_note_field.dart';
part 'items/report_publish.dart';

/// UX-MOBILE-010 · /teacher/report/:lessonId · post__lessons__lessonId__report.
class TeacherReportScreen extends StatefulWidget {
  const TeacherReportScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  State<TeacherReportScreen> createState() => _TeacherReportScreenState();
}

class _TeacherReportScreenState extends State<TeacherReportScreen> {
  final viewModel = sl<TeacherReportViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load(widget.lessonId));
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-010',
      header: NightHeader(
        title: l10n.reportTitle,
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.teacherSettings,
          ),
        ],
      ),
      body: CubitStateView<ReportDraft>(
        cubit: viewModel.draft,
        onRetry: () => viewModel.load(widget.lessonId),
        writeScreen: true,
        data: (draft) => _ReportForm(draft: draft, viewModel: viewModel),
      ),
    );
  }
}

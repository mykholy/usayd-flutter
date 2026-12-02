import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/contracts/session_models.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/usayd_format.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/exam_entities.dart';
import 'view_models/exam_view_model.dart';

part 'items/exam_body.dart';
part 'items/exam_status_row.dart';
part 'items/exam_submit.dart';

/// UX-MOBILE-007 · /exam/:attemptId · postExamCheckpoint / submit.
/// Leaving asks for confirmation; answers stay saved on this device.
class ExamScreen extends StatefulWidget {
  const ExamScreen({super.key, required this.attemptId});

  final String attemptId;

  @override
  State<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends State<ExamScreen> {
  final viewModel = sl<ExamViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load(widget.attemptId));
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _leave() async {
    final l10n = context.l10n;
    final ok = await ConfirmDialog.show(
      context,
      title: l10n.examLeaveTitle,
      body: l10n.examLeaveBody,
      confirmLabel: l10n.commonConfirm,
    );
    if (!ok || !mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoute.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: UsaydMobileScaffold(
        screenId: 'UX-MOBILE-007',
        header: NightHeader(
          title: l10n.todayExamLink,
          onBack: _leave,
          actions: [
            HeaderActions(
              icon: UsaydIcons.bell,
              label: l10n.commonNotificationsSettings,
              route: AppRoute.settings,
            ),
          ],
        ),
        body: CubitStateView<ExamView>(
          cubit: viewModel.exam,
          onRetry: () => viewModel.load(widget.attemptId),
          data: (view) => _ExamBody(view: view, viewModel: viewModel),
        ),
      ),
    );
  }
}

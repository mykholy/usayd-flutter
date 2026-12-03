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
import '../domain/entities/classroom_entities.dart';
import 'view_models/classroom_view_model.dart';

part 'items/classroom_body.dart';
part 'items/classroom_stage.dart';
part 'items/reader_sheet.dart';

/// UX-MOBILE-003 · /lesson/:id/classroom · post__lessons__lessonId__join.
/// Leaving asks for confirmation. Recording/AI only when provider-verified
/// AND consented (O-05) — off in this build.
class ClassroomScreen extends StatefulWidget {
  const ClassroomScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  State<ClassroomScreen> createState() => _ClassroomScreenState();
}

class _ClassroomScreenState extends State<ClassroomScreen> {
  final viewModel = sl<ClassroomViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.join(widget.lessonId));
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
      title: l10n.classroomLeave,
      confirmLabel: l10n.classroomLeave,
      destructive: true,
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
        screenId: 'UX-MOBILE-003',
        header: NightHeader(
          title: l10n.classroomTitle,
          onBack: _leave,
          actions: [
            HeaderActions(
              icon: UsaydIcons.bell,
              label: l10n.commonNotificationsSettings,
              route: AppRoute.settings,
            ),
          ],
        ),
        body: CubitStateView<ClassroomSession>(
          cubit: viewModel.session,
          onRetry: () => viewModel.join(widget.lessonId),
          data: (session) => _ClassroomBody(
            session: session,
            viewModel: viewModel,
            onLeave: _leave,
          ),
        ),
      ),
    );
  }
}

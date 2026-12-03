import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/contracts/learning_models.dart';
import '../../../core/contracts/shared_views.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/coach_entities.dart';
import 'view_models/coach_view_model.dart';

part 'items/coach_body.dart';
part 'items/coach_suggestion.dart';

/// UX-MOBILE-006 · /coach · post__learning_plans_suggestions.
/// Suggests, never decides: results stay proposed until a teacher approves.
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final viewModel = sl<CoachViewModel>();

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
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-006',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.todayCoachLink,
        titleIsScreenHeading: false,
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
      ),
      body: CubitStateView<CoachView>(
        cubit: viewModel.coach,
        onRetry: viewModel.load,
        isEmpty: (v) => v.aiAvailable && v.suggestions.isEmpty,
        data: (view) => _CoachBody(view: view, viewModel: viewModel),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/contracts/shared_views.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/display_name.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../../shared/widgets/next_lesson_summary.dart';
import '../../assessment/presentation/assessment_entry.dart';
import '../../auth/presentation/child_account.dart';
import '../../chat/presentation/widgets/messages_button.dart';
import '../../subscription/presentation/pending_payment_banner.dart';
import '../domain/entities/today_entities.dart';
import 'view_models/today_view_model.dart';
import 'widgets/home_showcase.dart';

part 'items/consultation_section.dart';
part 'items/next_lesson_glass_card.dart';
part 'items/plans_rail.dart';
part 'items/shortcuts_grid.dart';
part 'items/start_here_card.dart';
part 'items/suggestion_section.dart';
part 'items/teachers_rail.dart';
part 'items/today_body.dart';
part 'items/today_hero.dart';
part 'items/today_hero_skeleton.dart';
part 'items/wird_list.dart';
part 'items/wird_row.dart';

/// UX-MOBILE-002 · /home · getLearnerLearningSummary.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  final viewModel = sl<TodayViewModel>();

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
      screenId: 'UX-MOBILE-002',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.appName,
        titleIsScreenHeading: false,
        actions: [
          if (sl<FeatureFlags>().chatV1) const MessagesButton(),
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
        hero: _TodayHero(viewModel: viewModel),
        // Al-Azhar courtyard: minarets and dome under the night tint.
        photo: const AssetImage(UsaydAssets.photoAzharCourtyard),
        photoAlignment: const Alignment(0, -0.35),
      ),
      body: CubitStateView<TodayView>(
        cubit: viewModel.today,
        skeleton: SkeletonLayout.today,
        onRetry: viewModel.load,
        isHome: true,
        isEmpty: (v) => v.isEmpty,
        data: (view) => _TodayBody(view: view, viewModel: viewModel),
      ),
    );
  }
}

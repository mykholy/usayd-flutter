import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/today_entities.dart';
import 'view_models/today_view_model.dart';
import 'widgets/home_showcase.dart';

/// UX-MOBILE-018 · all plans: the same night header as Today, then every plan
/// as an animated card, the learner's usage and what every plan includes.
class PlansScreen extends StatefulWidget {
  const PlansScreen({super.key});

  @override
  State<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends State<PlansScreen> {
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
    void change() => context.push(AppRoute.web(WebDestination.plans));
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-018',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.homePlansTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
        hero: Text(
          l10n.homePlansNote,
          style: context.type.body.copyWith(color: context.surfaceTx2),
        ),
        photo: const AssetImage(UsaydAssets.photoAzharCourtyard),
        photoAlignment: const Alignment(0, -0.35),
      ),
      body: CubitStateView<TodayView>(
        cubit: viewModel.today,
        onRetry: viewModel.load,
        isEmpty: (v) => v.plans.isEmpty,
        data: (view) {
          PlanOffer? current;
          for (final p in view.plans) {
            if (p.isCurrent) current = p;
          }
          final used = current?.lessonsUsed;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s16,
            children: [
              PlansStack(plans: view.plans, onOpen: change),
              if (current != null && used != null)
                PlanUsageMeter(used: used, total: current.lessonsPerMonth),
              UsaydButton(
                label: l10n.homePlanChange,
                trailingIcon: UsaydIcons.arrowRight,
                expand: true,
                onPressed: change,
              ),
              const PlanIncludesCard(),
            ],
          );
        },
      ),
    );
  }
}

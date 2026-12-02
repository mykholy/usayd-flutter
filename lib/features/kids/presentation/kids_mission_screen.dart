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
import '../../../shared/widgets/display_name.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/kids_entities.dart';
import 'view_models/kids_view_models.dart';

part 'items/kids_mission_body.dart';
part 'items/kids_mission_hero.dart';

/// UX-MOBILE-K02 · /kids/today. Reciter audio is licence-blocked (O-06);
/// no payments, external links, chat or ranking in Kids mode.
class KidsMissionScreen extends StatefulWidget {
  const KidsMissionScreen({super.key});

  @override
  State<KidsMissionScreen> createState() => _KidsMissionScreenState();
}

class _KidsMissionScreenState extends State<KidsMissionScreen> {
  final viewModel = sl<KidsMissionViewModel>();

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
      screenId: 'UX-MOBILE-K02',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.kidsMissionTitle,
        titleIsScreenHeading: false,
        actions: [
          HeaderActions(
            icon: UsaydIcons.star,
            label: l10n.tabKidsStars,
            route: AppRoute.kidsStars,
          ),
        ],
        hero: _KidsMissionHero(viewModel: viewModel),
      ),
      body: CubitStateView<KidsMissionView>(
        cubit: viewModel.mission,
        onRetry: viewModel.load,
        isHome: true,
        data: (view) => _KidsMissionBody(view: view),
      ),
    );
  }
}

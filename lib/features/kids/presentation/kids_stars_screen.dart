import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/kids_entities.dart';
import 'view_models/kids_view_models.dart';

part 'items/kids_stars_body.dart';
part 'items/kids_stars_hero.dart';

/// UX-MOBILE-K08 · /kids/stars · get__achievements. Private and
/// non-monetary; the badge catalogue is owner content (D-36).
class KidsStarsScreen extends StatefulWidget {
  const KidsStarsScreen({super.key});

  @override
  State<KidsStarsScreen> createState() => _KidsStarsScreenState();
}

class _KidsStarsScreenState extends State<KidsStarsScreen> {
  final viewModel = sl<KidsStarsViewModel>();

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
      screenId: 'UX-MOBILE-K08',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.tabKidsStars,
        titleIsScreenHeading: false,
        actions: [
          HeaderActions(
            icon: UsaydIcons.smile,
            label: l10n.tabKidsMe,
            route: AppRoute.kidsMe,
          ),
        ],
        hero: _KidsStarsHero(viewModel: viewModel),
      ),
      body: CubitStateView<KidsStarsView>(
        cubit: viewModel.stars,
        skeleton: SkeletonLayout.grid,
        onRetry: viewModel.load,
        isEmpty: (v) => v.badges.isEmpty,
        emptyTitle: l10n.kidsStarsEmpty,
        emptyActionLabel: l10n.kidsEarnStar,
        onEmptyAction: () => context.go(AppRoute.kidsToday),
        data: (view) => _KidsStarsBody(view: view),
      ),
    );
  }
}

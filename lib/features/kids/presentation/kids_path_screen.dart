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

part 'items/kids_path_body.dart';
part 'items/kids_path_hero.dart';

/// UX-MOBILE-K05 · /kids/path · get__memory_map.
class KidsPathScreen extends StatefulWidget {
  const KidsPathScreen({super.key});

  @override
  State<KidsPathScreen> createState() => _KidsPathScreenState();
}

class _KidsPathScreenState extends State<KidsPathScreen> {
  final viewModel = sl<KidsPathViewModel>();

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
      screenId: 'UX-MOBILE-K05',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.tabKidsPath,
        titleIsScreenHeading: false,
        actions: [
          HeaderActions(
            icon: UsaydIcons.star,
            label: l10n.tabKidsStars,
            route: AppRoute.kidsStars,
          ),
        ],
        hero: _KidsPathHero(viewModel: viewModel),
      ),
      body: CubitStateView<KidsPathView>(
        cubit: viewModel.path,
        onRetry: viewModel.load,
        isEmpty: (v) => v.stations.isEmpty,
        data: (view) => _KidsPathBody(view: view),
      ),
    );
  }
}

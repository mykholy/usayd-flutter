import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/competition_entities.dart';
import 'view_models/competition_view_model.dart';

part 'items/competition_body.dart';
part 'items/competition_card_view.dart';
part 'items/result_card.dart';

/// UX-MOBILE-008 · /competition · get__competitions__competitionId.
/// Opt-in, private results; minors never see public rankings. Not
/// reachable in Kids mode (router).
class CompetitionScreen extends StatefulWidget {
  const CompetitionScreen({super.key});

  @override
  State<CompetitionScreen> createState() => _CompetitionScreenState();
}

class _CompetitionScreenState extends State<CompetitionScreen> {
  final viewModel = sl<CompetitionViewModel>();

  Future<void> _load() =>
      viewModel.load(limited: context.read<SessionCubit>().state.data.limited);

  @override
  void initState() {
    super.initState();
    unawaited(_load());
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
      screenId: 'UX-MOBILE-008',
      onRefresh: _load,
      header: NightHeader(
        title: l10n.tabChallenges,
        titleIsScreenHeading: false,
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
      ),
      body: CubitStateView<CompetitionView>(
        cubit: viewModel.competitions,
        onRetry: _load,
        isEmpty: (v) => v.cards.isEmpty && v.result == null,
        data: (view) => _CompetitionBody(view: view),
      ),
    );
  }
}

import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/memory_map_entities.dart';
import 'view_models/memory_map_view_model.dart';

part 'items/memory_body.dart';
part 'items/memory_legend.dart';
part 'items/review_due_card.dart';

/// UX-MOBILE-005 · /memory · get__memory_map. Status comes only from
/// teacher-verified evidence.
class MemoryMapScreen extends StatefulWidget {
  const MemoryMapScreen({super.key});

  @override
  State<MemoryMapScreen> createState() => _MemoryMapScreenState();
}

class _MemoryMapScreenState extends State<MemoryMapScreen> {
  final viewModel = sl<MemoryMapViewModel>();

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
      screenId: 'UX-MOBILE-005',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.memoryTitle,
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
      ),
      body: CubitStateView<MemoryMapView>(
        cubit: viewModel.memoryMap,
        skeleton: SkeletonLayout.grid,
        onRetry: viewModel.load,
        isEmpty: (v) => v.juz.isEmpty,
        data: (view) => _MemoryBody(view: view),
      ),
    );
  }
}

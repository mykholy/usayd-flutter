import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/clock.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/glass_filter_chip.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/app_notification.dart';
import '../domain/notification_rules.dart';
import 'notification_route.dart';
import 'view_models/notifications_badge.dart';
import 'view_models/notifications_view_model.dart';
import 'widgets/notifications_button.dart';

part 'items/notification_list.dart';
part 'items/notification_row.dart';

/// UX-LEARNER-030 · /notifications · the inbox behind the bell (USYD-760),
/// behind the `notificationsV1` flag.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final viewModel = sl<NotificationsViewModel>();
  NotificationViewer? viewer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = notificationViewer(context);
    if (next == null || next == viewer) return;
    viewer = next;
    unawaited(viewModel.load(next));
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _reload() async {
    final v = viewer;
    if (v != null) await viewModel.load(v);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-LEARNER-030',
      onRefresh: _reload,
      header: NightHeader(
        title: l10n.notifTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
        actions: [
          GlassIconButton(
            icon: UsaydIcons.settings,
            label: l10n.notifSettingsLink,
            onPressed: () =>
                unawaited(context.push(AppRoute.notificationSettings)),
          ),
        ],
        hero: _NotificationFilters(viewModel: viewModel, viewer: viewer),
      ),
      body: CubitStateView<NotificationPage>(
        cubit: viewModel.page,
        onRetry: _reload,
        isEmpty: (p) => p.items.isEmpty && p.nextCursor == null,
        emptyTitle: l10n.notifEmpty,
        data: (p) =>
            _NotificationList(page: p, viewModel: viewModel, viewer: viewer!),
      ),
    );
  }
}

class _NotificationFilters extends StatelessWidget {
  const _NotificationFilters({required this.viewModel, required this.viewer});

  final NotificationsViewModel viewModel;
  final NotificationViewer? viewer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final kids = viewer?.kids ?? false;
    return BlocBuilder<
      GenericCubit<NotificationCategory?>,
      GenericCubitState<NotificationCategory?>
    >(
      bloc: viewModel.filter,
      builder: (context, selected) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          spacing: UsaydSpace.s8,
          children: [
            for (final f in [null, ...NotificationCategory.values])
              // Kids mode has no chat (USYD-31).
              if (!(kids && f == NotificationCategory.messages))
                GlassFilterChip(
                  label: l10n.notifFilter(f?.name ?? 'all'),
                  selected: selected.data == f,
                  onTap: () => viewModel.selectFilter(f),
                ),
          ],
        ),
      ),
    );
  }
}

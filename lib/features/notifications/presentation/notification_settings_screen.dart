import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../domain/entities/notification_settings.dart';
import 'view_models/notification_settings_view_model.dart';

part 'items/notification_settings_form.dart';

/// /settings/notifications (USYD-760), behind the `notificationsV1` flag.
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  final viewModel = sl<NotificationSettingsViewModel>();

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
  Widget build(BuildContext context) => UsaydMobileScaffold(
    screenId: 'NOTIFICATION-PREFERENCES',
    header: NightHeader(
      title: context.l10n.accountNotifications,
      onBack: () =>
          context.canPop() ? context.pop() : context.go(AppRoute.settings),
    ),
    body: CubitStateView<NotificationSettingsForm>(
      cubit: viewModel.form,
      skeleton: SkeletonLayout.rows,
      onRetry: () => unawaited(viewModel.load()),
      writeScreen: true,
      data: (form) => _SettingsForm(options: form, viewModel: viewModel),
    ),
  );
}

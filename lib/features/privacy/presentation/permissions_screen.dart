import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../domain/device_permissions.dart';

/// /settings/permissions (USYD-760): each permission, why it is needed and
/// its state. Reads again when the app comes back from the system settings.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  final port = sl<DevicePermissions>();
  final GenericCubit<Map<DevicePermission, PermissionState>?> states =
      GenericCubit(null);
  late final AppLifecycleListener lifecycle;

  @override
  void initState() {
    super.initState();
    lifecycle = AppLifecycleListener(onResume: () => unawaited(read()));
    unawaited(read());
  }

  Future<void> read() async {
    final next = await port.statuses();
    if (mounted) states.onUpdateData(next);
  }

  @override
  void dispose() {
    lifecycle.dispose();
    unawaited(states.close());
    super.dispose();
  }

  Future<void> openSettings() async {
    final toast = context.toast;
    final failed = context.l10n.permissionsOpenFailed;
    if (!await port.openSettings()) toast.error(failed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'DEVICE-PERMISSIONS',
      header: NightHeader(
        title: l10n.accountPermissions,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.settings),
      ),
      body:
          BlocBuilder<
            GenericCubit<Map<DevicePermission, PermissionState>?>,
            GenericCubitState<Map<DevicePermission, PermissionState>?>
          >(
            bloc: states,
            builder: (context, state) {
              final all = state.data;
              if (all == null) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s16,
                children: [
                  UsaydCard(
                    child: Column(
                      children: [
                        for (final (i, p) in DevicePermission.values.indexed)
                          ListRow(
                            title: l10n.permissionName(p.name),
                            subtitle:
                                '${l10n.permissionState(all[p]!.name)}\n'
                                '${l10n.permissionWhy(p.name)}',
                            showDivider: i < DevicePermission.values.length - 1,
                          ),
                      ],
                    ),
                  ),
                  UsaydButton(
                    label: l10n.permissionsOpenSettings,
                    expand: true,
                    onPressed: () => unawaited(openSettings()),
                  ),
                ],
              );
            },
          ),
    );
  }
}

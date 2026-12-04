import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/app_info/app_build_info.dart';
import '../../../core/app_info/store_launcher.dart';
import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/usayd_format.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/app_status.dart';
import 'cubits/app_gate_cubit.dart';
import 'cubits/app_gate_value.dart';

part 'items/force_update_content.dart';
part 'items/gate_layout.dart';
part 'items/maintenance_content.dart';
part 'items/optional_update_sheet.dart';
part 'items/update_button.dart';

/// UX-APP-GATE (USYD-755) · /app-gate. Full screen and blocking: the force
/// update or maintenance. Back does nothing; the router keeps every other
/// route closed until the gate opens.
class AppGateScreen extends StatelessWidget {
  const AppGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final gate = sl<AppGateCubit>();
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocBuilder<AppGateCubit, GenericCubitState<AppGateValue>>(
          bloc: gate,
          builder: (context, state) {
            final value = state.data;
            return value.gate == AppGate.maintenance
                ? _MaintenanceContent(
                    value: value,
                    onRetry: () => unawaited(gate.check(manual: true)),
                  )
                : _ForceUpdateContent(value: value);
          },
        ),
      ),
    );
  }
}

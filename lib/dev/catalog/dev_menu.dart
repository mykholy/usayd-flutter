import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/base/dependency_injection.dart';
import '../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../core/blocs/status_banner_cubit/status_banner_cubit.dart';
import '../../core/common/clock.dart';
import '../../core/common/error_reporter.dart';
import '../../core/config/interface_mode.dart';
import '../../core/config/user_preferences.dart';
import '../../core/connection/connection_cubit.dart';
import '../../core/design_system/design_system.dart';
import '../../core/localization/app_locale.dart';
import '../../core/telemetry/telemetry.dart';
import '../../features/app_status/data/datasources/app_status_local_store.dart';
import '../../features/app_status/presentation/cubits/app_gate_cubit.dart';
import '../../features/subscription/data/datasources/payment_remote_data_source.dart';
import '../fixtures/dev_clock.dart';
import '../fixtures/fixture_payment_data_source.dart';
import '../fixtures/fixture_scenario.dart';
import '../fixtures/sample_accounts.dart';

part 'items/dev_menu_journey.dart';
part 'items/dev_menu_sheet.dart';

/// Dev-only overlay: a small button that opens the state/locale/theme/mode
/// switcher. Changing the state notifies [reload] so the app rebuilds its
/// router and every screen reloads.
class DevMenu extends StatefulWidget {
  const DevMenu({super.key, required this.child, required this.reload});

  final Widget child;
  final ValueNotifier<int> reload;

  @override
  State<DevMenu> createState() => _DevMenuState();
}

class _DevMenuState extends State<DevMenu> {
  bool _open = false;

  void _apply(FixtureState state) {
    sl<FixtureScenario>().value = state;
    final banner = sl<StatusBannerCubit>();
    state == FixtureState.success ? banner.show() : banner.hide();
    setState(() => _open = false);
    widget.reload.value++;
    // Offline simulates “no network”; leaving it brings the strip back.
    unawaited(sl<ConnectionCubit>().check(manual: true));
  }

  void _appStatus(AppStatusScenario value) {
    sl<FixtureScenario>().appStatus = value;
    // Forget “Later”, so the optional update shows again.
    final store = sl<AppStatusLocalStore>();
    if (store is InMemoryAppStatusLocalStore) store.values.clear();
    setState(() => _open = false);
    unawaited(sl<AppGateCubit>().check());
  }

  void _serverDown(bool value) {
    sl<FixtureScenario>().serverDown = value;
    setState(() => _open = false);
    unawaited(sl<ConnectionCubit>().check(manual: true));
  }

  void _account(SampleAccount account) {
    setState(() => _open = false);
    useSampleAccount(account);
    widget.reload.value++;
  }

  void _lessonNow(bool value) {
    sl<FixtureScenario>().lessonNow = value;
    setState(() => _open = false);
    widget.reload.value++;
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      widget.child,
      PositionedDirectional(
        start: UsaydSpace.s8,
        bottom: MediaQuery.paddingOf(context).bottom + 96,
        child: Semantics(
          label: 'Dev menu',
          button: true,
          child: Material(
            color: context.tokens.lamp,
            shape: const CircleBorder(),
            elevation: 4,
            child: IconButton(
              icon: Icon(UsaydIcons.settings, color: context.tokens.onLamp),
              onPressed: () => setState(() => _open = !_open),
            ),
          ),
        ),
      ),
      if (_open)
        PositionedDirectional(
          start: UsaydSpace.s8,
          end: UsaydSpace.s8,
          bottom: MediaQuery.paddingOf(context).bottom + 150,
          child: Material(
            elevation: 8,
            color: context.tokens.bgRaised,
            borderRadius: BorderRadius.circular(UsaydRadius.lg),
            child: _DevMenuSheet(
              onState: _apply,
              onLessonNow: _lessonNow,
              onServerDown: _serverDown,
              onAppStatus: _appStatus,
              onAccount: _account,
              onClockMoved: () => setState(() => _open = false),
            ),
          ),
        ),
    ],
  );
}

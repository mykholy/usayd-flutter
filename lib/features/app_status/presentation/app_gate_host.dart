import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_route.dart';
import '../domain/entities/app_status.dart';
import '../domain/entities/app_version.dart';
import 'app_gate_screen.dart';
import 'cubits/app_gate_cubit.dart';

/// Runs the app status gate while the app is on screen (USYD-755): starts
/// and stops [gate], checks again when the app returns to the foreground,
/// and offers the optional update.
///
/// The optional update never interrupts an exam or a live lesson, the
/// splash or the gate itself: it waits until the user leaves them. It is
/// offered once per version per session: “Later” hides it for three days,
/// and after “Update” it returns at the next start if the app is still
/// old.
class AppGateHost extends StatefulWidget {
  const AppGateHost({
    super.key,
    required this.gate,
    required this.router,
    required this.child,
  });

  final AppGateCubit gate;
  final GoRouter router;
  final Widget child;

  /// Where the optional update must wait.
  static bool busy(String path) =>
      path == AppRoute.splash ||
      path == AppRoute.appGate ||
      path.startsWith('/exam/') ||
      path.startsWith('/lesson/');

  @override
  State<AppGateHost> createState() => _AppGateHostState();
}

class _AppGateHostState extends State<AppGateHost> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<Object?>? _gateSub;
  bool _showing = false;
  AppVersion? _offered;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => unawaited(widget.gate.check()),
    );
    _gateSub = widget.gate.stream.listen((_) => _schedule());
    widget.router.routerDelegate.addListener(_schedule);
    unawaited(widget.gate.start());
  }

  @override
  void didUpdateWidget(AppGateHost old) {
    super.didUpdateWidget(old);
    if (old.router != widget.router) {
      old.router.routerDelegate.removeListener(_schedule);
      widget.router.routerDelegate.addListener(_schedule);
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_gateSub?.cancel());
    widget.router.routerDelegate.removeListener(_schedule);
    unawaited(widget.gate.stop());
    super.dispose();
  }

  void _schedule() =>
      WidgetsBinding.instance.addPostFrameCallback((_) => _maybeShow());

  void _maybeShow() {
    if (!mounted || _showing) return;
    final value = widget.gate.state.data;
    if (value.gate != AppGate.optionalUpdate) return;
    final latest = value.status.latestVersion;
    if (latest == _offered) return;
    final delegate = widget.router.routerDelegate;
    if (AppGateHost.busy(delegate.currentConfiguration.uri.path)) return;
    final navigator = delegate.navigatorKey.currentContext;
    if (navigator == null) return;
    _showing = true;
    _offered = latest;
    unawaited(
      showOptionalUpdateSheet(navigator).whenComplete(() => _showing = false),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

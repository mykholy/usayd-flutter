import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../core/config/feature_flags.dart';
import '../../core/design_system/design_system.dart';
import '../../core/routing/app_route.dart';
import '../../features/ai_coach/presentation/coach_screen.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/classroom/presentation/classroom_screen.dart';
import '../../features/competition/presentation/competition_screen.dart';
import '../../features/exam/presentation/exam_screen.dart';
import '../../features/kids/presentation/kids_me_screen.dart';
import '../../features/kids/presentation/kids_mission_screen.dart';
import '../../features/kids/presentation/kids_path_screen.dart';
import '../../features/kids/presentation/kids_stars_screen.dart';
import '../../features/memory_map/presentation/memory_map_screen.dart';
import '../../features/preferences/presentation/account_screen.dart';
import '../../features/preferences/presentation/region_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/teacher/presentation/teacher_report_screen.dart';
import '../../features/teacher/presentation/teacher_today_screen.dart';
import '../../features/today/domain/entities/today_entities.dart';
import '../../features/today/presentation/teacher_profile_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../shared/widgets/web_fallback_screen.dart';
import 'cubit_listenable.dart';
import 'route_guard.dart';
import 'tab_shell.dart';

part 'items/root_routes.dart';
part 'items/learner_shell.dart';
part 'items/teacher_shell.dart';
part 'items/kids_shell.dart';

/// Builds the app router. Redirects re-run whenever the session or the
/// preferences cubit emits.
GoRouter buildAppRouter({
  required SessionCubit session,
  required AppPreferencesCubit preferences,
  required FeatureFlags flags,
  String initialLocation = AppRoute.splash,
}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: CubitListenable([session, preferences]),
    redirect: (context, state) => RouteGuard.evaluate(
      state.matchedLocation,
      session.state.data,
      mode: RouteGuard.effectiveMode(
        preferences.state.data.interfaceMode,
        flags.kidsMode,
      ),
    ),
    routes: [
      ..._rootRoutes(rootKey),
      _learnerShell(),
      _teacherShell(),
      _kidsShell(),
    ],
  );
}

/// Screen id carried in route metadata for analytics (`screen_viewed`).
GoRoute _screen(
  String path,
  String screenId,
  Widget Function(GoRouterState s) build, {
  GlobalKey<NavigatorState>? parent,
}) => GoRoute(
  path: path,
  name: screenId,
  parentNavigatorKey: parent,
  builder: (context, state) => build(state),
);

/// Route whose screen ships in a later ticket of this PR stack: an honest
/// empty state, never sample data. Removed once every route has its screen.
class _PendingScreen extends StatelessWidget {
  const _PendingScreen(this.screenId);

  final String screenId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'PENDING-$screenId',
      header: NightHeader(title: l10n.stateEmptyTitle),
      body: StatePanel(
        kind: StatePanelKind.empty,
        title: l10n.stateEmptyTitle,
        body: l10n.stateEmptyBody,
      ),
    );
  }
}

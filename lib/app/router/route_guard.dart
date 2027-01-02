import '../../core/config/interface_mode.dart';
import '../../core/routing/app_route.dart';
import '../../features/app_status/presentation/cubits/app_gate_value.dart';
import '../../features/auth/presentation/child_account.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';

/// Redirect logic (§7.3). Client guards are UX only; the server authorizes
/// every request. `ui_mode` is presentation only and never unlocks routes.
abstract final class RouteGuard {
  /// Home for the role and effective mode.
  static String homeFor(SessionValue session, InterfaceMode mode) {
    if (session.isTeacher) return AppRoute.teacher;
    return switch (mode) {
      InterfaceMode.kids => AppRoute.kidsToday,
      InterfaceMode.pro => AppRoute.home,
    };
  }

  /// Support destination used by the denied state on the home screen.
  static String supportFor(SessionValue session, InterfaceMode mode) {
    if (session.isTeacher) return AppRoute.teacherSettings;
    return switch (mode) {
      InterfaceMode.kids => AppRoute.kidsMe,
      InterfaceMode.pro => AppRoute.settings,
    };
  }

  /// Without the `kids_mode` flag every learner gets Professional.
  static InterfaceMode effectiveMode(InterfaceMode saved, bool kidsModeFlag) =>
      kidsModeFlag ? saved : InterfaceMode.pro;

  static bool _isSupport(String location) =>
      location == AppRoute.support ||
      location.startsWith('${AppRoute.support}/');

  static bool _isPublic(String location) =>
      location == AppRoute.auth ||
      location == AppRoute.register ||
      location == AppRoute.verify ||
      location == AppRoute.recover ||
      _isSupport(location) ||
      location.startsWith('/web/');

  /// The guardian screens: an invitation by link, and the guardian's
  /// children.
  static bool isGuardianRoute(String location) =>
      location.startsWith('/guardian/');

  static bool _isShared(String location) =>
      location.startsWith('/lesson/') ||
      location.startsWith('/exam/') ||
      location.startsWith('/profiles/') ||
      location == AppRoute.plans ||
      location.startsWith('${AppRoute.plans}/') ||
      location == AppRoute.teachers ||
      location.startsWith('/subscribe/') ||
      location == AppRoute.appStyle ||
      location == AppRoute.assessment ||
      location == AppRoute.region ||
      location == AppRoute.recover ||
      _isSupport(location) ||
      location == AppRoute.notifications ||
      location == AppRoute.notificationSettings ||
      location == AppRoute.permissions ||
      location == AppRoute.privacy ||
      location.startsWith('/web/');

  /// Billing and every step of the subscribe journey that shows money.
  static bool _isMoney(String location) =>
      location == AppRoute.billing || location.startsWith('/subscribe/');

  /// The fiqh consultation journey (USYD-795): it shows prices and ends in a
  /// payment.
  static bool _isConsultation(String location) =>
      location == AppRoute.consultation ||
      location.startsWith('${AppRoute.consultation}/');

  static bool _isChat(String location) =>
      location == AppRoute.messages ||
      location.startsWith('${AppRoute.messages}/');

  /// Learner shell owning [location], or null for shared/teacher paths.
  static InterfaceMode? _learnerShell(String location) {
    if (AppRoute.proShell.contains(location)) return InterfaceMode.pro;
    if (location.startsWith('/kids/')) return InterfaceMode.kids;
    return null;
  }

  /// The app status gate (USYD-755) comes before the session: while it is
  /// closed every route leads to the gate; before the start-up check ends
  /// the splash stays; once it opens the gate route goes back to the splash.
  /// Otherwise [next] decides.
  static String? gate(
    String location,
    AppGateValue gate, {
    required String? Function() next,
  }) {
    if (gate.blocks) {
      return location == AppRoute.appGate ? null : AppRoute.appGate;
    }
    if (!gate.ready && location == AppRoute.splash) return null;
    if (location == AppRoute.appGate) return AppRoute.splash;
    return next();
  }

  /// Returns the redirect target, or null to allow [location].
  ///
  /// [onboarded]: whether the welcome pages were seen on this device (null
  /// while the flag loads). Signed-out learners see them once, before login.
  static String? evaluate(
    String location,
    SessionValue session, {
    required InterfaceMode mode,
    bool? onboarded = true,

    /// A guardian link opened while signed out; signing in goes back to it.
    String? pendingLink,
  }) {
    switch (session.status) {
      case SessionStatus.bootstrapping:
        return location == AppRoute.splash ? null : AppRoute.splash;
      case SessionStatus.signedOut:
        if (onboarded == null) {
          return location == AppRoute.splash ? null : AppRoute.splash;
        }
        if (!onboarded) {
          return location == AppRoute.onboarding ? null : AppRoute.onboarding;
        }
        if (location == AppRoute.onboarding) return AppRoute.auth;
        return _isPublic(location) ? null : AppRoute.auth;
      case SessionStatus.signedIn:
        break;
    }
    final user = session.user;
    final valid =
        user != null && user.role.isNotEmpty && user.status == 'active';
    if (!valid) return location == AppRoute.auth ? null : AppRoute.auth;

    final home = homeFor(session, mode);
    if (location == AppRoute.splash ||
        location == AppRoute.onboarding ||
        location == AppRoute.auth ||
        location == AppRoute.register) {
      return pendingLink ?? home;
    }
    if (isGuardianRoute(location)) {
      // A guardian is an adult learner. A child's own tap is never a
      // guardian's consent (UX-AUTH-002).
      return session.isTeacher || isChildAccount(session, mode) ? home : null;
    }
    if (_isMoney(location)) {
      // Money screens are for adult learners only (USYD-779, USYD-783): never
      // for teachers, Kids or a minor in limited mode.
      return session.isTeacher || isChildAccount(session, mode) ? home : null;
    }
    if (_isConsultation(location)) {
      // Adult learners only: a child's consultation waits on the guardian
      // rule (O-04, USYD-808 F7).
      return session.isTeacher || isChildAccount(session, mode) ? home : null;
    }
    // Teachers do not assess themselves (USYD-774).
    if (location == AppRoute.assessment && session.isTeacher) return home;
    if (_isShared(location)) return null;
    if (_isChat(location)) {
      // No chat in Kids mode until the safeguarding policy decides (USYD-31).
      return !session.isTeacher && mode == InterfaceMode.kids ? home : null;
    }
    if (location.startsWith('/teacher')) {
      return session.isTeacher ? null : home;
    }
    if (session.isTeacher) return home;
    final shell = _learnerShell(location);
    if (shell != null && shell != mode) return home;
    return null;
  }
}

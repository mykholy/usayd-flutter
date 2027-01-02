import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../core/config/feature_flags.dart';
import '../../core/routing/app_route.dart';
import '../../core/routing/pending_link.dart';
import '../../features/ai_coach/presentation/coach_screen.dart';
import '../../features/app_status/presentation/app_gate_screen.dart';
import '../../features/app_status/presentation/cubits/app_gate_cubit.dart';
import '../../features/assessment/presentation/assessment_screen.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/auth/presentation/otp_screen.dart';
import '../../features/auth/presentation/register_screen.dart';
import '../../features/booking/presentation/booking_screen.dart';
import '../../features/chat/presentation/chat_thread_screen.dart';
import '../../features/chat/presentation/inbox_screen.dart';
import '../../features/classroom/presentation/classroom_screen.dart';
import '../../features/competition/presentation/appeal_screen.dart';
import '../../features/competition/presentation/competition_detail_screen.dart';
import '../../features/competition/presentation/competition_screen.dart';
import '../../features/consultation/domain/entities/consultation_entities.dart';
import '../../features/consultation/presentation/consultation_booking_screen.dart';
import '../../features/consultation/presentation/consultation_done_screen.dart';
import '../../features/consultation/presentation/consultation_gate.dart';
import '../../features/consultation/presentation/consultation_mine_screen.dart';
import '../../features/consultation/presentation/consultation_pay_screen.dart';
import '../../features/consultation/presentation/consultation_teachers_screen.dart';
import '../../features/exam/presentation/exam_screen.dart';
import '../../features/guardian/presentation/guardian_family_screen.dart';
import '../../features/guardian/presentation/guardian_invitation_screen.dart';
import '../../features/kids/presentation/kids_me_screen.dart';
import '../../features/kids/presentation/kids_mission_screen.dart';
import '../../features/kids/presentation/kids_path_screen.dart';
import '../../features/kids/presentation/kids_stars_screen.dart';
import '../../features/memory_map/presentation/memory_map_screen.dart';
import '../../features/notifications/presentation/notification_settings_screen.dart';
import '../../features/notifications/presentation/notifications_screen.dart';
import '../../features/onboarding/presentation/cubits/onboarding_cubit.dart';
import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/preferences/presentation/account_screen.dart';
import '../../features/preferences/presentation/app_style_screen.dart';
import '../../features/preferences/presentation/region_screen.dart';
import '../../features/privacy/presentation/permissions_screen.dart';
import '../../features/privacy/presentation/privacy_screen.dart';
import '../../features/recovery/presentation/recovery_screen.dart';
import '../../features/revision/presentation/revision_screen.dart';
import '../../features/schedule/presentation/schedule_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/subscription/domain/payment_return_policy.dart';
import '../../features/subscription/presentation/activation_screen.dart';
import '../../features/subscription/presentation/billing_screen.dart';
import '../../features/subscription/presentation/checkout_review_screen.dart';
import '../../features/subscription/presentation/child_money_gate.dart';
import '../../features/subscription/presentation/payment_confirm_screen.dart';
import '../../features/subscription/presentation/schedule_builder_screen.dart';
import '../../features/support/presentation/support_screen.dart';
import '../../features/support/presentation/ticket_screens.dart';
import '../../features/teacher/presentation/teacher_report_screen.dart';
import '../../features/teacher/presentation/teacher_today_screen.dart';
import '../../features/teacher_classroom/presentation/teacher_classroom_screen.dart';
import '../../features/today/domain/entities/today_entities.dart';
import '../../features/today/presentation/plans_screen.dart';
import '../../features/today/presentation/teacher_profile_screen.dart';
import '../../features/today/presentation/teachers_screen.dart';
import '../../features/today/presentation/today_screen.dart';
import '../../shared/widgets/web_fallback_screen.dart';
import 'cubit_listenable.dart';
import 'route_guard.dart';
import 'tab_shell.dart';

part 'items/account_routes.dart';
part 'items/kids_shell.dart';
part 'items/learner_shell.dart';
part 'items/root_routes.dart';
part 'items/teacher_shell.dart';

/// Builds the app router. Redirects re-run whenever the session, the
/// preferences or the app status gate emits.
GoRouter buildAppRouter({
  required SessionCubit session,
  required AppPreferencesCubit preferences,
  required AppGateCubit gate,
  required OnboardingCubit onboarding,
  required FeatureFlags flags,
  String initialLocation = AppRoute.splash,
  PendingLink? pendingLink,
  VoidCallback? onSignedOut,
  PaymentReturnPolicy returnPolicy = const PaymentReturnPolicy(),
}) {
  final pending = pendingLink ?? PendingLink();
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  var wasSignedIn = false;
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: CubitListenable([
      session,
      preferences,
      gate,
      onboarding,
    ]),
    redirect: (context, state) {
      final location = state.matchedLocation;
      final value = session.state.data;
      // The way back from the pay page (USYD-777). A link that is not
      // allowed goes home; the payment id only asks the server.
      if (location == PaymentReturnPolicy.path) {
        final id = returnPolicy.paymentIdIn(state.uri);
        return id == null
            ? AppRoute.splash
            : Uri(
                path: AppRoute.subscribeConfirm,
                queryParameters: {'payment': id},
              ).toString();
      }
      if (flags.competitionNativeV1 &&
          location == AppRoute.web(WebDestination.competitionAppeal)) {
        return AppRoute.competitionAppeal;
      }
      // With `revision_v1`, “Review now” stays in the app (USYD-762).
      if (flags.revisionV1 &&
          location == AppRoute.web(WebDestination.revision)) {
        return AppRoute.revision;
      }
      // Every “Help & support” link asks for the web page; with `support_v1`
      // the native help centre answers it (USYD-763).
      if (flags.supportV1 && location == AppRoute.web(WebDestination.support)) {
        return AppRoute.support;
      }
      // A guardian link opened while signed out: sign in, then come back.
      // Signing out drops it, even from the link's own screen: whoever signs
      // in next on this device must not land on someone's invitation.
      final signedIn = value.status == SessionStatus.signedIn;
      if (wasSignedIn && !signedIn) {
        pending.location = null;
        onSignedOut?.call();
      } else if (!signedIn &&
          (RouteGuard.isGuardianRoute(location) ||
              location == AppRoute.assessment)) {
        // The full address: the chosen teacher travels in the query.
        pending.location = state.uri.toString();
      }
      wasSignedIn = signedIn;
      final target = RouteGuard.gate(
        location,
        gate.state.data,
        next: () => RouteGuard.evaluate(
          location,
          value,
          mode: RouteGuard.effectiveMode(
            preferences.state.data.interfaceMode,
            flags.kidsMode,
          ),
          onboarded: onboarding.state.data,
          pendingLink: pending.location,
        ),
      );
      if (target != null && target == pending.location) pending.location = null;
      return target;
    },
    routes: [
      ..._rootRoutes(rootKey, flags),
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

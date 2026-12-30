part of '../app_router.dart';

/// Support, notification and privacy screens, each behind its own flag.
List<RouteBase> _helpAndAccountRoutes(
  GlobalKey<NavigatorState> root,
  FeatureFlags flags,
) => [
  if (flags.supportV1) ...[
    _screen(
      AppRoute.support,
      'UX-PUBLIC-011',
      (_) => const SupportScreen(),
      parent: root,
    ),
    _screen(
      AppRoute.supportNew,
      'UX-PUBLIC-011-NEW',
      (_) => const NewTicketScreen(),
      parent: root,
    ),
    _screen(
      '/support/tickets/:ticketId',
      'UX-PUBLIC-011-TICKET',
      (s) => TicketScreen(ticketId: s.pathParameters['ticketId']!),
      parent: root,
    ),
  ],
  if (flags.notificationsV1) ...[
    _screen(
      AppRoute.notifications,
      'UX-LEARNER-030',
      (_) => const NotificationsScreen(),
      parent: root,
    ),
    _screen(
      AppRoute.notificationSettings,
      // No approved screen id yet, and route names must be unique.
      'NOTIFICATION-PREFERENCES',
      (_) => const NotificationSettingsScreen(),
      parent: root,
    ),
  ],
  if (flags.privacySettingsV1) ...[
    // No approved screen ids yet.
    _screen(
      AppRoute.permissions,
      'DEVICE-PERMISSIONS',
      (_) => const PermissionsScreen(),
      parent: root,
    ),
    _screen(
      AppRoute.privacy,
      'PRIVACY-DATA',
      (_) => const PrivacyScreen(),
      parent: root,
    ),
  ],
];

part of '../app_router.dart';

/// Full-screen and pushed routes outside the tab shells.
List<RouteBase> _rootRoutes(GlobalKey<NavigatorState> root) => [
  _screen(
    AppRoute.splash,
    'UX-MOBILE-000',
    (_) => const _PendingScreen('UX-MOBILE-000'),
  ),
  _screen(
    AppRoute.auth,
    'UX-MOBILE-001',
    (_) => const _PendingScreen('UX-MOBILE-001'),
  ),
  _screen(
    AppRoute.register,
    'UX-AUTH-001',
    (_) => const _PendingScreen('UX-AUTH-001'),
  ),
  _screen(
    AppRoute.verify,
    'UX-AUTH-001-OTP',
    (_) => const _PendingScreen('UX-AUTH-001-OTP'),
  ),
  _screen(
    '/lesson/:id/classroom',
    'UX-MOBILE-003',
    (_) => const _PendingScreen('UX-MOBILE-003'),
    parent: root,
  ),
  _screen(
    '/exam/:attemptId',
    'UX-MOBILE-007',
    (_) => const _PendingScreen('UX-MOBILE-007'),
    parent: root,
  ),
  _screen(
    '/profiles/teacher/:id',
    'UX-MOBILE-017',
    (_) => const _PendingScreen('UX-MOBILE-017'),
    parent: root,
  ),
  _screen(
    AppRoute.appStyle,
    'UX-MOBILE-012',
    (_) => const _PendingScreen('UX-MOBILE-012'),
    parent: root,
  ),
  _screen(
    AppRoute.region,
    'UX-GLOB-017',
    (_) => const _PendingScreen('UX-GLOB-017'),
    parent: root,
  ),
  _screen(
    '/web/:destination',
    'WEB-FALLBACK',
    (s) => WebFallbackScreen(
      destination: WebDestination.parse(s.pathParameters['destination']),
    ),
    parent: root,
  ),
];

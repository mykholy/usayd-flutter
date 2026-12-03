part of '../app_router.dart';

/// Professional learner tabs: Today · Memory · Lessons · Challenges · Account.
StatefulShellRoute _learnerShell() => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) =>
      TabShell(shell: shell, kind: ShellKind.learner),
  branches: [
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.home,
          'UX-MOBILE-002',
          (_) => const _PendingScreen('UX-MOBILE-002'),
        ),
        _screen(
          AppRoute.coach,
          'UX-MOBILE-006',
          (_) => const _PendingScreen('UX-MOBILE-006'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.memory,
          'UX-MOBILE-005',
          (_) => const _PendingScreen('UX-MOBILE-005'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.schedule,
          'UX-MOBILE-004',
          (_) => const _PendingScreen('UX-MOBILE-004'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.competition,
          'UX-MOBILE-008',
          (_) => const _PendingScreen('UX-MOBILE-008'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.settings,
          'UX-MOBILE-011',
          (_) => const _PendingScreen('UX-MOBILE-011'),
        ),
      ],
    ),
  ],
);

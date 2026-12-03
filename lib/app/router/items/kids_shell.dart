part of '../app_router.dart';

/// Kids tabs: Mission · My path · My stars · Me.
StatefulShellRoute _kidsShell() => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) =>
      TabShell(shell: shell, kind: ShellKind.kids),
  branches: [
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.kidsToday,
          'UX-MOBILE-K02',
          (_) => const _PendingScreen('UX-MOBILE-K02'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.kidsPath,
          'UX-MOBILE-K05',
          (_) => const _PendingScreen('UX-MOBILE-K05'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.kidsStars,
          'UX-MOBILE-K08',
          (_) => const _PendingScreen('UX-MOBILE-K08'),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.kidsMe,
          'UX-MOBILE-K11',
          (_) => const _PendingScreen('UX-MOBILE-K11'),
        ),
      ],
    ),
  ],
);

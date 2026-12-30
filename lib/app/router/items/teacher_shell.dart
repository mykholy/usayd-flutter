part of '../app_router.dart';

/// Teacher tabs: Today · Reports · Account.
StatefulShellRoute _teacherShell() => StatefulShellRoute.indexedStack(
  builder: (context, state, shell) =>
      TabShell(shell: shell, kind: ShellKind.teacher),
  branches: [
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.teacher,
          'UX-MOBILE-009',
          (_) => const TeacherTodayScreen(),
        ),
      ],
    ),
    StatefulShellBranch(
      initialLocation: AppRoute.teacherReportDue,
      routes: [
        _screen(
          '/teacher/report/:lessonId',
          'UX-MOBILE-010',
          (s) => TeacherReportScreen(
            // A new address after a lesson reads the draft again.
            key: ValueKey(s.uri.toString()),
            lessonId: s.pathParameters['lessonId']!,
          ),
        ),
      ],
    ),
    StatefulShellBranch(
      routes: [
        _screen(
          AppRoute.teacherSettings,
          'UX-MOBILE-011-teacher',
          (_) => const AccountScreen(),
        ),
      ],
    ),
  ],
);

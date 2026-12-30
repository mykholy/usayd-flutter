import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';
import 'package:usayd_flutter/features/teacher_classroom/presentation/teacher_classroom_screen.dart';

import '../../helpers/test_harness.dart';

GoRouter _router(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(UsaydMobileScaffold).first));

Future<void> _go(WidgetTester tester, String route) async {
  _router(tester).go(route);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Finder _inDialog(String text) =>
    find.descendant(of: find.byType(ConfirmDialog), matching: find.text(text));

Future<void> _teacher(
  WidgetTester tester, {
  FeatureFlags flags = const FeatureFlags.designPreview(),
}) => TestHarness.pumpApp(
  tester,
  locale: AppLocale.en,
  role: 'teacher',
  flags: flags,
);

Future<void> _markAndNote(WidgetTester tester) async {
  await _tap(tester, find.byKey(const ValueKey('ayah-3')));
  await _tap(tester, find.byKey(const ValueKey('mark-tajweed')));
  await tester.enterText(find.byType(EditableText).first, 'Good pace');
}

void main() {
  testWidgets('mark, end, then the report is filled in', (tester) async {
    await _teacher(tester);
    // The report was open before the lesson, as it can be for a teacher.
    await _go(tester, AppRoute.teacherReport('lesson-b'));
    await _go(tester, AppRoute.teacher);
    await _tap(tester, find.text('Start'));
    expect(find.byType(TeacherClassroomScreen), findsOneWidget);
    await _markAndNote(tester);
    await _tap(tester, find.text('End lesson').last);
    await _tap(tester, _inDialog('End lesson'));

    expect(find.byType(TeacherClassroomScreen), findsNothing);
    expect(find.textContaining('Good pace'), findsOneWidget);
    expect(
      find.textContaining('Tajweed: Surah Al-Mulk, ayah 3'),
      findsOneWidget,
    );
    final draft = await sl<TeacherRepository>().loadReport('lesson-b');
    expect(draft.segments.single.result, SegmentResult.strengthen);
    expect(draft.attendance, isNull);
  });

  testWidgets('a removed mark and a cancelled end change nothing', (
    tester,
  ) async {
    await _teacher(tester);
    await _tap(tester, find.text('Start'));
    await _markAndNote(tester);
    await _tap(tester, find.text('Remove'));
    expect(find.text('None yet'), findsOneWidget);
    await _tap(tester, find.text('End lesson').last);
    await _tap(tester, find.text('Cancel'));
    expect(find.byType(TeacherClassroomScreen), findsOneWidget);
    final draft = await sl<TeacherRepository>().loadReport('lesson-b');
    expect(draft.note, isEmpty);
    expect(draft.segments.single.result, isNull);
  });

  testWidgets('a failed save keeps the lesson and its marks', (tester) async {
    await _teacher(tester);
    await _tap(tester, find.text('Start'));
    await _markAndNote(tester);
    sl<FixtureScenario>().value = FixtureState.offline;
    await _tap(tester, find.text('End lesson').last);
    await _tap(tester, _inDialog('End lesson'));
    expect(find.byType(TeacherClassroomScreen), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('back asks first', (tester) async {
    await _teacher(tester);
    await _tap(tester, find.text('Start'));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.textContaining('will be lost'), findsOneWidget);
  });

  testWidgets('with the flag off Start opens the web page', (tester) async {
    await _teacher(tester, flags: const FeatureFlags());
    await _tap(tester, find.text('Start'));
    expect(find.byType(TeacherClassroomScreen), findsNothing);
  });

  testWidgets('a learner cannot open it', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.teacherLive('lesson-b'));
    expect(find.byType(TeacherClassroomScreen), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    for (final size in [
      ScreenBreakpoint.compactPhone,
      ScreenBreakpoint.tablet,
    ]) {
      testWidgets('Arabic ${theme.name} ${size.name}, large text', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await TestHarness.pumpApp(
          tester,
          role: 'teacher',
          themeMode: theme,
          breakpoint: size,
        );
        final errors = <FlutterErrorDetails>[];
        final old = FlutterError.onError;
        FlutterError.onError = errors.add;
        await _go(tester, AppRoute.teacherLive('lesson-b'));
        FlutterError.onError = old;
        for (final e in errors) {
          debugPrint('DBG $e');
        }
        expect(errors, isEmpty);
      });
    }
  }
}

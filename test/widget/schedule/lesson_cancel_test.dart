import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_lesson_change_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/schedule/data/datasources/lesson_change_remote_data_source.dart';

import '../../helpers/test_harness.dart';

Future<FixtureLessonChangeDataSource> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  bool flag = true,
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  if (!flag) {
    await sl.unregister<FeatureFlags>();
    sl.registerSingleton<FeatureFlags>(const FeatureFlags());
  }
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.schedule);
  await tester.pumpAndSettle();
  return sl<LessonChangeRemoteDataSource>() as FixtureLessonChangeDataSource;
}

Future<void> _manage(
  WidgetTester tester, {
  bool last = false,
  String label = 'Manage lesson',
}) async {
  final link = last ? find.text(label).last : find.text(label).first;
  // Mid-screen, clear of the bottom bar.
  await Scrollable.ensureVisible(tester.element(link), alignment: 0.4);
  await tester.pumpAndSettle();
  await tester.tap(link);
  await tester.pumpAndSettle();
}

Future<void> _startCancel(WidgetTester tester, {bool last = false}) async {
  await _manage(tester, last: last);
  await tester.tap(find.byKey(const ValueKey('manage-cancel')));
  await tester.pumpAndSettle();
}

void main() {
  group('the Manage link', () {
    testWidgets('is off with the flag, so Schedule is unchanged', (t) async {
      await _open(t, flag: false);
      expect(find.text('Manage lesson'), findsNothing);
      expect(find.text('Join lesson'), findsWidgets);
    });

    testWidgets('shows on every upcoming lesson with the flag', (t) async {
      await _open(t);
      expect(find.text('Manage lesson'), findsWidgets);
    });
  });

  group('cancel', () {
    testWidgets('late: the server says the credit is used', (t) async {
      final data = await _open(t);
      await _startCancel(t);
      expect(find.text('Cancel this lesson?'), findsOneWidget);
      expect(find.text('The lesson credit is used'), findsOneWidget);
      expect(find.text("This can't be undone."), findsOneWidget);
      expect(data.changes.cancelled, isEmpty);
    });

    testWidgets('in time: the credit comes back, then it is cancelled', (
      t,
    ) async {
      final data = await _open(t);
      await _startCancel(t, last: true);
      expect(find.text('Your credit comes back'), findsOneWidget);
      await t.tap(find.text('Cancel the lesson'));
      await t.pumpAndSettle();
      expect(
        find.text('Lesson cancelled. Your credit was returned.'),
        findsOneWidget,
      );
      expect(find.text('Book again'), findsOneWidget);
      expect(data.changes.cancelled, hasLength(1));
    });

    testWidgets('keep the lesson: nothing is cancelled', (t) async {
      final data = await _open(t);
      await _startCancel(t);
      await t.tap(find.text('Keep the lesson'));
      await t.pumpAndSettle();
      expect(find.text('Manage this lesson'), findsOneWidget);
      expect(data.changes.cancelled, isEmpty);
    });

    testWidgets('outcome changed: the new outcome must be confirmed', (
      t,
    ) async {
      final data = await _open(t);
      await _startCancel(t);
      data.outcomeChangesOnConfirm = true;
      await t.tap(find.text('Cancel the lesson'));
      await t.pumpAndSettle();
      expect(
        find.text(
          'The outcome changed since you opened this. Please read it again.',
        ),
        findsOneWidget,
      );
      expect(data.changes.cancelled, isEmpty);
      expect(find.text('Confirm'), findsOneWidget);
      await t.tap(find.text('Confirm'));
      await t.pumpAndSettle();
      await t.tap(find.text('Cancel the lesson'));
      await t.pumpAndSettle();
      expect(data.changes.cancelled, hasLength(1));
    });

    testWidgets('a failure changes nothing and can be retried', (t) async {
      final data = await _open(t);
      await _startCancel(t);
      sl<FixtureScenario>().value = FixtureState.offline;
      await t.tap(find.text('Cancel the lesson'));
      await t.pumpAndSettle();
      expect(
        find.text("We couldn't cancel the lesson. Nothing changed."),
        findsOneWidget,
      );
      expect(data.changes.cancelled, isEmpty);
      sl<FixtureScenario>().value = FixtureState.data;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(data.changes.cancelled, hasLength(1));
    });

    testWidgets('a cancelled lesson leaves Upcoming', (t) async {
      final data = await _open(t);
      final before = find.text('Manage lesson').evaluate().length;
      await _startCancel(t, last: true);
      await t.tap(find.text('Cancel the lesson'));
      await t.pumpAndSettle();
      await t.tap(find.text('Close'));
      await t.pumpAndSettle();
      expect(data.changes.cancelled, hasLength(1));
      expect(find.text('Manage lesson').evaluate().length, before - 1);
    });
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await _open(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _manage(t);
      await t.tap(find.byKey(const ValueKey('manage-cancel')));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _open(t, locale: AppLocale.ar);
      await _manage(t, label: 'إدارة الحصة');
      expect(find.text('إدارة هذه الحصة'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('manage-cancel')));
      await t.pumpAndSettle();
      expect(find.text('إلغاء هذه الحصة؟'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

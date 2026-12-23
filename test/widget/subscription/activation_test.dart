import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_activation_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/activation_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/activation_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/lesson_calendar.dart';
import 'package:usayd_flutter/features/subscription/presentation/activation_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/schedule_builder_screen.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

FixtureActivationDataSource get _data =>
    sl<ActivationRemoteDataSource>() as FixtureActivationDataSource;
FixtureLessonCalendar get _calendar =>
    sl<LessonCalendar>() as FixtureLessonCalendar;

Future<void> _open(
  WidgetTester t, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  void Function()? configure,
}) async {
  await TestHarness.pumpApp(t, locale: locale, mode: mode);
  configure?.call();
  GoRouter.of(
    t.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.subscribeWelcome);
  await t.pumpAndSettle();
}

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

final _lessons = find.byKey(const ValueKey('activation-lessons'));
final _addAll = find.byKey(const ValueKey('activation-add-all'));
final _note = find.byKey(const ValueKey('activation-calendar-note'));

void main() {
  group('every time was booked', () {
    testWidgets('the welcome shows what the server made', (t) async {
      await _open(t);
      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(find.text('Steady plan · Monthly'), findsOneWidget);
      expect(find.textContaining('Renews on'), findsOneWidget);
      expect(find.text('8 lessons added to your account'), findsOneWidget);
      expect(find.text('Your first lesson is in 2 days'), findsOneWidget);
      expect(find.byKey(const ValueKey('activation-celebrate')), findsOne);
      for (var i = 1; i <= 8; i++) {
        await t.ensureVisible(find.byKey(ValueKey('activation-lesson-bl-$i')));
        expect(find.byKey(ValueKey('activation-lesson-bl-$i')), findsOne);
      }
      expect(find.byKey(const ValueKey('activation-book')), findsNothing);
    });

    testWidgets('auto-renew off shows the end date', (t) async {
      await _open(t, configure: () => _data.autoRenew = false);
      expect(find.textContaining('Ends on'), findsOneWidget);
      expect(find.textContaining('Renews on'), findsNothing);
    });

    testWidgets('Receipt opens My subscription', (t) async {
      await _open(t);
      await _tap(t, find.byKey(const ValueKey('activation-receipt')));
      expect(find.text('My subscription'), findsWidgets);
    });
  });

  group('some times were lost', () {
    testWidgets('the booked ones, the rest, and credits safe', (t) async {
      await _open(
        t,
        configure: () => _data.outcome = ActivationOutcome.partial,
      );
      expect(
        find.text('3 lessons still to book. Your credits are safe.'),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('activation-lesson-bl-5')), findsOne);
      expect(
        find.byKey(const ValueKey('activation-lesson-bl-6')),
        findsNothing,
      );
    });

    testWidgets('Book them opens the schedule with the teacher', (t) async {
      await _open(
        t,
        configure: () => _data.outcome = ActivationOutcome.partial,
      );
      await _tap(t, find.byKey(const ValueKey('activation-book')));
      expect(find.byType(ScheduleBuilderScreen), findsOneWidget);
      expect(sl<SubscribeDraft>().teacherId, 'teacher-1');
    });
  });

  group('credits first', () {
    testWidgets('no dates, and Book your first lesson', (t) async {
      await _open(
        t,
        configure: () => _data.outcome = ActivationOutcome.creditsFirst,
      );
      expect(
        find.byKey(const ValueKey('activation-credits-first')),
        findsOneWidget,
      );
      expect(_lessons, findsNothing);
      expect(find.textContaining('Your first lesson is'), findsNothing);
      await _tap(t, find.byKey(const ValueKey('activation-book')));
      expect(find.byType(ScheduleBuilderScreen), findsOneWidget);
    });
  });

  group('still processing', () {
    testWidgets('says so and settles on Retry', (t) async {
      await _open(t, configure: () => _data.processingReads = 1);
      expect(find.text('Setting up your lessons…'), findsOneWidget);
      expect(find.byKey(const ValueKey('activation-lessons')), findsNothing);
      await _tap(t, find.byKey(const ValueKey('activation-retry')));
      expect(find.text('Setting up your lessons…'), findsNothing);
      expect(_lessons, findsOneWidget);
    });

    testWidgets('a failed read is not blank and can be retried', (t) async {
      await _open(
        t,
        configure: () => sl<FixtureScenario>().value = FixtureState.offline,
      );
      expect(find.text('Retry'), findsWidgets);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, find.text('Retry').first);
      expect(_lessons, findsOneWidget);
    });
  });

  group('calendar', () {
    testWidgets('granted: add all puts every lesson in', (t) async {
      await _open(t);
      await _tap(t, _addAll);
      expect(_calendar.added, hasLength(8));
      expect(find.text('The lessons are in your calendar.'), findsOneWidget);
      expect(find.textContaining('In your calendar'), findsNWidgets(8));
    });

    testWidgets('granted: one lesson only', (t) async {
      await _open(t);
      await _tap(t, find.byKey(const ValueKey('activation-add-bl-3')));
      expect(_calendar.added, {'bl-3'});
      expect(find.textContaining('In your calendar'), findsOneWidget);
    });

    testWidgets('denied: a note, nothing added, and the settings', (t) async {
      await _open(t, configure: () => _calendar.allowed = false);
      await _tap(t, _addAll);
      expect(_calendar.added, isEmpty);
      expect(find.textContaining('Calendar access is off'), findsOneWidget);
      expect(find.textContaining('In your calendar'), findsNothing);
      await _tap(t, find.byKey(const ValueKey('activation-open-settings')));
      expect(_calendar.settingsOpened, 1);
    });

    testWidgets('a calendar that fails says nothing was added', (t) async {
      await _open(t, configure: () => _calendar.broken = true);
      await _tap(t, _addAll);
      expect(find.textContaining('Nothing was added'), findsOneWidget);
      expect(_note, findsOneWidget);
    });
  });

  group('who and how', () {
    testWidgets('Kids never see it', (t) async {
      await _open(t, mode: InterfaceMode.kids);
      expect(find.byType(ActivationScreen), findsNothing);
    });

    testWidgets('Check payment opens it from My subscription', (t) async {
      await TestHarness.pumpApp(t, locale: AppLocale.en);
      (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status =
          BillingStatus.pendingPayment;
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await t.pumpAndSettle();
      await _tap(t, find.byKey(const ValueKey('billing-status-action')));
      expect(find.byType(ActivationScreen), findsOneWidget);
    });

    testWidgets('large text does not overflow', (t) async {
      await _open(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _tap(t, _addAll);
      expect(t.takeException(), isNull);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _open(t, locale: AppLocale.ar);
      expect(find.text('تم اشتراكك'), findsWidgets);
      expect(find.text('حصتك الأولى بعد يومين'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

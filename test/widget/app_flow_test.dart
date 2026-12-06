import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';

import '../helpers/test_harness.dart';

BuildContext _ctx(WidgetTester t) =>
    t.element(find.byType(UsaydMobileScaffold).first);

Future<void> _go(WidgetTester tester, String location) async {
  GoRouter.of(_ctx(tester)).go(location);
  await tester.pumpAndSettle();
}

Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

/// The page's vertical scroll (the plan/teacher rails scroll horizontally).
final _page = find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

void main() {
  testWidgets('signed out: phone is the default; sign-in lands on Today', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, role: null, locale: AppLocale.en);
    expect(_screen('UX-MOBILE-001'), findsOneWidget);
    expect(find.byType(PhoneField), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(PhoneField),
        matching: find.byType(EditableText),
      ),
      '0501234567',
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'secret');
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-002'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('demo account: Egypt +20 stays picked and signs in', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, role: null, locale: AppLocale.en);
    await tester.tap(find.text('+966'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'Egypt');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intl_country_EG_key')));
    await tester.pumpAndSettle();
    final phone = find.descendant(
      of: find.byType(PhoneField),
      matching: find.byType(EditableText),
    );
    await tester.enterText(phone, '1069103550');
    await tester.pumpAndSettle();
    // Focusing the number used to rebuild the field and reset it to +966.
    expect(find.text('+20'), findsOneWidget);
    expect(find.text('+966'), findsNothing);
    // A wrong password shows an error and rebuilds the form: the country
    // must stay Egypt (it used to jump back to +966).
    await tester.enterText(find.byType(TextField).last, 'nope');
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-001'), findsOneWidget);
    expect(find.text('+20'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-002'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  // 09:00 UTC = noon Riyadh, hours before the 19:00 sample lesson.
  final morning = FixedClock(DateTime.utc(2026, 12, 1, 9));
  const joinNote = 'The button works ten minutes before the lesson.';

  testWidgets('slide to join: outside the window it says why on screen', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, clock: morning);
    final slide = tester.widget<SlideToConfirm>(find.byType(SlideToConfirm));
    expect(slide.disabledReason, joinNote);
    expect(find.text(joinNote), findsOneWidget);
  });

  testWidgets('dev “lesson starting now” opens the join window', (
    tester,
  ) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      clock: morning,
      lessonNow: true,
    );
    final slide = tester.widget<SlideToConfirm>(find.byType(SlideToConfirm));
    expect(slide.disabledReason, isNull);
    expect(find.text(joinNote), findsNothing);
  });

  testWidgets('lessons: Join is locked until the window and says when', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, clock: morning);
    await _go(tester, AppRoute.schedule);
    final joins = tester.widgetList<UsaydButton>(
      find.widgetWithText(UsaydButton, 'Join lesson'),
    );
    expect(joins, hasLength(3));
    expect(joins.every((b) => b.disabledReason != null), isTrue);
    expect(find.textContaining('Opens at 6:50'), findsNWidgets(3));
    expect(find.text('Open now'), findsNothing);
  });

  testWidgets('lessons: inside the window Join lesson opens the classroom', (
    tester,
  ) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      clock: morning,
      lessonNow: true,
    );
    await _go(tester, AppRoute.schedule);
    expect(find.text('Open now'), findsOneWidget);
    final join = find.widgetWithText(UsaydButton, 'Join lesson').first;
    expect(tester.widget<UsaydButton>(join).disabledReason, isNull);
    await tester.ensureVisible(join);
    await tester.pumpAndSettle();
    await tester.tap(join);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-003'), findsOneWidget);
  });

  testWidgets('lessons: past tab shows completed and cancelled, no Join', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, clock: morning);
    await _go(tester, AppRoute.schedule);
    await tester.tap(find.text('Past'));
    await tester.pumpAndSettle();
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Join lesson'), findsNothing);
  });

  testWidgets('featured teacher → profile (UX-MOBILE-017), a11y', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    final view = find.text('View profile').first;
    await tester.scrollUntilVisible(view, 300, scrollable: _page);
    await tester.pumpAndSettle();
    await tester.tap(view);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-017'), findsOneWidget);
    expect(find.text('عبد الرحمن السيد'), findsWidgets);
    expect(find.text('Credentials'), findsOneWidget);
    expect(
      find.text('Book a level assessment with this teacher'),
      findsOneWidget,
    );
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    expect(tester.takeException(), isNull);
    handle.dispose();
  });

  testWidgets('teacher profile at text scale 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    final view = find.text('View profile').first;
    await tester.scrollUntilVisible(view, 300, scrollable: _page);
    await tester.pumpAndSettle();
    await tester.tap(view);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-017'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('“All plans” and “All teachers” open the list screens', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    final plans = find.text('All plans');
    await tester.scrollUntilVisible(plans, 300, scrollable: _page);
    await tester.tap(plans);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-018'), findsOneWidget);
    expect(find.text('Change your plan'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final teachers = find.text('All teachers');
    await tester.scrollUntilVisible(teachers, 300, scrollable: _page);
    await tester.tap(teachers);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-016'), findsOneWidget);
    expect(find.text('View profile'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home “Fiqh consultation” opens the teacher list', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    final book = find.text('Book a consultation');
    await tester.scrollUntilVisible(book, 300, scrollable: _page);
    await tester.tap(book);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-019'), findsOneWidget);
    expect(find.text('Choose'), findsWidgets);
    expect(find.textContaining('From'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('list screens at text scale 2.0', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    for (final route in [
      AppRoute.plans,
      AppRoute.teachers,
      AppRoute.consultation,
      AppRoute.consultationBook('teacher-1'),
      AppRoute.consultationMine,
    ]) {
      await _go(tester, route);
      expect(tester.takeException(), isNull, reason: route);
    }
  });

  testWidgets('teacher profile without data shows TEACHER_NOT_FOUND', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.teacherProfile('unknown'));
    expect(_screen('UX-MOBILE-017'), findsOneWidget);
    expect(find.textContaining('TEACHER_NOT_FOUND'), findsOneWidget);
  });

  testWidgets('email sign-in is one tap away and lands on Today', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, role: null, locale: AppLocale.en);
    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'learner@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    await tester.ensureVisible(find.text('Sign in').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in').last);
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-002'), findsOneWidget);
    expect(find.text('Slide to join lesson'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  const learnerRoutes = {
    AppRoute.home: 'UX-MOBILE-002',
    AppRoute.memory: 'UX-MOBILE-005',
    AppRoute.schedule: 'UX-MOBILE-004',
    AppRoute.competition: 'UX-MOBILE-008',
    AppRoute.settings: 'UX-MOBILE-011',
    AppRoute.coach: 'UX-MOBILE-006',
    '/lesson/lesson-b1/classroom': 'UX-MOBILE-003',
    '/exam/attempt-sample': 'UX-MOBILE-007',
    AppRoute.appStyle: 'UX-MOBILE-012',
    AppRoute.region: 'UX-GLOB-017',
    AppRoute.plans: 'UX-MOBILE-018',
    AppRoute.teachers: 'UX-MOBILE-016',
    AppRoute.consultation: 'UX-MOBILE-019',
    AppRoute.consultationMine: 'UX-MOBILE-019-MINE',
    '/web/booking': 'UX-LEARNER-008',
  };

  for (final locale in AppLocale.values) {
    for (final theme in [ThemeMode.light, ThemeMode.dark]) {
      testWidgets(
        'learner (Professional) routes · ${locale.name} · ${theme.name}',
        (tester) async {
          await TestHarness.pumpApp(tester, locale: locale, themeMode: theme);
          for (final e in learnerRoutes.entries) {
            await _go(tester, e.key);
            expect(_screen(e.value), findsOneWidget, reason: e.key);
            expect(tester.takeException(), isNull, reason: e.key);
          }
        },
      );
    }
  }

  testWidgets('teacher routes and tabs', (tester) async {
    await TestHarness.pumpApp(tester, role: 'teacher', locale: AppLocale.en);
    expect(_screen('UX-MOBILE-009'), findsOneWidget);
    expect(find.text('Report: Learner A'), findsOneWidget);
    await tester.ensureVisible(find.text('Write'));
    await tester.tap(find.text('Write'));
    await tester.pumpAndSettle();
    expect(_screen('UX-MOBILE-010'), findsOneWidget);
    await _go(tester, AppRoute.teacherSettings);
    expect(_screen('UX-MOBILE-011'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Kids mode: four tabs; challenges unreachable', (tester) async {
    await TestHarness.pumpApp(
      tester,
      mode: InterfaceMode.kids,
      locale: AppLocale.en,
    );
    expect(_screen('UX-MOBILE-K02'), findsOneWidget);
    for (final e in {
      AppRoute.kidsPath: 'K05',
      AppRoute.kidsStars: 'K08',
      AppRoute.kidsMe: 'K11',
    }.entries) {
      await _go(tester, e.key);
      expect(_screen('UX-MOBILE-${e.value}'), findsOneWidget);
    }
    await _go(tester, AppRoute.competition);
    expect(
      _screen('UX-MOBILE-K02'),
      findsOneWidget,
      reason: 'mode never unlocks routes',
    );
    expect(tester.takeException(), isNull);
  });

  const stateTitles = {
    FixtureState.empty: 'Nothing here yet',
    FixtureState.error: 'We couldn’t load this',
    FixtureState.denied: 'This page isn’t available on your account',
    FixtureState.offline: 'You’re offline',
    FixtureState.success: 'Assalamu alaykum, يوسف',
  };
  for (final e in stateTitles.entries) {
    testWidgets('Today state: ${e.key.name}', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en, state: e.key);
      expect(find.text(e.value), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'denied on home offers Contact support (no request-access button)',
    (tester) async {
      await TestHarness.pumpApp(
        tester,
        locale: AppLocale.en,
        state: FixtureState.denied,
      );
      expect(find.text('Contact support'), findsOneWidget);
      expect(find.textContaining('Request access'), findsNothing);
    },
  );

  testWidgets('language switch keeps the lesson time (no shift)', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    expect(find.textContaining('7:00'), findsWidgets);
    sl<AppPreferencesCubit>().setLocale(AppLocale.ar);
    await tester.pumpAndSettle();
    expect(find.textContaining('٧:٠٠'), findsWidgets);
    expect(sl<AppPreferencesCubit>().state.data.timezone, 'Asia/Riyadh');
  });

  testWidgets(
    'text scale 2.0: Professional and Kids screens render without overflow',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      expect(tester.takeException(), isNull);
      sl<AppPreferencesCubit>().setInterfaceMode(InterfaceMode.kids);
      await tester.pumpAndSettle();
      await _go(tester, AppRoute.kidsToday);
      expect(tester.takeException(), isNull);
      await _go(tester, AppRoute.kidsPath);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('a11y guidelines on Today and Login', (tester) async {
    final handle = tester.ensureSemantics();
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    handle.dispose();
  });
}

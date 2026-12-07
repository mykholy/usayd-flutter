import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

final _page = find
    .byWidgetPredicate(
      (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
    )
    .first;

Future<void> _open(
  WidgetTester tester, {
  String plan = 'plan-essential',
  bool teacher = true,
  FixtureState state = FixtureState.data,
}) async {
  await TestHarness.pumpApp(tester, locale: AppLocale.en, state: state);
  sl<SubscribeDraft>()
    ..selection = SubscribeSelection(planId: plan, term: PlanTerm.monthly)
    ..teacherId = teacher ? 't1' : null;
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.subscribeSchedule);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(f, 200, scrollable: _page);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Finder _day(int weekday) => find.byKey(ValueKey('schedule-day-$weekday'));
Finder _rows() => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('schedule-lesson-'),
);
Finder _alts(int index) => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith('schedule-alt-$index-'),
);

UsaydButton _continue(WidgetTester tester) =>
    tester.widget<UsaydButton>(find.widgetWithText(UsaydButton, 'Continue'));

void main() {
  testWidgets('the plan decides how many days; the preview shows every date', (
    tester,
  ) async {
    await _open(tester, plan: 'plan-steady');
    expect(find.textContaining('Pick 2 days a week'), findsOneWidget);
    expect(_rows(), findsNothing);
    expect(_continue(tester).onPressed, isNull);

    await _tap(tester, _day(DateTime.monday));
    await _tap(tester, _day(DateTime.thursday));
    expect(find.text('Your first 8 lessons'), findsOneWidget);
    expect(find.textContaining('Teacher:'), findsWidgets);

    // A third day is refused and says why.
    await _tap(tester, _day(DateTime.saturday));
    expect(find.textContaining('2 lessons a week'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    await tester.scrollUntilVisible(
      find.text('Your first 8 lessons'),
      -200,
      scrollable: _page,
    );
  });

  testWidgets('a busy date is marked and swapped alone', (tester) async {
    await _open(tester); // 4 a month: one day a week
    await _tap(tester, _day(DateTime.monday));

    expect(find.text('Teacher busy'), findsWidgets);
    expect(_continue(tester).onPressed, isNull);
    final busy = find.text('Teacher busy').evaluate().length;

    // Swap the first busy date for the nearest free time.
    final first = _alts(0).evaluate().isNotEmpty ? 0 : 3;
    await _tap(tester, _alts(first).first);
    expect(find.text('Moved'), findsOneWidget);
    expect(find.text('Teacher busy').evaluate().length, busy - 1);
    expect(_rows(), findsNWidgets(4));
  });

  testWidgets('every busy date swapped: Continue saves the times', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, _day(DateTime.monday));
    while (find.text('Teacher busy').evaluate().isNotEmpty) {
      final alt = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key! as ValueKey<String>).value.startsWith('schedule-alt-'),
      );
      await _tap(tester, alt.first);
    }
    expect(_continue(tester).onPressed, isNotNull);
    await tester.tap(find.widgetWithText(UsaydButton, 'Continue'));
    await tester.pump();
    expect(find.text('Your times are saved.'), findsOneWidget);
    expect(sl<SubscribeDraft>().lessons, hasLength(4));
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('no room: the teacher is full, another teacher is offered', (
    tester,
  ) async {
    await _open(tester, state: FixtureState.empty);
    await _tap(tester, _day(DateTime.monday));
    expect(
      find.text('The teacher has no room for these times'),
      findsOneWidget,
    );
    expect(find.text('Choose another teacher'), findsOneWidget);
    expect(_continue(tester).onPressed, isNull);
  });

  testWidgets('without a teacher the learner is sent to choose one', (
    tester,
  ) async {
    await _open(tester, teacher: false);
    expect(find.text('Choose a teacher first'), findsOneWidget);
    expect(_day(DateTime.monday), findsNothing);
  });

  testWidgets('changing the zone recomputes the times and says so', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, _day(DateTime.monday));
    await _tap(
      tester,
      find.byKey(const ValueKey('schedule-zone-Africa/Cairo')),
    );
    expect(find.textContaining('recalculated for Cairo'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  for (final locale in [AppLocale.en, AppLocale.ar]) {
    testWidgets('text x2 at 360 px does not overflow · ${locale.name}', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        locale: locale,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      sl<SubscribeDraft>()
        ..selection = const SubscribeSelection(
          planId: 'plan-essential',
          term: PlanTerm.monthly,
        )
        ..teacherId = 't1';
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.subscribeSchedule);
      await tester.pumpAndSettle();
      await _tap(tester, _day(DateTime.monday));
      expect(tester.takeException(), isNull);
    });
  }
}

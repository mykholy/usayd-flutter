import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_subscription_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

class _Clock implements Clock {
  _Clock(this.now);

  DateTime now;

  @override
  DateTime nowUtc() => now;
}

final _starts = [
  for (var i = 0; i < 4; i++) DateTime.utc(2026, 12, 7 + i * 7, 16),
];

late _Clock _clock;

Future<FixtureSubscriptionDataSource> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
  Set<DateTime> taken = const {},
  bool checkout = true,
}) async {
  await TestHarness.pumpApp(
    tester,
    locale: locale,
    mode: mode,
    breakpoint: breakpoint,
  );
  final source =
      sl<SubscriptionRemoteDataSource>() as FixtureSubscriptionDataSource
        ..takenStarts.addAll(taken);
  _clock = _Clock(testClock.nowUtc());
  await sl.unregister<Clock>();
  sl.registerSingleton<Clock>(_clock);
  if (!checkout) {
    await sl.unregister<FeatureFlags>();
    sl.registerSingleton<FeatureFlags>(const FeatureFlags());
  }
  sl<SubscribeDraft>()
    ..selection = const SubscribeSelection(
      planId: 'plan-steady',
      term: PlanTerm.monthly,
    )
    ..teacherId = 't1'
    ..teacherName = 'Sample teacher'
    ..learnerZoneId = 'Asia/Riyadh'
    ..takenStarts = {}
    ..lessons = [
      for (var i = 0; i < _starts.length; i++)
        PlannedLesson(
          index: i,
          startUtc: _starts[i],
          learnerLocal: _starts[i],
          teacherLocal: _starts[i],
        ),
    ];
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.subscribeReview);
  await tester.pumpAndSettle();
  return source;
}

final _terms = find.byKey(const ValueKey('review-agree-terms'));
final _renewal = find.byKey(const ValueKey('review-agree-renewal'));
final _pay = find.widgetWithText(UsaydButton, 'Pay 349 SAR');

Future<void> _check(WidgetTester tester, Finder f) async {
  await tester.ensureVisible(f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('hold, quote, then Pay opens only after both agreements', (
    tester,
  ) async {
    await _open(tester);
    expect(find.textContaining('Your times are kept for'), findsOneWidget);
    expect(find.text('All 4 dates'), findsOneWidget);
    expect(find.text('Teacher: Sample teacher'), findsOneWidget);
    // A selection without a name shows the term, never the plan's id.
    expect(find.textContaining('plan-steady'), findsNothing);
    expect(find.byKey(const ValueKey('review-plan')), findsOneWidget);
    expect(find.text('Sold by Usayd Academy (sample)'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-total')), findsOneWidget);
    expect(find.text('VAT (included)'), findsOneWidget);

    expect(tester.widget<UsaydButton>(_pay).onPressed, isNull);
    await _check(tester, _terms);
    expect(tester.widget<UsaydButton>(_pay).onPressed, isNull);
    await _check(tester, _renewal);
    expect(tester.widget<UsaydButton>(_pay).onPressed, isNotNull);

    await _check(tester, _terms); // withdrawing closes Pay again
    expect(tester.widget<UsaydButton>(_pay).onPressed, isNull);
  });

  testWidgets('a partial hold lists the taken time and goes back', (
    tester,
  ) async {
    await _open(tester, taken: {_starts[1]});
    expect(find.text('Some times were taken'), findsOneWidget);
    expect(find.textContaining('14 Dec'), findsOneWidget);
    expect(find.text('Pick times again'), findsOneWidget);
    expect(_pay, findsNothing);
    expect(sl<SubscribeDraft>().takenStarts, {_starts[1]});
  });

  testWidgets('the hold runs out; Hold again keeps the same times', (
    tester,
  ) async {
    await _open(tester);
    _clock.now = _clock.now.add(const Duration(minutes: 11));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Your times were released'), findsOneWidget);
    expect(_pay, findsNothing);

    await tester.tap(find.text('Hold again'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Your times are kept for'), findsOneWidget);
    expect(find.text('Your times were released'), findsNothing);
  });

  testWidgets('checkout off: no price, no Pay, nothing held', (tester) async {
    final source = await _open(tester, checkout: false);
    expect(source.holdsMade, 0);
    expect(find.text('Available soon'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-total')), findsNothing);
    expect(find.textContaining('Pay'), findsNothing);
  });

  testWidgets('kids are sent home and never see a price or Pay', (
    tester,
  ) async {
    await _open(tester, mode: InterfaceMode.kids);
    expect(find.byKey(const ValueKey('review-total')), findsNothing);
    expect(find.textContaining('Pay'), findsNothing);
    expect(
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).routerDelegate.currentConfiguration.uri.path,
      AppRoute.kidsToday,
    );
  });

  for (final locale in [AppLocale.en, AppLocale.ar]) {
    testWidgets('text x2 at 360 px does not overflow · ${locale.name}', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(
        tester,
        locale: locale,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}

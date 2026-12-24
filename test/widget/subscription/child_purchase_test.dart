import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_subscription_data_source.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/subscription_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

/// USYD-783 · a guardian buys for a child, up to the server's quote (paying
/// is USYD-777).

late FixtureGuardianDataSource _guardian;
late FixtureSubscriptionDataSource _sales;

Future<void> _open(
  WidgetTester t, {
  String role = 'learner',
  bool minor = false,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
}) async {
  await TestHarness.pumpApp(
    t,
    role: role,
    minor: minor,
    locale: locale,
    breakpoint: breakpoint,
    beforeLaunch: () {
      _guardian = sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource;
      _sales =
          sl<SubscriptionRemoteDataSource>() as FixtureSubscriptionDataSource;
    },
  );
  await _go(t, AppRoute.plans);
}

Future<void> _go(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(UsaydMobileScaffold).first)).go(path);
  await t.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.tap(f);
  await t.pumpAndSettle();
}

ChoiceChip _chip(WidgetTester t, String key) => t.widget<ChoiceChip>(_key(key));

String? _chosen() => sl<SubscribeDraft>().forChild.state.data?.id;

/// The review step with the choices already made for whoever is picked.
Future<void> _review(WidgetTester t) async {
  final starts = [
    for (var i = 0; i < 4; i++) DateTime.utc(2027, 1, 4 + i * 7, 16),
  ];
  sl<SubscribeDraft>()
    ..selection = const SubscribeSelection(
      planId: 'plan-steady',
      term: PlanTerm.monthly,
    )
    ..teacherId = 't1'
    ..teacherName = 'Sample teacher'
    ..lessons = [
      for (var i = 0; i < starts.length; i++)
        PlannedLesson(
          index: i,
          startUtc: starts[i],
          learnerLocal: starts[i],
          teacherLocal: starts[i],
        ),
    ];
  await _go(t, AppRoute.subscribeReview);
}

final _change = find.widgetWithText(UsaydButton, 'Change your plan');

void main() {
  testWidgets('a guardian picks a child; a child without consent cannot be', (
    t,
  ) async {
    await _open(t);
    expect(_chip(t, 'switcher-self').selected, isTrue);
    expect(_chip(t, 'switcher-c2').onSelected, isNull);
    expect(
      find.text('Mariam needs your approval for lessons first.'),
      findsOneWidget,
    );
    expect(_change, findsOneWidget);

    await _tap(t, _key('switcher-c1'));
    expect(_chosen(), 'c1');
    expect(_chip(t, 'switcher-c1').selected, isTrue);
    // “Change your plan” and “Your plan” are the guardian's own subscription.
    expect(_change, findsNothing);

    await _tap(t, _key('switcher-self'));
    expect(_chosen(), isNull);
    expect(_change, findsOneWidget);
  });

  testWidgets('the plan sheet and the review say who it is for', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _go(t, AppRoute.plan('plan-steady'));
    expect(_key('plan-for-child'), findsOneWidget);
    expect(find.text('Your plan'), findsNothing);
    Navigator.of(t.element(_key('plan-for-child'))).pop();
    await t.pumpAndSettle();

    await _review(t);
    expect(_key('review-for-child'), findsOneWidget);
    expect(find.text('For Omar'), findsOneWidget);
    expect(find.byKey(const ValueKey('review-total')), findsOneWidget);
    expect(_sales.holdLearnerIds, ['c1']);
  });

  testWidgets('buying for myself sends no child', (t) async {
    await _open(t);
    await _review(t);
    expect(_key('review-for-child'), findsNothing);
    expect(_sales.holdLearnerIds, [null]);
  });

  testWidgets(
    'a consent withdrawn before review: no hold, a link to my children',
    (t) async {
      await _open(t);
      await _tap(t, _key('switcher-c1'));
      await _guardian.withdrawConsent('r-lessons');
      await _review(t);
      expect(_key('review-needsConsent'), findsOneWidget);
      expect(find.byKey(const ValueKey('review-total')), findsNothing);
      await _tap(t, find.widgetWithText(UsaydButton, 'My children'));
      expect(_key('family-consent-r-lessons'), findsOneWidget);
    },
  );

  testWidgets('a sheet opened by link drops a child who lost consent', (
    t,
  ) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _go(t, AppRoute.home);
    await _guardian.withdrawConsent('r-lessons');
    await _go(t, AppRoute.plan('plan-steady'));
    expect(_chosen(), isNull);
    expect(_key('plan-for-child'), findsNothing);
  });

  testWidgets('an open sheet follows the choice back to “myself”', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _go(t, AppRoute.plan('plan-steady'));
    expect(_key('plan-for-child'), findsOneWidget);
    sl<SubscribeDraft>().pickLearner(null);
    await t.pumpAndSettle();
    expect(_key('plan-for-child'), findsNothing);
  });

  testWidgets('a failed read never traps the guardian on a child', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _go(t, AppRoute.home);
    _guardian.failChildren = true;
    await _go(t, AppRoute.plans);
    expect(_key('switcher-retry'), findsOneWidget);
    expect(_chip(t, 'switcher-c1').selected, isTrue);
    expect(_key('switcher-c2'), findsNothing);
    await _tap(t, _key('switcher-self'));
    expect(_chosen(), isNull);

    _guardian.failChildren = false;
    await _tap(t, _key('switcher-retry'));
    expect(_key('switcher-c2'), findsOneWidget);
    expect(_key('switcher-retry'), findsNothing);
  });

  testWidgets('the next account starts with no child chosen', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    unawaited(sl<SessionCubit>().signOut());
    await t.pumpAndSettle();
    expect(_chosen(), isNull);
  });

  testWidgets('a child never sees the switcher', (t) async {
    await _open(t, minor: true);
    expect(_key('switcher-self'), findsNothing);
    expect(find.text('Buying for'), findsNothing);
  });

  testWidgets('Arabic on a small phone fits', (t) async {
    await _open(
      t,
      locale: AppLocale.ar,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    expect(_key('switcher-c1'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

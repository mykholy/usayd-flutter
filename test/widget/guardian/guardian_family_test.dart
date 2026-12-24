import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';

import '../../helpers/test_harness.dart';

/// USYD-783 · the guardian's children, their consents and withdrawing one.

late FixtureGuardianDataSource _source;

Future<void> _go(WidgetTester t, String path) async {
  GoRouter.of(t.element(find.byType(UsaydMobileScaffold).first)).go(path);
  await t.pumpAndSettle();
}

String _path(WidgetTester t) => GoRouter.of(
  t.element(find.byType(UsaydMobileScaffold).first),
).routerDelegate.currentConfiguration.uri.toString();

Future<void> _open(
  WidgetTester t, {
  String role = 'learner',
  bool minor = false,
  InterfaceMode mode = InterfaceMode.pro,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
  bool goToFamily = true,
}) async {
  await TestHarness.pumpApp(
    t,
    role: role,
    minor: minor,
    mode: mode,
    locale: locale,
    breakpoint: breakpoint,
    beforeLaunch: () {
      _source = sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource;
    },
  );
  if (goToFamily) await _go(t, AppRoute.guardianChildren);
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester t, String key) async {
  await t.ensureVisible(_key(key));
  await t.tap(_key(key));
  await t.pumpAndSettle();
}

Finder _in(String receipt, String text) => find.descendant(
  of: _key('family-consent-$receipt'),
  matching: find.text(text),
);

void main() {
  group('my children', () {
    testWidgets('lists each child with what was agreed', (t) async {
      await _open(t);
      expect(find.text('Omar'), findsOneWidget);
      expect(find.text('Mariam'), findsOneWidget);
      expect(_in('r-lessons', 'Allowed'), findsOneWidget);
      expect(_in('r-recording', 'Allowed'), findsOneWidget);
      expect(find.text('Nothing agreed yet.'), findsOneWidget);
    });

    testWidgets('a failed read can be retried', (t) async {
      await _open(t, goToFamily: false);
      sl<FixtureScenario>().value = FixtureState.error;
      await _go(t, AppRoute.guardianChildren);
      expect(_key('family-failed'), findsOneWidget);
      sl<FixtureScenario>().value = FixtureState.data;
      await t.tap(find.text('Retry'));
      await t.pumpAndSettle();
      expect(find.text('Omar'), findsOneWidget);
    });

    testWidgets('no linked children says so', (t) async {
      await _open(t, goToFamily: false);
      sl<FixtureScenario>().value = FixtureState.empty;
      await _go(t, AppRoute.guardianChildren);
      expect(_key('family-empty'), findsOneWidget);
    });
  });

  group('withdrawing', () {
    testWidgets('explains first and sends nothing yet', (t) async {
      await _open(t);
      await _tap(t, 'family-withdraw-r-recording');
      expect(
        find.text('Omar will no longer be covered by “Recording lessons”.'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (w) => w is ContentSlot && w.slotKey == 'guardian.withdraw_impact',
        ),
        findsOneWidget,
      );
      expect(_source.withdrawn, isEmpty);
    });

    testWidgets('keeping it goes back and sends nothing', (t) async {
      await _open(t);
      await _tap(t, 'family-withdraw-r-recording');
      await _tap(t, 'withdraw-keep');
      expect(_in('r-recording', 'Allowed'), findsOneWidget);
      expect(_source.withdrawn, isEmpty);
    });

    testWidgets('system back closes the explanation, not the screen', (
      t,
    ) async {
      await _open(t);
      await _tap(t, 'family-withdraw-r-recording');
      await t.binding.handlePopRoute();
      await t.pumpAndSettle();
      expect(_path(t), AppRoute.guardianChildren);
      expect(_key('withdraw-explain'), findsNothing);
      expect(find.text('Omar'), findsOneWidget);
      expect(_source.withdrawn, isEmpty);
    });

    testWidgets('confirming withdraws that consent only', (t) async {
      await _open(t);
      await _tap(t, 'family-withdraw-r-recording');
      await _tap(t, 'withdraw-confirm');
      expect(_key('withdraw-done'), findsOneWidget);
      expect(_source.withdrawn, ['r-recording']);
      await _tap(t, 'withdraw-close');
      expect(_in('r-recording', 'Withdrawn'), findsOneWidget);
      expect(_in('r-lessons', 'Allowed'), findsOneWidget);
      expect(_key('family-withdraw-r-recording'), findsNothing);
      expect(_key('family-withdraw-r-lessons'), findsOneWidget);
    });

    testWidgets('a failure says so and can be tried again', (t) async {
      await _open(t);
      await _tap(t, 'family-withdraw-r-recording');
      sl<FixtureScenario>().value = FixtureState.error;
      await _tap(t, 'withdraw-confirm');
      expect(_key('withdraw-failed'), findsOneWidget);
      expect(_source.withdrawn, isEmpty);
      sl<FixtureScenario>().value = FixtureState.data;
      await _tap(t, 'withdraw-retry');
      await _tap(t, 'withdraw-confirm');
      expect(_source.withdrawn, ['r-recording']);
    });
  });

  group('who can open it', () {
    testWidgets('an adult finds it under Profile and settings', (t) async {
      await _open(t, goToFamily: false);
      await _go(t, AppRoute.settings);
      await _tap(t, 'account-family');
      expect(find.text('Omar'), findsOneWidget);
    });

    for (final (name, role, mode, minor) in [
      ('a Kids profile', 'learner', InterfaceMode.kids, false),
      ('a minor in limited mode', 'learner', InterfaceMode.pro, true),
      ('a teacher', 'teacher', InterfaceMode.pro, false),
    ]) {
      testWidgets('$name has no row and is sent home', (t) async {
        await _open(t, role: role, mode: mode, minor: minor, goToFamily: false);
        await _go(t, AppRoute.settings);
        expect(_key('account-family'), findsNothing);
        await _go(t, AppRoute.guardianChildren);
        expect(_path(t), isNot(contains('guardian')));
        expect(find.text('Omar'), findsNothing);
      });
    }
  });

  for (final locale in AppLocale.values) {
    testWidgets('text x2 at 360 px does not overflow · ${locale.name}', (
      t,
    ) async {
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(t, locale: locale, breakpoint: ScreenBreakpoint.compactPhone);
      expect(t.takeException(), isNull);
      await _tap(t, 'family-withdraw-r-recording');
      expect(t.takeException(), isNull);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_revision_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/revision/data/datasources/revision_remote_data_source.dart';
import 'package:usayd_flutter/features/revision/presentation/revision_screen.dart';

import '../../helpers/test_harness.dart';

FixtureRevisionDataSource get _server =>
    sl<RevisionRemoteDataSource>() as FixtureRevisionDataSource;

Future<void> _open(WidgetTester tester) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.web(WebDestination.revision));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('rate each task, then the summary', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    expect(find.text('Task 1 of 2'), findsOneWidget);
    await _tap(tester, find.text('Done'));
    expect(_server.keys, isEmpty);
    for (final rating in ['strong', 'weak']) {
      await _tap(tester, find.byKey(ValueKey('rate-$rating')));
      await _tap(tester, find.text('Done'));
    }
    expect(find.text('Today’s revision is done'), findsOneWidget);
    expect(_server.keys.toSet(), hasLength(2));
  });

  testWidgets('a retry reuses the key and keeps the rating', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.byKey(const ValueKey('rate-ok')));
    sl<FixtureScenario>().value = FixtureState.offline;
    await _tap(tester, find.text('Done'));
    await _tap(tester, find.text('Done'));
    expect(_server.keys, hasLength(2));
    expect(_server.keys.toSet(), hasLength(1));
    expect(find.text('Not saved. Try again.'), findsOneWidget);
  });

  testWidgets('with the flag off the web page stays', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(RevisionScreen), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Kids, ${theme.name}, large text on a small phone', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        mode: InterfaceMode.kids,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _open(tester);
      expect(find.byType(RevisionScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}

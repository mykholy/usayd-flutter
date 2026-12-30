import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_appeal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/competition/data/datasources/appeal_remote_data_source.dart';
import 'package:usayd_flutter/features/competition/presentation/appeal_screen.dart';

import '../../helpers/test_harness.dart';

FixtureAppealDataSource get _server =>
    sl<AppealRemoteDataSource>() as FixtureAppealDataSource;

Future<void> _open(WidgetTester tester) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.web(WebDestination.competitionAppeal));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a reason and details, confirmed, then the timeline', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.text('Send the request'));
    expect(find.byType(ConfirmDialog), findsNothing);
    await _tap(tester, find.byKey(const ValueKey('reason-scoring')));
    await tester.enterText(find.byType(EditableText), 'Second page');
    await _tap(tester, find.text('Send the request'));
    await _tap(tester, find.text('Cancel'));
    expect(_server.keys, isEmpty);
    await _tap(tester, find.text('Send the request'));
    await _tap(
      tester,
      find.descendant(
        of: find.byType(ConfirmDialog),
        matching: find.text('Send the request'),
      ),
    );
    expect(_server.keys, hasLength(1));
    expect(find.text('Received'), findsOneWidget);
    expect(find.text('Not yet'), findsNWidgets(2));
  });

  testWidgets('a retry after being offline reuses the key', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.byKey(const ValueKey('reason-technical')));
    await tester.enterText(find.byType(EditableText), 'No sound');
    sl<FixtureScenario>().value = FixtureState.offline;
    for (var i = 0; i < 2; i++) {
      await _tap(tester, find.text('Send the request'));
      await _tap(
        tester,
        find.descendant(
          of: find.byType(ConfirmDialog),
          matching: find.text('Send the request'),
        ),
      );
      sl<FixtureScenario>().value = FixtureState.data;
    }
    expect(_server.keys, hasLength(2));
    expect(_server.keys.toSet(), hasLength(1));
    expect(find.text('Received'), findsOneWidget);
  });

  testWidgets('a minor is asked to go through the guardian', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, minor: true);
    await _open(tester);
    expect(find.text('Send the request'), findsNothing);
    expect(find.textContaining('Ask your guardian'), findsOneWidget);
  });

  testWidgets('with the flag off the web page stays', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(AppealScreen), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Arabic, ${theme.name}, large text on a small phone', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _open(tester);
      expect(tester.takeException(), isNull);
    });
  }
}

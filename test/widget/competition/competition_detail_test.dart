import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_competition_detail_data_source.dart';
import 'package:usayd_flutter/features/competition/data/datasources/competition_detail_remote_data_source.dart';
import 'package:usayd_flutter/features/competition/presentation/competition_detail_screen.dart';

import '../../helpers/test_harness.dart';

Future<void> _go(WidgetTester tester, String route) async {
  GoRouter.of(tester.element(find.byType(UsaydMobileScaffold).first)).go(route);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Details opens the competition; register once', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, AppRoute.competition);
    await _tap(tester, find.text('Details').first);
    expect(find.byType(CompetitionDetailScreen), findsOneWidget);
    await _tap(tester, find.text('Register'));
    expect(find.text('You are registered'), findsOneWidget);
    final server =
        sl<CompetitionDetailRemoteDataSource>()
            as FixtureCompetitionDetailDataSource;
    expect(server.keys, hasLength(1));
  });

  testWidgets('a minor cannot register alone', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, minor: true);
    await _go(tester, AppRoute.competitionDetail('c-29'));
    expect(find.text('Register'), findsNothing);
    expect(find.text('Ask your guardian to register you.'), findsOneWidget);
  });

  testWidgets('with the flag off there is no native page', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _go(tester, AppRoute.competition);
    await _tap(tester, find.text('Details').first);
    expect(find.byType(CompetitionDetailScreen), findsNothing);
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
      await _go(tester, AppRoute.competitionDetail('c-29'));
      expect(tester.takeException(), isNull);
    });
  }
}

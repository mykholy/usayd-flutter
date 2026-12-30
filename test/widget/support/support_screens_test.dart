import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_support_data_source.dart';
import 'package:usayd_flutter/features/support/data/datasources/support_remote_data_source.dart';
import 'package:usayd_flutter/features/support/presentation/support_screen.dart';

import '../../helpers/test_harness.dart';

FixtureSupportDataSource get _server =>
    sl<SupportRemoteDataSource>() as FixtureSupportDataSource;

Future<void> _open(WidgetTester tester, [String? route]) async {
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(route ?? AppRoute.web(WebDestination.support));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the help link opens the centre; search narrows it', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    expect(find.byType(SupportScreen), findsOneWidget);
    await tester.enterText(find.byType(EditableText).first, 'invoices');
    await tester.pumpAndSettle();
    expect(find.text('Where are my invoices?'), findsOneWidget);
    expect(find.text('How do I move a lesson?'), findsNothing);
  });

  testWidgets('a new ticket is sent once and shows its thread', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.text('Contact us'));
    await _tap(tester, find.text('Send'));
    expect(_server.createKeys, isEmpty);
    await tester.enterText(find.byType(EditableText).at(0), 'Help me');
    await tester.enterText(find.byType(EditableText).at(1), 'Details');
    await _tap(tester, find.text('Send'));
    expect(_server.createKeys, hasLength(1));
    expect(find.text('Details'), findsOneWidget);
  });

  testWidgets('a reply joins the thread', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _open(tester);
    await _tap(tester, find.byKey(const ValueKey('ticket-ticket-1')));
    await tester.ensureVisible(find.byType(EditableText));
    await tester.enterText(find.byType(EditableText), 'Yes I did');
    await _tap(tester, find.text('Send'));
    expect(_server.replyKeys, hasLength(1));
    expect(find.text('Yes I did'), findsOneWidget);
  });

  testWidgets('signed out: questions only', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, role: null);
    await _open(tester);
    expect(find.text('Where are my invoices?'), findsOneWidget);
    expect(find.text('Contact us'), findsNothing);
    expect(find.textContaining('Sign in to contact us'), findsOneWidget);
  });

  testWidgets('a minor: no payment questions and no contact', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, minor: true);
    await _open(tester);
    expect(find.text('Where are my invoices?'), findsNothing);
    expect(find.text('Contact us'), findsNothing);
    await _open(tester, AppRoute.supportTicket('ticket-1'));
    expect(find.text('لا يسمعني المعلم.'), findsNothing);
  });

  testWidgets('with the flag off the web page stays', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(SupportScreen), findsNothing);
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
      for (final route in [
        AppRoute.support,
        AppRoute.supportNew,
        AppRoute.supportTicket('ticket-1'),
      ]) {
        await _open(tester, route);
        expect(tester.takeException(), isNull, reason: route);
      }
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_privacy.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/privacy/data/datasources/privacy_remote_data_source.dart';
import 'package:usayd_flutter/features/privacy/domain/device_permissions.dart';
import 'package:usayd_flutter/features/privacy/presentation/permissions_screen.dart';
import 'package:usayd_flutter/features/privacy/presentation/privacy_screen.dart';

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

FixturePrivacyDataSource get _server =>
    sl<PrivacyRemoteDataSource>() as FixturePrivacyDataSource;

void main() {
  testWidgets('Account opens permissions; each shows its state', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _tap(tester, find.text('Account'));
    await _tap(tester, find.text('Device permissions'));
    expect(find.byType(PermissionsScreen), findsOneWidget);
    expect(find.textContaining('Allowed\n'), findsOneWidget);
    expect(find.textContaining('Not asked yet\n'), findsOneWidget);
    expect(find.textContaining('Not allowed\n'), findsOneWidget);
    await _tap(tester, find.text('Open system settings'));
    expect((sl<DevicePermissions>() as FixtureDevicePermissions).opened, 1);
  });

  testWidgets('with the flag off the Account rows do nothing', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _tap(tester, find.text('Account'));
    await _tap(tester, find.text('Device permissions'));
    await _tap(tester, find.text('Privacy & consents'));
    expect(find.byType(PermissionsScreen), findsNothing);
    expect(find.byType(PrivacyScreen), findsNothing);
  });

  testWidgets('a request is sent only after confirming, and only once', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, '/settings/privacy');
    await _tap(tester, find.text('Request account deletion'));
    await _tap(tester, find.text('Cancel'));
    expect(_server.keys, isEmpty);
    await _tap(tester, find.text('Request account deletion'));
    await _tap(tester, find.text('Send request'));
    expect(_server.keys, hasLength(1));
    expect(find.text('Your deletion request was received.'), findsOneWidget);
    expect(find.text('Request account deletion'), findsNothing);
    // Still signed in, on the same screen.
    expect(find.byType(PrivacyScreen), findsOneWidget);
  });

  testWidgets('a retry reuses the request key', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, '/settings/privacy');
    sl<FixtureScenario>().value = FixtureState.offline;
    for (var i = 0; i < 2; i++) {
      await _tap(tester, find.text('Request my data'));
      await _tap(tester, find.text('Send request'));
    }
    expect(_server.keys, hasLength(2));
    expect(_server.keys.toSet(), hasLength(1));
    expect(find.text('Your data request was received.'), findsNothing);
  });

  testWidgets('a minor cannot send a request', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, minor: true);
    await _go(tester, '/settings/privacy');
    expect(find.text('Request my data'), findsNothing);
    expect(find.text('Request account deletion'), findsNothing);
    expect(
      find.text('Ask your guardian to make data requests for you.'),
      findsOneWidget,
    );
  });

  for (final (status, text) in [
    (GuardianAskStatus.none, 'No request has been sent to your guardian yet.'),
    (GuardianAskStatus.pending, 'Waiting for your guardian to answer.'),
    (GuardianAskStatus.approved, 'Your guardian agreed.'),
    (GuardianAskStatus.declined, 'Your guardian has not agreed for now.'),
    (GuardianAskStatus.expired, 'The request to your guardian expired.'),
  ]) {
    testWidgets('a minor sees consent ${status.name}', (tester) async {
      await TestHarness.pumpApp(
        tester,
        locale: AppLocale.en,
        minor: true,
        beforeLaunch: () =>
            (sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource)
                    .askStatus =
                status,
      );
      await _go(tester, '/settings/privacy');
      expect(find.text(text), findsOneWidget);
    });
  }

  testWidgets('an adult sees no guardian consent', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _go(tester, '/settings/privacy');
    expect(find.text('Guardian consent'), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Kids, ${theme.name}: permissions and privacy fit', (
      tester,
    ) async {
      await TestHarness.pumpApp(
        tester,
        minor: true,
        mode: InterfaceMode.kids,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _go(tester, '/settings/permissions');
      expect(find.byType(PermissionsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
      await _go(tester, '/settings/privacy');
      expect(find.byType(PrivacyScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Arabic with large text on a small phone does not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await TestHarness.pumpApp(
      tester,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    await _go(tester, '/settings/permissions');
    expect(tester.takeException(), isNull);
    await _go(tester, '/settings/privacy');
    expect(tester.takeException(), isNull);
  });
}

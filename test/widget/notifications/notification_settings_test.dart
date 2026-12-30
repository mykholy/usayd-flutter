import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_notification_settings_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/notifications/data/datasources/notification_settings_remote_data_source.dart';
import 'package:usayd_flutter/features/notifications/domain/entities/notification_settings.dart';
import 'package:usayd_flutter/features/notifications/presentation/notification_settings_screen.dart';

import '../../helpers/test_harness.dart';

final _screen = find.byType(NotificationSettingsScreen);

Future<void> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
}) async {
  await TestHarness.pumpApp(tester, locale: locale, mode: mode);
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go('/settings/notifications');
  await tester.pumpAndSettle();
  expect(_screen, findsOneWidget);
}

FixtureNotificationSettingsDataSource get _server =>
    sl<NotificationSettingsRemoteDataSource>()
        as FixtureNotificationSettingsDataSource;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  test('quiet hours may cross midnight; equal times are not a window', () {
    const night = QuietHours(enabled: true);
    expect(night.endsNextDay, isTrue);
    expect(night.valid, isTrue);
    expect(night.copyWith(toMinute: night.fromMinute).valid, isFalse);
    expect(night.copyWith(toMinute: 23 * 60).endsNextDay, isFalse);
  });

  testWidgets('Account opens the preferences', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en);
    await _tap(tester, find.text('Account'));
    await _tap(tester, find.text('Notifications').first);
    expect(_screen, findsOneWidget);
  });

  testWidgets('with the flag off the Account row does nothing', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      flags: const FeatureFlags(),
    );
    await _tap(tester, find.text('Account'));
    await _tap(tester, find.text('Notifications').first);
    expect(_screen, findsNothing);
  });

  testWidgets('a change is saved only on Save, and survives a reload', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, find.text('Competitions'));
    expect(_server.keys, isEmpty);
    await _tap(tester, find.text('Save'));
    final form = await _server.load();
    expect(form.settings.topics, contains(NotificationTopic.competitions));
  });

  testWidgets('a retry reuses the key; a new choice gets a new one', (
    tester,
  ) async {
    await _open(tester);
    await _tap(tester, find.text('Competitions'));
    sl<FixtureScenario>().value = FixtureState.offline;
    await _tap(tester, find.text('Save'));
    expect(find.text('That did not go through. Try again.'), findsOneWidget);
    await _tap(tester, find.text('Save'));
    await _tap(tester, find.text('Homework'));
    await _tap(tester, find.text('Save'));
    final keys = _server.keys;
    expect(keys, hasLength(3));
    expect(keys[0], keys[1]);
    expect(keys[2], isNot(keys[0]));
  });

  testWidgets('quiet hours show the times and that they end next day', (
    tester,
  ) async {
    await _open(tester);
    expect(find.text('From'), findsNothing);
    await _tap(tester, find.text('Quiet hours'));
    expect(find.text('From'), findsOneWidget);
    expect(find.text('Ends the next day'), findsOneWidget);
  });

  testWidgets('Kids mode offers no teacher messages or product news', (
    tester,
  ) async {
    await _open(tester, mode: InterfaceMode.kids);
    expect(find.text('Homework'), findsOneWidget);
    expect(find.text('Teacher messages'), findsNothing);
    expect(find.text('Product news'), findsNothing);
  });

  testWidgets('Arabic with large text on a small phone does not overflow', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await TestHarness.pumpApp(
      tester,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    ).go('/settings/notifications');
    await tester.pumpAndSettle();
    await _tap(tester, find.text('ساعات الهدوء'));
    expect(tester.takeException(), isNull);
  });
}

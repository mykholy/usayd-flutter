import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_recovery_data_source.dart';
import 'package:usayd_flutter/features/recovery/data/datasources/recovery_remote_data_source.dart';
import 'package:usayd_flutter/features/recovery/presentation/recovery_screen.dart';

import '../../helpers/test_harness.dart';

FixtureRecoveryDataSource get _server =>
    sl<RecoveryRemoteDataSource>() as FixtureRecoveryDataSource;

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _open(WidgetTester tester) =>
    _tap(tester, find.text('Forgot password?'));

Future<void> _enter(WidgetTester tester, String text) async {
  await tester.enterText(find.byType(EditableText).first, text);
  await tester.pumpAndSettle();
}

Future<void> _toPassword(WidgetTester tester, String code) async {
  await _enter(tester, 'learner@example.com');
  await _tap(tester, find.text('Send the code'));
  await _enter(tester, code);
}

void main() {
  testWidgets('contact, code, new password, back to sign in', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, role: null);
    await _open(tester);
    await _toPassword(tester, '123456');
    await _enter(tester, 'short');
    await _tap(tester, find.text('Save the password'));
    expect(_server.resets, 0);
    await _enter(tester, 'longenough1');
    await _tap(tester, find.text('Save the password'));
    expect(_server.resets, 1);
    await _tap(tester, find.text('Back to sign in'));
    expect(find.byType(RecoveryScreen), findsNothing);
  });

  for (final (code, message) in [
    ('111111', 'That code is not right.'),
    ('000000', 'The code expired. Ask for a new one.'),
  ]) {
    testWidgets('code $code goes back to the code step', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en, role: null);
      await _open(tester);
      await _toPassword(tester, code);
      await _enter(tester, 'longenough1');
      await _tap(tester, find.text('Save the password'));
      expect(find.text(message), findsOneWidget);
      expect(find.text('Send the code again'), findsOneWidget);
    });
  }

  testWidgets('a bad contact and too many tries say so', (tester) async {
    await TestHarness.pumpApp(tester, locale: AppLocale.en, role: null);
    await _open(tester);
    await _enter(tester, 'nope');
    await _tap(tester, find.text('Send the code'));
    expect(find.text('Check the e-mail or phone number.'), findsOneWidget);
    expect(_server.requested, isEmpty);
    _server.rateLimited = true;
    await _enter(tester, '+966500000000');
    await _tap(tester, find.text('Send the code'));
    expect(find.textContaining('Too many tries'), findsOneWidget);
  });

  testWidgets('with the flag off it opens the web page', (tester) async {
    await TestHarness.pumpApp(
      tester,
      locale: AppLocale.en,
      role: null,
      flags: const FeatureFlags(),
    );
    await _open(tester);
    expect(find.byType(RecoveryScreen), findsNothing);
  });

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('Arabic, ${theme.name}, large text on a small phone', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await TestHarness.pumpApp(
        tester,
        role: null,
        themeMode: theme,
        breakpoint: ScreenBreakpoint.compactPhone,
      );
      await _tap(tester, find.text('نسيت كلمة المرور؟'));
      expect(tester.takeException(), isNull);
      await _enter(tester, 'learner@example.com');
      await _tap(tester, find.text('إرسال الرمز'));
      await _enter(tester, '123456');
      expect(tester.takeException(), isNull);
    });
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/design_system/foundation/usayd_icons.dart';
import 'package:usayd_flutter/dev/catalog/dev_menu.dart';
import 'package:usayd_flutter/dev/fixtures/dev_clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('dev menu sits above the Navigator without needing an Overlay', (
    tester,
  ) async {
    TestHarness.reduceMotion(tester);
    TestHarness.setBreakpoint(tester, ScreenBreakpoint.standardPhone);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true),
    );
    final reload = ValueNotifier(0);
    await tester.pumpWidget(
      UsaydApp(
        showSampleMarkers: true,
        reload: reload,
        overlayBuilder: (context, child) =>
            DevMenu(reload: reload, child: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(UsaydIcons.settings));
    await tester.pumpAndSettle();
    expect(find.text('Screen state (sample data)'), findsOneWidget);

    // Crashlytics test actions stay disabled while nothing is collected.
    for (final label in ['Send test error', 'Force test crash']) {
      final chip = tester.widget<ActionChip>(
        find.widgetWithText(ActionChip, label),
      );
      expect(chip.onPressed, isNull, reason: label);
    }

    await tester.tap(find.text('error'));
    await tester.pumpAndSettle();
    expect(find.text('تعذّر تحميل البيانات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dev menu picks a sample account and moves the clock', (
    tester,
  ) async {
    TestHarness.reduceMotion(tester);
    TestHarness.setBreakpoint(tester, ScreenBreakpoint.standardPhone);
    final clock = DevClock(testClock);
    await TestHarness.configureFixtures(
      auth: FixtureAuthDataSource(startSignedIn: true),
      clock: clock,
    );
    final reload = ValueNotifier(0);
    await tester.pumpWidget(
      UsaydApp(
        showSampleMarkers: true,
        reload: reload,
        overlayBuilder: (context, child) =>
            DevMenu(reload: reload, child: child),
      ),
    );
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();

    Future<void> pick(String chip) async {
      await tester.tap(find.byIcon(UsaydIcons.settings));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(chip));
      await tester.pumpAndSettle();
      await tester.tap(find.text(chip));
      await tester.pumpAndSettle();
    }

    await pick('pastDue');
    final billing = sl<BillingRemoteDataSource>() as FixtureBillingDataSource;
    expect(billing.status, BillingStatus.pastDue);

    await pick('+11 min');
    expect(
      sl<Clock>().nowUtc(),
      testClock.nowUtc().add(const Duration(minutes: 11)),
    );
    await pick('reset clock');
    expect(sl<Clock>().nowUtc(), testClock.nowUtc());
    expect(tester.takeException(), isNull);
  });
}

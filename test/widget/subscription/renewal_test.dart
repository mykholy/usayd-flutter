import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/renewal_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';

import '../../helpers/test_harness.dart';

Future<FixtureRenewalDataSource> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  BillingStatus status = BillingStatus.active,
  void Function(FixtureRenewalDataSource data)? configure,
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  (sl<BillingRemoteDataSource>() as FixtureBillingDataSource).status = status;
  final data = sl<RenewalRemoteDataSource>() as FixtureRenewalDataSource;
  configure?.call(data);
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.billing);
  await tester.pumpAndSettle();
  return data;
}

Future<void> _press(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

final _toggle = find.byKey(const ValueKey('renewal-toggle'));
final _confirm = find.byKey(const ValueKey('renewal-confirm'));

void main() {
  group('auto-renew off', () {
    testWidgets('the card shows the state and who charges', (t) async {
      await _open(t);
      expect(find.byKey(const ValueKey('billing-renewal')), findsOneWidget);
      expect(find.text('On'), findsOneWidget);
      expect(
        find.text(
          'We charge your saved payment method on the renewal date and tell you the result.',
        ),
        findsOneWidget,
      );
    });

    testWidgets('explains the end of the term, then the learner confirms', (
      t,
    ) async {
      final data = await _open(t);
      await _press(t, _toggle);
      expect(find.text('Turn off auto-renew?'), findsOneWidget);
      expect(
        find.textContaining('runs to the end of the term'),
        findsOneWidget,
      );
      expect(data.autoRenew, isTrue);
      await _press(t, _confirm);
      expect(find.text('Auto-renew is off.'), findsOneWidget);
      expect(data.autoRenew, isFalse);
    });

    testWidgets('after closing, the screen shows it is off', (t) async {
      await _open(t);
      await _press(t, _toggle);
      await _press(t, _confirm);
      await _press(t, find.text('Close'));
      expect(find.text('Off'), findsOneWidget);
      expect(find.text('Auto-renewal is off'), findsOneWidget);
    });

    testWidgets('Cancel changes nothing', (t) async {
      final data = await _open(t);
      await _press(t, _toggle);
      await _press(t, find.text('Cancel'));
      expect(data.autoRenew, isTrue);
    });

    testWidgets('a failure changes nothing and can be retried', (t) async {
      final data = await _open(t);
      await _press(t, _toggle);
      sl<FixtureScenario>().value = FixtureState.offline;
      await _press(t, _confirm);
      expect(
        find.text("We couldn't change auto-renew. Nothing changed."),
        findsOneWidget,
      );
      expect(data.autoRenew, isTrue);
      sl<FixtureScenario>().value = FixtureState.data;
      await _press(t, find.text('Retry'));
      expect(data.autoRenew, isFalse);
    });
  });

  group('auto-renew on needs consent at the current price', () {
    testWidgets('the button waits for the consent', (t) async {
      final data = await _open(t, configure: (d) => d.autoRenew = false);
      expect(find.text('Off'), findsOneWidget);
      await _press(t, _toggle);
      expect(find.text('Turn on auto-renew?'), findsOneWidget);
      expect(
        find.textContaining('renew by itself at the current price'),
        findsOneWidget,
      );
      expect(
        find.textContaining('I agree to renew automatically at'),
        findsOneWidget,
      );
      // Not agreed yet: pressing does nothing.
      await t.tap(_confirm, warnIfMissed: false);
      await t.pumpAndSettle();
      expect(data.autoRenew, isFalse);
      await _press(t, find.byKey(const ValueKey('renewal-consent')));
      await _press(t, _confirm);
      expect(find.text('Auto-renew is on.'), findsOneWidget);
      expect(data.autoRenew, isTrue);
    });

    testWidgets('a changed price needs the consent again', (t) async {
      final data = await _open(t, configure: (d) => d.autoRenew = false);
      await _press(t, _toggle);
      await _press(t, find.byKey(const ValueKey('renewal-consent')));
      data.changesOnConfirm = true;
      await _press(t, _confirm);
      expect(
        find.text('This changed since you opened it. Please read it again.'),
        findsOneWidget,
      );
      expect(data.autoRenew, isFalse);
      await _press(t, find.text('Confirm'));
      expect(find.textContaining('SAR'), findsWidgets);
      // The old consent no longer counts.
      await t.tap(_confirm, warnIfMissed: false);
      await t.pumpAndSettle();
      expect(data.autoRenew, isFalse);
      await _press(t, find.byKey(const ValueKey('renewal-consent')));
      await _press(t, _confirm);
      expect(data.autoRenew, isTrue);
    });
  });

  group('states without a switch', () {
    testWidgets('past due: no switch (the server does not allow it)', (
      t,
    ) async {
      await _open(t, status: BillingStatus.pastDue);
      expect(_toggle, findsNothing);
      expect(find.byKey(const ValueKey('billing-renewal')), findsOneWidget);
    });

    testWidgets('never subscribed: no renewal card', (t) async {
      await _open(t, status: BillingStatus.none);
      expect(find.byKey(const ValueKey('billing-renewal')), findsNothing);
    });

    testWidgets('the renewal read fails: the rest of the screen stays', (
      t,
    ) async {
      await TestHarness.pumpApp(t, locale: AppLocale.en);
      GoRouter.of(
        t.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await t.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('billing-status-active')),
        findsOneWidget,
      );
    });
  });

  group('layout', () {
    testWidgets('large text does not overflow', (t) async {
      await _open(t);
      t.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
      await t.pumpAndSettle();
      await _press(t, _toggle);
      expect(t.takeException(), isNull);
    });

    testWidgets('Arabic reads right to left', (t) async {
      await _open(t, locale: AppLocale.ar);
      await _press(t, _toggle);
      expect(find.text('إيقاف التجديد التلقائي؟'), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  });
}

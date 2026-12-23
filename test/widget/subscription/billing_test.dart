import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/invoice_opener.dart';
import 'package:usayd_flutter/features/subscription/presentation/billing_screen.dart';

import '../../helpers/test_harness.dart';

class _Opener implements InvoiceOpener {
  final opened = <Uri>[];
  bool result = true;

  @override
  Future<bool> open(Uri link) async {
    opened.add(link);
    return result;
  }
}

late _Opener _opener;

Future<FixtureBillingDataSource> _open(
  WidgetTester tester, {
  AppLocale locale = AppLocale.en,
  InterfaceMode mode = InterfaceMode.pro,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
  BillingStatus status = BillingStatus.active,
  String? role = 'learner',
  bool checkout = true,
}) async {
  await TestHarness.pumpApp(
    tester,
    locale: locale,
    mode: mode,
    breakpoint: breakpoint,
    role: role,
  );
  final source = sl<BillingRemoteDataSource>() as FixtureBillingDataSource
    ..status = status;
  _opener = _Opener();
  await sl.unregister<InvoiceOpener>();
  sl.registerSingleton<InvoiceOpener>(_opener);
  if (!checkout) {
    await sl.unregister<FeatureFlags>();
    sl.registerSingleton<FeatureFlags>(const FeatureFlags());
  }
  GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.billing);
  await tester.pumpAndSettle();
  return source;
}

Finder _card(BillingStatus s) =>
    find.byKey(ValueKey('billing-status-${s.name}'));

Future<void> _show(WidgetTester tester, Finder f) async {
  await tester.scrollUntilVisible(
    f,
    300,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.pumpAndSettle();
}

void main() {
  group('one status card per state', () {
    final cases = <BillingStatus, ({String title, String? action})>{
      BillingStatus.none: (title: 'No subscription yet', action: 'See plans'),
      BillingStatus.pendingPayment: (
        title: 'Confirming your payment',
        action: 'Check payment',
      ),
      BillingStatus.active: (title: 'Your plan', action: 'Manage renewal'),
      BillingStatus.renewalDueSoon: (
        title: 'Renews soon',
        action: 'Review renewal',
      ),
      BillingStatus.pastDue: (title: 'Payment needed', action: 'Pay now'),
      BillingStatus.cancelled: (title: 'Cancelled', action: 'Subscribe again'),
      BillingStatus.expired: (title: 'Ended', action: 'Subscribe again'),
    };
    for (final e in cases.entries) {
      testWidgets('${e.key.name} shows ${e.value.title}', (tester) async {
        await _open(tester, status: e.key);
        expect(_card(e.key), findsOneWidget);
        expect(find.text(e.value.title), findsWidgets);
        expect(
          find.widgetWithText(UsaydButton, e.value.action!),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a cancelled plan the server will not renew has no button', (
      tester,
    ) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en);
      (sl<BillingRemoteDataSource>() as FixtureBillingDataSource)
        ..status = BillingStatus.cancelled
        ..canResubscribe = false;
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await tester.pumpAndSettle();
      expect(_card(BillingStatus.cancelled), findsOneWidget);
      expect(find.text('Ends on'), findsNothing);
      expect(find.textContaining('Ends on'), findsOneWidget);
      expect(find.byKey(const ValueKey('billing-status-action')), findsNothing);
    });

    testWidgets('active shows the next renewal and the auto-renewal line', (
      tester,
    ) async {
      await _open(tester);
      expect(find.textContaining('Steady · Monthly'), findsOneWidget);
      expect(find.textContaining('349 SAR'), findsWidgets);
      expect(find.text('Auto-renewal is on'), findsOneWidget);
    });

    testWidgets('past due says what failed and what is at risk', (
      tester,
    ) async {
      await _open(tester, status: BillingStatus.pastDue);
      expect(find.text('The renewal payment did not go through.'), findsOne);
      expect(
        find.text('Your upcoming lessons may stop if it is not paid.'),
        findsOne,
      );
    });

    testWidgets(
      'finishing a pending payment says it comes in the next update',
      (tester) async {
        await _open(tester, status: BillingStatus.pendingPayment);
        await tester.tap(find.byKey(const ValueKey('billing-status-action')));
        await tester.pump();
        expect(
          find.text('This step opens in the next update.'),
          findsOneWidget,
        );
      },
    );
  });

  testWidgets('the wallet shows every balance and every reason', (
    tester,
  ) async {
    await _open(tester);
    await _show(tester, find.byKey(const ValueKey('billing-wallet')));
    for (final t in const [
      'Available',
      'Booked',
      'Used',
      'Returned',
      'Expired',
      'Expiring soon',
    ]) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    for (final t in const [
      'Lesson booked',
      'Lesson done',
      'Cancelled in time',
      'Late cancellation',
      'Teacher was absent',
      'Credit expired',
      'Refund',
      'Renewal',
    ]) {
      await _show(tester, find.text(t));
      expect(find.text(t), findsOneWidget, reason: t);
    }
  });

  group('payments', () {
    testWidgets('a payment opens its detail, with no card number', (
      tester,
    ) async {
      await _open(tester);
      final row = find.byKey(const ValueKey('billing-payment-p1'));
      await _show(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billing-payment-detail')), findsOne);
      expect(find.text('Card, paid at the provider'), findsOneWidget);
      expect(find.textContaining('PRV-P1-2041'), findsOneWidget);
      expect(find.text('VAT 15%'), findsOneWidget);
      expect(find.byKey(const ValueKey('billing-refund')), findsOneWidget);
    });

    testWidgets('a payment the server did not mark has no refund button', (
      tester,
    ) async {
      await _open(tester);
      final row = find.byKey(const ValueKey('billing-payment-p2'));
      await _show(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billing-payment-detail')), findsOne);
      expect(find.byKey(const ValueKey('billing-refund')), findsNothing);
    });
  });

  group('invoices', () {
    testWidgets('Open PDF fetches a link and opens it outside the app', (
      tester,
    ) async {
      final source = await _open(tester);
      final open = find.byKey(const ValueKey('billing-open-i1'));
      await _show(tester, open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(source.lastLinkFor, 'i1');
      expect(_opener.opened, hasLength(1));
      expect(_opener.opened.single.scheme, 'https');
    });

    testWidgets('a viewer that cannot open it shows a message', (tester) async {
      await _open(tester);
      _opener.result = false;
      final open = find.byKey(const ValueKey('billing-open-r1'));
      await _show(tester, open);
      await tester.tap(open);
      await tester.pumpAndSettle();
      expect(
        find.text('We couldn’t open this document. Try again.'),
        findsOneWidget,
      );
    });

    testWidgets('a learner who never subscribed has empty lists', (
      tester,
    ) async {
      await _open(tester, status: BillingStatus.none);
      for (final t in const [
        'No credit movements yet.',
        'No payments yet.',
        'No invoices yet.',
      ]) {
        await _show(tester, find.text(t));
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.byKey(const ValueKey('billing-change')), findsNothing);
    });
  });

  testWidgets('change or cancel sends the learner to support', (tester) async {
    await _open(tester);
    final card = find.byKey(const ValueKey('billing-change'));
    await _show(tester, card);
    await tester.tap(find.text('Contact support'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-UX-PUBLIC-011')), findsOneWidget);
  });

  group('offline', () {
    testWidgets('a failed refresh keeps the last view, read-only', (
      tester,
    ) async {
      await _open(tester);
      sl<FixtureScenario>().value = FixtureState.offline;
      await tester.fling(
        find.byType(Scrollable).first,
        const Offset(0, 500),
        1000,
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('billing-as-of')), findsOneWidget);
      expect(_card(BillingStatus.active), findsOneWidget);
      expect(
        tester
            .widget<UsaydButton>(
              find.byKey(const ValueKey('billing-status-action')),
            )
            .onPressed,
        isNull,
      );
      final open = find.byKey(const ValueKey('billing-open-i1'));
      await _show(tester, open);
      expect(tester.widget<UsaydButton>(open).onPressed, isNull);
    });

    testWidgets('with nothing loaded the offline panel shows', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en);
      sl<FixtureScenario>().value = FixtureState.offline;
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.billing);
      await tester.pumpAndSettle();
      expect(find.text('You’re offline'), findsWidgets);
      expect(find.byKey(const ValueKey('billing-wallet')), findsNothing);
    });
  });

  group('who can reach it', () {
    testWidgets('Kids is sent home', (tester) async {
      await _open(tester, mode: InterfaceMode.kids);
      expect(find.byKey(const ValueKey('screen-UX-LEARNER-029')), findsNothing);
      expect(find.byType(BillingScreen), findsNothing);
      expect(find.byKey(const ValueKey('billing-wallet')), findsNothing);
    });

    testWidgets('a teacher is sent home', (tester) async {
      await _open(tester, role: 'teacher');
      expect(find.byKey(const ValueKey('screen-UX-LEARNER-029')), findsNothing);
      expect(find.byType(BillingScreen), findsNothing);
    });

    testWidgets('with checkout off the screen says it is coming', (
      tester,
    ) async {
      await _open(tester, checkout: false);
      expect(find.text('Available soon'), findsOneWidget);
      expect(find.byKey(const ValueKey('billing-wallet')), findsNothing);
    });
  });

  group('the Account row', () {
    testWidgets('opens My subscription when checkout is on', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en);
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.settings);
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('account-subscription'));
      await _show(tester, row);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(BillingScreen), findsOneWidget);
    });

    testWidgets('is hidden while checkout is off', (tester) async {
      await TestHarness.pumpApp(tester, locale: AppLocale.en);
      await sl.unregister<FeatureFlags>();
      sl.registerSingleton<FeatureFlags>(const FeatureFlags());
      GoRouter.of(
        tester.element(find.byType(UsaydMobileScaffold).first),
      ).go(AppRoute.settings);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('account-subscription')), findsNothing);
    });
  });

  group('layout', () {
    testWidgets('Arabic at text x2 on a 360 phone does not overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(
        tester,
        locale: AppLocale.ar,
        breakpoint: ScreenBreakpoint.compactPhone,
        status: BillingStatus.pastDue,
      );
      for (final k in const [
        'billing-wallet',
        'billing-payments',
        'billing-invoices',
        'billing-change',
      ]) {
        await _show(tester, find.byKey(ValueKey(k)));
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('English at text x2 on a 360 phone does not overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(tester, breakpoint: ScreenBreakpoint.compactPhone);
      for (final k in const [
        'billing-wallet',
        'billing-payments',
        'billing-invoices',
      ]) {
        await _show(tester, find.byKey(ValueKey(k)));
      }
      expect(tester.takeException(), isNull);
    });
  });
}

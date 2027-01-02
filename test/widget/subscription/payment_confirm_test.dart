import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_payment_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/payment_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/payment_ports.dart';

import '../../helpers/test_harness.dart';

Future<FixturePaymentDataSource> _open(
  WidgetTester tester,
  FixturePaymentOutcome outcome, {
  AppLocale locale = AppLocale.en,
  String? quote = 'q1',
}) async {
  await TestHarness.pumpApp(tester, locale: locale);
  final source = sl<PaymentRemoteDataSource>() as FixturePaymentDataSource
    ..outcome = outcome;
  final router = GoRouter.of(
    tester.element(find.byType(UsaydMobileScaffold).first),
  );
  router.go(AppRoute.subscribeConfirm, extra: quote);
  // Two minutes of polling at most; a spinner never settles.
  for (var i = 0; i < 160; i++) {
    await tester.pump(const Duration(seconds: 1));
  }
  return source;
}

void main() {
  testWidgets('success goes to the welcome', (tester) async {
    await _open(tester, FixturePaymentOutcome.success);
    await tester.pumpAndSettle();
    expect(find.text('Payment'), findsNothing);
    expect(find.byKey(const ValueKey('payment-confirming')), findsNothing);
    final opened = (sl<PaymentHandoff>() as FixturePaymentHandoff).opened;
    expect(opened, hasLength(1));
  });

  for (final locale in AppLocale.values) {
    testWidgets('decline shows the reason (${locale.name})', (tester) async {
      await _open(tester, FixturePaymentOutcome.decline, locale: locale);
      expect(find.byKey(const ValueKey('payment-failed')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('pending offers to check again', (tester) async {
    final source = await _open(tester, FixturePaymentOutcome.pending);
    expect(find.byKey(const ValueKey('payment-pending')), findsOneWidget);
    source.outcome = FixturePaymentOutcome.success;
    await tester.tap(find.byKey(const ValueKey('payment-primary')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('payment-pending')), findsNothing);
    expect(source.started, 1);
  });

  testWidgets('with no quote and nothing open, goes home', (tester) async {
    final source = await _open(
      tester,
      FixturePaymentOutcome.success,
      quote: null,
    );
    expect(source.started, 0);
    expect(find.byKey(const ValueKey('payment-confirming')), findsNothing);
  });
}

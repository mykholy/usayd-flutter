import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_payment_data_source.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/payment_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/payment_entities.dart';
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

  testWidgets('a return link asks about its payment', (tester) async {
    await _open(tester, FixturePaymentOutcome.pending, quote: null);
    GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    ).go('https://pay.sample.invalid/pay/return?payment=sample-payment-9');
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('payment-confirming')), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('a foreign link is ignored', (tester) async {
    await _open(tester, FixturePaymentOutcome.pending, quote: null);
    GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    ).go('https://evil.example/pay/return?payment=p1');
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('payment-confirming')), findsNothing);
  });

  testWidgets('a pending payment shows on Today after a launch', (
    tester,
  ) async {
    await TestHarness.pumpApp(tester);
    final account = sl<SessionCubit>().state.data.user!.id.toString();
    await sl<PendingPaymentStore>().write(
      PendingPayment(
        accountId: account,
        quoteId: 'q1',
        idempotencyKey: 'k',
        paymentId: 'p1',
      ),
    );
    (sl<PaymentRemoteDataSource>() as FixturePaymentDataSource).outcome =
        FixturePaymentOutcome.pending;
    final router = GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    );
    router.go(AppRoute.plans);
    await tester.pumpAndSettle();
    router.go(AppRoute.home);
    await tester.pump();
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // It reopened the confirm screen once.
    expect(find.byKey(const ValueKey('payment-pending')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('payment-secondary')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('today-pending-payment')), findsOneWidget);
  });

  testWidgets('a mounted Today shows the payment left behind', (tester) async {
    await TestHarness.pumpApp(tester);
    (sl<PaymentRemoteDataSource>() as FixturePaymentDataSource).outcome =
        FixturePaymentOutcome.pending;
    final router = GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    );
    // Pushed over Today, as the journey is.
    unawaited(router.push(AppRoute.subscribeConfirm, extra: 'q1'));
    for (var i = 0; i < 160; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.byKey(const ValueKey('payment-continue')), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('today-pending-payment')), findsOneWidget);
    expect(find.byKey(const ValueKey('payment-pending')), findsNothing);
  });

  testWidgets('system back from a decline returns `true`', (tester) async {
    await TestHarness.pumpApp(tester);
    (sl<PaymentRemoteDataSource>() as FixturePaymentDataSource).outcome =
        FixturePaymentOutcome.decline;
    final router = GoRouter.of(
      tester.element(find.byType(UsaydMobileScaffold).first),
    );
    final result = router.push<bool>(AppRoute.subscribeConfirm, extra: 'q1');
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(await result, isTrue);
  });
}

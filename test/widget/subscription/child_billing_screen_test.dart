import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_refund_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/refund_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/renewal_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/billing_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/learner_ref.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/billing_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/renew_now_sheet.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

import '../../helpers/test_harness.dart';

/// USYD-783 · a guardian looks at a child's billing: every figure and every
/// action on the screen is that child's.

late FixtureBillingDataSource _billing;
late FixtureRenewalDataSource _renewal;
late FixtureRefundDataSource _refunds;
late FixtureGuardianDataSource _guardian;

Future<void> _open(
  WidgetTester t, {
  BillingStatus childStatus = BillingStatus.active,
  void Function()? configure,
  AppLocale locale = AppLocale.en,
  ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
}) async {
  await TestHarness.pumpApp(
    t,
    locale: locale,
    breakpoint: breakpoint,
    beforeLaunch: () {
      _billing = sl<BillingRemoteDataSource>() as FixtureBillingDataSource;
      _renewal = sl<RenewalRemoteDataSource>() as FixtureRenewalDataSource;
      _guardian = sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource;
      _refunds = sl<RefundRemoteDataSource>() as FixtureRefundDataSource;
      _billing.childStatus = childStatus;
      configure?.call();
    },
  );
  GoRouter.of(
    t.element(find.byType(UsaydMobileScaffold).first),
  ).go(AppRoute.billing);
  await t.pumpAndSettle();
}

Finder _key(String key) => find.byKey(ValueKey(key));

Future<void> _tap(WidgetTester t, Finder f) async {
  await t.ensureVisible(f);
  await t.pumpAndSettle();
  await t.tap(f);
  await t.pumpAndSettle();
}

/// The child’s status answers only once [gate] does.
void _slowChild(Future<void> gate) {
  sl.unregister<BillingRepository>();
  sl.registerSingleton<BillingRepository>(
    _Gated(BillingRepositoryImpl(_billing), gate),
  );
}

class _Gated implements BillingRepository {
  _Gated(this._inner, this._gate);

  final BillingRepository _inner;
  final Future<void> _gate;

  @override
  Future<SubscriptionSummary> getSummary({String? learnerId}) async {
    if (learnerId != null) await _gate;
    return _inner.getSummary(learnerId: learnerId);
  }

  @override
  Future<CreditWallet> getWallet({String? learnerId}) =>
      _inner.getWallet(learnerId: learnerId);

  @override
  Future<List<PaymentRecord>> getPayments({String? learnerId}) =>
      _inner.getPayments(learnerId: learnerId);

  @override
  Future<List<InvoiceRecord>> getInvoices({String? learnerId}) =>
      _inner.getInvoices(learnerId: learnerId);

  @override
  Future<Uri> getInvoiceLink(String invoiceId) =>
      _inner.getInvoiceLink(invoiceId);
}

/// c1 keeps a profile but loses the approved lessons consent.
void _withdraw() =>
    _guardian.children[0] = const GuardianChild(id: 'c1', name: 'Omar');

LearnerRef? _draftChild() => sl<SubscribeDraft>().forChild.state.data;

void main() {
  testWidgets('switching shows that learner’s plan and payments only', (
    t,
  ) async {
    await _open(t);
    expect(find.textContaining('Steady'), findsWidgets);
    expect(_key('billing-payment-p1'), findsOneWidget);

    await _tap(t, _key('switcher-c1'));
    expect(find.textContaining('Essential'), findsWidgets);
    expect(find.textContaining('Steady'), findsNothing);
    expect(_key('billing-payment-c1-p1'), findsOneWidget);
    expect(_key('billing-payment-p1'), findsNothing);
    // Looking is not choosing whom to buy for.
    expect(_draftChild(), isNull);

    await _tap(t, _key('switcher-self'));
    expect(_key('billing-payment-p1'), findsOneWidget);
    expect(_key('billing-payment-c1-p1'), findsNothing);
  });

  testWidgets('auto-renew off changes the child’s switch', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('renewal-toggle'));
    await _tap(t, _key('renewal-confirm'));
    expect(_renewal.childAutoRenew, isFalse);
    expect(_renewal.autoRenew, isTrue);
    expect(_renewal.previewLearners, ['c1']);
  });

  testWidgets('“Pay now” quotes the child’s price', (t) async {
    await _open(t, childStatus: BillingStatus.pastDue);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    Finder inSheet(String price) => find.descendant(
      of: find.byType(RenewNowSheet),
      matching: find.textContaining(price),
    );
    expect(inSheet('199'), findsWidgets);
    expect(inSheet('379'), findsNothing);
  });

  testWidgets('a refund asked for a child shows on the child’s payment', (
    t,
  ) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-payment-c1-p1'));
    final reads = _refunds.readLearners.length;
    await _tap(t, _key('billing-refund'));
    await _tap(t, _key('refund-reason-plan'));
    await _tap(t, _key('refund-preview'));
    await _tap(t, _key('refund-confirm'));
    // The sheet reads the request back with the child’s id.
    expect(_key('refund-status'), findsOneWidget);
    expect(_refunds.readLearners.sublist(reads), everyElement('c1'));
    expect(_refunds.readLearners.length, greaterThan(reads));
  });

  testWidgets('“Manage renewal” previews the child’s', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    expect(_renewal.previewLearners, ['c1']);
  });

  testWidgets('a child’s price change is answered for the child', (t) async {
    await _open(t, childStatus: BillingStatus.renewalDueSoon);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    // The price moves while the sheet is open: the child’s is read again.
    _renewal.changesOnConfirm = true;
    await _tap(t, _key('price-accept'));
    expect(_renewal.childPriceAnswered, isFalse);
    expect(find.textContaining('229'), findsWidgets);
    await _tap(t, find.widgetWithText(UsaydButton, 'Confirm'));
    await _tap(t, _key('price-accept'));
    expect(_renewal.childPriceAnswered, isTrue);
    expect(_renewal.priceChangeAnswered, isFalse);
  });

  testWidgets('without consent a new price cannot be accepted', (t) async {
    await _open(
      t,
      childStatus: BillingStatus.renewalDueSoon,
      configure: _withdraw,
    );
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    expect(_key('price-accept'), findsNothing);
    await _tap(t, _key('price-turn-off'));
    expect(_renewal.childAutoRenew, isFalse);
    expect(_renewal.autoRenew, isTrue);
  });

  testWidgets('a late answer for a child never reaches my screen', (t) async {
    final gate = Completer<void>();
    await _open(t, configure: () => _slowChild(gate.future));
    await t.tap(_key('switcher-c1'));
    await t.pump();
    await _tap(t, _key('switcher-self'));
    gate.complete();
    await t.pumpAndSettle();
    expect(_key('billing-payment-p1'), findsOneWidget);
    expect(_key('billing-payment-c1-p1'), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('a child gone on refresh falls back to me', (t) async {
    await _open(t);
    await _tap(t, _key('switcher-c1'));
    _guardian.children.removeAt(0);
    await t
        .widget<UsaydMobileScaffold>(find.byType(UsaydMobileScaffold))
        .onRefresh!();
    await t.pumpAndSettle();
    expect(_key('billing-payment-p1'), findsOneWidget);
    expect(_key('billing-payment-c1-p1'), findsNothing);
  });

  testWidgets('a withdrawn consent: readable, nothing can be bought', (
    t,
  ) async {
    await _open(t, childStatus: BillingStatus.pastDue, configure: _withdraw);
    await _tap(t, _key('switcher-c1'));
    expect(_key('billing-payment-c1-p1'), findsOneWidget);
    expect(_key('billing-status-action'), findsNothing);
    expect(
      find.text('Omar needs your approval for lessons first.'),
      findsOneWidget,
    );
  });

  testWidgets('a withdrawn consent still allows turning auto-renew off only', (
    t,
  ) async {
    await _open(t, configure: _withdraw);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('renewal-toggle'));
    await _tap(t, _key('renewal-confirm'));
    expect(_renewal.childAutoRenew, isFalse);
    await _tap(t, find.text('Close'));
    expect(_key('renewal-toggle'), findsNothing);
    expect(_key('billing-status-action'), findsNothing);
  });

  testWidgets('“See plans” buys for the learner being viewed', (t) async {
    await _open(t, childStatus: BillingStatus.none);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    expect(_draftChild()?.id, 'c1');
  });

  testWidgets('“See plans” for myself drops a child chosen earlier', (t) async {
    await _open(t, configure: () => _billing.status = BillingStatus.none);
    sl<SubscribeDraft>().pickLearner(const LearnerRef(id: 'c1', name: 'Omar'));
    await _tap(t, _key('billing-status-action'));
    expect(_draftChild(), isNull);
  });

  testWidgets('a child’s offer is prefilled for that child', (t) async {
    await _open(t, childStatus: BillingStatus.expired);
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    expect(_draftChild()?.id, 'c1');
    expect(sl<SubscribeDraft>().selection?.planId, 'plan-essential');
  });

  testWidgets('an offer naming someone else is not prefilled', (t) async {
    await _open(
      t,
      childStatus: BillingStatus.expired,
      configure: () => _renewal.offerLearnerId = 'c2',
    );
    await _tap(t, _key('switcher-c1'));
    await _tap(t, _key('billing-status-action'));
    expect(_draftChild()?.id, 'c1');
    expect(sl<SubscribeDraft>().selection, isNull);
  });

  testWidgets('a child’s pending payment has no activation action', (t) async {
    await _open(t, childStatus: BillingStatus.pendingPayment);
    await _tap(t, _key('switcher-c1'));
    expect(_key('billing-status-action'), findsNothing);
  });

  testWidgets('a failed child list leaves my billing usable, with retry', (
    t,
  ) async {
    await _open(t, configure: () => _guardian.failChildren = true);
    expect(_key('billing-payment-p1'), findsOneWidget);
    _guardian.failChildren = false;
    await _tap(t, _key('switcher-retry'));
    expect(_key('switcher-c1'), findsOneWidget);
  });

  testWidgets('no children, no switcher', (t) async {
    await _open(t, configure: () => _guardian.children.clear());
    expect(_key('switcher-self'), findsNothing);
    expect(_key('billing-payment-p1'), findsOneWidget);
  });

  testWidgets('Arabic on a compact phone', (t) async {
    await _open(
      t,
      locale: AppLocale.ar,
      breakpoint: ScreenBreakpoint.compactPhone,
    );
    await _tap(t, _key('switcher-c1'));
    expect(find.text('عرض اشتراك'), findsOneWidget);
    expect(t.takeException(), isNull);
  });
}

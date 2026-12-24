import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_refund_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_renewal_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/billing_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/refund_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/renewal_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/invoice_opener.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/auto_renew_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/billing_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/refund_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/refunds_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/renew_now_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/renewal_view_model.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

class _Opener implements InvoiceOpener {
  @override
  Future<bool> open(Uri url) async => true;
}

/// USYD-783 · billing for a guardian's child: every read is the child's and
/// every write lands on the child's subscription or payment.
void main() {
  late FixtureBillingDataSource billing;
  late FixtureRenewalDataSource renewal;
  late FixtureRefundDataSource refunds;

  setUp(() {
    final scenario = FixtureScenario();
    final time = FixtureTime(_Clock());
    billing = FixtureBillingDataSource(scenario, time);
    renewal = FixtureRenewalDataSource(scenario, time, billing);
    refunds = FixtureRefundDataSource(scenario, time);
  });

  Future<BillingViewModel> billingFor(String? learner) async {
    final vm = BillingViewModel(
      repository: BillingRepositoryImpl(billing),
      clock: _Clock(),
      opener: _Opener(),
      learnerId: learner,
    );
    await vm.load();
    return vm;
  }

  test('the status, credits, payments and invoices are the child’s', () async {
    final s = (await billingFor('c1')).snapshot.state.data!;
    expect(s.summary.planName?.en, 'Essential');
    expect(s.wallet.balance.available, 1);
    expect(s.payments.map((p) => p.id), ['c1-p1']);
    expect(s.payments.single.lines.first.label.en, startsWith('Essential'));
    expect(s.invoices.map((i) => i.id), ['c1-i1']);

    final own = (await billingFor(null)).snapshot.state.data!;
    expect(own.summary.planName?.en, 'Steady');
    expect(own.payments.map((p) => p.id), isNot(contains('c1-p1')));
  });

  test('another family’s learner is refused', () async {
    final vm = await billingFor('stranger');
    expect(vm.snapshot.state.data, isNull);
  });

  test('turning renewal off changes the child’s, not the guardian’s', () async {
    final repo = RenewalRepositoryImpl(renewal);
    final state = RenewalViewModel(repository: repo, learnerId: 'c1');
    await state.load();
    final sub = state.renewal.state.data!.subscriptionId;
    expect(sub, 'sub-c1');
    final change = AutoRenewViewModel(
      repository: repo,
      subscriptionId: sub,
      enable: false,
      learnerId: 'c1',
    );
    await change.start();
    await change.confirm();
    expect(change.phase.state.data, AutoRenewPhase.done);
    expect(renewal.childAutoRenew, isFalse);
    expect(renewal.autoRenew, isTrue);
  });

  test('“Renew now” quotes the child’s price', () async {
    final vm = RenewNowViewModel(
      repository: RenewalRepositoryImpl(renewal),
      learnerId: 'c1',
    );
    await vm.load();
    expect(vm.quote.state.data!.total.minor, 19900);
  });

  test('a refund request on the child’s payment shows for the child', () async {
    final repo = RefundRepositoryImpl(refunds);
    final ask = RefundViewModel(
      repository: repo,
      paymentId: 'c1-p1',
      learnerId: 'c1',
    );
    await ask.start();
    ask.pick('other');
    await ask.showPreview();
    await ask.confirm();
    expect(ask.phase.state.data, RefundPhase.done);

    // Asking again finds it, so it is read with the child’s id.
    final again = RefundViewModel(
      repository: repo,
      paymentId: 'c1-p1',
      learnerId: 'c1',
    );
    await again.start();
    expect(again.phase.state.data, RefundPhase.tracking);

    final list = RefundsViewModel(repository: repo, learnerId: 'c1');
    await list.load();
    expect(list.byPayment.state.data.keys, ['c1-p1']);
    final own = RefundsViewModel(repository: repo);
    await own.load();
    expect(own.byPayment.state.data, isEmpty);
  });

  test('a child who never subscribed has nothing', () async {
    final s = (await billingFor('c2')).snapshot.state.data!;
    expect(s.payments, isEmpty);
    expect(s.invoices, isEmpty);
    await expectLater(
      () async => billing.statusOf('x'),
      throwsA(isA<Failure>()),
    );
  });
}

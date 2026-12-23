import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_billing_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/subscription/data/datasources/billing_remote_data_source.dart';
import 'package:usayd_flutter/features/subscription/data/repositories/billing_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/data/url_invoice_opener.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/invoice_opener.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/billing_view_model.dart';

class _Opener implements InvoiceOpener {
  final opened = <Uri>[];
  bool result = true;

  @override
  Future<bool> open(Uri link) async {
    opened.add(link);
    return result;
  }
}

final _now = DateTime.utc(2026, 12, 9, 10);

({
  BillingViewModel vm,
  FixtureBillingDataSource data,
  FixtureScenario s,
  _Opener opener,
})
_make() {
  final s = FixtureScenario();
  final data = FixtureBillingDataSource(s, FixtureTime(FixedClock(_now)));
  final opener = _Opener();
  final vm = BillingViewModel(
    repository: BillingRepositoryImpl(data),
    clock: FixedClock(_now),
    opener: opener,
  );
  return (vm: vm, data: data, s: s, opener: opener);
}

void main() {
  group('the status card follows the server', () {
    for (final status in BillingStatus.values) {
      test('$status is shown as the server names it', () async {
        final t = _make();
        t.data.status = status;
        await t.vm.load();
        final snap = t.vm.snapshot.state.data!;
        expect(snap.summary.status, status);
        expect(snap.fetchedAtUtc, _now);
        t.vm.dispose();
      });
    }

    test('never subscribed: no payments, invoices or credits', () async {
      final t = _make();
      t.data.status = BillingStatus.none;
      await t.vm.load();
      final snap = t.vm.snapshot.state.data!;
      expect(snap.payments, isEmpty);
      expect(snap.invoices, isEmpty);
      expect(snap.wallet.history, isEmpty);
      expect(snap.wallet.balance.available, 0);
    });

    test('the sample server carries each field a card needs', () async {
      final t = _make();
      for (final status in BillingStatus.values) {
        t.data.status = status;
        await t.vm.load();
        final s = t.vm.snapshot.state.data!.summary;
        switch (status) {
          case BillingStatus.active || BillingStatus.renewalDueSoon:
            expect(s.nextChargeUtc, isNotNull);
            expect(s.nextCharge, isNotNull);
          case BillingStatus.pastDue:
            expect(s.issue, isNotNull);
            expect(s.atRisk, isNotNull);
          case BillingStatus.cancelled || BillingStatus.expired:
            expect(s.endsAtUtc, isNotNull);
            expect(s.canResubscribe, isTrue);
          case BillingStatus.none || BillingStatus.pendingPayment:
            expect(s.nextCharge, isNull);
        }
      }
    });
  });

  group('wallet and payments', () {
    test('every balance type and every reason is covered', () async {
      final t = _make();
      await t.vm.load();
      final w = t.vm.snapshot.state.data!.wallet;
      final b = w.balance;
      expect([
        b.available,
        b.reserved,
        b.consumed,
        b.returned,
        b.expired,
        b.expiringSoon,
      ], everyElement(greaterThan(0)));
      expect(b.expiringOnUtc, isNotNull);
      expect({
        for (final e in w.history) e.reason,
      }, CreditReason.values.toSet());
    });

    test('a refund is offered only on a payment the server marks', () async {
      final t = _make();
      await t.vm.load();
      final eligible = [
        for (final p in t.vm.snapshot.state.data!.payments)
          if (p.refundEligible) p.id,
      ];
      expect(eligible, ['p1']);
    });

    test('a payment has no card field: only a label and a reference', () async {
      final t = _make();
      await t.vm.load();
      final p = t.vm.snapshot.state.data!.payments.first;
      expect(p.methodLabel, isNotNull);
      expect(p.providerReference, isNotNull);
      expect(p.lines, isNotEmpty);
    });
  });

  group('failures', () {
    test('a failed refresh keeps the last good view', () async {
      final t = _make();
      await t.vm.load();
      final first = t.vm.snapshot.state.data;
      t.s.value = FixtureState.offline;
      await t.vm.load();
      final state = t.vm.snapshot.state;
      expect(state, isA<GenericErrorState<BillingSnapshot?>>());
      expect(state.data, same(first));
    });

    test('with nothing loaded yet an error leaves no view', () async {
      final t = _make();
      t.s.value = FixtureState.error;
      await t.vm.load();
      expect(t.vm.snapshot.state.data, isNull);
    });

    test('production binding reports NOT_INTEGRATED for every read', () async {
      const pending = PendingBillingRemoteDataSource();
      for (final call in <Future<Object?> Function()>[
        pending.getSummary,
        pending.getWallet,
        pending.getPayments,
        pending.getInvoices,
        () => pending.getInvoiceLink('i1'),
      ]) {
        await expectLater(
          call(),
          throwsA(
            isA<Failure>().having(
              (f) => f.kind,
              'kind',
              FailureKind.notIntegrated,
            ),
          ),
        );
      }
    });
  });

  group('invoices', () {
    test('a fresh link is asked for on every open, never kept', () async {
      final t = _make();
      await t.vm.load();
      expect(await t.vm.openInvoice('i1'), InvoiceOpenResult.opened);
      expect(await t.vm.openInvoice('i1'), InvoiceOpenResult.opened);
      expect(t.opener.opened, hasLength(2));
      expect(t.opener.opened.first.scheme, 'https');
      expect(t.data.lastLinkFor, 'i1');
    });

    test('a viewer that cannot open it is reported', () async {
      final t = _make();
      t.opener.result = false;
      expect(await t.vm.openInvoice('i1'), InvoiceOpenResult.unavailable);
    });

    test('a link the server refuses is reported', () async {
      final t = _make();
      expect(await t.vm.openInvoice('gone'), InvoiceOpenResult.unavailable);
      expect(t.opener.opened, isEmpty);
    });

    test('a second tap while one is opening is ignored', () async {
      final t = _make();
      t.s.latency = const Duration(milliseconds: 20);
      final first = t.vm.openInvoice('i1');
      expect(await t.vm.openInvoice('r1'), InvoiceOpenResult.unavailable);
      expect(await first, InvoiceOpenResult.opened);
      expect(t.opener.opened, hasLength(1));
      expect(t.vm.opening.state.data, isNull);
    });

    test('only https links open', () async {
      const opener = UrlInvoiceOpener();
      expect(await opener.open(Uri.parse('http://example.com/a.pdf')), isFalse);
      expect(await opener.open(Uri.parse('file:///etc/passwd')), isFalse);
      expect(await opener.open(Uri.parse('javascript:alert(1)')), isFalse);
    });
  });
}

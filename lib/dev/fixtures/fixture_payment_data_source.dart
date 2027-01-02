import 'dart:async';

import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/payment_remote_data_source.dart';
import '../../features/subscription/domain/entities/payment_entities.dart';
import '../../features/subscription/domain/payment_ports.dart';
import 'fixture_scenario.dart';

/// How the sample provider answers.
enum FixturePaymentOutcome { success, decline, pending, cancel }

/// SAMPLE payments. No money moves and no page opens.
class FixturePaymentDataSource implements PaymentRemoteDataSource {
  FixturePaymentDataSource(this.scenario);

  final FixtureScenario scenario;

  /// What the sample server does elsewhere once a payment succeeds.
  void Function()? onSucceeded;

  /// Dev menu and tests.
  var outcome = FixturePaymentOutcome.success;

  final _byKey = <String, String>{};
  String? _open;

  /// How many different payments were started (tests).
  int get started => _byKey.length;

  @override
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  }) => scenario.run(() {
    final id = _byKey.putIfAbsent(
      idempotencyKey,
      () => 'sample-payment-${_byKey.length + 1}',
    );
    _open = id;
    return CheckoutSession(
      paymentId: id,
      payUrl: Uri.https('pay.sample.invalid', '/checkout/$id'),
    );
  });

  @override
  Future<PaymentState> getStatus(String paymentId) => scenario.run(() {
    final status = switch (outcome) {
      FixturePaymentOutcome.success => PaymentStatus.succeeded,
      FixturePaymentOutcome.decline => PaymentStatus.failed,
      FixturePaymentOutcome.pending => PaymentStatus.pending,
      FixturePaymentOutcome.cancel => PaymentStatus.cancelled,
    };
    if (status != PaymentStatus.pending) _open = null;
    if (status == PaymentStatus.succeeded) onSucceeded?.call();
    return PaymentState(
      paymentId: paymentId,
      status: status,
      reason: status == PaymentStatus.failed
          ? const LocalizedText(
              ar: 'رفض البنك العملية (بيانات تجريبية).',
              en: 'The bank declined the payment (sample).',
            )
          : null,
    );
  });

  @override
  Future<PaymentState?> findPending() => scenario.run(
    () => _open == null
        ? null
        : PaymentState(paymentId: _open!, status: PaymentStatus.pending),
    empty: () => null,
  );
}

class FixturePaymentHandoff implements PaymentHandoff {
  final opened = <Uri>[];

  @override
  Future<bool> open(Uri payUrl) async {
    opened.add(payUrl);
    return true;
  }
}

class InMemoryPendingPaymentStore implements PendingPaymentStore {
  PendingPayment? payment;
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<PendingPayment?> read() async => payment;

  @override
  Future<void> write(PendingPayment next) async {
    payment = next;
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    payment = null;
    _changes.add(null);
  }
}

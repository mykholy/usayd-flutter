import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_payment_data_source.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/payment_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/payment_ports.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/payment_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/payment_view_model.dart';

class _Repo implements PaymentRepository {
  final keys = <String>[];
  final asked = <String>[];
  var statuses = <PaymentStatus?>[PaymentStatus.succeeded]; // null: offline
  Failure? startFails;
  PaymentState? pending;

  @override
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    final f = startFails;
    startFails = null;
    if (f != null) throw f;
    return CheckoutSession(
      paymentId: 'p1',
      payUrl: Uri.https('pay.sample.invalid'),
    );
  }

  @override
  Future<PaymentState> getStatus(String paymentId) async {
    asked.add(paymentId);
    final next = statuses.length > 1 ? statuses.removeAt(0) : statuses.first;
    if (next == null) throw const Failure.offline();
    return PaymentState(paymentId: paymentId, status: next);
  }

  @override
  Future<PaymentState?> findPending() async {
    if (findFails) throw const Failure.offline();
    return pending;
  }

  var findFails = false;
}

class _Updates implements PaymentUpdates {
  final controller = StreamController<String>.broadcast();

  @override
  Stream<String> get paymentIds => controller.stream;
}

void main() {
  late _Repo repo;
  late FixturePaymentHandoff handoff;
  late InMemoryPendingPaymentStore store;
  late _Updates updates;
  late List<Duration> waits;

  PaymentViewModel make({
    String? account = 'a1',
    Timer Function(Duration, void Function())? timer,
  }) => PaymentViewModel(
    repository: repo,
    handoff: handoff,
    store: store,
    updates: updates,
    accountId: () => account,
    timer:
        timer ??
        (d, done) {
          waits.add(d);
          return Timer(Duration.zero, done);
        },
  );

  setUp(() {
    repo = _Repo();
    handoff = FixturePaymentHandoff();
    store = InMemoryPendingPaymentStore();
    updates = _Updates();
    waits = [];
  });

  test('success, decline and cancel end the payment', () async {
    for (final (status, phase) in [
      (PaymentStatus.succeeded, PaymentPhase.succeeded),
      (PaymentStatus.failed, PaymentPhase.failed),
      (PaymentStatus.cancelled, PaymentPhase.cancelled),
    ]) {
      repo.statuses = [status];
      final vm = make();
      await vm.pay('q1');
      expect(vm.phase.state.data, phase);
      expect(store.payment, isNull);
    }
    // A new attempt after a final answer uses a new key.
    expect(repo.keys.toSet(), hasLength(3));
  });

  test('pending polls for about two minutes and keeps the record', () async {
    repo.statuses = [PaymentStatus.pending];
    final vm = make();
    await vm.pay('q1');
    expect(vm.phase.state.data, PaymentPhase.stillPending);
    final total = waits.fold(0, (s, d) => s + d.inSeconds);
    expect(total, inInclusiveRange(100, 140));
    expect(store.payment?.paymentId, 'p1');
  });

  test('an offline read is not a failure', () async {
    repo.statuses = [null, PaymentStatus.succeeded];
    final vm = make();
    await vm.pay('q1');
    expect(vm.phase.state.data, PaymentPhase.succeeded);
  });

  test('a retry of the start reuses the key', () async {
    repo.startFails = const Failure.offline();
    final vm = make();
    await vm.pay('q1');
    expect(vm.phase.state.data, PaymentPhase.notStarted);
    await make().pay('q1'); // as after a restart
    expect(repo.keys, hasLength(2));
    expect(repo.keys.toSet(), hasLength(1));
  });

  test('a double tap starts one checkout', () async {
    final vm = make();
    await Future.wait([vm.pay('q1'), vm.pay('q1')]);
    expect(repo.keys, hasLength(1));
    expect(handoff.opened, hasLength(1));
  });

  test('a closed pay page opens again, for the same payment', () async {
    repo.statuses = [PaymentStatus.pending];
    await make().pay('q1');
    await make().pay('q1');
    expect(handoff.opened, hasLength(2));
    expect(repo.keys.toSet(), hasLength(1));
    final vm = make();
    await vm.resume();
    expect(vm.canContinue, isTrue);
    await vm.continuePayment();
    expect(handoff.opened, hasLength(3));
    expect(repo.keys.toSet(), hasLength(1));
  });

  test('without a record, the server is asked before paying', () async {
    repo
      ..pending = const PaymentState(
        paymentId: 'p9',
        status: PaymentStatus.pending,
      )
      ..statuses = [PaymentStatus.pending];
    await make().pay('q1'); // as after signing out and in again
    expect(repo.keys, isEmpty);
    expect(repo.asked, contains('p9'));
  });

  test('no payment starts when that lookup fails', () async {
    repo.findFails = true;
    final vm = make();
    await vm.pay('q1');
    expect(vm.phase.state.data, PaymentPhase.notStarted);
    expect(repo.keys, isEmpty);
  });

  test('an open payment is answered, not started again', () async {
    repo.statuses = [PaymentStatus.pending];
    await make().pay('q1');
    repo.statuses = [PaymentStatus.succeeded];
    final vm = make();
    await vm.pay('q2');
    expect(repo.keys, hasLength(1));
    expect(vm.phase.state.data, PaymentPhase.succeeded);
  });

  test('resume uses the record, else asks the server', () async {
    store.payment = const PendingPayment(
      accountId: 'a1',
      quoteId: 'q1',
      idempotencyKey: 'k',
      paymentId: 'p7',
    );
    await make().resume();
    expect(repo.asked, ['p7']);

    repo.pending = const PaymentState(
      paymentId: 'p8',
      status: PaymentStatus.pending,
    );
    await make().resume();
    expect(repo.asked.last, 'p8');
  });

  test('another account never reads the record', () async {
    store.payment = const PendingPayment(
      accountId: 'someone-else',
      quoteId: 'q1',
      idempotencyKey: 'k',
      paymentId: 'p7',
    );
    await make().resume();
    expect(repo.asked, isEmpty);
    await make().pay('q1');
    expect(repo.keys.single, isNot('k'));
  });

  test('a push ends the wait early', () async {
    repo.statuses = [PaymentStatus.pending, PaymentStatus.succeeded];
    final waiting = Completer<void>();
    final vm = make(
      timer: (_, _) {
        waiting.complete();
        return Timer(const Duration(days: 1), () {}); // never in this test
      },
    );
    final paying = vm.pay('q1');
    await waiting.future;
    updates.controller.add('p1');
    await paying;
    expect(vm.phase.state.data, PaymentPhase.succeeded);
  });
}

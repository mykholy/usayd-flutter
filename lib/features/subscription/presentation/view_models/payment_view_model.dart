import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/payment_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/payment_ports.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/payment_repository.dart';

enum PaymentPhase {
  idle,
  starting, // asking the server for the pay page
  confirming, // asking the server for the answer
  stillPending, // no final answer yet; the learner may leave
  succeeded,
  failed, // declined: see [PaymentViewModel.reason]
  cancelled, // back to the review
  notStarted, // no payment page; trying again is safe
}

/// USYD-777 · pay a quote and wait for the server's answer. Coming back from
/// the pay page proves nothing: only [PaymentRepository.getStatus] counts.
/// The Idempotency-Key is stored before the start call, so a retry or a
/// restart never pays twice.
class PaymentViewModel {
  PaymentViewModel({
    required PaymentRepository repository,
    required PaymentHandoff handoff,
    required PendingPaymentStore store,
    required PaymentUpdates updates,
    required String? Function() accountId,
    Future<void> Function(Duration) wait = Future<void>.delayed,
  }) : _repository = repository,
       _handoff = handoff,
       _store = store,
       _accountId = accountId,
       _wait = wait {
    _updates = updates.paymentIds.listen((id) {
      if (id == _paymentId) _nudge?.complete();
      if (id == _paymentId) _nudge = null;
    });
  }

  /// Waits between status reads: about two minutes in all.
  static const backoff = [1, 2, 3, 5, 8, 13, 15, 15, 15, 15, 15, 15];

  final PaymentRepository _repository;
  final PaymentHandoff _handoff;
  final PendingPaymentStore _store;
  final String? Function() _accountId;
  final Future<void> Function(Duration) _wait;
  late final StreamSubscription<String> _updates;
  Completer<void>? _nudge;
  String? _paymentId;
  bool _busy = false;
  bool _isDisposed = false;

  final GenericCubit<PaymentPhase> phase = GenericCubit(PaymentPhase.idle);

  /// The server's reason for the last decline.
  PaymentState? lastState;

  /// Pays [quoteId]. A second tap while one runs does nothing.
  Future<void> pay(String quoteId) => _once(() async {
    final account = _accountId();
    if (account == null) return _set(PaymentPhase.notStarted);
    var record = await _record(account);
    final openId = record?.paymentId;
    // A payment that is still open is answered before another starts.
    if (openId != null) return _poll(openId);
    if (record == null || record.quoteId != quoteId) {
      record = PendingPayment(
        accountId: account,
        quoteId: quoteId,
        idempotencyKey: newIdempotencyKey(),
      );
    }
    _set(PaymentPhase.starting);
    await _store.write(record);
    final CheckoutSession session;
    try {
      session = await _repository.startCheckout(
        quoteId: record.quoteId,
        idempotencyKey: record.idempotencyKey,
      );
    } on Failure {
      return _set(PaymentPhase.notStarted);
    }
    // Stored before the page opens: the app may be killed while away.
    await _store.write(record.withPayment(session.paymentId));
    if (!await _handoff.open(session.payUrl)) {
      // Nothing was shown. The same key gives the same payment next time.
      await _store.write(record);
      return _set(PaymentPhase.notStarted);
    }
    await _poll(session.paymentId);
  });

  /// Reads the answer for [paymentId]: a return link, or the app coming back.
  Future<void> confirm(String paymentId) => _once(() => _poll(paymentId));

  /// On launch: carries on with a payment that has no answer yet.
  Future<void> resume() => _once(() async {
    final account = _accountId();
    if (account == null) return;
    var id = (await _record(account))?.paymentId;
    if (id == null) {
      try {
        id = (await _repository.findPending())?.paymentId;
      } on Failure {
        return;
      }
    }
    if (id != null) await _poll(id);
  });

  Future<PendingPayment?> _record(String account) async {
    final record = await _store.read();
    return record?.accountId == account ? record : null;
  }

  Future<void> _poll(String paymentId) async {
    _paymentId = paymentId;
    _set(PaymentPhase.confirming);
    for (var i = 0; !_isDisposed; i++) {
      // Made before the read, so a push during it is not lost.
      final nudge = _nudge = Completer<void>();
      try {
        final state = await _repository.getStatus(paymentId);
        if (state.status != PaymentStatus.pending) return await _finish(state);
      } on Failure {
        // Offline or a server fault: the payment is still open.
      }
      if (i >= backoff.length) break;
      await Future.any([_wait(Duration(seconds: backoff[i])), nudge.future]);
    }
    _set(PaymentPhase.stillPending);
  }

  Future<void> _finish(PaymentState state) async {
    lastState = state;
    await _store.clear();
    _set(switch (state.status) {
      PaymentStatus.succeeded => PaymentPhase.succeeded,
      PaymentStatus.failed => PaymentPhase.failed,
      PaymentStatus.cancelled => PaymentPhase.cancelled,
      PaymentStatus.pending => PaymentPhase.stillPending,
    });
  }

  Future<void> _once(Future<void> Function() action) async {
    if (_busy || _isDisposed) return;
    _busy = true;
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  void _set(PaymentPhase next) {
    if (!_isDisposed) phase.onUpdateData(next);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    unawaited(_updates.cancel());
    phase.close();
  }
}

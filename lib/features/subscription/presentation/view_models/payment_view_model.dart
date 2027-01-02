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
    void Function()? onStarted,
    Timer Function(Duration, void Function()) timer = Timer.new,
  }) : _repository = repository,
       _handoff = handoff,
       _store = store,
       _accountId = accountId,
       _onStarted = onStarted ?? _nothing,
       _timer = timer {
    _updates = updates.paymentIds.listen((id) {
      if (id == _paymentId) _wake();
    });
  }

  static void _nothing() {}

  /// Waits between status reads: about two minutes in all.
  static const backoff = [1, 2, 3, 5, 8, 13, 15, 15, 15, 15, 15, 15];

  final PaymentRepository _repository;
  final PaymentHandoff _handoff;
  final PendingPaymentStore _store;
  final String? Function() _accountId;
  final void Function() _onStarted;
  final Timer Function(Duration, void Function()) _timer;
  late final StreamSubscription<String> _updates;
  Completer<void>? _nudge;
  String? _paymentId;
  bool _busy = false;
  bool _isDisposed = false;

  final GenericCubit<PaymentPhase> phase = GenericCubit(PaymentPhase.idle);

  /// The pending payment was started here, so its page can be opened again.
  bool canContinue = false;

  /// The server's reason for the last decline.
  PaymentState? lastState;

  /// Pays [quoteId]. A second tap while one runs does nothing.
  Future<void> pay(String quoteId) => _once(() async {
    final account = _accountId();
    if (account == null) return _set(PaymentPhase.notStarted);
    _onStarted();
    var record = await _record(account);
    final openId = record?.paymentId;
    if (record != null && openId != null) {
      // A payment that is still open is answered before another starts.
      if (record.quoteId != quoteId) return _poll(openId);
      // Same quote: the learner closed the page, or never finished on it.
      return _reopen(record);
    }
    if (record == null || record.quoteId != quoteId) {
      // No record here does not mean no payment: signing out forgets it.
      try {
        final open = await _repository.findPending();
        if (open != null) return await _poll(open.paymentId);
      } on Failure {
        return _set(PaymentPhase.notStarted);
      }
      record = PendingPayment(
        accountId: account,
        quoteId: quoteId,
        idempotencyKey: newIdempotencyKey(),
      );
    }
    await _start(record);
  });

  /// “Continue payment”: the page again, for the same payment.
  Future<void> continuePayment() => _once(() async {
    final account = _accountId();
    final record = account == null ? null : await _record(account);
    if (record?.paymentId != null) await _reopen(record!);
  });

  Future<void> _reopen(PendingPayment record) async {
    try {
      final state = await _repository.getStatus(record.paymentId!);
      if (state.status != PaymentStatus.pending) {
        _paymentId = state.paymentId;
        return await _finish(state);
      }
    } on Failure {
      // Unknown: the same key can only give back the same payment.
    }
    await _start(record);
  }

  Future<void> _start(PendingPayment record) async {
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
      // The same key gives the same payment next time.
      return _set(PaymentPhase.notStarted);
    }
    await _poll(session.paymentId);
  }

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

  void _wake() {
    final nudge = _nudge;
    if (nudge != null && !nudge.isCompleted) nudge.complete();
  }

  /// Asks again about the same payment: “Check again”, back online, or the
  /// app returning to the foreground.
  Future<void> recheck() => _once(() async {
    final id = _paymentId;
    if (id != null) await _poll(id);
  });

  Future<PendingPayment?> _record(String account) async {
    final record = await _store.read();
    return record?.accountId == account ? record : null;
  }

  Future<void> _poll(String paymentId) async {
    _paymentId = paymentId;
    _onStarted();
    final account = _accountId();
    canContinue =
        account != null && (await _record(account))?.paymentId == paymentId;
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
      final timer = _timer(Duration(seconds: backoff[i]), _wake);
      await nudge.future;
      timer.cancel();
    }
    _set(PaymentPhase.stillPending);
  }

  Future<void> _finish(PaymentState state) async {
    lastState = state;
    // A link can name any payment: only its own record is forgotten.
    if ((await _store.read())?.paymentId == state.paymentId) {
      await _store.clear();
    }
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
    _wake();
    unawaited(_updates.cancel());
    phase.close();
  }
}

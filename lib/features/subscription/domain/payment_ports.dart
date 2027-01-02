import 'entities/payment_entities.dart';

/// Opens the place where the learner pays. A hosted page today; the web or
/// an in-app purchase can replace it without touching the screens
/// (USYD-770 D1).
abstract interface class PaymentHandoff {
  /// False when nothing could be opened.
  Future<bool> open(Uri payUrl);
}

/// The device's record of the open payment.
abstract interface class PendingPaymentStore {
  Future<PendingPayment?> read();

  Future<void> write(PendingPayment payment);

  Future<void> clear();

  /// Fires after every write and clear.
  Stream<void> get changes;
}

/// Whether this launch already reopened its pending payment.
class PaymentResume {
  bool done = false;
}

/// Payment ids whose status changed, from a push. Only a nudge to ask the
/// server again.
abstract interface class PaymentUpdates {
  Stream<String> get paymentIds;
}

class NoPaymentUpdates implements PaymentUpdates {
  const NoPaymentUpdates();

  @override
  Stream<String> get paymentIds => const Stream.empty();
}

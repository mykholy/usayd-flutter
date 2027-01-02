import '../../../../core/contracts/api_contract.dart';
import '../entities/payment_entities.dart';

/// Data port for paying (USYD-777). PROPOSED API (USYD-771): the implemented
/// `/me/checkout` takes a plan code and the sandbox provider only, with no
/// quote, hold, key or pay page, so production reports `NOT_INTEGRATED`.
/// Throws `Failure`.
abstract interface class PaymentRepository {
  /// Starts paying a quote. The same [idempotencyKey] on a retry gives back
  /// the same payment.
  @ProposedApi('USYD-771', 'post__v1_checkout')
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  });

  @ProposedApi('USYD-771', 'get__v1_payments_id')
  Future<PaymentState> getStatus(String paymentId);

  /// The learner's payment that is still open, if any (G4). For a restart
  /// when the device has no record.
  @ProposedApi('USYD-771', 'get__v1_me_payments_pending')
  Future<PaymentState?> findPending();
}

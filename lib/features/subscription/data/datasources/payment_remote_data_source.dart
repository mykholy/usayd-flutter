import '../../../../core/common/models/failure.dart';
import '../../domain/entities/payment_entities.dart';

/// Remote data source for PaymentRepository (PROPOSED API, USYD-771).
abstract interface class PaymentRemoteDataSource {
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  });

  Future<PaymentState> getStatus(String paymentId);

  Future<PaymentState?> findPending();
}

/// Production binding until the endpoints exist: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingPaymentRemoteDataSource implements PaymentRemoteDataSource {
  const PendingPaymentRemoteDataSource();

  @override
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<PaymentState> getStatus(String paymentId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<PaymentState?> findPending() =>
      Future.error(const Failure.notIntegrated());
}

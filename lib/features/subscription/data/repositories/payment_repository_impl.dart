import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/payment_entities.dart';
import '../../domain/repositories/payment_repository.dart';
import '../datasources/payment_remote_data_source.dart';

/// PaymentRepository backed by [PaymentRemoteDataSource].
class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl(this._remote);

  final PaymentRemoteDataSource _remote;

  @override
  Future<CheckoutSession> startCheckout({
    required String quoteId,
    required String idempotencyKey,
  }) => guardFailure(
    () =>
        _remote.startCheckout(quoteId: quoteId, idempotencyKey: idempotencyKey),
  );

  @override
  Future<PaymentState> getStatus(String paymentId) =>
      guardFailure(() => _remote.getStatus(paymentId));

  @override
  Future<PaymentState?> findPending() => guardFailure(_remote.findPending);
}

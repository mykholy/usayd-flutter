import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/refund_entities.dart';
import '../../domain/repositories/refund_repository.dart';
import '../datasources/refund_remote_data_source.dart';

/// RefundRepository backed by [RefundRemoteDataSource].
class RefundRepositoryImpl implements RefundRepository {
  const RefundRepositoryImpl(this._remote);

  final RefundRemoteDataSource _remote;

  @override
  Future<List<RefundRequest>> getRefunds({String? learnerId}) =>
      guardFailure(() => _remote.getRefunds(learnerId: learnerId));

  @override
  Future<RefundForm> getRefundForm(String paymentId) =>
      guardFailure(() => _remote.getRefundForm(paymentId));

  @override
  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  }) => guardFailure(
    () => _remote.previewRefund(
      paymentId: paymentId,
      reasonId: reasonId,
      note: note,
    ),
  );

  @override
  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  }) => guardFailure(
    () => _remote.requestRefund(
      paymentId: paymentId,
      previewId: previewId,
      reasonId: reasonId,
      idempotencyKey: idempotencyKey,
      note: note,
    ),
  );
}

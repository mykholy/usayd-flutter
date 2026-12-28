import '../../../../core/common/models/failure.dart';
import '../../domain/entities/refund_entities.dart';

/// Remote data source for RefundRepository (PROPOSED API, USYD-771).
abstract interface class RefundRemoteDataSource {
  Future<List<RefundRequest>> getRefunds({String? learnerId});

  Future<RefundForm> getRefundForm(String paymentId);

  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  });

  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  });
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingRefundRemoteDataSource implements RefundRemoteDataSource {
  const PendingRefundRemoteDataSource();

  @override
  Future<List<RefundRequest>> getRefunds({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<RefundForm> getRefundForm(String paymentId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  }) => Future.error(const Failure.notIntegrated());
}

import '../../../../core/contracts/api_contract.dart';
import '../entities/refund_entities.dart';

/// Data port for refund requests (USYD-782). Throws `Failure`.
///
/// Submitting is `requestRefund` (USYD-495, PROPOSED_UNAPPROVED); the rest has
/// no operation yet (USYD-771 G9, G13), and production binds a data source
/// that reports `NOT_INTEGRATED`. Conflict codes arrive in
/// `Failure.errorMessage`: `PREVIEW_CHANGED`, `ALREADY_REQUESTED`.
abstract interface class RefundRepository {
  /// Every request of the learner, with where it is (G13).
  @ProposedApi('USYD-771', 'get__v1_me_refund_requests')
  Future<List<RefundRequest>> getRefunds();

  /// Whether this payment can be refunded, the reasons, or why not (G9).
  @ProposedApi('USYD-771', 'get__v1_payments_id_refund_form')
  Future<RefundForm> getRefundForm(String paymentId);

  /// What the refund would do (G9).
  @ProposedApi('USYD-771', 'post__v1_payments_id_refund_preview')
  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  });

  /// Asks for the refund the learner was shown (USYD-495).
  @ProposedApi('USYD-495', 'requestRefund')
  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  });
}

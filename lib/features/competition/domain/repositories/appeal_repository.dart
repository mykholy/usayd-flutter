import '../../../../core/contracts/api_contract.dart';
import '../entities/result_appeal.dart';

/// Appeal of the learner's latest result (USYD-762). Throws `Failure`. Not
/// approved yet. Attachments are not part of it: no upload is approved.
abstract interface class AppealRepository {
  /// Null when nothing was sent.
  @ProposedApi('USYD-378', 'get__v1_me_result_appeal')
  Future<ResultAppeal?> getAppeal();

  /// The same [idempotencyKey] on a retry sends once.
  @ProposedApi('USYD-378', 'post__v1_me_result_appeal')
  Future<ResultAppeal> send({
    required AppealReason reason,
    required String details,
    required String idempotencyKey,
  });
}

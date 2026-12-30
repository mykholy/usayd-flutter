import '../../../../core/contracts/api_contract.dart';
import '../entities/competition_detail.dart';

/// Details and registration (USYD-762). Throws `Failure`. Not approved yet.
abstract interface class CompetitionDetailRepository {
  @ProposedApi('USYD-762', 'get__v1_competitions_id')
  Future<CompetitionDetail> getDetail(String id);

  /// The same [idempotencyKey] on a retry registers once.
  @ProposedApi('USYD-762', 'post__v1_competitions_id_registrations')
  Future<CompetitionDetail> register({
    required String id,
    required String idempotencyKey,
  });
}

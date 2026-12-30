import '../../../../core/common/models/failure.dart';
import '../../domain/entities/competition_detail.dart';

/// Remote data source for CompetitionDetailRepository (PROPOSED, USYD-762).
abstract interface class CompetitionDetailRemoteDataSource {
  Future<CompetitionDetail> getDetail(String id);

  Future<CompetitionDetail> register({
    required String id,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved.
class PendingCompetitionDetailRemoteDataSource
    implements CompetitionDetailRemoteDataSource {
  const PendingCompetitionDetailRemoteDataSource();

  @override
  Future<CompetitionDetail> getDetail(String id) async =>
      throw const Failure('NOT_INTEGRATED');

  @override
  Future<CompetitionDetail> register({
    required String id,
    required String idempotencyKey,
  }) async => throw const Failure('NOT_INTEGRATED');
}

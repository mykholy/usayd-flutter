import '../../../../core/common/models/failure.dart';
import '../../domain/entities/result_appeal.dart';

/// Remote data source for AppealRepository (PROPOSED APIs, USYD-762).
abstract interface class AppealRemoteDataSource {
  Future<ResultAppeal?> getAppeal();

  Future<ResultAppeal> send({
    required AppealReason reason,
    required String details,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved.
class PendingAppealRemoteDataSource implements AppealRemoteDataSource {
  const PendingAppealRemoteDataSource();

  @override
  Future<ResultAppeal?> getAppeal() async =>
      throw const Failure('NOT_INTEGRATED');

  @override
  Future<ResultAppeal> send({
    required AppealReason reason,
    required String details,
    required String idempotencyKey,
  }) async => throw const Failure('NOT_INTEGRATED');
}

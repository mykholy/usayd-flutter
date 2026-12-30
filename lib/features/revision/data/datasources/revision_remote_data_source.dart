import '../../../../core/common/models/failure.dart';
import '../../domain/entities/revision_entities.dart';

/// Remote data source for RevisionRepository (PROPOSED APIs, USYD-762).
abstract interface class RevisionRemoteDataSource {
  Future<List<RevisionTask>> getTasks();

  Future<void> complete({
    required String taskId,
    required SelfCheck rating,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved.
class PendingRevisionRemoteDataSource implements RevisionRemoteDataSource {
  const PendingRevisionRemoteDataSource();

  @override
  Future<List<RevisionTask>> getTasks() async =>
      throw const Failure('NOT_INTEGRATED');

  @override
  Future<void> complete({
    required String taskId,
    required SelfCheck rating,
    required String idempotencyKey,
  }) async => throw const Failure('NOT_INTEGRATED');
}

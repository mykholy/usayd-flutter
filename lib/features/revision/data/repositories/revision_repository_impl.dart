import '../../domain/entities/revision_entities.dart';
import '../../domain/repositories/revision_repository.dart';
import '../datasources/revision_remote_data_source.dart';

class RevisionRepositoryImpl implements RevisionRepository {
  const RevisionRepositoryImpl(this._remote);

  final RevisionRemoteDataSource _remote;

  @override
  Future<List<RevisionTask>> getTasks() => _remote.getTasks();

  @override
  Future<void> complete({
    required String taskId,
    required SelfCheck rating,
    required String idempotencyKey,
  }) => _remote.complete(
    taskId: taskId,
    rating: rating,
    idempotencyKey: idempotencyKey,
  );
}

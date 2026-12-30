import '../../domain/entities/result_appeal.dart';
import '../../domain/repositories/appeal_repository.dart';
import '../datasources/appeal_remote_data_source.dart';

class AppealRepositoryImpl implements AppealRepository {
  const AppealRepositoryImpl(this._remote);

  final AppealRemoteDataSource _remote;

  @override
  Future<ResultAppeal?> getAppeal() => _remote.getAppeal();

  @override
  Future<ResultAppeal> send({
    required AppealReason reason,
    required String details,
    required String idempotencyKey,
  }) => _remote.send(
    reason: reason,
    details: details,
    idempotencyKey: idempotencyKey,
  );
}

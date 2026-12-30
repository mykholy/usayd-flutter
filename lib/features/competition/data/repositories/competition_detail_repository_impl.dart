import '../../domain/entities/competition_detail.dart';
import '../../domain/repositories/competition_detail_repository.dart';
import '../datasources/competition_detail_remote_data_source.dart';

class CompetitionDetailRepositoryImpl implements CompetitionDetailRepository {
  const CompetitionDetailRepositoryImpl(this._remote);

  final CompetitionDetailRemoteDataSource _remote;

  @override
  Future<CompetitionDetail> getDetail(String id) => _remote.getDetail(id);

  @override
  Future<CompetitionDetail> register({
    required String id,
    required String idempotencyKey,
  }) => _remote.register(id: id, idempotencyKey: idempotencyKey);
}

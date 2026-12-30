import '../../../../core/network/failure_mapper.dart';
import '../../domain/repositories/privacy_repository.dart';
import '../datasources/privacy_remote_data_source.dart';

/// [PrivacyRepository] backed by [PrivacyRemoteDataSource].
class PrivacyRepositoryImpl implements PrivacyRepository {
  const PrivacyRepositoryImpl(this._remote);

  final PrivacyRemoteDataSource _remote;

  @override
  Future<Set<DataRequestKind>> pending() => guardFailure(_remote.pending);

  @override
  Future<void> request(
    DataRequestKind kind, {
    required String idempotencyKey,
  }) =>
      guardFailure(() => _remote.request(kind, idempotencyKey: idempotencyKey));
}

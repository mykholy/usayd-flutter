import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/activation_entities.dart';
import '../../domain/repositories/activation_repository.dart';
import '../datasources/activation_remote_data_source.dart';

/// ActivationRepository backed by [ActivationRemoteDataSource].
class ActivationRepositoryImpl implements ActivationRepository {
  const ActivationRepositoryImpl(this._remote);

  final ActivationRemoteDataSource _remote;

  @override
  Future<Activation> getActivation() => guardFailure(_remote.getActivation);
}

import '../../domain/repositories/recovery_repository.dart';
import '../datasources/recovery_remote_data_source.dart';

class RecoveryRepositoryImpl implements RecoveryRepository {
  const RecoveryRepositoryImpl(this._remote);

  final RecoveryRemoteDataSource _remote;

  @override
  Future<void> requestCode(String contact) => _remote.requestCode(contact);

  @override
  Future<void> reset({
    required String contact,
    required String code,
    required String password,
  }) => _remote.reset(contact: contact, code: code, password: password);
}

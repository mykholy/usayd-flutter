import '../../../../core/common/models/failure.dart';

/// Remote data source for RecoveryRepository (PROPOSED APIs, USYD-763).
abstract interface class RecoveryRemoteDataSource {
  Future<void> requestCode(String contact);

  Future<void> reset({
    required String contact,
    required String code,
    required String password,
  });
}

/// Production binding until the endpoints are approved.
class PendingRecoveryRemoteDataSource implements RecoveryRemoteDataSource {
  const PendingRecoveryRemoteDataSource();

  @override
  Future<void> requestCode(String contact) async =>
      throw const Failure('NOT_INTEGRATED');

  @override
  Future<void> reset({
    required String contact,
    required String code,
    required String password,
  }) async => throw const Failure('NOT_INTEGRATED');
}

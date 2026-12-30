import '../../../../core/common/models/failure.dart';
import '../../domain/repositories/privacy_repository.dart';

/// Remote side of the data requests (PROPOSED, USYD-760).
abstract interface class PrivacyRemoteDataSource {
  Future<Set<DataRequestKind>> pending();

  Future<void> request(DataRequestKind kind, {required String idempotencyKey});
}

/// Production binding until the endpoints are approved.
class PendingPrivacyRemoteDataSource implements PrivacyRemoteDataSource {
  const PendingPrivacyRemoteDataSource();

  @override
  Future<Set<DataRequestKind>> pending() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> request(
    DataRequestKind kind, {
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());
}

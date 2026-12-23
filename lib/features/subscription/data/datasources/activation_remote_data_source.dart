import '../../../../core/common/models/failure.dart';
import '../../domain/entities/activation_entities.dart';

/// Remote data source for ActivationRepository (PROPOSED API, USYD-771 G5).
abstract interface class ActivationRemoteDataSource {
  Future<Activation> getActivation();
}

/// Production binding until the endpoint is approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingActivationRemoteDataSource implements ActivationRemoteDataSource {
  const PendingActivationRemoteDataSource();

  @override
  Future<Activation> getActivation() =>
      Future.error(const Failure.notIntegrated());
}

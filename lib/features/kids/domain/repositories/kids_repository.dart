import '../../../../core/contracts/api_contract.dart';
import '../entities/kids_entities.dart';

/// Data port for the kids experience.
abstract interface class KidsRepository {
  @OperationId('getLearnerLearningSummary')
  Future<KidsMissionView> getMission();

  @OperationId('get__memory_map')
  Future<KidsPathView> getPath();

  @OperationId('get__achievements')
  Future<KidsStarsView> getAchievements();
}

/// Guardian PIN check (Q-PIN: device-local vs server storage is open).
abstract interface class GuardianPinVerifier {
  Future<bool> verify(String pin);
}

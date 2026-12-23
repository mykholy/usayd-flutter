import '../../../../core/contracts/api_contract.dart';
import '../entities/activation_entities.dart';

/// Data port for activation (USYD-778). PROPOSED API (USYD-771 G5): there is
/// no operation yet, so production binds a data source that reports
/// `NOT_INTEGRATED`. Throws `Failure`.
abstract interface class ActivationRepository {
  /// What the confirmed payment turned into. While the server is still
  /// setting up the lessons the outcome is `processing`; ask again.
  @ProposedApi('USYD-771', 'get__v1_me_activation')
  Future<Activation> getActivation();
}

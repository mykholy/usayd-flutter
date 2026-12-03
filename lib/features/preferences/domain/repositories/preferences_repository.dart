import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';
import '../entities/preferences_entities.dart';

/// Data port for preferences (account, app style, region).
abstract interface class PreferencesRepository {
  @OperationId('get__api_v1_me_preferences')
  Future<Preference> getPreferences();

  /// `ui_mode` is only sent when the PROPOSED correction C-04 is enabled.
  @OperationId('patch__api_v1_me_preferences')
  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  });

  @ApiGap('Sign-up age band is not exposed by the approved API.')
  Future<AgeBand> getAgeBand();

  Future<RegionOptions> getRegionOptions();
}

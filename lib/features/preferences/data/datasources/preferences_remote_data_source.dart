import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';

/// Remote data source for PreferencesRepository. Errors propagate unmapped; the
/// repository implementation maps them to `Failure`.
abstract interface class PreferencesRemoteDataSource {
  Future<Preference> getPreferences();

  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  });

  Future<AgeBand> getAgeBand();

  Future<RegionOptions> getRegionOptions();
}

/// Production binding until the approved endpoints and DTO mapping are
/// integrated: every call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingPreferencesRemoteDataSource
    implements PreferencesRemoteDataSource {
  const PendingPreferencesRemoteDataSource();

  @override
  Future<Preference> getPreferences() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<AgeBand> getAgeBand() => Future.error(const Failure.notIntegrated());

  @override
  Future<RegionOptions> getRegionOptions() =>
      Future.error(const Failure.notIntegrated());
}

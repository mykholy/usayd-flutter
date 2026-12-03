import 'package:usayd_flutter/core/contracts/session_models.dart';
import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/preferences/domain/entities/preferences_entities.dart';
import 'package:usayd_flutter/features/preferences/domain/repositories/preferences_repository.dart';

import '../datasources/preferences_remote_data_source.dart';

/// PreferencesRepository backed by [PreferencesRemoteDataSource].
class PreferencesRepositoryImpl implements PreferencesRepository {
  const PreferencesRepositoryImpl(this._remote);

  final PreferencesRemoteDataSource _remote;

  @override
  Future<Preference> getPreferences() =>
      guardFailure(() => _remote.getPreferences());

  @override
  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.patchPreferences(preference, idempotencyKey: idempotencyKey),
  );

  @override
  Future<AgeBand> getAgeBand() => guardFailure(() => _remote.getAgeBand());

  @override
  Future<RegionOptions> getRegionOptions() =>
      guardFailure(() => _remote.getRegionOptions());
}

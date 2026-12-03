import '../../core/contracts/session_models.dart';
import '../../features/preferences/data/datasources/preferences_remote_data_source.dart';
import '../../features/preferences/domain/entities/preferences_entities.dart';
import 'fixture_scenario.dart';

/// SAMPLE preferences (Arabic · Saudi · Riyadh).
class FixturePreferencesDataSource implements PreferencesRemoteDataSource {
  FixturePreferencesDataSource(this.scenario);

  final FixtureScenario scenario;
  Preference _current = const Preference(
    locale: 'ar',
    countrySelected: 'SA',
    timezoneId: 'Asia/Riyadh',
    uiMode: 'professional',
  );

  @override
  Future<Preference> getPreferences() => scenario.run(() => _current);

  @override
  Future<Preference> patchPreferences(
    Preference preference, {
    required String idempotencyKey,
  }) async {
    _current = Preference(
      locale: preference.locale ?? _current.locale,
      countrySelected: preference.countrySelected ?? _current.countrySelected,
      timezoneId: preference.timezoneId ?? _current.timezoneId,
      uiMode: preference.uiMode ?? _current.uiMode,
    );
    return _current;
  }

  @override
  Future<AgeBand> getAgeBand() async => AgeBand.pro;

  @override
  Future<RegionOptions> getRegionOptions() => scenario.run(
    () => const RegionOptions(
      countries: [
        CountryOption(code: 'SA', currency: 'SAR'),
        CountryOption(code: 'EG', currency: 'EGP'),
      ],
      zoneIds: ['Asia/Riyadh', 'Africa/Cairo'],
    ),
  );
}

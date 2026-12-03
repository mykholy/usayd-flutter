import 'package:get_it/get_it.dart';

import '../../core/common/clock.dart';
import '../../core/config/feature_flags.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import 'fixture_auth_data_source.dart';
import 'fixture_scenario.dart';

/// Binds SAMPLE data sources (dev flavor, tests, goldens).
DataSourceRegistrarFn registerFixtureDataSources({
  Clock clock = const SystemClock(),
  FixtureScenario? scenario,
  FixtureAuthDataSource? auth,
  FeatureFlags flags = const FeatureFlags.designPreview(),
}) {
  return (GetIt sl) {
    final s = scenario ?? FixtureScenario();
    sl
      ..registerSingleton<FixtureScenario>(s)
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<FeatureFlags>(flags)
      ..registerSingleton<AuthRemoteDataSource>(
        auth ?? FixtureAuthDataSource(),
      );
  };
}

typedef DataSourceRegistrarFn = void Function(GetIt sl);

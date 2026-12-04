import 'package:get_it/get_it.dart';

import '../../features/ai_coach/data/datasources/coach_remote_data_source.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/classroom/data/datasources/classroom_remote_data_source.dart';
import '../../features/competition/data/datasources/competition_remote_data_source.dart';
import '../../features/exam/data/datasources/exam_remote_data_source.dart';
import '../../features/kids/data/datasources/kids_remote_data_source.dart';
import '../../features/kids/domain/repositories/kids_repository.dart';
import '../../features/memory_map/data/datasources/memory_map_remote_data_source.dart';
import '../../features/preferences/data/datasources/preferences_remote_data_source.dart';
import '../../features/schedule/data/datasources/schedule_remote_data_source.dart';
import '../../features/teacher/data/datasources/teacher_remote_data_source.dart';
import '../../features/today/data/datasources/today_remote_data_source.dart';
import '../common/clock.dart';
import '../config/feature_flags.dart';
import '../config/flavor_config.dart';
import '../connection/network_signals.dart';
import '../connection/platform_network.dart';
import '../network/api_client.dart';
import '../network/token_storage.dart';
import '../telemetry/performance_http_client.dart';

/// Staging/prod bindings. Auth uses the real ApiClient; feature data
/// sources fail with NOT_INTEGRATED until their endpoints and DTO mapping
/// are integrated and verified — no fabricated data reaches production.
void registerProductionDataSources(GetIt sl) {
  const storage = SecureAuthTokenStorage();
  sl
    ..registerLazySingleton<Clock>(() => const SystemClock())
    ..registerLazySingleton(() => const FeatureFlags())
    ..registerLazySingleton<AuthTokenStorage>(() => storage)
    ..registerLazySingleton<NetworkInterfaces>(PlatformNetworkInterfaces.new)
    ..registerLazySingleton<ServerReachability>(
      () => HttpServerReachability(FlavorConfig.instance.apiBaseUrl),
    )
    ..registerLazySingleton(
      () => ApiClient(
        baseUrl: FlavorConfig.instance.apiBaseUrl,
        httpClient: PerformanceHttpClient(),
        tokenStorage: sl(),
      ),
    )
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthApiDataSource(client: sl(), storage: sl()),
    )
    ..registerLazySingleton<TodayRemoteDataSource>(
      () => const PendingTodayRemoteDataSource(),
    )
    ..registerLazySingleton<ScheduleRemoteDataSource>(
      () => const PendingScheduleRemoteDataSource(),
    )
    ..registerLazySingleton<MemoryMapRemoteDataSource>(
      () => const PendingMemoryMapRemoteDataSource(),
    )
    ..registerLazySingleton<CoachRemoteDataSource>(
      () => const PendingCoachRemoteDataSource(),
    )
    ..registerLazySingleton<CompetitionRemoteDataSource>(
      () => const PendingCompetitionRemoteDataSource(),
    )
    ..registerLazySingleton<ClassroomRemoteDataSource>(
      () => const PendingClassroomRemoteDataSource(),
    )
    ..registerLazySingleton<ExamRemoteDataSource>(
      () => const PendingExamRemoteDataSource(),
    )
    ..registerLazySingleton<TeacherRemoteDataSource>(
      () => const PendingTeacherRemoteDataSource(),
    )
    ..registerLazySingleton<PreferencesRemoteDataSource>(
      () => const PendingPreferencesRemoteDataSource(),
    )
    ..registerLazySingleton<KidsRemoteDataSource>(
      () => const PendingKidsRemoteDataSource(),
    )
    ..registerLazySingleton<GuardianPinVerifier>(
      () => const _UnavailablePinVerifier(),
    );
}

/// Q-PIN storage is undecided: never accepts a PIN in production.
class _UnavailablePinVerifier implements GuardianPinVerifier {
  const _UnavailablePinVerifier();

  @override
  Future<bool> verify(String pin) async => false;
}

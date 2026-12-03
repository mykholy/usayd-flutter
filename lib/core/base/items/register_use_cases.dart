part of '../dependency_injection.dart';

void _registerUseCases() {
  sl
    ..registerLazySingleton(() => BootstrapSessionUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    ..registerLazySingleton(() => GetPreferencesUseCase(sl()))
    ..registerLazySingleton(() => UpdatePreferencesUseCase(sl()))
    ..registerLazySingleton(() => GetAgeBandUseCase(sl()))
    ..registerLazySingleton(() => GetRegionOptionsUseCase(sl()));
}

part of '../dependency_injection.dart';

void _registerUseCases() {
  sl
    ..registerLazySingleton(() => BootstrapSessionUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()));
}

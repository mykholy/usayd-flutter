part of '../dependency_injection.dart';

void _registerRepositories() {
  sl
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton<TodayRepository>(() => TodayRepositoryImpl(sl()))
    ..registerLazySingleton<ScheduleRepository>(
      () => ScheduleRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ClassroomRepository>(
      () => ClassroomRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(sl()),
    );
}

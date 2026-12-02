part of '../dependency_injection.dart';

void _registerRepositories() {
  sl.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()));
}

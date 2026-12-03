part of '../dependency_injection.dart';

void _registerUseCases() {
  sl
    ..registerLazySingleton(() => BootstrapSessionUseCase(sl()))
    ..registerLazySingleton(() => SignInUseCase(sl()))
    ..registerLazySingleton(() => SignOutUseCase(sl()))
    ..registerLazySingleton(() => RegisterUseCase(sl()))
    ..registerLazySingleton(() => VerifyOtpUseCase(sl()))
    ..registerLazySingleton(() => ResendOtpUseCase(sl()))
    ..registerLazySingleton(() => GetTodayUseCase(sl()))
    ..registerLazySingleton(() => GetScheduleUseCase(sl()))
    ..registerLazySingleton(() => GetMemoryMapUseCase(sl()))
    ..registerLazySingleton(() => GetCoachSuggestionsUseCase(sl()))
    ..registerLazySingleton(() => GetCompetitionsUseCase(sl()))
    ..registerLazySingleton(() => JoinLessonUseCase(sl()))
    ..registerLazySingleton(() => LoadExamUseCase(sl()))
    ..registerLazySingleton(() => SaveExamCheckpointUseCase(sl()))
    ..registerLazySingleton(() => SubmitExamUseCase(sl()))
    ..registerLazySingleton(() => GetTeacherDayUseCase(sl()))
    ..registerLazySingleton(() => LoadReportUseCase(sl()))
    ..registerLazySingleton(() => SaveLocalReportDraftUseCase(sl()))
    ..registerLazySingleton(() => PublishReportUseCase(sl()))
    ..registerLazySingleton(() => GetPreferencesUseCase(sl()))
    ..registerLazySingleton(() => UpdatePreferencesUseCase(sl()))
    ..registerLazySingleton(() => GetAgeBandUseCase(sl()))
    ..registerLazySingleton(() => GetRegionOptionsUseCase(sl()))
    ..registerLazySingleton(() => GetKidsMissionUseCase(sl()))
    ..registerLazySingleton(() => GetKidsPathUseCase(sl()))
    ..registerLazySingleton(() => GetKidsStarsUseCase(sl()))
    ..registerLazySingleton(() => VerifyGuardianPinUseCase(sl()));
}

part of '../dependency_injection.dart';

void _registerRepositories() {
  sl
    ..registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(sl()))
    ..registerLazySingleton<TeacherConsultationRepository>(
      () => TeacherConsultationRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ConsultationRepository>(
      () => ConsultationRepositoryImpl(sl()),
    )
    ..registerLazySingleton<SubscriptionRepository>(
      () => SubscriptionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<BillingRepository>(
      () => BillingRepositoryImpl(sl()),
    )
    ..registerLazySingleton<RenewalRepository>(
      () => RenewalRepositoryImpl(sl()),
    )
    ..registerLazySingleton<AssessmentRepository>(
      () => AssessmentRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PaymentRepository>(
      () => PaymentRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ActivationRepository>(
      () => ActivationRepositoryImpl(sl()),
    )
    ..registerLazySingleton<GuardianRepository>(
      () => GuardianRepositoryImpl(sl()),
    )
    ..registerLazySingleton<RefundRepository>(() => RefundRepositoryImpl(sl()))
    ..registerLazySingleton<LessonChangeRepository>(
      () => LessonChangeRepositoryImpl(sl()),
    )
    ..registerLazySingleton<RevisionRepository>(
      () => RevisionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<CompetitionDetailRepository>(
      () => CompetitionDetailRepositoryImpl(sl()),
    )
    ..registerLazySingleton<AppealRepository>(() => AppealRepositoryImpl(sl()))
    ..registerLazySingleton<RecoveryRepository>(
      () => RecoveryRepositoryImpl(sl()),
    )
    ..registerLazySingleton<SupportRepository>(
      () => SupportRepositoryImpl(sl()),
    )
    ..registerLazySingleton<BookingRepository>(
      () => BookingRepositoryImpl(sl()),
    )
    ..registerLazySingleton<TeacherSessionRepository>(
      () => TeacherSessionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<TodayRepository>(() => TodayRepositoryImpl(sl()))
    ..registerLazySingleton<ScheduleRepository>(
      () => ScheduleRepositoryImpl(sl()),
    )
    ..registerLazySingleton<MemoryMapRepository>(
      () => MemoryMapRepositoryImpl(sl()),
    )
    ..registerLazySingleton<CoachRepository>(() => CoachRepositoryImpl(sl()))
    ..registerLazySingleton<CompetitionRepository>(
      () => CompetitionRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ClassroomRepository>(
      () => ClassroomRepositoryImpl(sl()),
    )
    ..registerLazySingleton<ExamRepository>(() => ExamRepositoryImpl(sl()))
    ..registerLazySingleton<TeacherRepository>(
      () => TeacherRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PreferencesRepository>(
      () => PreferencesRepositoryImpl(sl()),
    )
    ..registerLazySingleton<KidsRepository>(() => KidsRepositoryImpl(sl()))
    ..registerLazySingleton<AppStatusRepository>(
      () => AppStatusRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<ChatRepository>(
      () => ChatRepositoryImpl(sl(), sl()),
    )
    ..registerLazySingleton<NotificationsRepository>(
      () => NotificationsRepositoryImpl(sl()),
    )
    ..registerLazySingleton<NotificationSettingsRepository>(
      () => NotificationSettingsRepositoryImpl(sl()),
    )
    ..registerLazySingleton<PrivacyRepository>(
      () => PrivacyRepositoryImpl(sl()),
    );
}

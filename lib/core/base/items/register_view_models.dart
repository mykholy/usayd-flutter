part of '../dependency_injection.dart';

void _registerViewModels() {
  sl
    ..registerFactory(() => LoginViewModel(signIn: sl()))
    ..registerFactory(() => RegisterViewModel(register: sl()))
    ..registerFactory(() => OtpViewModel(verify: sl(), resend: sl()))
    ..registerFactory(() => ConsultationTeachersViewModel(repository: sl()))
    ..registerFactory(() => TeacherConsultationsViewModel(repository: sl()))
    ..registerLazySingleton(SubscribeDraft.new)
    ..registerLazySingleton(PaymentResume.new)
    ..registerFactory(
      () =>
          LearnerSwitcherViewModel(repository: sl(), flags: sl(), draft: sl()),
    )
    ..registerFactory(
      () => PlanSheetViewModel(repository: sl(), flags: sl(), draft: sl()),
    )
    ..registerFactory(
      () =>
          ScheduleBuilderViewModel(repository: sl(), clock: sl(), draft: sl()),
    )
    ..registerFactory(
      () => CheckoutReviewViewModel(repository: sl(), clock: sl(), draft: sl()),
    )
    ..registerFactoryParam<BillingViewModel, String?, void>(
      (learnerId, _) => BillingViewModel(
        repository: sl(),
        clock: sl(),
        opener: sl(),
        learnerId: learnerId,
      ),
    )
    ..registerFactoryParam<RenewalViewModel, String?, void>(
      (learnerId, _) =>
          RenewalViewModel(repository: sl(), learnerId: learnerId),
    )
    ..registerFactory(
      () => BillingLearnerViewModel(repository: sl(), flags: sl()),
    )
    ..registerFactory(() => PriceGateViewModel(repository: sl(), flags: sl()))
    ..registerFactoryParam<RenewNowViewModel, String?, void>(
      (learnerId, _) =>
          RenewNowViewModel(repository: sl(), learnerId: learnerId),
    )
    ..registerFactory(() => AskGuardianViewModel(repository: sl()))
    ..registerFactory(() => GuardianFamilyViewModel(repository: sl()))
    ..registerFactoryParam<GuardianInvitationViewModel, String, void>(
      (token, _) => GuardianInvitationViewModel(repository: sl(), token: token),
    )
    ..registerFactoryParam<RefundsViewModel, String?, void>(
      (learnerId, _) =>
          RefundsViewModel(repository: sl(), learnerId: learnerId),
    )
    ..registerFactory(
      () => PaymentViewModel(
        repository: sl(),
        handoff: sl(),
        store: sl(),
        updates: sl(),
        accountId: () => sl<SessionCubit>().state.data.user?.id.toString(),
        onStarted: () => sl<PaymentResume>().done = true,
      ),
    )
    ..registerFactory(
      () => ActivationViewModel(repository: sl(), calendar: sl()),
    )
    ..registerFactoryParam<RefundViewModel, String, String?>(
      (paymentId, learnerId) => RefundViewModel(
        repository: sl(),
        paymentId: paymentId,
        learnerId: learnerId,
      ),
    )
    ..registerFactory(() => TodayViewModel(getToday: sl(), clock: sl()))
    ..registerFactory(() => ScheduleViewModel(getSchedule: sl(), clock: sl()))
    ..registerLazySingleton(() => ChatUnreadBadge(sl()))
    ..registerLazySingleton(() => NotificationsBadge(sl()))
    ..registerFactory(
      () => NotificationsViewModel(repository: sl(), badge: sl()),
    )
    ..registerFactory(() => NotificationSettingsViewModel(repository: sl()))
    ..registerFactory(() => PrivacyViewModel(repository: sl(), guardian: sl()))
    ..registerFactory(() => InboxViewModel(repository: sl(), badge: sl()))
    ..registerLazySingleton(() => ChatOutbox(sl()), dispose: (o) => o.close())
    ..registerFactory(
      () => ThreadViewModel(repository: sl(), outbox: sl(), clock: sl()),
    )
    ..registerFactory(() => MemoryMapViewModel(getMemoryMap: sl()))
    ..registerFactory(() => CoachViewModel(getSuggestions: sl()))
    ..registerFactory(() => CompetitionViewModel(getCompetitions: sl()))
    ..registerFactory(() => ClassroomViewModel(joinLesson: sl()))
    ..registerFactory(
      () => ExamViewModel(
        loadExam: sl(),
        saveCheckpoint: sl(),
        submitExam: sl(),
        clock: sl(),
      ),
    )
    ..registerFactory(() => TeacherTodayViewModel(getDay: sl(), clock: sl()))
    ..registerFactory(
      () => TeacherReportViewModel(
        loadReport: sl(),
        saveLocalDraft: sl(),
        publishReport: sl(),
      ),
    )
    ..registerFactory(() => AccountViewModel(getPreferences: sl()))
    ..registerFactory(
      () => AppStyleViewModel(
        getAgeBand: sl(),
        updatePreferences: sl(),
        flags: sl(),
      ),
    )
    ..registerFactory(
      () => RegionViewModel(getOptions: sl(), updatePreferences: sl()),
    )
    ..registerFactory(() => KidsMissionViewModel(getMission: sl()))
    ..registerFactory(() => KidsPathViewModel(getPath: sl()))
    ..registerFactory(() => KidsStarsViewModel(getStars: sl()))
    ..registerFactory(() => KidsMeViewModel(verifyPin: sl()));
}

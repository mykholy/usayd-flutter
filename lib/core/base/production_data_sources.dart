import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

import '../../features/ai_coach/data/datasources/coach_remote_data_source.dart';
import '../../features/app_status/data/datasources/app_status_local_store.dart';
import '../../features/app_status/data/datasources/app_status_remote_data_source.dart';
import '../../features/assessment/data/assessment_data.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/booking/data/datasources/booking_remote_data_source.dart';
import '../../features/chat/data/datasources/chat_media_picker_unavailable.dart';
import '../../features/chat/data/datasources/chat_playback_unavailable.dart';
import '../../features/chat/data/datasources/chat_recorder_unavailable.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/domain/chat_media_picker.dart';
import '../../features/chat/domain/chat_playback.dart';
import '../../features/chat/domain/chat_recorder.dart';
import '../../features/classroom/data/datasources/classroom_remote_data_source.dart';
import '../../features/competition/data/datasources/appeal_remote_data_source.dart';
import '../../features/competition/data/datasources/competition_detail_remote_data_source.dart';
import '../../features/competition/data/datasources/competition_remote_data_source.dart';
import '../../features/consultation/data/datasources/consultation_remote_data_source.dart';
import '../../features/consultation/data/datasources/teacher_consultation_remote_data_source.dart';
import '../../features/exam/data/datasources/exam_remote_data_source.dart';
import '../../features/guardian/data/datasources/guardian_remote_data_source.dart';
import '../../features/kids/data/datasources/kids_remote_data_source.dart';
import '../../features/kids/domain/repositories/kids_repository.dart';
import '../../features/memory_map/data/datasources/memory_map_remote_data_source.dart';
import '../../features/notifications/data/datasources/notification_settings_remote_data_source.dart';
import '../../features/notifications/data/datasources/notifications_remote_data_source.dart';
import '../../features/onboarding/data/datasources/onboarding_local_store.dart';
import '../../features/onboarding/domain/repositories/onboarding_store.dart';
import '../../features/preferences/data/datasources/preferences_remote_data_source.dart';
import '../../features/privacy/data/datasources/privacy_remote_data_source.dart';
import '../../features/privacy/data/unavailable_device_permissions.dart';
import '../../features/privacy/domain/device_permissions.dart';
import '../../features/recovery/data/datasources/recovery_remote_data_source.dart';
import '../../features/revision/data/datasources/revision_remote_data_source.dart';
import '../../features/schedule/data/datasources/lesson_change_remote_data_source.dart';
import '../../features/schedule/data/datasources/schedule_remote_data_source.dart';
import '../../features/subscription/data/datasources/activation_remote_data_source.dart';
import '../../features/subscription/data/datasources/billing_remote_data_source.dart';
import '../../features/subscription/data/datasources/payment_remote_data_source.dart';
import '../../features/subscription/data/datasources/refund_remote_data_source.dart';
import '../../features/subscription/data/datasources/renewal_remote_data_source.dart';
import '../../features/subscription/data/datasources/subscription_remote_data_source.dart';
import '../../features/subscription/data/secure_pending_payment_store.dart';
import '../../features/subscription/data/url_invoice_opener.dart';
import '../../features/subscription/data/url_payment_handoff.dart';
import '../../features/subscription/domain/invoice_opener.dart';
import '../../features/subscription/domain/payment_ports.dart';
import '../../features/subscription/domain/payment_return_policy.dart';
import '../../features/subscription/domain/repositories/lesson_calendar.dart';
import '../../features/support/data/datasources/support_remote_data_source.dart';
import '../../features/teacher/data/datasources/teacher_remote_data_source.dart';
import '../../features/teacher_classroom/data/datasources/teacher_session_remote_data_source.dart';
import '../../features/today/data/datasources/today_remote_data_source.dart';
import '../app_info/app_gate_http_client.dart';
import '../app_info/store_launcher.dart';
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
        httpClient: AppGateHttpClient(
          inner: PerformanceHttpClient(),
          build: sl(),
          signals: sl(),
        ),
        tokenStorage: sl(),
      ),
    )
    ..registerLazySingleton<AppStatusRemoteDataSource>(
      () => AppStatusApiDataSource(
        client: AppGateHttpClient(
          inner: http.Client(),
          build: sl(),
          signals: sl(),
        ),
        baseUrl: FlavorConfig.instance.apiBaseUrl,
        build: sl(),
        flags: sl(),
      ),
    )
    ..registerLazySingleton<AppStatusLocalStore>(SecureAppStatusLocalStore.new)
    ..registerLazySingleton<OnboardingStore>(SecureOnboardingStore.new)
    ..registerLazySingleton<StoreLauncher>(UrlStoreLauncher.new)
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthApiDataSource(client: sl(), storage: sl()),
    )
    ..registerLazySingleton<TeacherConsultationRemoteDataSource>(
      () => const PendingTeacherConsultationRemoteDataSource(),
    )
    ..registerLazySingleton<ConsultationRemoteDataSource>(
      () => const PendingConsultationRemoteDataSource(),
    )
    ..registerLazySingleton<SubscriptionRemoteDataSource>(
      () => const PendingSubscriptionRemoteDataSource(),
    )
    ..registerLazySingleton<BillingRemoteDataSource>(
      () => const PendingBillingRemoteDataSource(),
    )
    ..registerLazySingleton<RenewalRemoteDataSource>(
      () => const PendingRenewalRemoteDataSource(),
    )
    ..registerLazySingleton<AssessmentRemoteDataSource>(
      () => const PendingAssessmentRemoteDataSource(),
    )
    ..registerLazySingleton<PaymentRemoteDataSource>(
      () => const PendingPaymentRemoteDataSource(),
    )
    ..registerLazySingleton<PaymentHandoff>(() => const UrlPaymentHandoff())
    ..registerLazySingleton<PendingPaymentStore>(SecurePendingPaymentStore.new)
    ..registerLazySingleton(() => const PaymentReturnPolicy())
    ..registerLazySingleton<PaymentUpdates>(() => const NoPaymentUpdates())
    ..registerLazySingleton<ActivationRemoteDataSource>(
      () => const PendingActivationRemoteDataSource(),
    )
    ..registerLazySingleton<LessonCalendar>(
      () => const UnavailableLessonCalendar(),
    )
    ..registerLazySingleton<GuardianRemoteDataSource>(
      () => const PendingGuardianRemoteDataSource(),
    )
    ..registerLazySingleton<RefundRemoteDataSource>(
      () => const PendingRefundRemoteDataSource(),
    )
    ..registerLazySingleton<InvoiceOpener>(UrlInvoiceOpener.new)
    ..registerLazySingleton<LessonChangeRemoteDataSource>(
      () => const PendingLessonChangeRemoteDataSource(),
    )
    ..registerLazySingleton<RevisionRemoteDataSource>(
      () => const PendingRevisionRemoteDataSource(),
    )
    ..registerLazySingleton<CompetitionDetailRemoteDataSource>(
      () => const PendingCompetitionDetailRemoteDataSource(),
    )
    ..registerLazySingleton<AppealRemoteDataSource>(
      () => const PendingAppealRemoteDataSource(),
    )
    ..registerLazySingleton<RecoveryRemoteDataSource>(
      () => const PendingRecoveryRemoteDataSource(),
    )
    ..registerLazySingleton<SupportRemoteDataSource>(
      () => const PendingSupportRemoteDataSource(),
    )
    ..registerLazySingleton<BookingRemoteDataSource>(
      () => const PendingBookingRemoteDataSource(),
    )
    ..registerLazySingleton<TeacherSessionRemoteDataSource>(
      () => const PendingTeacherSessionRemoteDataSource(),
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
    ..registerLazySingleton<NotificationsRemoteDataSource>(
      () => const PendingNotificationsRemoteDataSource(),
    )
    ..registerLazySingleton<NotificationSettingsRemoteDataSource>(
      () => const PendingNotificationSettingsRemoteDataSource(),
    )
    ..registerLazySingleton<PrivacyRemoteDataSource>(
      () => const PendingPrivacyRemoteDataSource(),
    )
    ..registerLazySingleton<DevicePermissions>(
      () => const UnavailableDevicePermissions(),
    )
    ..registerLazySingleton<ChatRemoteDataSource>(
      () => const PendingChatRemoteDataSource(),
    )
    ..registerLazySingleton<ChatRealtime>(() => const UnavailableChatRealtime())
    ..registerLazySingleton<ChatPlayback>(() => const UnavailableChatPlayback())
    ..registerLazySingleton<ChatMediaPicker>(
      () => const UnavailableChatMediaPicker(),
    )
    // O-05: a real recorder is bound only with `recording_v1` on, once the
    // audio package is approved; none is integrated yet.
    ..registerLazySingleton<ChatRecorder>(() => const UnavailableChatRecorder())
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

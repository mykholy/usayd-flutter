import 'package:get_it/get_it.dart';

import '../../core/app_info/store_launcher.dart';
import '../../core/common/clock.dart';
import '../../core/config/feature_flags.dart';
import '../../core/connection/connection_cubit.dart';
import '../../core/connection/network_signals.dart';
import '../../features/ai_coach/data/datasources/coach_remote_data_source.dart';
import '../../features/app_status/data/datasources/app_status_local_store.dart';
import '../../features/app_status/data/datasources/app_status_remote_data_source.dart';
import '../../features/assessment/data/assessment_data.dart';
import '../../features/auth/data/datasources/auth_remote_data_source.dart';
import '../../features/booking/data/datasources/booking_remote_data_source.dart';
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
import '../../features/subscription/data/url_invoice_opener.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/domain/invoice_opener.dart';
import '../../features/subscription/domain/payment_ports.dart';
import '../../features/subscription/domain/payment_return_policy.dart';
import '../../features/subscription/domain/repositories/lesson_calendar.dart';
import '../../features/support/data/datasources/support_remote_data_source.dart';
import '../../features/teacher/data/datasources/teacher_remote_data_source.dart';
import '../../features/teacher_classroom/data/datasources/teacher_session_remote_data_source.dart';
import '../../features/today/data/datasources/today_remote_data_source.dart';
import 'fixture_activation_data_source.dart';
import 'fixture_app_status_data_source.dart';
import 'fixture_appeal_data_source.dart';
import 'fixture_assessment_data_source.dart';
import 'fixture_auth_data_source.dart';
import 'fixture_billing_data_source.dart';
import 'fixture_booking_data_source.dart';
import 'fixture_chat_data_source.dart';
import 'fixture_chat_media_picker.dart';
import 'fixture_chat_playback.dart';
import 'fixture_chat_recorder.dart';
import 'fixture_coach_data_source.dart';
import 'fixture_competition_detail_data_source.dart';
import 'fixture_consultation_data_source.dart';
import 'fixture_guardian_data_source.dart';
import 'fixture_learning_data_sources.dart';
import 'fixture_lesson_change_data_source.dart';
import 'fixture_network.dart';
import 'fixture_notification_settings_data_source.dart';
import 'fixture_notifications_data_source.dart';
import 'fixture_payment_data_source.dart';
import 'fixture_privacy.dart';
import 'fixture_profile_data_sources.dart';
import 'fixture_recovery_data_source.dart';
import 'fixture_refund_data_source.dart';
import 'fixture_renewal_data_source.dart';
import 'fixture_revision_data_source.dart';
import 'fixture_scenario.dart';
import 'fixture_session_data_sources.dart';
import 'fixture_subscription_data_source.dart';
import 'fixture_support_data_source.dart';
import 'fixture_teacher_consultation_data_source.dart';
import 'fixture_teacher_session_data_source.dart';
import 'fixture_time.dart';

/// Binds SAMPLE data sources (dev flavor, tests, goldens). [device] is the
/// real network signal in dev builds; tests stay always connected.
/// [store] opens the store page and [invoices] opens an invoice PDF (tests
/// pass recorders).
DataSourceRegistrarFn registerFixtureDataSources({
  Clock clock = const SystemClock(),
  FixtureScenario? scenario,
  FixtureAuthDataSource? auth,
  FeatureFlags flags = const FeatureFlags.designPreview(),
  NetworkInterfaces device = const AlwaysConnected(),
  StoreLauncher store = const UrlStoreLauncher(),
  InvoiceOpener invoices = const UrlInvoiceOpener(),
}) {
  return (GetIt sl) {
    final s = scenario ?? FixtureScenario();
    final time = FixtureTime(clock);
    final network = FixtureNetwork(s, device: device);
    final signIn = auth ?? FixtureAuthDataSource();
    final billing = FixtureBillingDataSource(s, time);
    final consultations = FixtureConsultationDataSource(s, time);
    final lessonChanges = FixtureLessonChangeDataSource(s, time);
    // The sample socket drops with the app connection (dev menu “server
    // down”, airplane mode), so queued messages can be tried.
    final chat = FixtureChatDataSource(
      s,
      clock,
      role: () => signIn.role,
      link: (
        online: () => !sl<ConnectionCubit>().state.data.isOffline,
        changes: () =>
            sl<ConnectionCubit>().stream.map((c) => !c.data.isOffline),
      ),
    );
    sl
      ..registerSingleton<FixtureScenario>(s)
      ..registerSingleton<NetworkInterfaces>(network)
      ..registerSingleton<ServerReachability>(network)
      ..registerSingleton<AppStatusRemoteDataSource>(
        FixtureAppStatusDataSource(s, sl(), clock),
      )
      ..registerSingleton<AppStatusLocalStore>(InMemoryAppStatusLocalStore())
      ..registerSingleton<OnboardingStore>(InMemoryOnboardingStore())
      ..registerSingleton<StoreLauncher>(store)
      ..registerSingleton<Clock>(clock)
      ..registerSingleton<FeatureFlags>(flags)
      ..registerSingleton<ConsultationRemoteDataSource>(consultations)
      ..registerSingleton<TeacherConsultationRemoteDataSource>(
        FixtureTeacherConsultationDataSource(s, time, consultations),
      )
      ..registerSingleton<SubscriptionRemoteDataSource>(
        FixtureSubscriptionDataSource(s, time)
          ..canEnrol = (id) =>
              (sl<GuardianRemoteDataSource>() as FixtureGuardianDataSource)
                  .children
                  .any((c) => c.id == id && c.canEnrol),
      )
      ..registerSingleton<BillingRemoteDataSource>(billing)
      ..registerSingleton<RenewalRemoteDataSource>(
        FixtureRenewalDataSource(s, time, billing),
      )
      ..registerSingleton<AssessmentRemoteDataSource>(
        FixtureAssessmentDataSource(s, time),
      )
      ..registerSingleton<PaymentRemoteDataSource>(
        FixturePaymentDataSource(s)
          ..onSucceeded = () {
            billing.status = BillingStatus.active;
            (sl<SubscriptionRemoteDataSource>()
                        as FixtureSubscriptionDataSource)
                    .hasPlan =
                true;
          },
      )
      ..registerSingleton<PaymentHandoff>(FixturePaymentHandoff())
      ..registerSingleton<PendingPaymentStore>(InMemoryPendingPaymentStore())
      ..registerSingleton(
        const PaymentReturnPolicy(hosts: {'pay.sample.invalid'}),
      )
      ..registerSingleton<PaymentUpdates>(const NoPaymentUpdates())
      ..registerSingleton<ActivationRemoteDataSource>(
        FixtureActivationDataSource(s, time),
      )
      ..registerSingleton<LessonCalendar>(FixtureLessonCalendar())
      ..registerSingleton<GuardianRemoteDataSource>(
        FixtureGuardianDataSource(s, time),
      )
      ..registerSingleton<RefundRemoteDataSource>(
        FixtureRefundDataSource(s, time),
      )
      ..registerSingleton<InvoiceOpener>(invoices)
      ..registerSingleton<AuthRemoteDataSource>(signIn)
      ..registerSingleton<TodayRemoteDataSource>(
        FixtureTodayDataSource(s, time),
      )
      ..registerSingleton<LessonChangeRemoteDataSource>(lessonChanges)
      ..registerSingleton<RevisionRemoteDataSource>(
        FixtureRevisionDataSource(s),
      )
      ..registerSingleton<CompetitionDetailRemoteDataSource>(
        FixtureCompetitionDetailDataSource(s, time),
      )
      ..registerSingleton<AppealRemoteDataSource>(
        FixtureAppealDataSource(s, time),
      )
      ..registerSingleton<RecoveryRemoteDataSource>(
        FixtureRecoveryDataSource(s),
      )
      ..registerSingleton<SupportRemoteDataSource>(
        FixtureSupportDataSource(s, time),
      )
      ..registerSingleton<BookingRemoteDataSource>(
        FixtureBookingDataSource(s, time),
      )
      ..registerSingleton<TeacherSessionRemoteDataSource>(
        FixtureTeacherSessionDataSource(s),
      )
      ..registerSingleton<ScheduleRemoteDataSource>(
        FixtureScheduleDataSource(s, time, lessonChanges.changes),
      )
      ..registerSingleton<MemoryMapRemoteDataSource>(
        FixtureMemoryMapDataSource(s),
      )
      ..registerSingleton<CoachRemoteDataSource>(FixtureCoachDataSource(s))
      ..registerSingleton<CompetitionRemoteDataSource>(
        FixtureCompetitionDataSource(s),
      )
      ..registerSingleton<ClassroomRemoteDataSource>(
        FixtureClassroomDataSource(s, time),
      )
      ..registerSingleton<ExamRemoteDataSource>(FixtureExamDataSource(s, time))
      ..registerSingleton<TeacherRemoteDataSource>(
        FixtureTeacherDataSource(s, time),
      )
      ..registerSingleton<PreferencesRemoteDataSource>(
        FixturePreferencesDataSource(s),
      )
      ..registerSingleton<KidsRemoteDataSource>(FixtureKidsDataSource(s, time))
      ..registerSingleton<NotificationsRemoteDataSource>(
        FixtureNotificationsDataSource(s, time),
      )
      ..registerSingleton<NotificationSettingsRemoteDataSource>(
        FixtureNotificationSettingsDataSource(s),
      )
      ..registerSingleton<PrivacyRemoteDataSource>(FixturePrivacyDataSource(s))
      ..registerSingleton<DevicePermissions>(FixtureDevicePermissions())
      ..registerSingleton<ChatRemoteDataSource>(chat)
      ..registerSingleton<ChatRealtime>(chat)
      ..registerSingleton<ChatPlayback>(FixtureChatPlayback())
      ..registerSingleton<ChatMediaPicker>(FixtureChatMediaPicker())
      ..registerSingleton<ChatRecorder>(FixtureChatRecorder())
      ..registerSingleton<GuardianPinVerifier>(
        const FixtureGuardianPinVerifier(),
      );
  };
}

typedef DataSourceRegistrarFn = void Function(GetIt sl);

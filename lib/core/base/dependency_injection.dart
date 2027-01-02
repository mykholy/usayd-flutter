import 'package:get_it/get_it.dart';

import '../../features/ai_coach/data/repositories/coach_repository_impl.dart';
import '../../features/ai_coach/domain/repositories/coach_repository.dart';
import '../../features/ai_coach/domain/usecases/get_coach_suggestions_usecase.dart';
import '../../features/ai_coach/presentation/view_models/coach_view_model.dart';
import '../../features/app_status/data/repositories/app_status_repository_impl.dart';
import '../../features/app_status/domain/entities/app_version.dart';
import '../../features/app_status/domain/repositories/app_status_repository.dart';
import '../../features/app_status/presentation/cubits/app_gate_cubit.dart';
import '../../features/assessment/data/assessment_data.dart';
import '../../features/assessment/domain/assessment_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/bootstrap_session_usecase.dart';
import '../../features/auth/domain/usecases/otp_usecases.dart';
import '../../features/auth/domain/usecases/register_usecase.dart';
import '../../features/auth/domain/usecases/sign_in_usecase.dart';
import '../../features/auth/domain/usecases/sign_out_usecase.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/auth/presentation/view_models/login_view_model.dart';
import '../../features/auth/presentation/view_models/otp_view_model.dart';
import '../../features/auth/presentation/view_models/register_view_model.dart';
import '../../features/booking/data/repositories/booking_repository_impl.dart';
import '../../features/booking/domain/repositories/booking_repository.dart';
import '../../features/chat/data/repositories/chat_repository_impl.dart';
import '../../features/chat/domain/chat_outbox.dart';
import '../../features/chat/domain/repositories/chat_repository.dart';
import '../../features/chat/presentation/view_models/inbox_view_model.dart';
import '../../features/chat/presentation/view_models/thread_view_model.dart';
import '../../features/classroom/data/repositories/classroom_repository_impl.dart';
import '../../features/classroom/domain/repositories/classroom_repository.dart';
import '../../features/classroom/domain/usecases/join_lesson_usecase.dart';
import '../../features/classroom/presentation/view_models/classroom_view_model.dart';
import '../../features/competition/data/repositories/appeal_repository_impl.dart';
import '../../features/competition/data/repositories/competition_detail_repository_impl.dart';
import '../../features/competition/data/repositories/competition_repository_impl.dart';
import '../../features/competition/domain/repositories/appeal_repository.dart';
import '../../features/competition/domain/repositories/competition_detail_repository.dart';
import '../../features/competition/domain/repositories/competition_repository.dart';
import '../../features/competition/domain/usecases/get_competitions_usecase.dart';
import '../../features/competition/presentation/view_models/competition_view_model.dart';
import '../../features/consultation/data/repositories/consultation_repository_impl.dart';
import '../../features/consultation/data/repositories/teacher_consultation_repository_impl.dart';
import '../../features/consultation/domain/repositories/consultation_repository.dart';
import '../../features/consultation/domain/repositories/teacher_consultation_repository.dart';
import '../../features/consultation/presentation/view_models/consultation_teachers_view_model.dart';
import '../../features/consultation/presentation/view_models/teacher_consultations_view_model.dart';
import '../../features/exam/data/repositories/exam_repository_impl.dart';
import '../../features/exam/domain/repositories/exam_repository.dart';
import '../../features/exam/domain/usecases/load_exam_usecase.dart';
import '../../features/exam/domain/usecases/save_exam_checkpoint_usecase.dart';
import '../../features/exam/domain/usecases/submit_exam_usecase.dart';
import '../../features/exam/presentation/view_models/exam_view_model.dart';
import '../../features/guardian/data/repositories/guardian_repository_impl.dart';
import '../../features/guardian/domain/repositories/guardian_repository.dart';
import '../../features/guardian/presentation/view_models/ask_guardian_view_model.dart';
import '../../features/guardian/presentation/view_models/guardian_family_view_model.dart';
import '../../features/guardian/presentation/view_models/guardian_invitation_view_model.dart';
import '../../features/kids/data/repositories/kids_repository_impl.dart';
import '../../features/kids/domain/repositories/kids_repository.dart';
import '../../features/kids/domain/usecases/get_kids_mission_usecase.dart';
import '../../features/kids/domain/usecases/get_kids_path_usecase.dart';
import '../../features/kids/domain/usecases/get_kids_stars_usecase.dart';
import '../../features/kids/domain/usecases/verify_guardian_pin_usecase.dart';
import '../../features/kids/presentation/view_models/kids_view_models.dart';
import '../../features/memory_map/data/repositories/memory_map_repository_impl.dart';
import '../../features/memory_map/domain/repositories/memory_map_repository.dart';
import '../../features/memory_map/domain/usecases/get_memory_map_usecase.dart';
import '../../features/memory_map/presentation/view_models/memory_map_view_model.dart';
import '../../features/notifications/data/repositories/notification_settings_repository_impl.dart';
import '../../features/notifications/data/repositories/notifications_repository_impl.dart';
import '../../features/notifications/domain/repositories/notification_settings_repository.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/presentation/view_models/notification_settings_view_model.dart';
import '../../features/notifications/presentation/view_models/notifications_badge.dart';
import '../../features/notifications/presentation/view_models/notifications_view_model.dart';
import '../../features/onboarding/presentation/cubits/onboarding_cubit.dart';
import '../../features/preferences/data/repositories/preferences_repository_impl.dart';
import '../../features/preferences/domain/repositories/preferences_repository.dart';
import '../../features/preferences/domain/usecases/get_age_band_usecase.dart';
import '../../features/preferences/domain/usecases/get_preferences_usecase.dart';
import '../../features/preferences/domain/usecases/get_region_options_usecase.dart';
import '../../features/preferences/domain/usecases/update_preferences_usecase.dart';
import '../../features/preferences/presentation/view_models/account_view_model.dart';
import '../../features/preferences/presentation/view_models/app_style_view_model.dart';
import '../../features/preferences/presentation/view_models/region_view_model.dart';
import '../../features/privacy/data/repositories/privacy_repository_impl.dart';
import '../../features/privacy/domain/repositories/privacy_repository.dart';
import '../../features/privacy/presentation/view_models/privacy_view_model.dart';
import '../../features/recovery/data/repositories/recovery_repository_impl.dart';
import '../../features/recovery/domain/repositories/recovery_repository.dart';
import '../../features/revision/data/repositories/revision_repository_impl.dart';
import '../../features/revision/domain/repositories/revision_repository.dart';
import '../../features/schedule/data/repositories/lesson_change_repository_impl.dart';
import '../../features/schedule/data/repositories/schedule_repository_impl.dart';
import '../../features/schedule/domain/repositories/lesson_change_repository.dart';
import '../../features/schedule/domain/repositories/schedule_repository.dart';
import '../../features/schedule/domain/usecases/get_schedule_usecase.dart';
import '../../features/schedule/presentation/view_models/schedule_view_model.dart';
import '../../features/subscription/data/repositories/activation_repository_impl.dart';
import '../../features/subscription/data/repositories/billing_repository_impl.dart';
import '../../features/subscription/data/repositories/payment_repository_impl.dart';
import '../../features/subscription/data/repositories/refund_repository_impl.dart';
import '../../features/subscription/data/repositories/renewal_repository_impl.dart';
import '../../features/subscription/data/repositories/subscription_repository_impl.dart';
import '../../features/subscription/domain/payment_ports.dart';
import '../../features/subscription/domain/repositories/activation_repository.dart';
import '../../features/subscription/domain/repositories/billing_repository.dart';
import '../../features/subscription/domain/repositories/payment_repository.dart';
import '../../features/subscription/domain/repositories/refund_repository.dart';
import '../../features/subscription/domain/repositories/renewal_repository.dart';
import '../../features/subscription/domain/repositories/subscription_repository.dart';
import '../../features/subscription/presentation/view_models/activation_view_model.dart';
import '../../features/subscription/presentation/view_models/billing_learner_view_model.dart';
import '../../features/subscription/presentation/view_models/billing_view_model.dart';
import '../../features/subscription/presentation/view_models/checkout_review_view_model.dart';
import '../../features/subscription/presentation/view_models/learner_switcher_view_model.dart';
import '../../features/subscription/presentation/view_models/payment_view_model.dart';
import '../../features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import '../../features/subscription/presentation/view_models/price_gate_view_model.dart';
import '../../features/subscription/presentation/view_models/refund_view_model.dart';
import '../../features/subscription/presentation/view_models/refunds_view_model.dart';
import '../../features/subscription/presentation/view_models/renew_now_view_model.dart';
import '../../features/subscription/presentation/view_models/renewal_view_model.dart';
import '../../features/subscription/presentation/view_models/schedule_builder_view_model.dart';
import '../../features/support/data/repositories/support_repository_impl.dart';
import '../../features/support/domain/repositories/support_repository.dart';
import '../../features/teacher/data/repositories/teacher_repository_impl.dart';
import '../../features/teacher/domain/repositories/teacher_repository.dart';
import '../../features/teacher/domain/usecases/get_teacher_day_usecase.dart';
import '../../features/teacher/domain/usecases/load_report_usecase.dart';
import '../../features/teacher/domain/usecases/publish_report_usecase.dart';
import '../../features/teacher/domain/usecases/save_local_report_draft_usecase.dart';
import '../../features/teacher/presentation/view_models/teacher_report_view_model.dart';
import '../../features/teacher/presentation/view_models/teacher_today_view_model.dart';
import '../../features/teacher_classroom/data/repositories/teacher_session_repository_impl.dart';
import '../../features/teacher_classroom/domain/repositories/teacher_session_repository.dart';
import '../../features/today/data/repositories/today_repository_impl.dart';
import '../../features/today/domain/repositories/today_repository.dart';
import '../../features/today/domain/usecases/get_today_usecase.dart';
import '../../features/today/presentation/view_models/today_view_model.dart';
import '../app_info/app_build_info.dart';
import '../app_info/app_gate_signals.dart';
import '../blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../blocs/status_banner_cubit/status_banner_cubit.dart';
import '../connection/connection_cubit.dart';
import '../design_system/components/toast/toast_controller.dart';

part 'items/register_repositories.dart';
part 'items/register_use_cases.dart';
part 'items/register_view_models.dart';

/// Service locator.
final GetIt sl = GetIt.instance;

/// Binds data sources, `Clock`, `FeatureFlags`, `GuardianPinVerifier`, the
/// connection signals (`NetworkInterfaces`, `ServerReachability`) and the
/// app status sources (`AppStatusRemoteDataSource`, `AppStatusLocalStore`,
/// `StoreLauncher`). `AppBuildInfo` and `AppGateSignals` are bound first.
/// Production: `registerProductionDataSources`; dev: fixtures in lib/dev.
typedef DataSourceRegistrar = void Function(GetIt sl);

/// Composition root: data sources → repositories → use cases → cubits /
/// ViewModels. Per-screen ViewModels are factories; app-wide cubits are
/// lazy singletons provided once in main_app.dart.
Future<void> configureDependencies(
  DataSourceRegistrar registerDataSources, {
  AppBuildInfo build = AppBuildInfo.unknown,
}) async {
  await sl.reset();
  sl
    ..registerSingleton(build)
    ..registerLazySingleton(AppGateSignals.new, dispose: (s) => s.close());
  registerDataSources(sl);
  _registerRepositories();
  _registerUseCases();
  sl
    ..registerLazySingleton(() => AppPreferencesCubit())
    ..registerLazySingleton(() => StatusBannerCubit())
    ..registerLazySingleton(ToastController.new, dispose: (t) => t.dispose())
    ..registerLazySingleton(
      () => ConnectionCubit(interfaces: sl(), server: sl()),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton(
      () => AppGateCubit(
        repository: sl(),
        current: AppVersion.tryParse(build.version) ?? const AppVersion(0),
        signals: sl(),
        clock: sl(),
      ),
      dispose: (cubit) => cubit.close(),
    )
    ..registerLazySingleton(
      () => SessionCubit(bootstrapSession: sl(), signOutUseCase: sl()),
    )
    ..registerLazySingleton(() => OnboardingCubit(store: sl()));
  _registerViewModels();
}

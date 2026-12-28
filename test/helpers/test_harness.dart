import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/core/app_info/app_build_info.dart';
import 'package:usayd_flutter/core/app_info/store_launcher.dart';
import 'package:usayd_flutter/core/base/dependency_injection.dart';
import 'package:usayd_flutter/core/base/main_app.dart';
import 'package:usayd_flutter/core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import 'package:usayd_flutter/core/blocs/status_banner_cubit/status_banner_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/flavor_config.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/config/user_preferences.dart';
import 'package:usayd_flutter/core/connection/connection_cubit.dart';
import 'package:usayd_flutter/core/design_system/design_system.dart';
import 'package:usayd_flutter/core/l10n/gen/app_localizations.dart';
import 'package:usayd_flutter/core/localization/app_locale.dart';
import 'package:usayd_flutter/core/network/api_client.dart';
import 'package:usayd_flutter/core/network/mock/mock_api_client.dart';
import 'package:usayd_flutter/core/network/token_storage.dart';
import 'package:usayd_flutter/core/offline/storage/offline_storage.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_auth_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/register_fixtures.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/onboarding/data/datasources/onboarding_local_store.dart';
import 'package:usayd_flutter/features/onboarding/domain/repositories/onboarding_store.dart';

/// Responsive viewports for tests (design widths 360 / 390 / 430).
enum ScreenBreakpoint {
  compactPhone(Size(360, 740), 2.0),
  standardPhone(Size(390, 844), 3.0),
  largePhone(Size(430, 932), 3.0),
  tablet(Size(768, 1024), 2.0);

  final Size logicalSize;
  final double pixelRatio;

  const ScreenBreakpoint(this.logicalSize, this.pixelRatio);

  Size get physicalSize =>
      Size(logicalSize.width * pixelRatio, logicalSize.height * pixelRatio);
}

/// Fixed test clock: Tue 1 Dec 2026, 15:55 UTC — five minutes before the
/// sample lesson (19:00 Riyadh), so the join window is open.
final testClock = FixedClock(DateTime.utc(2026, 12, 1, 15, 55));

/// Test infrastructure: flavor, in-memory mocks, fixture DI and pumping.
class TestHarness {
  static bool _flavorInitialized = false;

  /// Initializes FlavorConfig once per test isolate.
  static void initFlavor({AppFlavor flavor = AppFlavor.dev}) {
    if (_flavorInitialized) return;
    try {
      FlavorConfig.init(
        flavor: flavor,
        name: 'Usayd Test',
        apiBaseUrl: 'http://127.0.0.1:8000/api/v1',
        appIdentifier: 'academy.usayd.learner.test',
        enableLogging: false,
      );
    } catch (_) {
      // Already initialized by an earlier test.
    }
    _flavorInitialized = true;
  }

  static InMemoryAuthTokenStorage createMockTokenStorage() =>
      InMemoryAuthTokenStorage();

  static InMemoryOfflineStorage createMockOfflineStorage() =>
      InMemoryOfflineStorage();

  static MockApiClient createMockApiClient({
    AuthTokenStorage? tokenStorage,
    LocaleProvider? localeProvider,
  }) => MockApiClient(
    tokenStorage: tokenStorage ?? createMockTokenStorage(),
    localeProvider: localeProvider ?? (() => 'ar'),
  );

  /// Configures DI with SAMPLE fixtures and the fixed clock.
  static Future<FixtureScenario> configureFixtures({
    FixtureAuthDataSource? auth,
    FeatureFlags flags = const FeatureFlags.designPreview(),
    FixtureState state = FixtureState.data,
    Clock? clock,
    bool lessonNow = false,
    AppStatusScenario appStatus = AppStatusScenario.normal,
    StoreLauncher? store,
    AppBuildInfo build = testBuild,
  }) async {
    initFlavor();
    tzdata.initializeTimeZones();
    final scenario = FixtureScenario()
      ..value = state
      ..lessonNow = lessonNow
      ..appStatus = appStatus;
    await configureDependencies(
      registerFixtureDataSources(
        clock: clock ?? testClock,
        scenario: scenario,
        auth: auth,
        flags: flags,
        store: store ?? const UrlStoreLauncher(),
      ),
      build: build,
    );
    return scenario;
  }

  /// The build the tests run as (Android, 1.3.0+7).
  static const testBuild = AppBuildInfo(
    version: '1.3.0',
    buildNumber: '7',
    platform: 'android',
    packageName: 'academy.usayd.learner.test',
  );

  /// Turns on reduce-motion so decorative loops (chevrons, shimmer, lamps)
  /// stop and pumpAndSettle can settle. This is also the reduced-motion path.
  static void reduceMotion(WidgetTester tester) {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }

  /// Applies a responsive breakpoint for the current test.
  static void setBreakpoint(WidgetTester tester, ScreenBreakpoint breakpoint) {
    tester.view.physicalSize = breakpoint.physicalSize;
    tester.view.devicePixelRatio = breakpoint.pixelRatio;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  /// Pumps the full app (router, shells, cubits) on fixtures, signed in as
  /// [role] (or signed out when null), at [location].
  static Future<void> pumpApp(
    WidgetTester tester, {
    String? role = 'learner',

    /// A minor in limited mode (O-04), as a restored session.
    bool minor = false,
    AppLocale locale = AppLocale.ar,
    ThemeMode themeMode = ThemeMode.light,
    InterfaceMode mode = InterfaceMode.pro,
    FixtureState state = FixtureState.data,
    ScreenBreakpoint breakpoint = ScreenBreakpoint.standardPhone,
    bool motion = false,
    Clock? clock,
    bool lessonNow = false,
    AppStatusScenario appStatus = AppStatusScenario.normal,
    StoreLauncher? store,
    bool onboarded = true,
    FeatureFlags flags = const FeatureFlags.designPreview(),

    /// Runs after the fixtures exist and before the app starts, so a test
    /// can set the sample server up for what the first screen asks.
    FutureOr<void> Function()? beforeLaunch,
  }) async {
    setBreakpoint(tester, breakpoint);
    if (!motion) reduceMotion(tester);
    await configureFixtures(
      auth: FixtureAuthDataSource(
        startSignedIn: role != null,
        role: role ?? 'learner',
        minor: minor,
      ),
      state: state,
      clock: clock,
      lessonNow: lessonNow,
      appStatus: appStatus,
      store: store,
      flags: flags,
    );
    // Signed-out runs start at sign-in unless a test asks for the welcome
    // pages (first launch).
    (sl<OnboardingStore>() as InMemoryOnboardingStore).value = onboarded;
    sl<AppPreferencesCubit>().replace(
      UserPreferences(
        locale: locale,
        themeMode: themeMode,
        interfaceMode: mode,
      ),
    );
    await beforeLaunch?.call();
    await tester.pumpWidget(const UsaydApp(showSampleMarkers: true));
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pumpAndSettle();
  }

  /// Pumps a single widget inside theme, localization and app cubits.
  static Future<void> pumpUsaydWidget(
    WidgetTester tester,
    Widget child, {
    InterfaceMode mode = InterfaceMode.pro,
    Brightness brightness = Brightness.light,
    AppLocale locale = AppLocale.ar,
    ScreenBreakpoint? breakpoint,
    bool settle = true,
    bool motion = false,
  }) async {
    initFlavor();
    if (!motion) reduceMotion(tester);
    if (breakpoint != null) setBreakpoint(tester, breakpoint);
    if (!sl.isRegistered<SessionCubit>()) await configureFixtures();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: sl<SessionCubit>()),
          BlocProvider.value(value: sl<AppPreferencesCubit>()),
          BlocProvider.value(value: sl<StatusBannerCubit>()),
          BlocProvider.value(value: sl<ConnectionCubit>()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: UsaydTheme.build(
            brightness: brightness,
            mode: mode,
            arabic: locale.isRtl,
          ),
          locale: locale.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          builder: (context, app) => ToastHost(
            controller: sl<ToastController>(),
            child: app ?? const SizedBox.shrink(),
          ),
          home: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
    }
  }
}

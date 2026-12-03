import 'package:flutter/foundation.dart';

import '../common/error_reporter.dart';
import '../config/flavor_config.dart';
import 'crash_reporter.dart';
import 'firebase_crash_reporter.dart';
import 'telemetry.dart';

/// Connects crash reporting for the configured flavor. Never throws: a
/// build without Firebase config, or any setup failure, runs with
/// [NoopCrashReporter] and collection off.
Future<void> initializeTelemetry({
  Future<CrashReporter?> Function({required String expectedAppId}) connect =
      connectFirebaseCrashlytics,
  bool debugBuild = kDebugMode,
  bool debugOptIn = const bool.fromEnvironment('USAYD_CRASHLYTICS_IN_DEBUG'),
}) async {
  final config = FlavorConfig.instance;
  try {
    final reporter = await connect(expectedAppId: config.appIdentifier);
    await Telemetry.install(
      reporter ?? const NoopCrashReporter(),
      collect:
          reporter != null &&
          crashCollectionAllowed(
            flavor: config.flavor,
            debugBuild: debugBuild,
            debugOptIn: debugOptIn,
          ),
    );
  } on Object catch (error) {
    if (debugBuild) debugPrint('Crash reporting disabled: $error');
    await Telemetry.install(const NoopCrashReporter(), collect: false);
  }
}

/// Routes uncaught framework and platform errors to [Telemetry]. Errors are
/// still printed in debug builds.
void routeUncaughtErrorsToTelemetry() {
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    Telemetry.recordFlutterError(details);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    reportUnexpectedError(error, stack, fatal: true);
    return true;
  };
}

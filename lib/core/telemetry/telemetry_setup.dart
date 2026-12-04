import 'package:flutter/foundation.dart';

import '../common/error_reporter.dart';
import '../config/flavor_config.dart';
import 'crash_reporter.dart';
import 'firebase_connection.dart';
import 'telemetry.dart';

/// Connects crash reporting and performance monitoring for the configured
/// flavor. Never throws: a build without Firebase config, or any setup
/// failure, runs with no-op sinks and collection off.
Future<void> initializeTelemetry({
  Future<TelemetrySinks?> Function({required String expectedAppId}) connect =
      connectFirebaseTelemetry,
  bool debugBuild = kDebugMode,
  bool debugOptIn = const bool.fromEnvironment('USAYD_TELEMETRY_IN_DEBUG'),
}) async {
  final config = FlavorConfig.instance;
  try {
    final sinks = await connect(expectedAppId: config.appIdentifier);
    if (sinks == null) {
      await Telemetry.install(const NoopCrashReporter(), collect: false);
      return;
    }
    await Telemetry.install(
      sinks.crash,
      performance: sinks.performance,
      collect: telemetryCollectionAllowed(
        flavor: config.flavor,
        debugBuild: debugBuild,
        debugOptIn: debugOptIn,
      ),
    );
  } on Object catch (error) {
    if (debugBuild) debugPrint('Telemetry disabled: $error');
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

import 'package:flutter/foundation.dart';

import '../config/flavor_config.dart';
import 'crash_reporter.dart';
import 'performance_monitor.dart';
import 'telemetry_sanitizer.dart';

/// The Firebase-backed sinks of one build.
typedef TelemetrySinks = ({
  CrashReporter crash,
  PerformanceMonitor performance,
});

/// Telemetry policy for crash reports and performance data (USYD-82,
/// privacy-safe telemetry with consent):
/// - dev and staging are internal builds: collection on, except local debug
///   runs unless built with `--dart-define=USAYD_TELEMETRY_IN_DEBUG=true`;
/// - prod collects only after the user has consented. Consent capture is an
///   open owner decision (copy, placement, guardian consent for minors), so
///   prod passes `userConsented: false` and stays off.
bool telemetryCollectionAllowed({
  required AppFlavor flavor,
  required bool debugBuild,
  bool debugOptIn = false,
  bool userConsented = false,
}) {
  final flavorAllows = switch (flavor) {
    AppFlavor.dev || AppFlavor.staging => true,
    AppFlavor.prod => userConsented,
  };
  return flavorAllows && (!debugBuild || debugOptIn);
}

/// App-wide entry point for crash reports, breadcrumbs and performance
/// traces. Everything is sanitized here (`sanitizeTelemetryText`,
/// `sanitizeMetricUrl`) before it reaches a sink, and nothing is sent while
/// collection is off.
abstract final class Telemetry {
  static CrashReporter _reporter = const NoopCrashReporter();
  static PerformanceMonitor _performance = const NoopPerformanceMonitor();
  static bool _collecting = false;

  /// Whether reports leave the device in this run.
  static bool get isCollecting => _collecting;

  /// Installs the sinks and applies the collection decision natively.
  static Future<void> install(
    CrashReporter reporter, {
    PerformanceMonitor performance = const NoopPerformanceMonitor(),
    required bool collect,
  }) async {
    _reporter = reporter;
    _performance = performance;
    _collecting = false;
    await reporter.setCollectionEnabled(collect);
    await performance.setCollectionEnabled(collect);
    _collecting = collect;
  }

  static void recordError(
    Object error,
    StackTrace stack, {
    bool fatal = false,
    String? reason,
  }) {
    if (!_collecting) return;
    _reporter
        .recordError(
          SanitizedError(error),
          stack,
          fatal: fatal,
          reason: reason == null ? null : sanitizeTelemetryText(reason),
        )
        .ignore();
  }

  /// Framework errors: only the exception, stack and context are sent; the
  /// diagnostics tree (widget text) is never attached.
  static void recordFlutterError(FlutterErrorDetails details) => recordError(
    details.exception,
    details.stack ?? StackTrace.empty,
    fatal: true,
    reason: details.context?.toDescription(),
  );

  static void log(String message) {
    if (!_collecting) return;
    _reporter.log(sanitizeTelemetryText(message)).ignore();
  }

  /// Custom trace with a constant [name] (at most 100 characters, no
  /// leading underscore). Stop it when the measured work is done.
  static TraceSpan startTrace(String name) =>
      _collecting ? _performance.startTrace(name) : const NoopSpan();

  /// Network request metric. Only scheme, host and a sanitized path are
  /// sent; see `sanitizeMetricUrl`.
  static HttpSpan startHttpMetric(Uri url, String method) => _collecting
      ? _performance.startHttpMetric(sanitizeMetricUrl(url), method)
      : const NoopSpan();

  /// Dev menu only: forces a native crash to verify the setup end to end.
  static void testCrash() {
    if (_collecting) _reporter.crash();
  }

  @visibleForTesting
  static void reset() {
    _reporter = const NoopCrashReporter();
    _performance = const NoopPerformanceMonitor();
    _collecting = false;
  }
}

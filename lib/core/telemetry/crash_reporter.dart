import 'telemetry_sanitizer.dart';

/// Sink for crash reports. App code talks to `Telemetry`, never to a
/// reporter directly, so everything a reporter receives is sanitized.
abstract interface class CrashReporter {
  /// Turns native collection on or off; it starts off (AndroidManifest /
  /// Info.plist `FirebaseCrashlyticsCollectionEnabled`).
  Future<void> setCollectionEnabled(bool enabled);

  Future<void> recordError(
    SanitizedError error,
    StackTrace stack, {
    required bool fatal,
    String? reason,
  });

  /// Breadcrumb attached to the next report.
  Future<void> log(String message);

  /// Forces a native crash. Dev menu only, to verify the setup end to end.
  void crash();
}

/// Used when the build has no Firebase config (CI, fresh checkouts) and in
/// tests.
final class NoopCrashReporter implements CrashReporter {
  const NoopCrashReporter();

  @override
  Future<void> setCollectionEnabled(bool enabled) async {}

  @override
  Future<void> recordError(
    SanitizedError error,
    StackTrace stack, {
    required bool fatal,
    String? reason,
  }) async {}

  @override
  Future<void> log(String message) async {}

  @override
  void crash() {}
}

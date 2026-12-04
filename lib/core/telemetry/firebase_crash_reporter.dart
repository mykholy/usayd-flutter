import 'package:firebase_crashlytics/firebase_crashlytics.dart';

import 'crash_reporter.dart';
import 'telemetry_sanitizer.dart';

/// Firebase Crashlytics adapter. No user identifier or custom keys are set:
/// reports carry the sanitized error, stack trace and device metadata only.
final class FirebaseCrashReporter implements CrashReporter {
  const FirebaseCrashReporter(this._crashlytics);

  final FirebaseCrashlytics _crashlytics;

  @override
  Future<void> setCollectionEnabled(bool enabled) =>
      _crashlytics.setCrashlyticsCollectionEnabled(enabled);

  @override
  Future<void> recordError(
    SanitizedError error,
    StackTrace stack, {
    required bool fatal,
    String? reason,
  }) => _crashlytics.recordError(
    error,
    stack,
    reason: reason,
    fatal: fatal,
    printDetails: false,
  );

  @override
  Future<void> log(String message) => _crashlytics.log(message);

  @override
  void crash() => _crashlytics.crash();
}

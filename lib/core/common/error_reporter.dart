import 'package:flutter/foundation.dart';

import '../telemetry/telemetry.dart';

/// Reports an unexpected (non-`Failure`) error: printed in debug builds and
/// sent, sanitized, to crash reporting when this build collects
/// (lib/core/telemetry, docs/FIREBASE_CRASHLYTICS.md).
void reportUnexpectedError(
  Object error,
  StackTrace stack, {
  bool fatal = false,
}) {
  if (kDebugMode) {
    debugPrint('Unexpected error: $error\n$stack');
  }
  Telemetry.recordError(error, stack, fatal: fatal);
}

import 'package:flutter/foundation.dart';

/// Reports an unexpected (non-`Failure`) error. Crash reporting is not
/// integrated yet; debug builds print, release builds drop it.
void reportUnexpectedError(Object error, StackTrace stack) {
  if (kDebugMode) {
    debugPrint('Unexpected error: $error\n$stack');
  }
}

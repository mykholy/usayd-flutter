import 'package:usayd_flutter/core/telemetry/crash_reporter.dart';
import 'package:usayd_flutter/core/telemetry/performance_monitor.dart';
import 'package:usayd_flutter/core/telemetry/telemetry_sanitizer.dart';

/// Records what would reach Crashlytics. Fixture only: real delivery is
/// verified on devices (docs/FIREBASE_CRASHLYTICS.md).
class FakeCrashReporter implements CrashReporter {
  FakeCrashReporter({this.failOnEnable = false});

  final bool failOnEnable;
  bool? enabled;
  final errors = <({SanitizedError error, bool fatal, String? reason})>[];
  final logs = <String>[];
  var crashes = 0;

  @override
  Future<void> setCollectionEnabled(bool enabled) async {
    if (failOnEnable) throw StateError('native channel unavailable');
    this.enabled = enabled;
  }

  @override
  Future<void> recordError(
    SanitizedError error,
    StackTrace stack, {
    required bool fatal,
    String? reason,
  }) async => errors.add((error: error, fatal: fatal, reason: reason));

  @override
  Future<void> log(String message) async => logs.add(message);

  @override
  void crash() => crashes++;
}

/// Records what would reach Performance Monitoring (fixture only).
class FakePerformanceMonitor implements PerformanceMonitor {
  bool? enabled;
  final traces = <FakeTrace>[];
  final requests = <FakeHttpMetric>[];

  @override
  Future<void> setCollectionEnabled(bool enabled) async =>
      this.enabled = enabled;

  @override
  TraceSpan startTrace(String name) {
    final trace = FakeTrace(name);
    traces.add(trace);
    return trace;
  }

  @override
  HttpSpan startHttpMetric(String url, String method) {
    final metric = FakeHttpMetric(url, method);
    requests.add(metric);
    return metric;
  }
}

class FakeTrace implements TraceSpan {
  FakeTrace(this.name);

  final String name;
  var stops = 0;

  @override
  void stop() => stops++;
}

class FakeHttpMetric implements HttpSpan {
  FakeHttpMetric(this.url, this.method);

  final String url;
  final String method;
  var stops = 0;
  int? statusCode;
  int? requestBytes;
  int? responseBytes;
  String? contentType;

  @override
  void stop({
    int? statusCode,
    int? requestBytes,
    int? responseBytes,
    String? contentType,
  }) {
    stops++;
    this.statusCode = statusCode;
    this.requestBytes = requestBytes;
    this.responseBytes = responseBytes;
    this.contentType = contentType;
  }
}

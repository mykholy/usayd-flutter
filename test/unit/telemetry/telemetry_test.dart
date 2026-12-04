import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/error_reporter.dart';
import 'package:usayd_flutter/core/config/environment.dart';
import 'package:usayd_flutter/core/config/flavor_config.dart';
import 'package:usayd_flutter/core/telemetry/telemetry.dart';
import 'package:usayd_flutter/core/telemetry/telemetry_setup.dart';

import '../../helpers/fake_telemetry.dart';

void main() {
  tearDown(Telemetry.reset);

  group('telemetryCollectionAllowed', () {
    test('dev and staging collect in profile/release builds', () {
      for (final flavor in [AppFlavor.dev, AppFlavor.staging]) {
        expect(
          telemetryCollectionAllowed(flavor: flavor, debugBuild: false),
          isTrue,
        );
      }
    });

    test('debug runs collect only with the explicit opt-in', () {
      expect(
        telemetryCollectionAllowed(flavor: AppFlavor.dev, debugBuild: true),
        isFalse,
      );
      expect(
        telemetryCollectionAllowed(
          flavor: AppFlavor.dev,
          debugBuild: true,
          debugOptIn: true,
        ),
        isTrue,
      );
    });

    test('prod never collects without user consent', () {
      for (final debugBuild in [true, false]) {
        expect(
          telemetryCollectionAllowed(
            flavor: AppFlavor.prod,
            debugBuild: debugBuild,
            debugOptIn: true,
          ),
          isFalse,
        );
      }
      expect(
        telemetryCollectionAllowed(
          flavor: AppFlavor.prod,
          debugBuild: false,
          userConsented: true,
        ),
        isTrue,
      );
    });
  });

  group('Telemetry', () {
    test('sends nothing while collection is off', () async {
      final reporter = FakeCrashReporter();
      await Telemetry.install(reporter, collect: false);

      Telemetry.recordError(StateError('x'), StackTrace.current);
      Telemetry.log('opened exam');
      Telemetry.testCrash();
      await pumpEventQueue();

      expect(reporter.enabled, isFalse);
      expect(Telemetry.isCollecting, isFalse);
      expect(reporter.errors, isEmpty);
      expect(reporter.logs, isEmpty);
      expect(reporter.crashes, 0);
    });

    test('sends sanitized errors and breadcrumbs while collecting', () async {
      final reporter = FakeCrashReporter();
      await Telemetry.install(reporter, collect: true);

      Telemetry.recordError(
        StateError('no audio for https://cdn.example/a.m4a in سورة الفاتحة'),
        StackTrace.current,
        fatal: true,
        reason: 'loading آية',
      );
      Telemetry.log('opened recitation of الفاتحة');
      await pumpEventQueue();

      expect(reporter.enabled, isTrue);
      final sent = reporter.errors.single;
      expect(sent.fatal, isTrue);
      expect(sent.error.type, 'StateError');
      expect(
        sent.error.toString(),
        'StateError: Bad state: no audio for [url] in [arabic]',
      );
      expect(sent.reason, 'loading [arabic]');
      expect(reporter.logs.single, 'opened recitation of [arabic]');
    });

    test('framework errors drop the diagnostics tree (widget text)', () async {
      final reporter = FakeCrashReporter();
      await Telemetry.install(reporter, collect: true);

      Telemetry.recordFlutterError(
        FlutterErrorDetails(
          exception: StateError('overflow in قالون'),
          stack: StackTrace.current,
          context: ErrorDescription('while building Text'),
          informationCollector: () => [ErrorDescription('بسم الله')],
        ),
      );
      await pumpEventQueue();

      final sent = reporter.errors.single;
      expect(sent.fatal, isTrue);
      expect(sent.reason, 'while building Text');
      expect(
        sent.error.toString(),
        'StateError: Bad state: overflow in [arabic]',
      );
    });

    test('reportUnexpectedError forwards to Telemetry', () async {
      final reporter = FakeCrashReporter();
      await Telemetry.install(reporter, collect: true);

      reportUnexpectedError(const FormatException('bad'), StackTrace.current);
      await pumpEventQueue();

      expect(reporter.errors.single.fatal, isFalse);
      expect(reporter.errors.single.error.toString(), 'FormatException: bad');
    });
  });

  group('Telemetry performance', () {
    test('no traces or request metrics while collection is off', () async {
      final performance = FakePerformanceMonitor();
      await Telemetry.install(
        FakeCrashReporter(),
        performance: performance,
        collect: false,
      );

      Telemetry.startTrace('flutter_first_frame').stop();
      Telemetry.startHttpMetric(Uri.parse('https://x.test/a'), 'GET').stop();

      expect(performance.enabled, isFalse);
      expect(performance.traces, isEmpty);
      expect(performance.requests, isEmpty);
    });

    test('traces and sanitized request metrics while collecting', () async {
      final performance = FakePerformanceMonitor();
      await Telemetry.install(
        FakeCrashReporter(),
        performance: performance,
        collect: true,
      );

      Telemetry.startTrace('flutter_first_frame').stop();
      Telemetry.startHttpMetric(
        Uri.parse(
          'https://user:pw@api.usayd.academy/api/v1/students/8812/'
          'recordings/9f1c2e4a-77aa-4b0e-9a54-1c2d3e4f5a6b?token=abc#x',
        ),
        'POST',
      ).stop(statusCode: 201);

      expect(performance.enabled, isTrue);
      expect(performance.traces.single.name, 'flutter_first_frame');
      expect(performance.traces.single.stops, 1);
      final request = performance.requests.single;
      expect(
        request.url,
        'https://api.usayd.academy/api/v1/students/{id}/recordings/{id}',
      );
      expect(request.method, 'POST');
      expect(request.statusCode, 201);
    });
  });

  group('initializeTelemetry', () {
    void configure(AppFlavor flavor) =>
        configureEnvironment(flavor, platform: TargetPlatform.android);

    test('collects for staging release builds of the matching app', () async {
      configure(AppFlavor.staging);
      final reporter = FakeCrashReporter();
      final performance = FakePerformanceMonitor();
      String? asked;

      await initializeTelemetry(
        connect: ({required expectedAppId}) async {
          asked = expectedAppId;
          return (crash: reporter, performance: performance);
        },
        debugBuild: false,
      );

      expect(asked, 'academy.usayd.learner.stg');
      expect(reporter.enabled, isTrue);
      expect(performance.enabled, isTrue);
      expect(Telemetry.isCollecting, isTrue);
    });

    test('keeps prod off and tells the native SDK so', () async {
      configure(AppFlavor.prod);
      final reporter = FakeCrashReporter();
      final performance = FakePerformanceMonitor();

      await initializeTelemetry(
        connect: ({required expectedAppId}) async =>
            (crash: reporter, performance: performance),
        debugBuild: false,
      );

      expect(reporter.enabled, isFalse);
      expect(performance.enabled, isFalse);
      expect(Telemetry.isCollecting, isFalse);
      Telemetry.startTrace('flutter_first_frame').stop();
      expect(performance.traces, isEmpty);
    });

    test('runs without Firebase when the build has no config', () async {
      configure(AppFlavor.dev);

      await initializeTelemetry(
        connect: ({required expectedAppId}) async => null,
        debugBuild: false,
      );

      expect(Telemetry.isCollecting, isFalse);
    });

    test('never throws when setup fails', () async {
      configure(AppFlavor.dev);

      await initializeTelemetry(
        connect: ({required expectedAppId}) async => (
          crash: FakeCrashReporter(failOnEnable: true),
          performance: FakePerformanceMonitor(),
        ),
        debugBuild: false,
      );
      expect(Telemetry.isCollecting, isFalse);

      await initializeTelemetry(
        connect: ({required expectedAppId}) =>
            Future.error(StateError('no Firebase')),
        debugBuild: false,
      );
      expect(Telemetry.isCollecting, isFalse);
    });
  });

  test('uncaught framework and platform errors reach Telemetry', () async {
    final flutterOnError = FlutterError.onError;
    final presentError = FlutterError.presentError;
    final platformOnError = PlatformDispatcher.instance.onError;
    addTearDown(() {
      FlutterError.onError = flutterOnError;
      FlutterError.presentError = presentError;
      PlatformDispatcher.instance.onError = platformOnError;
    });
    FlutterError.presentError = (_) {};
    final reporter = FakeCrashReporter();
    await Telemetry.install(reporter, collect: true);

    routeUncaughtErrorsToTelemetry();
    FlutterError.onError!(FlutterErrorDetails(exception: StateError('build')));
    final handled = PlatformDispatcher.instance.onError!(
      StateError('async'),
      StackTrace.current,
    );
    await pumpEventQueue();

    expect(handled, isTrue);
    expect(reporter.errors.map((e) => e.error.toString()), [
      'StateError: Bad state: build',
      'StateError: Bad state: async',
    ]);
    expect(reporter.errors.every((e) => e.fatal), isTrue);
  });
}

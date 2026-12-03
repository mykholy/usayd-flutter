import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/error_reporter.dart';
import 'package:usayd_flutter/core/config/environment.dart';
import 'package:usayd_flutter/core/config/flavor_config.dart';
import 'package:usayd_flutter/core/telemetry/crash_reporter.dart';
import 'package:usayd_flutter/core/telemetry/telemetry.dart';
import 'package:usayd_flutter/core/telemetry/telemetry_sanitizer.dart';
import 'package:usayd_flutter/core/telemetry/telemetry_setup.dart';

/// Records what would reach Crashlytics. Fixture only: real delivery is
/// verified on devices (docs/FIREBASE_CRASHLYTICS.md).
class _FakeReporter implements CrashReporter {
  _FakeReporter({this.failOnEnable = false});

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

void main() {
  tearDown(Telemetry.reset);

  group('crashCollectionAllowed', () {
    test('dev and staging collect in profile/release builds', () {
      for (final flavor in [AppFlavor.dev, AppFlavor.staging]) {
        expect(
          crashCollectionAllowed(flavor: flavor, debugBuild: false),
          isTrue,
        );
      }
    });

    test('debug runs collect only with the explicit opt-in', () {
      expect(
        crashCollectionAllowed(flavor: AppFlavor.dev, debugBuild: true),
        isFalse,
      );
      expect(
        crashCollectionAllowed(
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
          crashCollectionAllowed(
            flavor: AppFlavor.prod,
            debugBuild: debugBuild,
            debugOptIn: true,
          ),
          isFalse,
        );
      }
      expect(
        crashCollectionAllowed(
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
      final reporter = _FakeReporter();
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
      final reporter = _FakeReporter();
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
      final reporter = _FakeReporter();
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
      final reporter = _FakeReporter();
      await Telemetry.install(reporter, collect: true);

      reportUnexpectedError(const FormatException('bad'), StackTrace.current);
      await pumpEventQueue();

      expect(reporter.errors.single.fatal, isFalse);
      expect(reporter.errors.single.error.toString(), 'FormatException: bad');
    });
  });

  group('initializeTelemetry', () {
    void configure(AppFlavor flavor) =>
        configureEnvironment(flavor, platform: TargetPlatform.android);

    test('collects for staging release builds of the matching app', () async {
      configure(AppFlavor.staging);
      final reporter = _FakeReporter();
      String? asked;

      await initializeTelemetry(
        connect: ({required expectedAppId}) async {
          asked = expectedAppId;
          return reporter;
        },
        debugBuild: false,
      );

      expect(asked, 'academy.usayd.learner.stg');
      expect(reporter.enabled, isTrue);
      expect(Telemetry.isCollecting, isTrue);
    });

    test('keeps prod off and tells the native SDK so', () async {
      configure(AppFlavor.prod);
      final reporter = _FakeReporter();

      await initializeTelemetry(
        connect: ({required expectedAppId}) async => reporter,
        debugBuild: false,
      );

      expect(reporter.enabled, isFalse);
      expect(Telemetry.isCollecting, isFalse);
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
        connect: ({required expectedAppId}) async =>
            _FakeReporter(failOnEnable: true),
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
    final reporter = _FakeReporter();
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

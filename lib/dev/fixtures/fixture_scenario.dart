import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../core/common/models/failure.dart';

/// Which state the fixture data sources simulate (dev menu `?state=`).
enum FixtureState { data, loading, empty, error, denied, offline, success }

/// What the sample app status says (dev menu, USYD-755).
enum AppStatusScenario { normal, optionalUpdate, forceUpdate, maintenance }

/// Global scenario for SAMPLE data. Dev builds and tests only.
class FixtureScenario extends ValueNotifier<FixtureState> {
  FixtureScenario({this.latency = Duration.zero}) : super(FixtureState.data);

  /// Simulated network latency in dev runs (zero in tests).
  Duration latency;

  /// Dev menu: the next lesson starts in two minutes, inside the join
  /// window, so slide-to-join is enabled.
  bool lessonNow = false;

  /// Dev menu: the device has a network but the server does not answer, so
  /// the connection strip reads “Can’t connect right now”.
  bool serverDown = false;

  /// Dev menu: the app status gate's sample status.
  AppStatusScenario appStatus = AppStatusScenario.normal;

  /// Resolves [data] according to the current scenario. [empty] is used for
  /// the empty state; [errorCode] is the screen's documented error code.
  Future<T> run<T>(
    T Function() data, {
    T Function()? empty,
    String errorCode = 'SERVER_ERROR',
  }) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    return switch (value) {
      FixtureState.loading => Completer<T>().future,
      FixtureState.empty => empty != null ? empty() : data(),
      FixtureState.error => throw Failure(errorCode, code: 500),
      FixtureState.denied => throw const Failure.forbidden(),
      FixtureState.offline => throw const Failure.offline(),
      FixtureState.data || FixtureState.success => data(),
    };
  }
}

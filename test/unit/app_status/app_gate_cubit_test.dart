import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/app_info/app_gate_signals.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/features/app_status/data/datasources/app_status_local_store.dart';
import 'package:usayd_flutter/features/app_status/data/datasources/app_status_remote_data_source.dart';
import 'package:usayd_flutter/features/app_status/data/repositories/app_status_repository_impl.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_status.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_version.dart';
import 'package:usayd_flutter/features/app_status/presentation/cubits/app_gate_cubit.dart';

class _Remote implements AppStatusRemoteDataSource {
  AppStatus? status = AppStatus.open;
  Object? error;
  Completer<void>? hold;
  int calls = 0;

  @override
  Future<AppStatus?> getStatus() async {
    calls++;
    if (hold != null) await hold!.future;
    if (error != null) throw error!;
    return status;
  }
}

class _Clock implements Clock {
  DateTime now = DateTime.utc(2026, 12, 4, 12);

  @override
  DateTime nowUtc() => now;
}

/// USYD-755: when the gate checks, what it decides, and how it fails.
void main() {
  const current = AppVersion(1, 3);
  const v14 = AppVersion(1, 4);
  late _Remote remote;
  late InMemoryAppStatusLocalStore store;
  late AppGateSignals signals;
  late _Clock clock;

  setUp(() {
    remote = _Remote();
    store = InMemoryAppStatusLocalStore();
    signals = AppGateSignals();
    clock = _Clock();
  });

  AppGateCubit gate() => AppGateCubit(
    repository: AppStatusRepositoryImpl(remote, store),
    current: current,
    signals: signals,
    clock: clock,
  );

  void run(void Function(FakeAsync async, AppGateCubit cubit) body) {
    fakeAsync((async) {
      final cubit = gate();
      body(async, cubit);
      unawaited(cubit.close());
      async.flushMicrotasks();
    });
  }

  AppGate gateOf(AppGateCubit c) => c.state.data.gate;

  test('the splash waits for the start-up check, then follows it', () {
    run((async, cubit) {
      remote.status = const AppStatus(latestVersion: v14);
      expect(cubit.state.data.ready, isFalse);
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(cubit.state.data.ready, isTrue);
      expect(gateOf(cubit), AppGate.optionalUpdate);
    });
  });

  test('a slow status lets the app in after 4 s, and blocks when it '
      'arrives', () {
    run((async, cubit) {
      remote
        ..hold = Completer<void>()
        ..status = const AppStatus(minimumVersion: v14);
      unawaited(cubit.start());
      async.elapse(const Duration(seconds: 3));
      expect(cubit.state.data.ready, isFalse);
      async.elapse(const Duration(seconds: 1));
      expect(cubit.state.data.ready, isTrue);
      expect(gateOf(cubit), AppGate.open);
      remote.hold!.complete();
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.forceUpdate);
    });
  });

  test('fails open when the status cannot be read', () {
    run((async, cubit) {
      remote.error = Exception('offline');
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(cubit.state.data.ready, isTrue);
      expect(gateOf(cubit), AppGate.open);
    });
  });

  test('a minimum seen once still blocks offline, until the dashboard '
      'lowers it', () {
    remote.status = const AppStatus(minimumVersion: v14);
    run((async, cubit) {
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.forceUpdate);
      expect(cubit.state.data.minimum, v14);
    });
    remote.error = Exception('offline');
    run((async, cubit) {
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.forceUpdate, reason: 'cached minimum');
      remote
        ..error = null
        ..status = AppStatus.open;
      unawaited(cubit.check(manual: true));
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.open);
    });
    remote.error = Exception('offline');
    run((async, cubit) {
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.open, reason: 'the cache was cleared');
    });
  });

  test('maintenance re-checks every 60 s and opens by itself', () {
    run((async, cubit) {
      remote.status = const AppStatus(maintenance: true);
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.maintenance);
      final calls = remote.calls;
      async.elapse(const Duration(seconds: 60));
      expect(remote.calls, calls + 1);
      expect(gateOf(cubit), AppGate.maintenance);
      remote.status = AppStatus.open;
      async.elapse(const Duration(seconds: 60));
      expect(gateOf(cubit), AppGate.open);
      final after = remote.calls;
      async.elapse(const Duration(minutes: 5));
      expect(remote.calls, after, reason: 'no fast checks once open');
    });
  });

  test('checks every 15 min while in use, and never after stop', () {
    run((async, cubit) {
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(remote.calls, 1);
      async.elapse(const Duration(minutes: 15));
      expect(remote.calls, 2);
      unawaited(cubit.stop());
      async.elapse(const Duration(hours: 2));
      expect(remote.calls, 2);
    });
  });

  test('426 APP_UPDATE_REQUIRED forces the update for the session', () {
    run((async, cubit) {
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.open);
      signals.add(AppGateSignal.updateRequired);
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.forceUpdate);
      unawaited(cubit.check(manual: true));
      async.elapse(const Duration(minutes: 30));
      expect(gateOf(cubit), AppGate.forceUpdate);
    });
  });

  test('503 MAINTENANCE holds until “Try again” when no status can be '
      'read', () {
    run((async, cubit) {
      remote.error = Exception('down');
      unawaited(cubit.start());
      async.flushMicrotasks();
      signals.add(AppGateSignal.maintenance);
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.maintenance);
      async.elapse(const Duration(minutes: 5));
      expect(gateOf(cubit), AppGate.maintenance, reason: 'no flapping');
      unawaited(cubit.check(manual: true));
      expect(cubit.state.data.checking, isTrue);
      async.flushMicrotasks();
      expect(cubit.state.data.checking, isFalse);
      expect(gateOf(cubit), AppGate.open);
    });
  });

  test('503 MAINTENANCE ends when the status says it ended', () {
    run((async, cubit) {
      remote.status = AppStatus.open;
      unawaited(cubit.start());
      async.flushMicrotasks();
      remote.status = const AppStatus(maintenance: true);
      signals.add(AppGateSignal.maintenance);
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.maintenance);
      remote.status = AppStatus.open;
      async.elapse(const Duration(seconds: 60));
      expect(gateOf(cubit), AppGate.open);
    });
  });

  test('“Later” hides this version for 3 days, not a newer one', () {
    run((async, cubit) {
      remote.status = const AppStatus(latestVersion: v14);
      unawaited(cubit.start());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.optionalUpdate);
      unawaited(cubit.later());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.open);
      expect(
        store.values.values,
        contains(DateTime.utc(2026, 12, 7, 12).toIso8601String()),
      );

      unawaited(cubit.check());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.open, reason: 'still snoozed');

      clock.now = clock.now.add(const Duration(days: 3, minutes: 1));
      unawaited(cubit.check());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.optionalUpdate, reason: 'snooze ended');

      unawaited(cubit.later());
      async.flushMicrotasks();
      remote.status = const AppStatus(latestVersion: AppVersion(1, 5));
      unawaited(cubit.check());
      async.flushMicrotasks();
      expect(gateOf(cubit), AppGate.optionalUpdate, reason: 'newer version');
    });
  });

  test('checks that overlap send one request', () {
    run((async, cubit) {
      remote.hold = Completer<void>();
      unawaited(cubit.check());
      unawaited(cubit.check());
      unawaited(cubit.check(manual: true));
      async.flushMicrotasks();
      expect(remote.calls, 1);
      remote.hold!.complete();
      async.flushMicrotasks();
      expect(cubit.state.data.checking, isFalse);
    });
  });
}

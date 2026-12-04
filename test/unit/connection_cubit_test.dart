import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/connection/connection_cubit.dart';
import 'package:usayd_flutter/core/connection/connection_status.dart';
import 'package:usayd_flutter/core/connection/network_signals.dart';

/// The device's network, switchable from the test.
class _Interfaces implements NetworkInterfaces {
  bool up = true;
  final _changes = StreamController<bool>.broadcast();

  void set(bool value) {
    up = value;
    _changes.add(value);
  }

  @override
  Future<bool> hasNetwork() async => up;

  @override
  Stream<bool> get changes => _changes.stream;
}

/// The server, switchable; counts the probes.
class _Server implements ServerReachability {
  bool reachable = true;
  int probes = 0;
  Completer<void>? gate;

  @override
  Future<bool> canReach() async {
    probes++;
    await gate?.future;
    return reachable;
  }
}

void main() {
  late _Interfaces device;
  late _Server server;

  ConnectionCubit cubit() =>
      ConnectionCubit(interfaces: device, server: server);

  setUp(() {
    device = _Interfaces();
    server = _Server();
  });

  ConnectionStatus status(ConnectionCubit c) => c.state.data.status;

  test('starts online, and offline when the device has no network', () {
    fakeAsync((async) {
      final c = cubit()..start();
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.online);
      expect(server.probes, 0, reason: 'no request at start');

      device.up = false;
      final d = cubit()..start();
      async.flushMicrotasks();
      expect(status(d), ConnectionStatus.noNetwork);
      c.close();
      d.close();
    });
  });

  test('losing the network shows at once; getting it back asks the server '
      'first, then says “Back online” and hides', () {
    fakeAsync((async) {
      final c = cubit()..start();
      async.flushMicrotasks();

      device.set(false);
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.noNetwork);
      expect(server.probes, 0);

      device.set(true);
      async.flushMicrotasks();
      expect(server.probes, 1);
      expect(status(c), ConnectionStatus.restored);

      async.elapse(const Duration(milliseconds: 2499));
      expect(status(c), ConnectionStatus.restored);
      async.elapse(const Duration(milliseconds: 1));
      expect(status(c), ConnectionStatus.online);
      c.close();
    });
  });

  test('a network without a server is “unreachable”, retried with backoff '
      'until the server answers', () {
    fakeAsync((async) {
      server.reachable = false;
      final c = cubit()..start();
      async.flushMicrotasks();

      c.reportFailure();
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.unreachable);
      expect(server.probes, 1);

      for (final (seconds, probes) in [(2, 2), (4, 3), (8, 4), (16, 5)]) {
        async.elapse(
          Duration(seconds: seconds) - const Duration(milliseconds: 1),
        );
        expect(server.probes, probes - 1, reason: 'not before ${seconds}s');
        async.elapse(const Duration(milliseconds: 1));
        expect(server.probes, probes, reason: 'after ${seconds}s');
      }
      async.elapse(const Duration(seconds: 30));
      async.elapse(const Duration(seconds: 30));
      expect(server.probes, 7, reason: 'the backoff stays at 30 s');

      server.reachable = true;
      async.elapse(const Duration(seconds: 30));
      expect(status(c), ConnectionStatus.restored);
      c.close();
    });
  });

  test('a failed request while online is verified, and a working server '
      'changes nothing', () {
    fakeAsync((async) {
      final c = cubit()..start();
      async.flushMicrotasks();
      final emitted = <ConnectionValue>[];
      final sub = c.stream.listen((s) => emitted.add(s.data));

      c.reportFailure();
      async.flushMicrotasks();
      expect(server.probes, 1);
      expect(status(c), ConnectionStatus.online);
      expect(emitted, isEmpty, reason: 'no flash of “Connecting…”');
      sub.cancel();
      c.close();
    });
  });

  test('reports while offline add no requests; checks share one probe', () {
    fakeAsync((async) {
      server.reachable = false;
      final c = cubit()..start();
      async.flushMicrotasks();
      c.reportFailure();
      async.flushMicrotasks();
      expect(server.probes, 1);

      c
        ..reportFailure()
        ..reportFailure();
      async.flushMicrotasks();
      expect(server.probes, 1, reason: 'the backoff already checks');

      server.gate = Completer<void>();
      c
        ..check(manual: true)
        ..check(manual: true);
      async.flushMicrotasks();
      expect(server.probes, 2, reason: 'one probe in flight');
      server.gate!.complete();
      async.flushMicrotasks();
      c.close();
    });
  });

  test('“Try again” shows progress, then the result, and restarts the '
      'backoff', () {
    fakeAsync((async) {
      server.reachable = false;
      final c = cubit()..start();
      async.flushMicrotasks();
      c.reportFailure();
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 2 + 4 + 8));
      expect(server.probes, 4);

      server.gate = Completer<void>();
      c.check(manual: true);
      async.flushMicrotasks();
      expect(c.state.data.checking, isTrue);
      expect(c.state.data.isOffline, isTrue);
      server.gate!.complete();
      server.gate = null;
      async.flushMicrotasks();
      expect(
        c.state.data,
        const ConnectionValue(status: ConnectionStatus.unreachable),
      );

      async.elapse(const Duration(seconds: 2));
      expect(server.probes, 6, reason: 'back to the first delay (2 s)');
      c.close();
    });
  });

  test('backoff checks are silent: no “Connecting…”, no repeated state', () {
    fakeAsync((async) {
      server.reachable = false;
      final c = cubit()..start();
      async.flushMicrotasks();
      c.reportFailure();
      async.flushMicrotasks();
      final emitted = <ConnectionValue>[];
      final sub = c.stream.listen((s) => emitted.add(s.data));

      async.elapse(const Duration(seconds: 2 + 4 + 8 + 16 + 30));
      expect(server.probes, 6);
      expect(emitted, isEmpty);

      server.reachable = true;
      async.elapse(const Duration(seconds: 30));
      expect(emitted.map((v) => v.status), [ConnectionStatus.restored]);
      sub.cancel();
      c.close();
    });
  });

  test('returning to the app re-reads the network', () {
    fakeAsync((async) {
      final c = cubit()..start();
      async.flushMicrotasks();

      device.up = false; // the event was missed in the background
      c.resumed();
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.noNetwork);

      device.up = true;
      c.resumed();
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.restored);
      c.close();
    });
  });

  test('going offline during “Back online” keeps the strip offline', () {
    fakeAsync((async) {
      final c = cubit()..start();
      async.flushMicrotasks();
      device.set(false);
      async.flushMicrotasks();
      device.set(true);
      async.flushMicrotasks();
      expect(status(c), ConnectionStatus.restored);

      device.set(false);
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 3));
      expect(status(c), ConnectionStatus.noNetwork);
      c.close();
    });
  });

  test('a cubit that is not watching sets no timers; stop cancels them', () {
    fakeAsync((async) {
      server.reachable = false;
      final idle = cubit()..reportFailure();
      async.flushMicrotasks();
      expect(status(idle), ConnectionStatus.unreachable);
      expect(async.pendingTimers, isEmpty);

      final c = cubit()..start();
      async.flushMicrotasks();
      c.reportFailure();
      async.flushMicrotasks();
      expect(async.pendingTimers, isNotEmpty);
      c.stop();
      async.flushMicrotasks();
      expect(async.pendingTimers, isEmpty);
      idle.close();
      c.close();
    });
  });
}

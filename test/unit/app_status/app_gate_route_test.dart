import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/app/router/route_guard.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_status.dart';
import 'package:usayd_flutter/features/app_status/presentation/app_gate_host.dart';
import 'package:usayd_flutter/features/app_status/presentation/cubits/app_gate_value.dart';

/// USYD-755: the gate comes before the session in the router.
void main() {
  const routes = [
    AppRoute.splash,
    AppRoute.auth,
    AppRoute.verify,
    AppRoute.home,
    AppRoute.schedule,
    AppRoute.settings,
    AppRoute.teacher,
    AppRoute.kidsToday,
    '/exam/attempt-1',
    '/lesson/l-1/classroom',
    '/web/privacy',
  ];

  String? guard(String location, AppGateValue gate) =>
      RouteGuard.gate(location, gate, next: () => 'next');

  test('a closed gate sends every route to the gate', () {
    for (final gate in [AppGate.forceUpdate, AppGate.maintenance]) {
      final value = AppGateValue(gate: gate, ready: true);
      for (final route in routes) {
        expect(guard(route, value), AppRoute.appGate, reason: '$gate $route');
      }
      expect(guard(AppRoute.appGate, value), isNull);
    }
  });

  test('before the start-up check ends the splash stays', () {
    const waiting = AppGateValue();
    expect(guard(AppRoute.splash, waiting), isNull);
    expect(guard(AppRoute.home, waiting), 'next');
  });

  test('an open gate hands over to the session', () {
    for (final gate in [AppGate.open, AppGate.optionalUpdate]) {
      final value = AppGateValue(gate: gate, ready: true);
      expect(guard(AppRoute.appGate, value), AppRoute.splash);
      for (final route in routes) {
        expect(guard(route, value), 'next', reason: '$gate $route');
      }
    }
  });

  test('the optional update waits on the splash, the gate, exams and '
      'lessons', () {
    for (final busy in [
      AppRoute.splash,
      AppRoute.appGate,
      '/exam/attempt-1',
      '/lesson/l-1/classroom',
    ]) {
      expect(AppGateHost.busy(busy), isTrue, reason: busy);
    }
    for (final free in [AppRoute.home, AppRoute.schedule, AppRoute.auth]) {
      expect(AppGateHost.busy(free), isFalse, reason: free);
    }
  });
}

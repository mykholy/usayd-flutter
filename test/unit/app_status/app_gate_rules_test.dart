import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_status.dart';
import 'package:usayd_flutter/features/app_status/domain/entities/app_version.dart';

/// USYD-755: version comparison and the gate decision.
void main() {
  AppVersion v(String s) => AppVersion.tryParse(s)!;

  group('AppVersion', () {
    test('reads major.minor.patch and fills what is missing', () {
      expect(v('1.4.2'), const AppVersion(1, 4, 2));
      expect(v('1.4'), const AppVersion(1, 4));
      expect(v('2'), const AppVersion(2));
      expect(v(' v1.4.0 '), const AppVersion(1, 4));
    });

    test('drops build and pre-release suffixes', () {
      expect(v('1.4.0+42'), const AppVersion(1, 4));
      expect(v('1.4.0-beta.2'), const AppVersion(1, 4));
      expect(v('1.4.0+42') == v('1.4.0+43'), isTrue);
    });

    test('rejects what is not a version', () {
      for (final bad in [null, '', 'abc', '1.x.0', '1.2.3.4', '-1.0.0']) {
        expect(AppVersion.tryParse(bad), isNull, reason: '$bad');
      }
    });

    test('compares numerically, not as text', () {
      expect(v('1.9.9') < v('1.10.0'), isTrue);
      expect(v('1.99.99') < v('2.0.0'), isTrue);
      expect(v('1.10.0') < v('1.9.9'), isFalse);
      expect(v('1.4.1') < v('1.4.10'), isTrue);
      expect(v('1.4.0') >= v('1.4'), isTrue);
      expect(v('1.4.0').toString(), '1.4.0');
    });
  });

  group('decideGate', () {
    final now = DateTime.utc(2026, 12, 4, 12);
    AppGate decide(
      AppStatus status, {
      String current = '1.3.0',
      String? cached,
      DateTime? snoozedUntil,
    }) => decideGate(
      status: status,
      current: v(current),
      cachedMinimum: cached == null ? null : v(cached),
      snoozedUntil: snoozedUntil,
      now: now,
    );

    test('maintenance beats force, force beats optional', () {
      expect(
        decide(
          AppStatus(
            maintenance: true,
            minimumVersion: v('2.0.0'),
            latestVersion: v('2.0.0'),
          ),
        ),
        AppGate.maintenance,
      );
      expect(
        decide(
          AppStatus(minimumVersion: v('1.4.0'), latestVersion: v('1.5.0')),
        ),
        AppGate.forceUpdate,
      );
      expect(
        decide(AppStatus(latestVersion: v('1.4.0'))),
        AppGate.optionalUpdate,
      );
      expect(decide(AppStatus.open), AppGate.open);
    });

    test('at or above the version nothing is asked', () {
      final status = AppStatus(
        minimumVersion: v('1.3.0'),
        latestVersion: v('1.3.0'),
      );
      expect(decide(status), AppGate.open);
      expect(decide(status, current: '1.3.0+99'), AppGate.open);
      expect(decide(status, current: '1.2.9'), AppGate.forceUpdate);
    });

    test('“Later” hides the optional update until it ends', () {
      final status = AppStatus(latestVersion: v('1.4.0'));
      expect(
        decide(status, snoozedUntil: now.add(const Duration(days: 3))),
        AppGate.open,
      );
      expect(
        decide(status, snoozedUntil: now.subtract(const Duration(seconds: 1))),
        AppGate.optionalUpdate,
      );
    });

    test('“Later” never hides a force update', () {
      expect(
        decide(
          AppStatus(minimumVersion: v('1.4.0'), latestVersion: v('1.4.0')),
          snoozedUntil: now.add(const Duration(days: 3)),
        ),
        AppGate.forceUpdate,
      );
    });

    test('the cached minimum forces the update when no status loaded', () {
      expect(decide(AppStatus.open, cached: '1.4.0'), AppGate.forceUpdate);
      expect(decide(AppStatus.open, cached: '1.3.0'), AppGate.open);
    });
  });
}

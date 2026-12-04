import '../../core/connection/network_signals.dart';
import 'fixture_scenario.dart';

/// Connection signals for SAMPLE data (dev flavor, tests).
///
/// The device signal is real in dev builds (airplane mode shows the strip)
/// and always connected in tests. On top of it, the dev menu simulates:
/// the offline state as “no network”, and [FixtureScenario.serverDown] as
/// a network whose server does not answer. Fixtures need no server, so no
/// request is ever sent.
class FixtureNetwork implements NetworkInterfaces, ServerReachability {
  const FixtureNetwork(
    this._scenario, {
    NetworkInterfaces device = const AlwaysConnected(),
  }) : _device = device;

  final FixtureScenario _scenario;
  final NetworkInterfaces _device;

  @override
  Future<bool> hasNetwork() async =>
      _scenario.value != FixtureState.offline && await _device.hasNetwork();

  @override
  Stream<bool> get changes => _device.changes;

  @override
  Future<bool> canReach() async => !_scenario.serverDown;
}

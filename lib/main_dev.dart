import 'package:flutter/foundation.dart';

import 'bootstrap.dart';
import 'core/config/flavor_config.dart';
import 'core/connection/platform_network.dart';
import 'dev/catalog/dev_menu.dart';
import 'dev/fixtures/dev_clock.dart';
import 'dev/fixtures/fixture_scenario.dart';
import 'dev/fixtures/register_fixtures.dart';

/// Dev flavor: SAMPLE fixture data + the dev state menu. Sample data is
/// tagged on screen; nothing here reaches staging or production builds.
void main() {
  final reload = ValueNotifier(0);
  bootstrap(
    requested: AppFlavor.dev,
    dataSources: registerFixtureDataSources(
      scenario: FixtureScenario(latency: const Duration(milliseconds: 350)),
      clock: DevClock(),
      device: PlatformNetworkInterfaces(),
    ),
    showSampleMarkers: true,
    reload: reload,
    overlayBuilder: (context, child) => DevMenu(reload: reload, child: child),
  );
}

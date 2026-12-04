/// The device's network interfaces (Wi-Fi, mobile data, ethernet).
///
/// Having one up does not mean the internet works: a Wi-Fi network can have
/// no internet behind it. [ServerReachability] answers that.
abstract interface class NetworkInterfaces {
  /// Whether any network interface is up.
  Future<bool> hasNetwork();

  /// Emits when interfaces come or go: true while one is up.
  Stream<bool> get changes;
}

/// Whether Usayd's server answers at all.
abstract interface class ServerReachability {
  Future<bool> canReach();
}

/// Always connected: for tests, and wherever no platform signal exists.
class AlwaysConnected implements NetworkInterfaces, ServerReachability {
  const AlwaysConnected();

  @override
  Future<bool> hasNetwork() async => true;

  @override
  Stream<bool> get changes => const Stream.empty();

  @override
  Future<bool> canReach() async => true;
}

import 'dart:async';

/// What an API answer said about the app as a whole (USYD-752 §2).
enum AppGateSignal {
  /// `426` with `APP_UPDATE_REQUIRED`: this version is below the minimum.
  updateRequired,

  /// `503` with `MAINTENANCE`: the server is in maintenance.
  maintenance,
}

/// Broadcasts [AppGateSignal]s from any request to the app status gate.
class AppGateSignals {
  final _controller = StreamController<AppGateSignal>.broadcast();

  Stream<AppGateSignal> get stream => _controller.stream;

  void add(AppGateSignal signal) => _controller.add(signal);

  Future<void> close() => _controller.close();
}

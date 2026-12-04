import 'package:equatable/equatable.dart';

/// What the app knows about its connection (USYD-754).
enum ConnectionStatus {
  /// Requests can go out. Nothing is shown.
  online,

  /// The device has no network: Wi-Fi and mobile data are off or have no
  /// signal.
  noNetwork,

  /// The device has a network, but Usayd's server does not answer: no
  /// internet behind the Wi-Fi, a sign-in page (captive portal), or the
  /// server is down.
  unreachable,

  /// The connection just came back. “Back online” shows briefly, then the
  /// status returns to [online].
  restored,
}

/// The connection as the top strip shows it.
class ConnectionValue extends Equatable {
  const ConnectionValue({
    this.status = ConnectionStatus.online,
    this.checking = false,
  });

  static const online = ConnectionValue();

  final ConnectionStatus status;

  /// A check is running; the strip shows progress instead of “Try again”.
  final bool checking;

  bool get isOffline =>
      status == ConnectionStatus.noNetwork ||
      status == ConnectionStatus.unreachable;

  @override
  List<Object?> get props => [status, checking];
}

import 'dart:async';
import 'dart:math' as math;

import '../blocs/generic_cubit/generic_cubit.dart';
import 'connection_status.dart';
import 'network_signals.dart';

/// Watches the connection for the whole app (USYD-754).
///
/// - “No network” from the operating system is trusted at once, so the strip
///   appears the moment Wi-Fi and mobile data drop.
/// - “There is a network” is only a hint. The server is asked (one `HEAD`
///   request) before the app says it is back, and whenever a screen reports
///   a request that failed for lack of connection.
/// - While offline it checks again with backoff ([retryDelays]), and at once
///   when the app returns to the foreground or the user taps “Try again”.
/// - When the connection comes back, “Back online” shows for [restoredFor].
class ConnectionCubit extends GenericCubit<ConnectionValue> {
  ConnectionCubit({
    required NetworkInterfaces interfaces,
    required ServerReachability server,
    this.restoredFor = const Duration(milliseconds: 2500),
    this.retryDelays = const [
      Duration(seconds: 2),
      Duration(seconds: 4),
      Duration(seconds: 8),
      Duration(seconds: 16),
      Duration(seconds: 30),
    ],
  }) : _interfaces = interfaces,
       _server = server,
       super(ConnectionValue.online);

  final NetworkInterfaces _interfaces;
  final ServerReachability _server;
  final Duration restoredFor;
  final List<Duration> retryDelays;

  StreamSubscription<bool>? _changes;
  Timer? _retry;
  Timer? _restored;
  Future<void>? _inFlight;
  int _attempt = 0;
  bool _watching = false;

  /// Starts following the operating system's network signal. Timers run
  /// only while watching, so a cubit that was never started stays passive.
  Future<void> start() async {
    if (_watching) return;
    _watching = true;
    _changes = _interfaces.changes.listen(_onInterfaces);
    if (!await _interfaces.hasNetwork()) _goOffline(ConnectionStatus.noNetwork);
  }

  /// Stops watching and cancels every timer.
  Future<void> stop() async {
    _watching = false;
    _retry?.cancel();
    _restored?.cancel();
    await _changes?.cancel();
    _changes = null;
  }

  /// A request failed for lack of connection. Verifies it, so the strip
  /// appears when the connection is really gone. While offline the backoff
  /// already checks, so this does nothing.
  void reportFailure() {
    if (!state.data.isOffline) unawaited(check());
  }

  /// The app came back to the foreground: network events may have been
  /// missed while it was in the background.
  Future<void> resumed() async {
    if (state.data.isOffline) return check(manual: true);
    if (!await _interfaces.hasNetwork()) _goOffline(ConnectionStatus.noNetwork);
  }

  /// Checks now. A [manual] check (Retry, the network or the app coming
  /// back) shows progress and restarts the backoff. Backoff checks are
  /// silent: the strip does not flicker, and screen readers hear nothing
  /// until the result changes.
  Future<void> check({bool manual = false}) {
    if (manual) {
      _attempt = 0;
      final now = state.data;
      if (now.isOffline && !now.checking) {
        onUpdateData(ConnectionValue(status: now.status, checking: true));
      }
    }
    return _inFlight ??= _check().whenComplete(() => _inFlight = null);
  }

  void _onInterfaces(bool up) {
    if (!up) {
      _goOffline(ConnectionStatus.noNetwork);
    } else if (state.data.isOffline) {
      unawaited(check(manual: true));
    }
  }

  Future<void> _check() async {
    _retry?.cancel();
    final ConnectionStatus result;
    if (!await _interfaces.hasNetwork()) {
      result = ConnectionStatus.noNetwork;
    } else if (await _server.canReach()) {
      result = ConnectionStatus.online;
    } else {
      result = ConnectionStatus.unreachable;
    }
    if (isClosed) return;
    result == ConnectionStatus.online ? _goOnline() : _goOffline(result);
  }

  void _goOffline(ConnectionStatus status) {
    _restored?.cancel();
    final value = ConnectionValue(status: status);
    if (state.data != value) onUpdateData(value);
    _retry?.cancel();
    if (!_watching || retryDelays.isEmpty) return;
    final delay = retryDelays[math.min(_attempt, retryDelays.length - 1)];
    _attempt++;
    _retry = Timer(delay, () => unawaited(check()));
  }

  void _goOnline() {
    _attempt = 0;
    if (!state.data.isOffline) return;
    _restored?.cancel();
    if (!_watching) return onUpdateData(ConnectionValue.online);
    onUpdateData(const ConnectionValue(status: ConnectionStatus.restored));
    _restored = Timer(restoredFor, () => onUpdateData(ConnectionValue.online));
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}

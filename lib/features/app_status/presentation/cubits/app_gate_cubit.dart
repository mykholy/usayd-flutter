import 'dart:async';

import '../../../../core/app_info/app_gate_signals.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/common/clock.dart';
import '../../domain/entities/app_status.dart';
import '../../domain/entities/app_version.dart';
import '../../domain/repositories/app_status_repository.dart';
import 'app_gate_value.dart';

/// The app status gate (USYD-755): maintenance, force update, optional
/// update.
///
/// - Checks at start-up (the splash waits up to [startupTimeout]), when the
///   app returns to the foreground, every [interval] while in use, and
///   every [maintenanceInterval] during maintenance.
/// - Fails open: when the status cannot be read nobody is blocked, except
///   by the minimum version this device already saw.
/// - A `426 APP_UPDATE_REQUIRED` from any request forces the update for
///   the rest of the session. A `503 MAINTENANCE` shows maintenance until
///   the status says it ended or, with no status to read, until the user
///   taps “Try again”.
class AppGateCubit extends GenericCubit<AppGateValue> {
  AppGateCubit({
    required AppStatusRepository repository,
    required AppVersion current,
    required AppGateSignals signals,
    required Clock clock,
    this.startupTimeout = const Duration(seconds: 4),
    this.interval = const Duration(minutes: 15),
    this.maintenanceInterval = const Duration(seconds: 60),
    this.snoozeFor = const Duration(days: 3),
  }) : _repository = repository,
       _signals = signals,
       _clock = clock,
       super(AppGateValue(current: current));

  final AppStatusRepository _repository;
  final AppGateSignals _signals;
  final Clock _clock;
  final Duration startupTimeout;
  final Duration interval;
  final Duration maintenanceInterval;
  final Duration snoozeFor;

  StreamSubscription<AppGateSignal>? _signalSub;
  Timer? _periodic;
  Timer? _maintenance;
  Future<void>? _inFlight;
  bool _watching = false;
  bool _updateRequired = false;
  bool _maintenanceSignal = false;

  /// Starts watching, and runs the start-up check. [AppGateValue.ready]
  /// turns true when it ends or after [startupTimeout], whichever is first.
  Future<void> start() async {
    if (_watching) return;
    _watching = true;
    _signalSub = _signals.stream.listen(_onSignal);
    _periodic = Timer.periodic(interval, (_) => unawaited(check()));
    final first = check();
    await first.timeout(startupTimeout, onTimeout: () {});
    if (!state.data.ready) onUpdateData(state.data.copyWith(ready: true));
  }

  Future<void> stop() async {
    _watching = false;
    _periodic?.cancel();
    _maintenance?.cancel();
    await _signalSub?.cancel();
    _signalSub = null;
  }

  /// Checks now; [manual] (“Try again”) shows progress and may lift a
  /// maintenance that only a 503 reported.
  Future<void> check({bool manual = false}) {
    if (manual) {
      _maintenanceSignal = false;
      onUpdateData(state.data.copyWith(checking: true));
    }
    return _inFlight ??= _check().whenComplete(() => _inFlight = null);
  }

  /// “Later”: hides the optional update for this version for [snoozeFor].
  Future<void> later() async {
    final latest = state.data.status.latestVersion;
    if (latest != null) {
      await _repository.snooze(latest, _clock.nowUtc().add(snoozeFor));
    }
    if (state.data.gate == AppGate.optionalUpdate) {
      onUpdateData(state.data.copyWith(gate: AppGate.open));
    }
  }

  void _onSignal(AppGateSignal signal) {
    switch (signal) {
      case AppGateSignal.updateRequired:
        _updateRequired = true;
      case AppGateSignal.maintenance:
        _maintenanceSignal = true;
    }
    unawaited(check());
  }

  Future<void> _check() async {
    AppStatus? status;
    var loaded = false;
    try {
      status = await _repository.getStatus();
      loaded = status != null;
    } catch (_) {
      // Fail open (below).
    }
    final current = state.data.current;
    final AppVersion? minimum;
    if (loaded) {
      minimum = status!.minimumVersion;
      await _repository.saveMinimum(minimum);
      if (!status.maintenance) _maintenanceSignal = false;
    } else {
      minimum = await _repository.cachedMinimum();
    }
    final latest = status?.latestVersion;
    var gate = decideGate(
      status: status ?? AppStatus.open,
      current: current,
      cachedMinimum: loaded ? null : minimum,
      snoozedUntil: latest == null
          ? null
          : await _repository.snoozedUntil(latest),
      now: _clock.nowUtc(),
    );
    if (_maintenanceSignal) {
      gate = AppGate.maintenance;
    } else if (_updateRequired && gate != AppGate.maintenance) {
      gate = AppGate.forceUpdate;
    }
    if (isClosed) return;
    onUpdateData(
      AppGateValue(
        gate: gate,
        status: status ?? state.data.status,
        current: current,
        minimum: minimum,
        ready: true,
      ),
    );
    _maintenance?.cancel();
    if (gate == AppGate.maintenance && _watching) {
      _maintenance = Timer(maintenanceInterval, () => unawaited(check()));
    }
  }

  @override
  Future<void> close() async {
    await stop();
    return super.close();
  }
}

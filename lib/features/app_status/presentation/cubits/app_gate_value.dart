import 'package:equatable/equatable.dart';

import '../../domain/entities/app_status.dart';
import '../../domain/entities/app_version.dart';

/// The gate as the router and the screens see it (USYD-755).
class AppGateValue extends Equatable {
  const AppGateValue({
    this.gate = AppGate.open,
    this.status = AppStatus.open,
    this.current = const AppVersion(0),
    this.minimum,
    this.ready = false,
    this.checking = false,
  });

  final AppGate gate;

  /// The last status read (message, end time, store link, release notes).
  final AppStatus status;
  final AppVersion current;

  /// The version the force update asks for.
  final AppVersion? minimum;

  /// The start-up check finished or timed out: the splash may leave.
  final bool ready;

  /// A check the user started is running.
  final bool checking;

  bool get blocks => gate == AppGate.maintenance || gate == AppGate.forceUpdate;

  AppGateValue copyWith({
    AppGate? gate,
    AppStatus? status,
    AppVersion? minimum,
    bool? ready,
    bool? checking,
  }) => AppGateValue(
    gate: gate ?? this.gate,
    status: status ?? this.status,
    current: current,
    minimum: minimum ?? this.minimum,
    ready: ready ?? this.ready,
    checking: checking ?? this.checking,
  );

  @override
  List<Object?> get props => [gate, status, current, minimum, ready, checking];
}

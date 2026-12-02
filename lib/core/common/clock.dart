/// Injected wall clock (UTC) so time-dependent UI (join window, exam timer,
/// “first in 25 min”) is deterministic in tests and goldens.
abstract interface class Clock {
  DateTime nowUtc();
}

/// System clock.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();
}

/// Fixed clock for tests and goldens.
class FixedClock implements Clock {
  const FixedClock(this.instant);

  final DateTime instant;

  @override
  DateTime nowUtc() => instant.toUtc();
}

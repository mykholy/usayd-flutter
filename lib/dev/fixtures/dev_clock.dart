import '../../core/common/clock.dart';

/// The dev flavor's clock: the dev menu moves it forward, so a hold or a
/// quote can run out without waiting (USYD-784). Sample dates move with it.
class DevClock implements Clock {
  DevClock([this.base = const SystemClock()]);

  final Clock base;

  Duration _ahead = Duration.zero;

  Duration get ahead => _ahead;

  void advance(Duration by) => _ahead += by;

  void reset() => _ahead = Duration.zero;

  @override
  DateTime nowUtc() => base.nowUtc().add(_ahead);
}

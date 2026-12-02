import '../../core/common/clock.dart';

/// Sample timeline anchored on the clock's current UTC day: the next lesson
/// is “today 7:00 PM (UTC+03:00)” in Riyadh = 16:00 UTC, as in the design.
class FixtureTime {
  const FixtureTime(this.clock);

  final Clock clock;

  DateTime get _day {
    final n = clock.nowUtc();
    return DateTime.utc(n.year, n.month, n.day);
  }

  /// Today at [hour]:[minute] UTC.
  DateTime todayUtc(int hour, [int minute = 0]) =>
      _day.add(Duration(hours: hour, minutes: minute));

  /// Two minutes from now, on the whole minute (inside the join window).
  DateTime startingSoon() {
    final n = clock.nowUtc();
    return DateTime.utc(n.year, n.month, n.day, n.hour, n.minute + 2);
  }

  /// [days] from today at [hour] UTC.
  DateTime dayUtc(int days, int hour) =>
      _day.add(Duration(days: days, hours: hour));
}

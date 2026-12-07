import 'package:timezone/timezone.dart' as tz;

import 'entities/schedule_entities.dart';

/// Turns a weekly pattern into dates, checks them against the teacher's free
/// times and swaps single dates (USYD-775). Pure Dart: no Flutter, no I/O.
/// The time-zone database must be initialised (`timezone` package).
abstract final class SchedulePlanner {
  /// [utc] on the wall clock of [zoneId].
  static tz.TZDateTime inZone(DateTime utc, String zoneId) =>
      tz.TZDateTime.from(utc.toUtc(), tz.getLocation(zoneId));

  /// How many lessons a week a plan asks for (8 a month → 2 a week).
  static int perWeek(int lessonsPerMonth) => (lessonsPerMonth ~/ 4).clamp(1, 7);

  /// The first [lessons] dates of [pattern]. Every date is computed in the
  /// learner's zone, then read in the teacher's zone.
  static List<PlannedLesson> expand({
    required WeeklyPattern pattern,
    required int lessons,
    required String learnerZoneId,
    required String teacherZoneId,
  }) {
    if (pattern.slots.isEmpty || lessons <= 0) return const [];
    final learner = tz.getLocation(learnerZoneId);
    final teacher = tz.getLocation(teacherZoneId);
    final slots = [...pattern.slots]
      ..sort((a, b) => a.minuteOfDay.compareTo(b.minuteOfDay));
    final out = <PlannedLesson>[];
    var day = pattern.startDay;
    // At most one lesson per slot per week: a safe bound on the loop.
    for (var i = 0; out.length < lessons && i < lessons * 7 + 7; i++) {
      for (final slot in slots) {
        if (slot.weekday != day.weekday || out.length >= lessons) continue;
        final (at, note) = _resolve(learner, day, slot.minuteOfDay);
        out.add(_lesson(out.length, at, note, learner, teacher));
      }
      day = DateTime.utc(day.year, day.month, day.day + 1);
    }
    return out;
  }

  /// Marks every date where the teacher is busy, with the nearest free
  /// times, and says whether the teacher has room for the pattern at all.
  static ScheduleCheck check({
    required List<PlannedLesson> lessons,
    required List<DateTime> freeSlots,
    int alternativesPerDate = 3,
  }) {
    final free = {for (final s in freeSlots) s.toUtc().millisecondsSinceEpoch};
    final taken = {for (final l in lessons) l.startUtc.millisecondsSinceEpoch};
    final conflicts = <LessonConflict>[];
    var stuck = false;
    for (final l in lessons) {
      if (free.contains(l.startUtc.millisecondsSinceEpoch)) continue;
      final near =
          [
            for (final s in freeSlots)
              if (!taken.contains(s.toUtc().millisecondsSinceEpoch)) s.toUtc(),
          ]..sort(
            (a, b) => a
                .difference(l.startUtc)
                .abs()
                .compareTo(b.difference(l.startUtc).abs()),
          );
      if (near.isEmpty) stuck = true;
      conflicts.add(
        LessonConflict(
          index: l.index,
          alternatives: near.take(alternativesPerDate).toList(),
        ),
      );
    }
    final spare = free.difference(taken).length;
    return ScheduleCheck(
      conflicts: conflicts,
      noRoom: stuck || (conflicts.isNotEmpty && spare < conflicts.length),
    );
  }

  /// Moves one date to [newStartUtc] and leaves the others as they are.
  static List<PlannedLesson> swap({
    required List<PlannedLesson> lessons,
    required int index,
    required DateTime newStartUtc,
    required String learnerZoneId,
    required String teacherZoneId,
  }) {
    final learner = tz.getLocation(learnerZoneId);
    final teacher = tz.getLocation(teacherZoneId);
    final moved = tz.TZDateTime.from(newStartUtc.toUtc(), learner);
    final out = [
      for (final l in lessons)
        if (l.index == index)
          _lesson(index, moved, ZoneNote.none, learner, teacher, swapped: true)
        else
          l,
    ]..sort((a, b) => a.startUtc.compareTo(b.startUtc));
    return [
      for (var i = 0; i < out.length; i++)
        PlannedLesson(
          index: i,
          startUtc: out[i].startUtc,
          learnerLocal: out[i].learnerLocal,
          teacherLocal: out[i].teacherLocal,
          note: out[i].note,
          swapped: out[i].swapped,
        ),
    ];
  }

  static PlannedLesson _lesson(
    int index,
    tz.TZDateTime at,
    ZoneNote note,
    tz.Location learner,
    tz.Location teacher, {
    bool swapped = false,
  }) {
    final instant = at.toUtc();
    final t = tz.TZDateTime.from(instant, teacher);
    return PlannedLesson(
      index: index,
      startUtc: instant,
      learnerLocal: DateTime.utc(at.year, at.month, at.day, at.hour, at.minute),
      teacherLocal: DateTime.utc(t.year, t.month, t.day, t.hour, t.minute),
      note: note,
      swapped: swapped,
    );
  }

  /// A wall-clock time on [day] in [zone]: the instant, and whether the
  /// clocks skipped it (gap) or showed it twice (overlap).
  static (tz.TZDateTime, ZoneNote) _resolve(
    tz.Location zone,
    DateTime day,
    int minuteOfDay,
  ) {
    final h = minuteOfDay ~/ 60;
    final m = minuteOfDay % 60;
    final at = tz.TZDateTime(zone, day.year, day.month, day.day, h, m);
    if (at.hour != h || at.minute != m || at.day != day.day) {
      return (at, ZoneNote.gap);
    }
    // The same wall time an hour (or half an hour) away means it repeats.
    for (final shift in const [60, 30]) {
      for (final sign in const [-1, 1]) {
        final other = tz.TZDateTime.from(
          at.add(Duration(minutes: sign * shift)),
          zone,
        );
        if (other.day == at.day && other.hour == h && other.minute == m) {
          return (sign < 0 ? other : at, ZoneNote.overlap);
        }
      }
    }
    return (at, ZoneNote.none);
  }
}

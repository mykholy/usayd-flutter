/// One weekday and a time of day in the learner's zone (USYD-775).
class WeeklySlot {
  const WeeklySlot({required this.weekday, required this.minuteOfDay});

  /// `DateTime.monday` … `DateTime.sunday`.
  final int weekday;

  /// Minutes after local midnight, in the learner's zone.
  final int minuteOfDay;

  @override
  bool operator ==(Object other) =>
      other is WeeklySlot &&
      other.weekday == weekday &&
      other.minuteOfDay == minuteOfDay;

  @override
  int get hashCode => Object.hash(weekday, minuteOfDay);
}

/// What the learner picked: weekdays with a time each, and a start date.
class WeeklyPattern {
  const WeeklyPattern({required this.slots, required this.startDay});

  final List<WeeklySlot> slots;

  /// First day that may hold a lesson: a calendar day in the learner's
  /// zone, kept as `DateTime.utc(y, m, d)`.
  final DateTime startDay;

  WeeklyPattern copyWith({List<WeeklySlot>? slots, DateTime? startDay}) =>
      WeeklyPattern(
        slots: slots ?? this.slots,
        startDay: startDay ?? this.startDay,
      );
}

/// Why a wall-clock time moved (FR-BOOK-007, USYD-155).
enum ZoneNote {
  none,

  /// The time does not exist (clocks jump forward): the lesson moved on.
  gap,

  /// The time happens twice (clocks go back): the first one is used.
  overlap,
}

/// One date of the plan: the instant, and how it reads in both zones.
class PlannedLesson {
  const PlannedLesson({
    required this.index,
    required this.startUtc,
    required this.learnerLocal,
    required this.teacherLocal,
    this.note = ZoneNote.none,
    this.swapped = false,
  });

  final int index;
  final DateTime startUtc;

  /// Wall clock in the learner's zone, as a UTC-flagged date-time
  /// (`DateTime.utc(y, m, d, h, min)`): read the fields, never the zone.
  final DateTime learnerLocal;

  /// The same instant on the teacher's wall clock.
  final DateTime teacherLocal;
  final ZoneNote note;

  /// The learner swapped this single date without changing the pattern.
  final bool swapped;
}

/// A teacher's free times, as the server sends them (USYD-415, 347).
class TeacherAvailability {
  const TeacherAvailability({
    required this.teacherId,
    required this.teacherZoneId,
    required this.learnerZoneId,
    required this.freeSlots,
  });

  final String teacherId;
  final String teacherZoneId;
  final String learnerZoneId;

  /// Start instants (UTC) when the teacher is free.
  final List<DateTime> freeSlots;

  /// The earliest free instant, or null when the teacher has none.
  DateTime? get earliest {
    DateTime? best;
    for (final s in freeSlots) {
      if (best == null || s.isBefore(best)) best = s;
    }
    return best;
  }
}

/// A date where the teacher is busy, and the nearest free times.
class LessonConflict {
  const LessonConflict({required this.index, required this.alternatives});

  final int index;
  final List<DateTime> alternatives;
}

/// The plan checked against the teacher's free times.
class ScheduleCheck {
  const ScheduleCheck({required this.conflicts, required this.noRoom});

  final List<LessonConflict> conflicts;

  /// The teacher cannot take the pattern: not enough free times left.
  final bool noRoom;

  bool get isClear => conflicts.isEmpty;

  LessonConflict? conflictAt(int index) {
    for (final c in conflicts) {
      if (c.index == index) return c;
    }
    return null;
  }
}

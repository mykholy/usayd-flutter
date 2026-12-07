import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/schedule_planner.dart';

const _riyadh = 'Asia/Riyadh';
const _ny = 'America/New_York';

WeeklySlot _s(int weekday, int h, [int m = 0]) =>
    WeeklySlot(weekday: weekday, minuteOfDay: h * 60 + m);

WeeklyPattern _p(List<WeeklySlot> slots, DateTime start) =>
    WeeklyPattern(slots: slots, startDay: start);

void main() {
  tzdata.initializeTimeZones();

  group('pattern → dates', () {
    test('8 a month is 2 a week', () {
      expect(SchedulePlanner.perWeek(4), 1);
      expect(SchedulePlanner.perWeek(8), 2);
      expect(SchedulePlanner.perWeek(12), 3);
    });

    test('the count matches the plan and dates follow the weekdays', () {
      // Mon 7 Dec 2026 start; Mon and Thu at 19:00 Riyadh.
      final lessons = SchedulePlanner.expand(
        pattern: _p([_s(1, 19), _s(4, 19)], DateTime.utc(2026, 12, 7)),
        lessons: 8,
        learnerZoneId: _riyadh,
        teacherZoneId: _riyadh,
      );
      expect(lessons, hasLength(8));
      expect(lessons.first.learnerLocal, DateTime.utc(2026, 12, 7, 19));
      expect(lessons[1].learnerLocal, DateTime.utc(2026, 12, 10, 19));
      expect(lessons.last.learnerLocal, DateTime.utc(2026, 12, 31, 19));
      expect(lessons.first.startUtc, DateTime.utc(2026, 12, 7, 16));
      expect(lessons.every((l) => l.note == ZoneNote.none), isTrue);
    });

    test('a start day after the first weekday skips to the next one', () {
      final lessons = SchedulePlanner.expand(
        pattern: _p([_s(1, 19), _s(4, 19)], DateTime.utc(2026, 12, 8)),
        lessons: 4,
        learnerZoneId: _riyadh,
        teacherZoneId: _riyadh,
      );
      expect(lessons.first.learnerLocal, DateTime.utc(2026, 12, 10, 19));
    });

    test('an empty pattern gives no dates', () {
      expect(
        SchedulePlanner.expand(
          pattern: _p(const [], DateTime.utc(2026, 12, 7)),
          lessons: 4,
          learnerZoneId: _riyadh,
          teacherZoneId: _riyadh,
        ),
        isEmpty,
      );
    });
  });

  group('two zones', () {
    test('the teacher reads the same instant on their own clock', () {
      final l = SchedulePlanner.expand(
        pattern: _p([_s(1, 19)], DateTime.utc(2026, 12, 7)),
        lessons: 1,
        learnerZoneId: _riyadh,
        teacherZoneId: 'Africa/Cairo',
      ).single;
      expect(l.learnerLocal, DateTime.utc(2026, 12, 7, 19));
      expect(l.teacherLocal, DateTime.utc(2026, 12, 7, 18));
    });

    test('a learner in New York and a teacher in Riyadh', () {
      final l = SchedulePlanner.expand(
        pattern: _p([_s(1, 10)], DateTime.utc(2026, 12, 7)),
        lessons: 1,
        learnerZoneId: _ny,
        teacherZoneId: _riyadh,
      ).single;
      // 10:00 EST = 15:00 UTC = 18:00 in Riyadh.
      expect(l.startUtc, DateTime.utc(2026, 12, 7, 15));
      expect(l.teacherLocal, DateTime.utc(2026, 12, 7, 18));
    });

    test('the offset between the zones changes with DST', () {
      // Mon 2 Mar 2026 is before the US change (8 Mar), Mon 9 Mar is after.
      final lessons = SchedulePlanner.expand(
        pattern: _p([_s(1, 10)], DateTime.utc(2026, 3, 2)),
        lessons: 2,
        learnerZoneId: _ny,
        teacherZoneId: _riyadh,
      );
      expect(lessons[0].teacherLocal.hour, 18);
      expect(lessons[1].teacherLocal.hour, 17);
    });
  });

  group('daylight saving', () {
    test('a time inside the spring gap moves on and says so', () {
      // Sun 8 Mar 2026: 02:30 does not exist in New York.
      final l = SchedulePlanner.expand(
        pattern: _p([_s(DateTime.sunday, 2, 30)], DateTime.utc(2026, 3, 8)),
        lessons: 1,
        learnerZoneId: _ny,
        teacherZoneId: _ny,
      ).single;
      expect(l.note, ZoneNote.gap);
      expect(l.learnerLocal.hour, isNot(2));
    });

    test('a time that happens twice uses the first one and says so', () {
      // Sun 1 Nov 2026: 01:30 happens twice in New York.
      final l = SchedulePlanner.expand(
        pattern: _p([_s(DateTime.sunday, 1, 30)], DateTime.utc(2026, 11, 1)),
        lessons: 1,
        learnerZoneId: _ny,
        teacherZoneId: _ny,
      ).single;
      expect(l.note, ZoneNote.overlap);
      expect(l.learnerLocal, DateTime.utc(2026, 11, 1, 1, 30));
      expect(l.startUtc, DateTime.utc(2026, 11, 1, 5, 30)); // EDT, the first
    });

    test('an ordinary time next to the change has no note', () {
      final l = SchedulePlanner.expand(
        pattern: _p([_s(DateTime.sunday, 10)], DateTime.utc(2026, 11, 1)),
        lessons: 1,
        learnerZoneId: _ny,
        teacherZoneId: _ny,
      ).single;
      expect(l.note, ZoneNote.none);
    });
  });

  group('conflicts and swaps', () {
    final lessons = SchedulePlanner.expand(
      pattern: _p([_s(1, 19), _s(4, 19)], DateTime.utc(2026, 12, 7)),
      lessons: 4,
      learnerZoneId: _riyadh,
      teacherZoneId: _riyadh,
    );
    // Free every day at 16:00 UTC (19:00 Riyadh) except Thu 10 Dec.
    final free = [
      for (var d = 7; d < 30; d++)
        if (d != 10) DateTime.utc(2026, 12, d, 16),
      DateTime.utc(2026, 12, 10, 17),
    ];

    test('a busy date is marked with the nearest free times', () {
      final c = SchedulePlanner.check(lessons: lessons, freeSlots: free);
      expect(c.conflicts.map((x) => x.index), [1]);
      expect(c.noRoom, isFalse);
      expect(
        c.conflictAt(1)!.alternatives.first,
        DateTime.utc(2026, 12, 10, 17),
      );
      expect(c.conflictAt(1)!.alternatives, hasLength(3));
    });

    test('an all-free plan has no conflicts', () {
      final c = SchedulePlanner.check(
        lessons: lessons,
        freeSlots: [for (final l in lessons) l.startUtc],
      );
      expect(c.isClear, isTrue);
    });

    test('no room: the teacher has nothing near', () {
      final c = SchedulePlanner.check(lessons: lessons, freeSlots: const []);
      expect(c.noRoom, isTrue);
      expect(c.conflicts, hasLength(4));
    });

    test('swapping one date leaves the rest as they are', () {
      final moved = SchedulePlanner.swap(
        lessons: lessons,
        index: 1,
        newStartUtc: DateTime.utc(2026, 12, 10, 17),
        learnerZoneId: _riyadh,
        teacherZoneId: _riyadh,
      );
      expect(moved, hasLength(4));
      expect(moved[1].swapped, isTrue);
      expect(moved[1].learnerLocal, DateTime.utc(2026, 12, 10, 20));
      expect(moved[0].startUtc, lessons[0].startUtc);
      expect(moved[2].startUtc, lessons[2].startUtc);
      expect(moved.where((l) => l.swapped), hasLength(1));
    });
  });
}

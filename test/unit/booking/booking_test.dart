import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/l10n/usayd_format.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_booking_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/booking/data/datasources/booking_remote_data_source.dart';
import 'package:usayd_flutter/features/booking/domain/entities/booking_entities.dart';
import 'package:usayd_flutter/features/booking/presentation/slot_days.dart';

FixtureBookingDataSource _server() => FixtureBookingDataSource(
  FixtureScenario(),
  const FixtureTime(SystemClock()),
);

Matcher _fails(String code) =>
    throwsA(isA<Failure>().having((f) => f.errorMessage, 'code', code));

void main() {
  setUpAll(tzdata.initializeTimeZones);

  test('a slot near midnight falls on the day of the learner’s zone', () {
    // 21:30 UTC is 00:30 the next day in Riyadh (+3) and 23:30 in Cairo (+2).
    final slot = TeacherSlot(startUtc: DateTime.utc(2027, 1, 10, 21, 30));
    expect(slotsByDay([slot], 'Asia/Riyadh').keys.single.day, 11);
    expect(slotsByDay([slot], 'Africa/Cairo').keys.single.day, 10);
  });

  test('the wall time follows daylight saving of each zone', () {
    const format = UsaydFormat('en');
    // London moves to summer time on 28 March 2027; Riyadh never does.
    final before = DateTime.utc(2027, 3, 27, 12);
    final after = DateTime.utc(2027, 3, 29, 12);
    expect(format.inZone(before, 'Europe/London').hour, 12);
    expect(format.inZone(after, 'Europe/London').hour, 13);
    expect(format.inZone(after, 'Asia/Riyadh').hour, 15);
  });

  test('days and their slots come soonest first', () {
    final days = slotsByDay([
      TeacherSlot(startUtc: DateTime.utc(2027, 1, 11, 9)),
      TeacherSlot(startUtc: DateTime.utc(2027, 1, 10, 12)),
      TeacherSlot(startUtc: DateTime.utc(2027, 1, 10, 8)),
    ], 'Asia/Riyadh');
    expect([for (final d in days.keys) d.day], [10, 11]);
    expect(days.values.first.first.startUtc.hour, 8);
  });

  test('a full or past slot is closed', () {
    final now = DateTime.utc(2027, 1, 10, 12);
    expect(TeacherSlot(startUtc: now).openAt(now), isFalse);
    final later = now.add(const Duration(hours: 1));
    expect(TeacherSlot(startUtc: later).openAt(now), isTrue);
    expect(TeacherSlot(startUtc: later, full: true).openAt(now), isFalse);
  });

  test('the flag is off unless asked for', () {
    expect(const FeatureFlags().bookingV1, isFalse);
    expect(const FeatureFlags.designPreview().bookingV1, isTrue);
  });

  test('production reports that nothing is integrated', () {
    const pending = PendingBookingRemoteDataSource();
    expect(pending.getOptions('teacher-1'), _fails('NOT_INTEGRATED'));
  });

  test('a retry with the same key books once', () async {
    final server = _server();
    final at = DateTime.utc(2027, 1, 10, 6);
    Future<BookedLesson> book() => server.book(
      teacherId: 'teacher-1',
      typeId: 'lesson-30',
      startUtc: at,
      idempotencyKey: 'k1',
    );
    final first = await book();
    final again = await book();
    expect(again.bookingId, first.bookingId);
    expect(server.credits, 2);
  });

  test('a taken slot and missing credits are refused', () async {
    final server = _server()..credits = 1;
    final at = DateTime.utc(2027, 1, 10, 6);
    expect(
      server.book(
        teacherId: 'teacher-1',
        typeId: 'lesson-60',
        startUtc: at,
        idempotencyKey: 'k1',
      ),
      _fails('NOT_ENOUGH_CREDITS'),
    );
    server.takenSlots.add(at);
    expect(
      server.book(
        teacherId: 'teacher-1',
        typeId: 'lesson-30',
        startUtc: at,
        idempotencyKey: 'k2',
      ),
      _fails('SLOT_TAKEN'),
    );
  });
}

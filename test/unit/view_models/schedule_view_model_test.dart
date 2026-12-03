import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/join_window.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/learning_models.dart';
import 'package:usayd_flutter/core/contracts/shared_views.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/usecases/get_schedule_usecase.dart';
import 'package:usayd_flutter/features/schedule/presentation/view_models/schedule_view_model.dart';

class MockGetSchedule extends Mock implements GetScheduleUseCase {}

class _MutableClock implements Clock {
  _MutableClock(this.instant);

  DateTime instant;

  @override
  DateTime nowUtc() => instant;
}

final _start = DateTime.utc(2026, 12, 1, 16);

Booking _booking({BookingStatus status = BookingStatus.confirmed}) => Booking(
  id: 'b1',
  learnerId: 'l',
  teacherId: 't',
  startAt: _start,
  endAt: _start.add(const Duration(minutes: 45)),
  status: status,
);

DateTime _at(int hour, int minute) => DateTime.utc(2026, 12, 1, hour, minute);

void main() {
  group('JoinWindow', () {
    test('opens ten minutes before the start and closes at the end', () {
      final b = _booking();
      expect(JoinWindow.isOpen(b, _at(15, 49)), isFalse);
      expect(JoinWindow.isOpen(b, _at(15, 50)), isTrue);
      expect(JoinWindow.isOpen(b, _at(16, 44)), isTrue);
      expect(JoinWindow.isOpen(b, _at(16, 45)), isFalse);
      expect(JoinWindow.hasEnded(b, _at(16, 45)), isTrue);
    });

    test('a cancelled booking never opens', () {
      final b = _booking(status: BookingStatus.cancelled);
      expect(JoinWindow.isOpen(b, _at(16, 0)), isFalse);
    });

    test('without an end time the lesson lasts an hour', () {
      final b = Booking(
        id: 'b',
        learnerId: 'l',
        teacherId: 't',
        startAt: _start,
        status: BookingStatus.confirmed,
      );
      expect(JoinWindow.isOpen(b, _at(16, 59)), isTrue);
      expect(JoinWindow.isOpen(b, _at(17, 0)), isFalse);
    });
  });

  testWidgets('ScheduleViewModel switches join on and off at the boundaries', (
    tester,
  ) async {
    final clock = _MutableClock(_at(15, 40));
    final lesson = LessonEntry(booking: _booking());
    final get = MockGetSchedule();
    when(() => get(const NoParams())).thenAnswer(
      (_) async => ScheduleView(zoneId: 'Asia/Riyadh', upcoming: [lesson]),
    );
    final vm = ScheduleViewModel(getSchedule: get, clock: clock);
    await vm.load();
    expect(vm.canJoin(lesson), isFalse);

    clock.instant = _at(15, 50);
    await tester.pump(const Duration(minutes: 10));
    expect(vm.canJoin(lesson), isTrue, reason: 'no reload needed');

    clock.instant = _at(16, 45);
    await tester.pump(const Duration(minutes: 55));
    expect(vm.canJoin(lesson), isFalse);
    expect(vm.hasEnded(lesson), isTrue);
    vm.dispose();
  });
}

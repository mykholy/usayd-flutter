import '../../core/contracts/learning_models.dart';
import '../../core/contracts/shared_views.dart';
import '../../features/schedule/domain/entities/lesson_change_entities.dart';
import '../../features/schedule/domain/entities/schedule_entities.dart';

/// What the sample lesson-change server remembers between calls, so the
/// sample Schedule shows a cancelled, moved or pending lesson afterwards.
class FixtureLessonChanges {
  final cancelled = <String>{};
  final moved = <String, DateTime>{};
  final requests = <String, RescheduleRequest>{};
  final keptOffers = <String>{};
  final bookedOffers = <String, DateTime>{};

  /// The sample Schedule with those changes applied.
  ScheduleView apply(ScheduleView v) {
    final upcoming = <LessonEntry>[];
    final past = [...v.past];
    for (final e in v.upcoming) {
      final id = e.booking.id;
      if (cancelled.contains(id)) {
        past.insert(0, _entry(e, status: BookingStatus.cancelled));
      } else if (moved.containsKey(id)) {
        upcoming.add(_entry(e, start: moved[id]));
      } else if (requests[id]?.status == RescheduleRequestStatus.pending) {
        upcoming.add(_entry(e, status: BookingStatus.reschedulePending));
      } else {
        upcoming.add(e);
      }
    }
    upcoming.sort((a, b) => a.booking.startAt.compareTo(b.booking.startAt));
    return ScheduleView(zoneId: v.zoneId, upcoming: upcoming, past: past);
  }

  LessonEntry _entry(LessonEntry e, {BookingStatus? status, DateTime? start}) {
    final b = e.booking;
    final from = start ?? b.startAt;
    final end = b.endAt;
    return LessonEntry(
      booking: Booking(
        id: b.id,
        learnerId: b.learnerId,
        teacherId: b.teacherId,
        lessonId: b.lessonId,
        startAt: from,
        endAt: end == null ? null : from.add(end.difference(b.startAt)),
        timezone: b.timezone,
        status: status ?? b.status,
      ),
      program: e.program,
      joinMode: e.joinMode,
      providerName: e.providerName,
      teacherName: e.teacherName,
    );
  }
}

import '../../../../core/contracts/api_contract.dart';

/// A lesson the learner can book, and what it costs in credits. No money:
/// paid steps are not part of the app.
class LessonType {
  const LessonType({
    required this.id,
    required this.title,
    required this.minutes,
    this.credits = 1,
  });

  final String id;
  final LocalizedText title;
  final int minutes;
  final int credits;
}

/// What the server says before a booking: who, which lessons, the two zones,
/// the credits left and the cancellation rules (shown as sent, never worked
/// out by the app).
class BookingOptions {
  const BookingOptions({
    required this.teacherId,
    required this.teacherName,
    required this.learnerZoneId,
    required this.teacherZoneId,
    required this.types,
    required this.creditsLeft,
    this.cancellationNote,
  });

  final String teacherId;
  final String teacherName;
  final String learnerZoneId;
  final String teacherZoneId;
  final List<LessonType> types;
  final int creditsLeft;
  final LocalizedText? cancellationNote;

  bool affords(LessonType type) => creditsLeft >= type.credits;
}

/// One time the teacher offers. [full] is the server's answer.
class TeacherSlot {
  const TeacherSlot({required this.startUtc, this.full = false});

  final DateTime startUtc;
  final bool full;

  /// A slot that already started cannot be booked either.
  bool openAt(DateTime nowUtc) => !full && startUtc.isAfter(nowUtc);
}

class BookedLesson {
  const BookedLesson({
    required this.bookingId,
    required this.startUtc,
    required this.minutes,
    required this.creditsLeft,
  });

  final String bookingId;
  final DateTime startUtc;
  final int minutes;
  final int creditsLeft;
}

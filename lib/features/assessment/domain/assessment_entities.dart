import '../../../core/contracts/api_contract.dart';

/// The free first assessment (USYD-774). No money anywhere in it.
enum AssessmentGoal { hifz, tajweed, ijazah, recitation }

enum TeacherPreference { any, female, male }

class AssessmentChoice {
  const AssessmentChoice(this.id, this.label);

  final String id;
  final LocalizedText label;
}

/// What the server offers to ask about, and how it will reach the learner.
class AssessmentForm {
  const AssessmentForm({
    required this.levels,
    required this.languages,
    required this.contact,
    required this.learnerZoneId,
    required this.minutes,
  });

  final List<AssessmentChoice> levels;
  final List<AssessmentChoice> languages;

  /// The confirmed channel, already masked by the server (FR-BOOK-002).
  final String contact;
  final String learnerZoneId;
  final int minutes;
}

class AssessmentAnswers {
  const AssessmentAnswers({
    this.goal,
    this.levelId,
    this.languageId,
    this.teacher = TeacherPreference.any,
  });

  final AssessmentGoal? goal;
  final String? levelId;
  final String? languageId;
  final TeacherPreference teacher;

  bool get complete => goal != null && levelId != null && languageId != null;

  AssessmentAnswers copyWith({
    AssessmentGoal? goal,
    String? levelId,
    String? languageId,
    TeacherPreference? teacher,
  }) => AssessmentAnswers(
    goal: goal ?? this.goal,
    levelId: levelId ?? this.levelId,
    languageId: languageId ?? this.languageId,
    teacher: teacher ?? this.teacher,
  );
}

/// One free time. [full] and the teacher's zone are the server's.
class AssessmentSlot {
  const AssessmentSlot({
    required this.id,
    required this.startUtc,
    required this.teacherZoneId,
    this.full = false,
  });

  final String id;
  final DateTime startUtc;
  final String teacherZoneId;
  final bool full;

  bool openAt(DateTime nowUtc) => !full && startUtc.isAfter(nowUtc);
}

class AssessmentBooking {
  const AssessmentBooking({
    required this.id,
    required this.startUtc,
    required this.minutes,
    required this.teacherName,
    required this.learnerZoneId,
  });

  final String id;
  final DateTime startUtc;
  final int minutes;
  final String teacherName;
  final String learnerZoneId;
}

/// What the teacher recommends after the session (USYD-771 G14).
class AssessmentResult {
  const AssessmentResult({
    required this.level,
    required this.track,
    required this.planId,
    required this.teacherId,
    required this.teacherName,
  });

  final LocalizedText level;
  final LocalizedText track;
  final String planId;
  final String teacherId;
  final String teacherName;
}

/// Where this learner stands. The server allows one free assessment.
sealed class AssessmentStatus {
  const AssessmentStatus();
}

class AssessmentAvailable extends AssessmentStatus {
  const AssessmentAvailable(this.form);

  final AssessmentForm form;
}

class AssessmentBooked extends AssessmentStatus {
  const AssessmentBooked(this.booking);

  final AssessmentBooking booking;
}

class AssessmentDone extends AssessmentStatus {
  const AssessmentDone(this.result);

  final AssessmentResult result;
}

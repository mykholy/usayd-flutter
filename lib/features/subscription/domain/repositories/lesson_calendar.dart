/// One lesson to put in the learner's calendar.
class CalendarEntry {
  const CalendarEntry({
    required this.lessonId,
    required this.teacherName,
    required this.startUtc,
    required this.minutes,
  });

  final String lessonId;
  final String teacherName;
  final DateTime startUtc;
  final int minutes;
}

enum CalendarOutcome {
  /// The lessons are in the calendar (adding one again changes nothing).
  added,

  /// The learner did not allow calendar access.
  denied,

  /// This build cannot reach the calendar yet.
  unavailable,

  /// Something else went wrong; nothing was half-added.
  failed,
}

/// The device calendar. Permission follows the permission screens (USYD-760);
/// no plugin is a dependency yet, so production binds an unavailable one.
abstract interface class LessonCalendar {
  Future<CalendarOutcome> add(List<CalendarEntry> entries);

  /// Opens the system settings page of the app. False when it could not.
  Future<bool> openSettings();
}

/// Production binding until a calendar plugin is approved: it never pretends
/// to have added anything.
class UnavailableLessonCalendar implements LessonCalendar {
  const UnavailableLessonCalendar();

  @override
  Future<CalendarOutcome> add(List<CalendarEntry> entries) async =>
      CalendarOutcome.unavailable;

  @override
  Future<bool> openSettings() async => false;
}

import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/shared_views.dart';

/// A lesson on the teacher's day.
class TeacherLesson {
  const TeacherLesson({
    required this.entry,
    required this.learnerLabel,
    required this.initial,
    this.minor = false,
  });

  final LessonEntry entry;

  @ApiGap('Booking has learner_id only; label needs an assigned-learner view.')
  final String learnerLabel;
  final String initial;
  final bool minor;
}

/// A report waiting to be written.
class PendingReport {
  const PendingReport({required this.lessonId, required this.learnerLabel});

  final String lessonId;
  final String learnerLabel;
}

/// Teacher today (UX-MOBILE-009).
class TeacherDayView {
  const TeacherDayView({
    required this.zoneId,
    this.lessons = const [],
    this.pendingReports = const [],
  });

  final String zoneId;
  final List<TeacherLesson> lessons;
  final List<PendingReport> pendingReports;
}

enum Attendance { full, partial, noShow }

enum SegmentResult { verified, strengthen }

/// One covered segment in the report.
class ReportSegment {
  const ReportSegment({required this.id, required this.label, this.result});

  final String id;

  /// Surah name + ayah range reference.
  final LocalizedText label;
  final SegmentResult? result;
}

/// Report form state (UX-MOBILE-010).
class ReportDraft {
  const ReportDraft({
    required this.lessonId,
    required this.learnerLabel,
    this.attendance,
    this.segments = const [],
    this.note = '',
    this.version,
  });

  final String lessonId;
  final String learnerLabel;
  final Attendance? attendance;
  final List<ReportSegment> segments;
  final String note;

  /// ETag for If-Match on the PROPOSED draft endpoint.
  final String? version;

  bool get isComplete =>
      attendance != null &&
      segments.every((s) => s.result != null) &&
      note.trim().isNotEmpty;

  ReportDraft copyWith({
    Attendance? attendance,
    List<ReportSegment>? segments,
    String? note,
    String? version,
  }) => ReportDraft(
    lessonId: lessonId,
    learnerLabel: learnerLabel,
    attendance: attendance ?? this.attendance,
    segments: segments ?? this.segments,
    note: note ?? this.note,
    version: version ?? this.version,
  );
}

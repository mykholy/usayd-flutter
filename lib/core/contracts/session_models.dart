/// OpenAPI schema mirrors for preferences, lessons, exams and competitions.
library;

/// `Preference` — get/patch__api_v1_me_preferences.
///
/// [uiMode] is correction C-04 (PROPOSED: `ui_mode` enum kids/professional/
/// simple). The approved schema has no such field; it is sent only when the
/// `proposed_api_v1` flag is on and otherwise kept on the device.
class Preference {
  const Preference({
    this.locale,
    this.countrySelected,
    this.timezoneId,
    this.notificationQuietStart,
    this.notificationQuietEnd,
    this.uiMode,
  });

  final String? locale;
  final String? countrySelected;
  final String? timezoneId;
  final String? notificationQuietStart;
  final String? notificationQuietEnd;
  final String? uiMode;
}

/// `JoinResponse.provider`.
enum ClassroomProviderId {
  livekit,
  videosdk,
  daily,
  zoomVideoSdk,
  zoomMeeting,
  googleMeet,
}

/// `JoinResponse.mode`.
enum JoinMode { embedded, external }

/// `JoinResponse` — post__lessons__lessonId__join.
class JoinResponse {
  const JoinResponse({
    required this.provider,
    required this.mode,
    required this.expiresAt,
    required this.capabilities,
    this.embedToken,
    this.externalUrl,
  });

  final ClassroomProviderId provider;
  final JoinMode mode;
  final String? embedToken;
  final Uri? externalUrl;
  final DateTime expiresAt;

  /// Provider-verified capabilities (e.g. recording); free-form in the spec.
  final Map<String, Object?> capabilities;
}

/// `ExamAttempt.state`.
enum ExamAttemptState { active, submitted, expired, underReview, graded }

/// `ExamAttempt` — postExamCheckpoint / submit.
class ExamAttempt {
  const ExamAttempt({
    required this.id,
    required this.examId,
    required this.learnerId,
    required this.state,
    this.deadlineAt,
    this.version,
    this.score,
  });

  final String id;
  final String examId;
  final String learnerId;
  final ExamAttemptState state;

  /// Server-authoritative deadline for the timer.
  final DateTime? deadlineAt;
  final int? version;
  final num? score;
}

/// One answer in `ExamCheckpointRequest.answers`.
class ExamAnswer {
  const ExamAnswer({required this.questionId, required this.answer});

  final String questionId;
  final String answer;
}

/// `LessonReportRequest` — post__lessons__lessonId__report.
class LessonReportRequest {
  const LessonReportRequest({
    required this.coveredSegments,
    required this.revisionSegments,
    required this.homeworkTasks,
    this.teacherNotes,
  });

  final List<String> coveredSegments;
  final List<String> revisionSegments;
  final List<Map<String, Object?>> homeworkTasks;
  final String? teacherNotes;
}

/// `Competition.privacy_mode`.
enum CompetitionPrivacy { private, optInPublic }

/// `Competition` — get__competitions__competitionId.
class Competition {
  const Competition({
    required this.id,
    required this.titleAr,
    required this.state,
    required this.privacyMode,
    this.levelBand,
    this.ageBand,
    this.registrationDeadlineAt,
  });

  final String id;
  final String titleAr;
  final String state;
  final CompetitionPrivacy privacyMode;
  final String? levelBand;
  final String? ageBand;
  final DateTime? registrationDeadlineAt;
}

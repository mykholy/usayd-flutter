/// OpenAPI schema mirrors (`07_api/openapi.yaml`). Fields are limited to the
/// approved schema; anything else a screen shows is an [ApiGap] field on the
/// feature view model.
library;

/// `LearningSummary` — getLearnerLearningSummary.
class LearningSummary {
  const LearningSummary({
    required this.learnerId,
    required this.nextLessonAt,
    required this.dueRevisions,
    required this.planState,
    this.lastVerifiedProgressAt,
  });

  final String learnerId;
  final DateTime? nextLessonAt;
  final int dueRevisions;
  final String planState;
  final DateTime? lastVerifiedProgressAt;
}

/// `Booking.status`.
enum BookingStatus {
  reserved,
  confirmed,
  reschedulePending,
  cancelled,
  completed,
  disputed,
}

/// `Booking` — get_bookings.
class Booking {
  const Booking({
    required this.id,
    required this.learnerId,
    required this.teacherId,
    required this.startAt,
    required this.status,
    this.lessonId,
    this.endAt,
    this.timezone,
  });

  final String id;
  final String learnerId;
  final String teacherId;
  final String? lessonId;
  final DateTime startAt;
  final DateTime? endAt;
  final String? timezone;
  final BookingStatus status;
}

/// `MemorySegment.state`.
enum MemorySegmentState {
  newSegment,
  learning,
  memorized,
  reviewDue,
  consolidated,
}

/// `MemorySegment.evidence_level`.
enum EvidenceLevel { selfReported, teacherVerified }

/// `MemorySegment` — get__memory_map.
class MemorySegment {
  const MemorySegment({
    required this.id,
    required this.quranReferenceId,
    required this.state,
    required this.evidenceLevel,
    this.verifiedAt,
  });

  final String id;
  final String quranReferenceId;
  final MemorySegmentState state;
  final EvidenceLevel evidenceLevel;
  final DateTime? verifiedAt;
}

/// `LearningRecommendation.state`.
enum RecommendationState { draft, pendingTeacherReview, approved, rejected }

/// `LearningRecommendation` — post__learning_plans_suggestions. Stays
/// proposed until a teacher approves; never presented as final.
class LearningRecommendation {
  const LearningRecommendation({
    required this.id,
    required this.learnerId,
    required this.state,
    this.type,
    this.reason,
    this.evidenceRefs = const [],
  });

  final String id;
  final String learnerId;
  final String? type;
  final RecommendationState state;
  final String? reason;
  final List<String> evidenceRefs;
}

/// `Achievement` — get__achievements (D-43).
class Achievement {
  const Achievement({
    required this.id,
    required this.learnerId,
    required this.type,
    this.awardedAt,
    this.source,
    this.revokedAt,
  });

  final String id;
  final String learnerId;
  final String type;
  final DateTime? awardedAt;
  final String? source;
  final DateTime? revokedAt;

  bool get isActive => revokedAt == null;
}

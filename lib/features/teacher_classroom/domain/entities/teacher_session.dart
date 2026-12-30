import '../../../../core/contracts/api_contract.dart';

/// An ayah range of today's plan (USYD-764, UX-TEACHER-006).
class PlanRange {
  const PlanRange({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
    this.segmentId,
  });

  final LocalizedText surah;
  final int fromAyah;
  final int toAyah;

  /// The report segment this range belongs to; null when it is not part of
  /// the report (the previous or next range).
  final String? segmentId;

  List<int> get ayahs => [for (var a = fromAyah; a <= toAyah; a++) a];
}

/// The teacher's side of a live lesson, as the server would hand it over.
class TeacherSession {
  const TeacherSession({
    required this.lessonId,
    required this.learnerLabel,
    required this.providerLabel,
    required this.ranges,
    this.current = 0,
    this.minor = false,
    this.recordingAllowed = false,
  });

  final String lessonId;
  final String learnerLabel;
  final String providerLabel;
  final List<PlanRange> ranges;

  /// Index in [ranges] of today's range.
  final int current;
  final bool minor;

  /// Provider-verified AND consented (O-05). The client never decides it.
  final bool recordingAllowed;
}

/// The two kinds the ticket names; no finer taxonomy is approved.
enum MistakeKind { tajweed, memorization }

/// A mistake the teacher marked on one ayah.
class MistakeMark {
  const MistakeMark({
    required this.kind,
    required this.range,
    required this.ayah,
  });

  final MistakeKind kind;
  final PlanRange range;
  final int ayah;
}

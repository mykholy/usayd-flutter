import 'api_contract.dart';
import 'learning_models.dart';
import 'session_models.dart';

/// AI suggestion as shown on Today / AI coach: the approved
/// `LearningRecommendation` plus display text the schema does not carry.
class RecommendationView {
  const RecommendationView({
    required this.recommendation,
    required this.title,
    required this.body,
  });

  final LearningRecommendation recommendation;

  @ApiGap('LearningRecommendation has no title; only `type` and `reason`.')
  final LocalizedText title;

  @ApiGap('`reason` is a single-language string in the schema.')
  final LocalizedText body;

  /// First evidence reference (e.g. `#L-2041`) for the provenance line.
  String get sourceRef => recommendation.evidenceRefs.isEmpty
      ? '—'
      : recommendation.evidenceRefs.first;
}

/// A lesson in a list: the approved `Booking` plus display metadata.
class LessonEntry {
  const LessonEntry({
    required this.booking,
    this.program,
    this.joinMode,
    this.providerName,
    this.teacherName,
  });

  final Booking booking;

  @ApiGap('Booking has no program; needs the lesson/program projection.')
  final LocalizedText? program;

  @ApiGap('Join mode is only known after post__lessons__lessonId__join.')
  final JoinMode? joinMode;

  @ApiGap('Provider name is only known after join.')
  final String? providerName;

  @ApiGap('Booking exposes teacher_id only; name needs a teacher projection.')
  final String? teacherName;
}

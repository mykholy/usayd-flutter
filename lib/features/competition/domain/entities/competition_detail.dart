import '../../../../core/contracts/api_contract.dart';

/// One dated step of a competition.
class CompetitionStage {
  const CompetitionStage({required this.title, required this.startUtc});

  final LocalizedText title;
  final DateTime startUtc;
}

/// Everything about one competition (USYD-762, UX-LEARNER-021). The texts are
/// the server's. No prizes: rewards wait on `competition_rewards_v1` (O-07).
class CompetitionDetail {
  const CompetitionDetail({
    required this.id,
    required this.title,
    required this.overview,
    required this.eligibility,
    required this.rules,
    required this.judging,
    required this.stages,
    required this.zoneId,
    this.registrationOpen = false,
    this.registered = false,
  });

  final String id;
  final LocalizedText title;
  final LocalizedText overview;
  final List<LocalizedText> eligibility;
  final List<LocalizedText> rules;
  final LocalizedText judging;
  final List<CompetitionStage> stages;

  /// The learner's IANA zone, for [stages].
  final String zoneId;
  final bool registrationOpen;
  final bool registered;
}

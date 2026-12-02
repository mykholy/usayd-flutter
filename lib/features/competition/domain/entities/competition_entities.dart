import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';

/// A competition card.
class CompetitionCard {
  const CompetitionCard({
    required this.competition,
    required this.title,
    required this.schedule,
    required this.matchesLevel,
  });

  final Competition competition;

  @ApiGap('Competition has `title_ar` only.')
  final LocalizedText title;

  @ApiGap('Round schedule is not in the Competition schema.')
  final LocalizedText schedule;
  final bool matchesLevel;
}

/// My private result.
class CompetitionResult {
  const CompetitionResult({required this.score, required this.provisional});

  final num score;
  final bool provisional;
}

/// Challenges (UX-MOBILE-008). Opt-in; results are private.
class CompetitionView {
  const CompetitionView({this.cards = const [], this.result});

  final List<CompetitionCard> cards;

  @ApiGap('No approved result operation for the learner.')
  final CompetitionResult? result;
}

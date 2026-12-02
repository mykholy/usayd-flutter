import '../../../../core/contracts/shared_views.dart';

/// AI coach (UX-MOBILE-006). Results stay proposed until a teacher approves.
class CoachView {
  const CoachView({required this.aiAvailable, this.suggestions = const []});

  /// False when AI is disabled by policy or consent (manual plan path).
  final bool aiAvailable;
  final List<RecommendationView> suggestions;
}

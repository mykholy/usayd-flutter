part of '../coach_screen.dart';

/// Suggestion card; approved ones show the teacher's decision and no actions.
class _CoachSuggestion extends StatelessWidget {
  const _CoachSuggestion({required this.suggestion, required this.onDismiss});

  final RecommendationView suggestion;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final status = switch (suggestion.recommendation.state) {
      RecommendationState.approved => AiSuggestionStatus.approved,
      RecommendationState.rejected => AiSuggestionStatus.declined,
      _ => AiSuggestionStatus.awaiting,
    };
    return AiSuggestionCard(
      status: status,
      title: context.loc(suggestion.title),
      body: context.loc(suggestion.body),
      sourceRef: suggestion.sourceRef,
      showActions: status == AiSuggestionStatus.awaiting,
      onDismiss: onDismiss,
    );
  }
}

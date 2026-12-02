part of '../today_screen.dart';

/// AI suggestion; “Dismiss” hides it locally for this session.
class _SuggestionSection extends StatelessWidget {
  const _SuggestionSection({required this.suggestion, required this.viewModel});

  final RecommendationView suggestion;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
        bloc: viewModel.suggestionDismissed,
        builder: (context, state) => state.data
            ? const SizedBox.shrink()
            : AiSuggestionCard(
                status: AiSuggestionStatus.awaiting,
                title: context.loc(suggestion.title),
                body: context.loc(suggestion.body),
                sourceRef: suggestion.sourceRef,
                onDismiss: viewModel.dismissSuggestion,
              ),
      );
}

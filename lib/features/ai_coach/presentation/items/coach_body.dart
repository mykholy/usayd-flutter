part of '../coach_screen.dart';

class _CoachBody extends StatelessWidget {
  const _CoachBody({required this.view, required this.viewModel});

  final CoachView view;
  final CoachViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<Set<String>>,
      GenericCubitState<Set<String>>
    >(
      bloc: viewModel.dismissed,
      builder: (context, dismissed) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s16,
        children: [
          NightBanner(
            title: l10n.coachBannerTitle,
            body: l10n.coachBannerBody,
            illustration: UsaydAssets.spotAi,
            panel: context.tokens.warnBg,
          ),
          InlineAlert(title: l10n.aiSuggestionsOnly, tone: AlertTone.ai),
          const SampleDataTag(),
          for (final s in view.suggestions)
            if (!dismissed.data.contains(s.recommendation.id))
              _CoachSuggestion(
                suggestion: s,
                onDismiss: () => viewModel.dismiss(s.recommendation.id),
              ),
        ],
      ),
    );
  }
}

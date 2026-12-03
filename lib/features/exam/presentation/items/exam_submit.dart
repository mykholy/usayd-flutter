part of '../exam_screen.dart';

/// Submit; disabled offline with the reason “Submit enables when online.”
class _ExamSubmit extends StatelessWidget {
  const _ExamSubmit({
    required this.viewModel,
    required this.online,
    required this.hasAnswer,
  });

  final ExamViewModel viewModel;
  final bool online;
  final bool hasAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<ExamAttempt?>,
      GenericCubitState<ExamAttempt?>
    >(
      bloc: viewModel.submitted,
      builder: (context, state) => UsaydButton(
        label: l10n.examSubmit,
        size: UsaydButtonSize.lg,
        expand: true,
        loading: state is GenericLoadingState,
        disabledReason: online ? null : l10n.examSubmitOffline,
        onPressed: hasAnswer ? viewModel.submit : null,
      ),
    );
  }
}

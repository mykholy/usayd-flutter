part of '../exam_screen.dart';

/// “Question 5” + server-authoritative timer (LTR).
class _ExamStatusRow extends StatelessWidget {
  const _ExamStatusRow({required this.view, required this.viewModel});

  final ExamView view;
  final ExamViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Wrap(
      spacing: UsaydSpace.s8,
      children: [
        StatusChip(label: l10n.examQuestion(fmt.count(view.questionNumber))),
        BlocBuilder<GenericCubit<Duration>, GenericCubitState<Duration>>(
          bloc: viewModel.remaining,
          builder: (context, state) {
            final d = state.data;
            final mm = d.inMinutes.toString().padLeft(2, '0');
            final ss = (d.inSeconds % 60).toString().padLeft(2, '0');
            return Semantics(
              label: l10n.examTimerLabel,
              value: '$mm:$ss',
              child: StatusChip(
                label: UsaydFormat.ltr(fmt.digits('$mm:$ss')),
                tone: ChipTone.warn,
                icon: UsaydIcons.clock,
              ),
            );
          },
        ),
      ],
    );
  }
}

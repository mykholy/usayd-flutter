part of '../teacher_report_screen.dart';

/// Slide to publish → back to teacher today with “Report published”.
class _ReportPublish extends StatelessWidget {
  const _ReportPublish({required this.viewModel, required this.complete});

  final TeacherReportViewModel viewModel;
  final bool complete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.published,
      listenWhen: (prev, curr) =>
          curr is GenericUpdatedState<bool> && curr.data,
      listener: (context, state) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.reportPublished)));
        context.go(AppRoute.teacher);
      },
      child: SlideToConfirm(
        label: l10n.reportSlidePublish,
        tone: SlideToConfirmTone.night,
        disabledReason: complete ? null : l10n.loginFieldRequired,
        onConfirm: viewModel.publish,
      ),
    );
  }
}

part of '../teacher_report_screen.dart';

/// Attendance, per-segment result and the note; autosaves locally.
class _ReportForm extends StatelessWidget {
  const _ReportForm({required this.draft, required this.viewModel});

  final ReportDraft draft;
  final TeacherReportViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        UsaydSelectField<Attendance>(
          label: l10n.reportAttendance,
          required: true,
          value: draft.attendance,
          onChanged: (v) => v == null ? null : viewModel.setAttendance(v),
          options: [
            SelectOption(value: Attendance.full, label: l10n.reportAttended),
            SelectOption(value: Attendance.partial, label: l10n.reportPartial),
            SelectOption(value: Attendance.noShow, label: l10n.reportNoShow),
          ],
        ),
        for (final s in draft.segments)
          UsaydSelectField<SegmentResult>(
            label: context.loc(s.label),
            required: true,
            value: s.result,
            onChanged: (v) => v == null ? null : viewModel.setSegment(s.id, v),
            options: [
              SelectOption(
                value: SegmentResult.verified,
                label: l10n.memoryVerified,
              ),
              SelectOption(
                value: SegmentResult.strengthen,
                label: l10n.memoryStrengthen,
              ),
            ],
          ),
        _ReportNoteField(initial: draft.note, onChanged: viewModel.setNote),
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: viewModel.savedLocally,
          builder: (context, saved) => saved.data
              ? InlineAlert(tone: AlertTone.lock, title: l10n.reportDraftSaved)
              : const SizedBox.shrink(),
        ),
        _ReportPublish(viewModel: viewModel, complete: draft.isComplete),
      ],
    );
  }
}

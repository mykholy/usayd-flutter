part of '../teacher_report_screen.dart';

/// Note to learner; owns its controller so typing never loses input.
class _ReportNoteField extends StatefulWidget {
  const _ReportNoteField({required this.initial, required this.onChanged});

  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_ReportNoteField> createState() => _ReportNoteFieldState();
}

class _ReportNoteFieldState extends State<_ReportNoteField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UsaydTextField(
    controller: _controller,
    label: context.l10n.reportNote,
    required: true,
    maxLines: 4,
    onChanged: widget.onChanged,
  );
}

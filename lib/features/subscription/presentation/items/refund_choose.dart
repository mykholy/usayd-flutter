part of '../refund_sheet.dart';

/// Step 1: the reason from the server's list, and an optional note.
class _Choose extends StatefulWidget {
  const _Choose({
    required this.viewModel,
    required this.note,
    required this.busy,
  });

  final RefundViewModel viewModel;
  final TextEditingController note;
  final bool busy;

  @override
  State<_Choose> createState() => _ChooseState();
}

class _ChooseState extends State<_Choose> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    final reasons = vm.form.state.data?.reasons ?? const <RefundReason>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.refundTitle,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        Text(l10n.refundReasonLabel, style: context.type.label),
        Column(
          children: [
            for (final (i, r) in reasons.indexed)
              ListRow(
                key: ValueKey('refund-reason-${r.id}'),
                title: context.loc(r.label),
                selected: vm.reasonId == r.id,
                showDivider: i != reasons.length - 1,
                onTap: widget.busy ? null : () => setState(() => vm.pick(r.id)),
              ),
          ],
        ),
        UsaydTextField(
          key: const ValueKey('refund-note'),
          label: l10n.refundNoteLabel,
          controller: widget.note,
          maxLines: 3,
          enabled: !widget.busy,
          onChanged: vm.write,
        ),
        UsaydButton(
          key: const ValueKey('refund-preview'),
          label: l10n.refundSeePreview,
          expand: true,
          loading: widget.busy,
          onPressed: vm.reasonId == null || widget.busy
              ? null
              : () => unawaited(vm.showPreview()),
        ),
        UsaydButton(
          label: l10n.commonCancel,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: widget.busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

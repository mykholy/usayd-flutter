part of '../refund_sheet.dart';

/// Step 2: what the server says the refund does. Nothing here is worked
/// out by the app: it shows the server's amount, deduction and notes.
class _Review extends StatelessWidget {
  const _Review({
    required this.preview,
    required this.changed,
    required this.busy,
    required this.onConfirm,
    required this.onAcknowledge,
    required this.onEdit,
  });

  final RefundPreview preview;
  final bool changed;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onAcknowledge;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final p = preview;
    final deduction = p.deduction;
    final deductionNote = p.deductionNote;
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
        if (changed)
          InlineAlert(tone: AlertTone.warn, title: l10n.refundChanged),
        Text(
          l10n.refundPreviewAmount(p.amount.text(context)),
          key: const ValueKey('refund-amount'),
          style: context.type.title.copyWith(fontWeight: FontWeight.w800),
        ),
        if (deduction != null)
          Text(
            l10n.refundPreviewDeduction(deduction.text(context)),
            style: context.type.body,
          ),
        if (deductionNote != null)
          Text(
            context.loc(deductionNote),
            style: context.type.bodyS.copyWith(color: context.tokens.tx2),
          ),
        Text(context.loc(p.creditsNote), style: context.type.body),
        Text(context.loc(p.lessonsNote), style: context.type.body),
        Text(
          l10n.refundPreviewDuration(context.loc(p.duration)),
          style: context.type.body,
        ),
        if (changed)
          UsaydButton(
            label: l10n.commonConfirm,
            expand: true,
            onPressed: onAcknowledge,
          )
        else ...[
          UsaydButton(
            key: const ValueKey('refund-confirm'),
            label: l10n.refundConfirm,
            variant: UsaydButtonVariant.danger,
            expand: true,
            loading: busy,
            onPressed: busy ? null : onConfirm,
          ),
          UsaydButton(
            label: l10n.refundEdit,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: busy ? null : onEdit,
          ),
        ],
      ],
    );
  }
}

part of '../guardian_family_screen.dart';

/// What withdrawing means, then the result. What happens to the lessons is
/// the owner's decision (D11): the text is a slot and promises nothing.
class _Withdraw extends StatelessWidget {
  const _Withdraw({required this.viewModel, required this.step});

  final GuardianFamilyViewModel viewModel;
  final WithdrawStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final child = viewModel.targetChild;
    final receipt = viewModel.target;
    final working = step == WithdrawStep.working;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        if (step == WithdrawStep.done) ...[
          InlineAlert(
            key: const ValueKey('withdraw-done'),
            title: l10n.withdrawDone,
            tone: AlertTone.ok,
          ),
          UsaydButton(
            key: const ValueKey('withdraw-close'),
            label: l10n.guardianInvDone,
            expand: true,
            onPressed: viewModel.closeWithdraw,
          ),
        ] else if (step == WithdrawStep.failed) ...[
          InlineAlert(
            key: const ValueKey('withdraw-failed'),
            title: l10n.withdrawFailed,
            tone: AlertTone.err,
          ),
          UsaydButton(
            key: const ValueKey('withdraw-retry'),
            label: l10n.stateRetry,
            expand: true,
            onPressed: viewModel.backToExplain,
          ),
          UsaydButton(
            key: const ValueKey('withdraw-keep'),
            label: l10n.withdrawKeep,
            expand: true,
            variant: UsaydButtonVariant.secondary,
            onPressed: viewModel.closeWithdraw,
          ),
        ] else if (child != null && receipt != null) ...[
          Semantics(
            header: true,
            child: Text(l10n.withdrawTitle, style: context.type.title),
          ),
          Text(
            l10n.withdrawBody(child.name, purposeLabel(l10n, receipt.purpose)),
            key: const ValueKey('withdraw-explain'),
            style: context.type.body,
          ),
          ContentSlot.owner(
            slotKey: 'guardian.withdraw_impact',
            safeState: Text(
              l10n.withdrawImpact,
              style: context.type.body.copyWith(color: context.tokens.tx2),
            ),
          ),
          UsaydButton(
            key: const ValueKey('withdraw-confirm'),
            label: l10n.withdrawConfirm,
            expand: true,
            variant: UsaydButtonVariant.danger,
            onPressed: working
                ? null
                : () => unawaited(viewModel.confirmWithdraw()),
          ),
          UsaydButton(
            key: const ValueKey('withdraw-keep'),
            label: l10n.withdrawKeep,
            expand: true,
            variant: UsaydButtonVariant.secondary,
            onPressed: working ? null : viewModel.cancelWithdraw,
          ),
        ],
      ],
    );
  }
}

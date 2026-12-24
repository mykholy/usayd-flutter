part of '../ask_guardian_card.dart';

/// Where the request is: sent (Remind), answered, or expired (send again).
/// A decline is a kind message: the reason never reaches the child.
class _Status extends StatelessWidget {
  const _Status({required this.viewModel, required this.phase});

  final AskGuardianViewModel viewModel;
  final AskPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final hint = viewModel.ask.state.data?.contactHint ?? '';
    final (key, title, body, tone) = switch (phase) {
      AskPhase.approved => (
        'ask-approved',
        l10n.askApprovedTitle,
        l10n.askApprovedBody,
        AlertTone.ok,
      ),
      AskPhase.declined => (
        'ask-declined',
        l10n.askDeclinedTitle,
        l10n.askDeclinedBody,
        AlertTone.info,
      ),
      AskPhase.expired => (
        'ask-expired',
        l10n.askExpiredTitle,
        l10n.askExpiredBody,
        AlertTone.warn,
      ),
      _ => (
        'ask-pending',
        l10n.askPendingTitle,
        l10n.askPendingBody(hint),
        AlertTone.info,
      ),
    };
    final canRemind = phase == AskPhase.pending || phase == AskPhase.expired;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(key: ValueKey(key), title: title, body: body, tone: tone),
        if (canRemind)
          BlocBuilder<
            GenericCubit<RemindOutcome>,
            GenericCubitState<RemindOutcome>
          >(
            bloc: viewModel.remindOutcome,
            builder: (context, state) {
              final outcome = state.data;
              final note = switch (outcome) {
                RemindOutcome.sent => l10n.askRemindSent,
                RemindOutcome.tooSoon => l10n.askRemindTooSoon,
                RemindOutcome.failed => l10n.askRemindFailed,
                _ => null,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s8,
                children: [
                  UsaydButton(
                    key: const ValueKey('ask-remind'),
                    label: phase == AskPhase.expired
                        ? l10n.askSendAgain
                        : l10n.askRemind,
                    variant: UsaydButtonVariant.secondary,
                    expand: true,
                    loading: outcome == RemindOutcome.sending,
                    onPressed: outcome == RemindOutcome.sending
                        ? null
                        : () => unawaited(viewModel.remind()),
                  ),
                  if (note != null)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        note,
                        key: const ValueKey('ask-remind-note'),
                        style: context.type.bodyS.copyWith(
                          color: context.tokens.tx2,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.viewModel});

  final AskGuardianViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(title: l10n.askRemindFailed, tone: AlertTone.err),
        UsaydButton(
          key: const ValueKey('ask-retry'),
          label: l10n.stateRetry,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: () => unawaited(viewModel.retry()),
        ),
      ],
    );
  }
}

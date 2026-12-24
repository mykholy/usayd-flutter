part of '../guardian_invitation_screen.dart';

/// How it ended: recorded, already answered, expired, or a failure.
class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.viewModel,
    required this.phase,
    required this.onDone,
  });

  final GuardianInvitationViewModel viewModel;
  final InvitationPhase phase;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (key, title, body, tone) = switch (phase) {
      InvitationPhase.done => (
        'guardian-done',
        l10n.guardianDoneTitle,
        viewModel.grantedAny
            ? l10n.guardianDoneGranted
            : l10n.guardianDoneDenied,
        AlertTone.ok,
      ),
      InvitationPhase.alreadyDecided => (
        'guardian-already',
        l10n.guardianAlreadyTitle,
        l10n.guardianAlreadyBody,
        AlertTone.info,
      ),
      InvitationPhase.expired => (
        'guardian-expired',
        l10n.guardianExpiredTitle,
        l10n.guardianExpiredBody,
        AlertTone.warn,
      ),
      _ => ('guardian-failed', l10n.guardianInvFailed, null, AlertTone.err),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        InlineAlert(key: ValueKey(key), title: title, body: body, tone: tone),
        if (phase == InvitationPhase.failed)
          UsaydButton(
            key: const ValueKey('guardian-retry'),
            label: l10n.stateRetry,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => unawaited(viewModel.retry()),
          )
        else
          UsaydButton(
            key: const ValueKey('guardian-leave'),
            label: l10n.guardianInvDone,
            expand: true,
            onPressed: onDone,
          ),
      ],
    );
  }
}

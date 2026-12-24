part of '../guardian_invitation_screen.dart';

/// Who the child is and what the guardian would agree to. Nothing is chosen
/// here: the choices come after the code.
class _Intro extends StatelessWidget {
  const _Intro({required this.viewModel});

  final GuardianInvitationViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final i = viewModel.invitation.state.data!;
    final zone = context.read<SessionCubit>().state.data.user?.timezone;
    return Column(
      key: const ValueKey('guardian-intro'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        Text(l10n.guardianInvIntro(i.childName), style: context.type.h2),
        Semantics(
          header: true,
          child: Text(l10n.guardianInvWhat, style: context.type.title),
        ),
        UsaydCard(
          child: Column(
            children: [
              for (final (n, p) in i.purposes.indexed)
                ListRow(
                  key: ValueKey('guardian-purpose-${p.name}'),
                  title: purposeLabel(l10n, p),
                  subtitle: i.policyVersions[p] == null
                      ? null
                      : l10n.guardianInvPolicy(i.policyVersions[p]!),
                  showDivider: n != i.purposes.length - 1,
                ),
            ],
          ),
        ),
        Text(
          l10n.guardianInvExpires(
            context.fmt.longDate(i.expiresUtc, zone ?? 'UTC'),
          ),
          style: context.type.bodyS.copyWith(color: context.tokens.tx2),
        ),
        UsaydButton(
          key: const ValueKey('guardian-verify'),
          label: l10n.guardianInvVerify,
          size: UsaydButtonSize.lg,
          expand: true,
          onPressed: () => unawaited(viewModel.requestCode()),
        ),
      ],
    );
  }
}

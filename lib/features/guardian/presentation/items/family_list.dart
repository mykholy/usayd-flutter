part of '../guardian_family_screen.dart';

class _FamilyList extends StatelessWidget {
  const _FamilyList({required this.viewModel});

  final GuardianFamilyViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<FamilyPhase>,
      GenericCubitState<FamilyPhase>
    >(
      bloc: viewModel.phase,
      builder: (context, state) => switch (state.data) {
        FamilyPhase.loading => const SkeletonView(count: 2),
        FamilyPhase.empty => StatePanel(
          key: const ValueKey('family-empty'),
          kind: StatePanelKind.empty,
          title: l10n.familyEmpty,
        ),
        FamilyPhase.failed => StatePanel(
          key: const ValueKey('family-failed'),
          kind: StatePanelKind.error,
          title: l10n.guardianInvFailed,
          actionLabel: l10n.stateRetry,
          onAction: () => unawaited(viewModel.load()),
        ),
        FamilyPhase.ready => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            for (final c in viewModel.children.state.data)
              _Child(viewModel: viewModel, child: c),
          ],
        ),
      },
    );
  }
}

class _Child extends StatelessWidget {
  const _Child({required this.viewModel, required this.child});

  final GuardianFamilyViewModel viewModel;
  final GuardianChild child;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      key: ValueKey('family-child-${child.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Semantics(
            header: true,
            child: Text(child.name, style: context.type.title),
          ),
          Text(
            child.consents.isEmpty
                ? l10n.familyNoConsents
                : l10n.familyConsents,
            style: context.type.caption.copyWith(color: context.tokens.tx2),
          ),
          for (final r in child.consents)
            Column(
              key: ValueKey('family-consent-${r.id}'),
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s8,
              children: [
                Text(purposeLabel(l10n, r.purpose), style: context.type.label),
                switch (r.state) {
                  ConsentState.approved => StatusChip(
                    label: l10n.consentApproved,
                    tone: ChipTone.ok,
                  ),
                  ConsentState.pending => StatusChip(
                    label: l10n.consentPending,
                    tone: ChipTone.warn,
                  ),
                  ConsentState.revoked => StatusChip(
                    label: l10n.consentRevoked,
                  ),
                  ConsentState.expired => StatusChip(
                    label: l10n.consentExpired,
                  ),
                },
                if (r.canWithdraw)
                  UsaydButton(
                    key: ValueKey('family-withdraw-${r.id}'),
                    label: l10n.consentWithdraw,
                    variant: UsaydButtonVariant.secondary,
                    onPressed: () => viewModel.beginWithdraw(child, r),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

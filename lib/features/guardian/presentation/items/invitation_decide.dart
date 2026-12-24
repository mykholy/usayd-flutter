part of '../guardian_invitation_screen.dart';

/// The decision: Allow or Do not allow for each purpose, with nothing chosen
/// beforehand, then the signed declaration. The declaration text is the
/// owner's (O-04); until it is approved the screen says so.
class _Decide extends StatefulWidget {
  const _Decide({required this.viewModel, required this.busy});

  final GuardianInvitationViewModel viewModel;
  final bool busy;

  @override
  State<_Decide> createState() => _DecideState();
}

class _DecideState extends State<_Decide> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    final purposes = vm.invitation.state.data!.purposes;
    return Column(
      key: const ValueKey('guardian-decide'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.guardianDecideTitle, style: context.type.h2),
        ),
        Text(
          l10n.guardianDecideHint,
          style: context.type.body.copyWith(color: context.tokens.tx2),
        ),
        BlocBuilder<
          GenericCubit<Map<ConsentPurpose, bool>>,
          GenericCubitState<Map<ConsentPurpose, bool>>
        >(
          bloc: vm.choices,
          builder: (context, state) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              for (final p in purposes)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: UsaydSpace.s8,
                  children: [
                    Text(purposeLabel(l10n, p), style: context.type.label),
                    SegmentedControl<bool?>(
                      key: ValueKey('guardian-choice-${p.name}'),
                      expand: true,
                      selected: state.data[p],
                      onChanged: (g) => widget.busy
                          ? null
                          : vm.choose(p, granted: g ?? false),
                      options: [
                        SegmentOption(value: true, label: l10n.guardianAllow),
                        SegmentOption(value: false, label: l10n.guardianDeny),
                      ],
                    ),
                  ],
                ),
            ],
          ),
        ),
        Semantics(
          header: true,
          child: Text(l10n.guardianDeclTitle, style: context.type.title),
        ),
        ContentSlot.owner(
          slotKey: 'guardian.declaration_text',
          safeState: Text(
            l10n.guardianDeclPending,
            key: const ValueKey('guardian-declaration'),
            style: context.type.body.copyWith(color: context.tokens.tx2),
          ),
        ),
        UsaydTextField(
          key: const ValueKey('guardian-name'),
          label: l10n.guardianNameLabel,
          controller: _name,
          enabled: !widget.busy,
          autofillHints: const [AutofillHints.name],
          onChanged: vm.setName,
        ),
        ConsentCheckbox(
          key: const ValueKey('guardian-agree'),
          label: l10n.guardianAgree,
          value: vm.agreed,
          onChanged: (v) {
            setState(() {});
            vm.setAgreed(value: v);
          },
        ),
        BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
          bloc: vm.ready,
          builder: (context, state) => UsaydButton(
            key: const ValueKey('guardian-submit'),
            label: l10n.guardianSubmit,
            size: UsaydButtonSize.lg,
            expand: true,
            loading: widget.busy,
            onPressed: state.data && !widget.busy
                ? () => unawaited(vm.submit())
                : null,
          ),
        ),
      ],
    );
  }
}

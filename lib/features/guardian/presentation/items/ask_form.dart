part of '../ask_guardian_card.dart';

/// No invitation yet: the guardian's contact, by e-mail or text message.
class _Form extends StatelessWidget {
  const _Form({
    required this.viewModel,
    required this.contact,
    required this.busy,
  });

  final AskGuardianViewModel viewModel;
  final TextEditingController contact;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Text(
          l10n.askIntro,
          style: context.type.body.copyWith(color: context.tokens.tx2),
        ),
        BlocBuilder<
          GenericCubit<AskFormError>,
          GenericCubitState<AskFormError>
        >(
          bloc: viewModel.formError,
          builder: (context, state) {
            final email = viewModel.channel == InvitationChannel.email;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s12,
              children: [
                SegmentedControl<InvitationChannel>(
                  key: const ValueKey('ask-channel'),
                  expand: true,
                  selected: viewModel.channel,
                  onChanged: busy
                      ? (_) {}
                      : (c) {
                          viewModel.setChannel(c);
                          contact.clear();
                          viewModel.setContact('');
                        },
                  options: [
                    SegmentOption(
                      value: InvitationChannel.email,
                      label: l10n.askChannelEmail,
                    ),
                    SegmentOption(
                      value: InvitationChannel.sms,
                      label: l10n.askChannelSms,
                    ),
                  ],
                ),
                UsaydTextField(
                  key: const ValueKey('ask-contact'),
                  label: email ? l10n.askContactEmail : l10n.askContactSms,
                  controller: contact,
                  keyboardType: email
                      ? TextInputType.emailAddress
                      : TextInputType.phone,
                  ltr: true,
                  enabled: !busy,
                  onChanged: viewModel.setContact,
                  errorText: switch (state.data) {
                    AskFormError.contactEmpty => l10n.askContactEmpty,
                    AskFormError.contactInvalid => l10n.askContactInvalid,
                    AskFormError.none => null,
                  },
                ),
              ],
            );
          },
        ),
        Text(
          l10n.askNotice,
          style: context.type.bodyS.copyWith(color: context.tokens.tx2),
        ),
        UsaydButton(
          key: const ValueKey('ask-send'),
          label: l10n.askSend,
          expand: true,
          loading: busy,
          onPressed: busy ? null : () => unawaited(viewModel.send()),
        ),
      ],
    );
  }
}

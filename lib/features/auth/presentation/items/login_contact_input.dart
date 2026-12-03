part of '../login_screen.dart';

/// Email / Phone switch; phone uses the international [PhoneField]
/// (country picker + E.164). The remembered country is read on mount only so
/// picking a country does not rebuild (and reset) the phone input.
class _LoginContactInput extends StatelessWidget {
  const _LoginContactInput({
    required this.viewModel,
    required this.email,
    required this.phone,
    required this.error,
  });

  final LoginViewModel viewModel;
  final TextEditingController email;
  final TextEditingController phone;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<ContactKind>,
      GenericCubitState<ContactKind>
    >(
      bloc: viewModel.contactKind,
      builder: (context, kind) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          SegmentedControl<ContactKind>(
            expand: true,
            selected: kind.data,
            onChanged: viewModel.selectContactKind,
            options: [
              SegmentOption(
                value: ContactKind.phone,
                label: l10n.registerPhone,
              ),
              SegmentOption(
                value: ContactKind.email,
                label: l10n.registerEmail,
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: context.motion.base,
            child: kind.data == ContactKind.phone
                ? PhoneField(
                    key: const ValueKey('phone'),
                    label: l10n.registerPhone,
                    controller: phone,
                    initialIso: viewModel.dialIso.state.data,
                    searchHint: l10n.phoneSearchCountry,
                    required: true,
                    textInputAction: TextInputAction.next,
                    errorText: error,
                    onChanged: (p) => viewModel.updatePhone(
                      e164: p.e164,
                      iso: p.iso,
                      valid: p.valid,
                      empty: p.isEmpty,
                    ),
                  )
                : UsaydTextField(
                    key: const ValueKey('email'),
                    controller: email,
                    label: l10n.registerEmail,
                    hint: l10n.loginContactHint,
                    icon: UsaydIcons.mail,
                    required: true,
                    ltr: true,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: error,
                  ),
          ),
        ],
      ),
    );
  }
}

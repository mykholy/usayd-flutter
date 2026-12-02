part of '../register_screen.dart';

/// Account section: name, email, phone and password — all required. The
/// verification code goes to the email; the phone uses the international
/// [PhoneField] (country picker + E.164), same as sign-in.
class _RegisterContactFields extends StatelessWidget {
  const _RegisterContactFields({
    required this.viewModel,
    required this.errors,
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });

  final RegisterViewModel viewModel;
  final Map<RegisterField, RegisterFieldError> errors;
  final TextEditingController name;
  final TextEditingController email;
  final TextEditingController phone;
  final TextEditingController password;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String? err(RegisterField f) => _RegisterFormState.message(l10n, errors[f]);
    return _RegisterSection(
      icon: UsaydIcons.userRound,
      title: l10n.registerSectionAccount,
      children: [
        UsaydTextField(
          controller: name,
          label: l10n.registerName,
          icon: UsaydIcons.user,
          required: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.name],
          errorText: err(RegisterField.name),
        ),
        UsaydTextField(
          controller: email,
          label: l10n.registerEmail,
          hint: l10n.loginContactHint,
          helperText: l10n.registerEmailHelper,
          icon: UsaydIcons.mail,
          required: true,
          ltr: true,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.email],
          errorText: err(RegisterField.email),
        ),
        PhoneField(
          label: l10n.registerPhone,
          controller: phone,
          initialIso: viewModel.choices.state.data.country,
          searchHint: l10n.phoneSearchCountry,
          required: true,
          textInputAction: TextInputAction.next,
          errorText: err(RegisterField.phone),
          onChanged: (p) => viewModel.updatePhone(
            e164: p.e164,
            valid: p.valid,
            empty: p.isEmpty,
          ),
        ),
        PasswordField(
          controller: password,
          label: l10n.loginPasswordLabel,
          required: true,
          textInputAction: TextInputAction.done,
          rules: [
            PasswordRule(
              label: l10n.passwordRuleLength,
              test: RegisterViewModel.longEnough,
            ),
            PasswordRule(
              label: l10n.passwordRuleDigit,
              test: RegisterViewModel.hasDigit,
            ),
          ],
          autofillHints: const [AutofillHints.newPassword],
          errorText: err(RegisterField.password),
        ),
      ],
    );
  }
}

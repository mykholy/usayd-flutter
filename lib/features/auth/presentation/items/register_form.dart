part of '../register_screen.dart';

class _RegisterForm extends StatefulWidget {
  const _RegisterForm({required this.viewModel});

  final RegisterViewModel viewModel;

  @override
  State<_RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<_RegisterForm> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  static String? message(AppLocalizations l10n, RegisterFieldError? e) =>
      switch (e) {
        RegisterFieldError.required => l10n.loginFieldRequired,
        RegisterFieldError.invalidEmail => l10n.registerEmailInvalid,
        RegisterFieldError.invalidPhone => l10n.loginPhoneInvalid,
        RegisterFieldError.weakPassword => l10n.registerPasswordHint,
        RegisterFieldError.mustAccept => l10n.registerTermsRequired,
        null => null,
      };

  void _submit() => widget.viewModel.submit(
    name: _name.text,
    email: _email.text,
    password: _password.text,
  );

  @override
  Widget build(BuildContext context) {
    final vm = widget.viewModel;
    return BlocBuilder<
      GenericCubit<Map<RegisterField, RegisterFieldError>>,
      GenericCubitState<Map<RegisterField, RegisterFieldError>>
    >(
      bloc: vm.fieldErrors,
      builder: (context, errors) =>
          BlocBuilder<
            GenericCubit<RegisterChoices>,
            GenericCubitState<RegisterChoices>
          >(
            bloc: vm.choices,
            builder: (context, choices) =>
                BlocBuilder<GenericCubit<bool?>, GenericCubitState<bool?>>(
                  bloc: vm.submitted,
                  builder: (context, submit) => AutofillGroup(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: UsaydSpace.s20,
                      children: [
                        _RegisterResult(state: submit),
                        _RegisterContactFields(
                          viewModel: vm,
                          errors: errors.data,
                          name: _name,
                          email: _email,
                          phone: _phone,
                          password: _password,
                        ),
                        const _RegisterDivider(),
                        _RegisterProfileFields(
                          viewModel: vm,
                          choices: choices.data,
                        ),
                        const _RegisterDivider(),
                        _RegisterConsents(
                          viewModel: vm,
                          choices: choices.data,
                          error: errors.data[RegisterField.terms],
                        ),
                        UsaydButton(
                          label: context.l10n.registerSubmit,
                          size: UsaydButtonSize.lg,
                          expand: true,
                          loading: submit is GenericLoadingState,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }
}

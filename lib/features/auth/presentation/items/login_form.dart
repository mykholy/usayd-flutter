part of '../login_screen.dart';

class _LoginForm extends StatefulWidget {
  const _LoginForm({required this.viewModel});

  final LoginViewModel viewModel;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    widget.viewModel.signIn(email: _email.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final vm = widget.viewModel;
    return BlocBuilder<
      GenericCubit<Map<LoginField, LoginFieldError>>,
      GenericCubitState<Map<LoginField, LoginFieldError>>
    >(
      bloc: vm.fieldErrors,
      builder: (context, errors) =>
          BlocBuilder<
            GenericCubit<UserProfile?>,
            GenericCubitState<UserProfile?>
          >(
            bloc: vm.loginResponse,
            builder: (context, login) {
              String? err(LoginField f) => switch (errors.data[f]) {
                LoginFieldError.required => l10n.loginFieldRequired,
                LoginFieldError.invalidPhone => l10n.loginPhoneInvalid,
                null => null,
              };
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  const _LoginHeading(),
                  if (login is GenericErrorState<UserProfile?>)
                    _LoginError(failure: login.responseError),
                  _LoginContactInput(
                    viewModel: vm,
                    email: _email,
                    phone: _phone,
                    error: err(LoginField.contact),
                  ),
                  PasswordField(
                    controller: _password,
                    label: l10n.loginPasswordLabel,
                    required: true,
                    textInputAction: TextInputAction.done,
                    autofillHints: const [AutofillHints.password],
                    onSubmitted: (_) => _submit(),
                    errorText: err(LoginField.password),
                  ),
                  _LoginOptions(viewModel: vm),
                  UsaydButton(
                    label: l10n.loginSubmit,
                    size: UsaydButtonSize.lg,
                    expand: true,
                    loading: login is GenericLoadingState,
                    onPressed: _submit,
                  ),
                ],
              );
            },
          ),
    );
  }
}

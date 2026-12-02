part of '../login_screen.dart';

/// Remember me + Forgot password?
class _LoginOptions extends StatelessWidget {
  const _LoginOptions({required this.viewModel});

  final LoginViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.rememberMe,
      builder: (context, remember) => Row(
        children: [
          Expanded(
            child: ConsentCheckbox(
              label: l10n.loginRememberMe,
              value: remember.data,
              onChanged: (_) => viewModel.toggleRememberMe(),
            ),
          ),
          UsaydLink(
            label: l10n.loginForgot,
            onPressed: () =>
                context.push(AppRoute.web(WebDestination.passwordRecovery)),
          ),
        ],
      ),
    );
  }
}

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
      // The link may take at most half the row, so at large text sizes it
      // wraps instead of overflowing.
      builder: (context, remember) => LayoutBuilder(
        builder: (context, box) => Row(
          children: [
            Expanded(
              child: ConsentCheckbox(
                label: l10n.loginRememberMe,
                value: remember.data,
                onChanged: (_) => viewModel.toggleRememberMe(),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: box.maxWidth / 2),
              child: UsaydLink(
                label: l10n.loginForgot,
                onPressed: () => context.push(
                  sl<FeatureFlags>().accountRecoveryV1
                      ? AppRoute.recover
                      : AppRoute.web(WebDestination.passwordRecovery),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

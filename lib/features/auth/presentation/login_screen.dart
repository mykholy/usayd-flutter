import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/contracts/user_profile.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/header_actions.dart';
import 'cubits/session_cubit.dart';
import 'view_models/login_view_model.dart';
import 'widgets/auth_footer_prompt.dart';
import 'widgets/auth_form_card.dart';
import 'widgets/auth_mode_switch.dart';
import 'widgets/auth_ornament.dart';

part 'items/login_contact_input.dart';
part 'items/login_error.dart';
part 'items/login_form.dart';
part 'items/login_heading.dart';
part 'items/login_hero.dart';
part 'items/login_options.dart';

/// UX-MOBILE-001 · /auth · post__auth_login. Tokens go to secure storage
/// only; the copy never reveals whether an account exists.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final viewModel = sl<LoginViewModel>();

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<
      GenericCubit<UserProfile?>,
      GenericCubitState<UserProfile?>
    >(
      bloc: viewModel.loginResponse,
      listenWhen: (prev, curr) =>
          curr is GenericUpdatedState && curr.data != null,
      listener: (context, state) {
        final user = state.data;
        if (user != null) context.read<SessionCubit>().signedIn(user);
      },
      child: UsaydMobileScaffold(
        screenId: 'UX-MOBILE-001',
        header: NightHeader(
          title: l10n.loginTitle,
          actions: [
            HeaderActions(
              icon: UsaydIcons.lifeBuoy,
              label: l10n.commonHelpSupport,
              route: AppRoute.web(WebDestination.support),
            ),
          ],
          hero: const _LoginHero(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            const RiseIn(child: AuthModeSwitch(registering: false)),
            RiseIn(
              index: 1,
              child: AuthFormCard(child: _LoginForm(viewModel: viewModel)),
            ),
            RiseIn(
              index: 2,
              child: AuthFooterPrompt(
                prompt: l10n.loginNewHere,
                action: l10n.loginCreateAccount,
                onPressed: () => context.go(AppRoute.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

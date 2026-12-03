import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/registration.dart';
import 'view_models/register_view_model.dart';
import 'widgets/auth_footer_prompt.dart';
import 'widgets/auth_form_card.dart';
import 'widgets/auth_mode_switch.dart';
import 'widgets/auth_ornament.dart';

part 'items/register_consents.dart';
part 'items/register_contact_fields.dart';
part 'items/register_form.dart';
part 'items/register_hero.dart';
part 'items/register_profile_fields.dart';
part 'items/register_result.dart';
part 'items/register_section.dart';

/// Learner sign-up (UX-AUTH-001 on mobile) · /auth/register ·
/// post__auth_register. One account for all ages; minors continue to the
/// guardian approval flow (O-04).
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final viewModel = sl<RegisterViewModel>();

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<GenericCubit<bool?>, GenericCubitState<bool?>>(
      bloc: viewModel.submitted,
      listenWhen: (p, c) => c is GenericUpdatedState<bool?> && c.data == true,
      listener: (context, _) =>
          context.go(AppRoute.verifyContact(viewModel.submittedContact)),
      child: UsaydMobileScaffold(
        screenId: 'UX-AUTH-001',
        header: NightHeader(
          title: l10n.registerTitle,
          titleIsScreenHeading: false,
          onBack: () => context.go(AppRoute.auth),
          actions: [
            HeaderActions(
              icon: UsaydIcons.lifeBuoy,
              label: l10n.commonHelpSupport,
              route: AppRoute.web(WebDestination.support),
            ),
          ],
          hero: const _RegisterHero(),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            const RiseIn(child: AuthModeSwitch(registering: true)),
            RiseIn(
              index: 1,
              child: AuthFormCard(child: _RegisterForm(viewModel: viewModel)),
            ),
            RiseIn(
              index: 2,
              child: AuthFooterPrompt(
                prompt: l10n.registerHaveAccount,
                action: l10n.registerLogin,
                onPressed: () => context.go(AppRoute.auth),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

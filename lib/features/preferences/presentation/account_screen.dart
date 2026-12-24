import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/config/user_preferences.dart';
import '../../../core/contracts/session_models.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/l10n/gen/app_localizations.dart';
import '../../../core/l10n/usayd_format.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../auth/presentation/child_account.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import 'view_models/account_view_model.dart';

part 'items/account_body.dart';
part 'items/account_rows.dart';
part 'items/appearance_card.dart';
part 'items/family_row.dart';
part 'items/logout_button.dart';
part 'items/profile_hero.dart';
part 'items/subscription_row.dart';

/// UX-MOBILE-011 · /settings · get/patch__api_v1_me_preferences.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final viewModel = sl<AccountViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-011',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.tabAccount,
        hero: const _ProfileHero(),
        actions: [
          HeaderActions(
            icon: UsaydIcons.bell,
            label: l10n.commonNotificationsSettings,
            route: AppRoute.settings,
          ),
        ],
      ),
      body: CubitStateView<Preference>(
        cubit: viewModel.preferences,
        skeleton: SkeletonLayout.profile,
        onRetry: viewModel.load,
        isHome: true,
        data: (_) => const _AccountBody(),
      ),
    );
  }
}

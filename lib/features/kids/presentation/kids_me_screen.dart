import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/guardian_pin_dialog.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import 'view_models/kids_view_models.dart';

part 'items/kids_me_body.dart';
part 'items/kids_toggles.dart';

/// UX-MOBILE-K11 · /kids/me. Settings are device-local; guardian settings
/// open only with the guardian PIN.
class KidsMeScreen extends StatefulWidget {
  const KidsMeScreen({super.key});

  @override
  State<KidsMeScreen> createState() => _KidsMeScreenState();
}

class _KidsMeScreenState extends State<KidsMeScreen> {
  final viewModel = sl<KidsMeViewModel>();

  static String assetFor(LanternColor c) => switch (c) {
    LanternColor.gold => UsaydAssets.kidsLanternGold,
    LanternColor.mint => UsaydAssets.kidsLanternMint,
    LanternColor.sky => UsaydAssets.kidsLanternSky,
    LanternColor.coral => UsaydAssets.kidsLanternCoral,
  };

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<KidsMeSettings>,
      GenericCubitState<KidsMeSettings>
    >(
      bloc: viewModel.settings,
      builder: (context, state) => UsaydMobileScaffold(
        screenId: 'UX-MOBILE-K11',
        header: NightHeader(
          title: l10n.tabKidsMe,
          titleIsScreenHeading: false,
          actions: [
            HeaderActions(
              icon: UsaydIcons.sparkles,
              label: l10n.kidsMissionTitle,
              route: AppRoute.kidsToday,
            ),
          ],
          hero: KidsHero(
            title:
                context.read<SessionCubit>().state.data.user?.name ??
                l10n.tabKidsMe,
            leading: Container(
              width: 72,
              height: 72,
              padding: const EdgeInsets.all(UsaydSpace.s6),
              decoration: BoxDecoration(
                color: context.tokens.bgRaised,
                shape: BoxShape.circle,
              ),
              child: UsaydIllustration(assetFor(state.data.lantern)),
            ),
          ),
        ),
        body: _KidsMeBody(viewModel: viewModel, settings: state.data),
      ),
    );
  }
}

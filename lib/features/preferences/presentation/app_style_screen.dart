import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router/route_guard.dart';
import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/config/interface_mode.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/guardian_pin_dialog.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/preferences_entities.dart';
import 'view_models/app_style_view_model.dart';

part 'items/app_style_body.dart';
part 'items/mode_options.dart';

/// UX-MOBILE-012 · /settings/app-style · patch preferences (`ui_mode`, C-04).
/// Presentation only: a style never changes permissions or API scopes.
class AppStyleScreen extends StatefulWidget {
  const AppStyleScreen({super.key});

  @override
  State<AppStyleScreen> createState() => _AppStyleScreenState();
}

class _AppStyleScreenState extends State<AppStyleScreen> {
  final viewModel = sl<AppStyleViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(
      viewModel.load(
        context.read<AppPreferencesCubit>().state.data.interfaceMode,
      ),
    );
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<GenericCubit<bool>, GenericCubitState<bool>>(
        bloc: viewModel.saved,
        listenWhen: (p, c) => c is GenericUpdatedState<bool> && c.data,
        listener: (context, state) {
          final mode = viewModel.selected.state.data ?? InterfaceMode.pro;
          context.read<AppPreferencesCubit>().setInterfaceMode(mode);
          final session = context.read<SessionCubit>().state.data;
          context.go(
            RouteGuard.homeFor(
              session,
              RouteGuard.effectiveMode(mode, sl<FeatureFlags>().kidsMode),
            ),
          );
        },
        child: UsaydMobileScaffold(
          screenId: 'UX-MOBILE-012',
          header: NightHeader(
            title: context.l10n.styleTitle,
            titleIsScreenHeading: false,
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(AppRoute.settings),
          ),
          body: _AppStyleBody(viewModel: viewModel),
        ),
      );
}

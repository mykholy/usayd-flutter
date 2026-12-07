import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/contracts/session_models.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/localization/app_locale.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/preferences_entities.dart';
import 'view_models/region_view_model.dart';

part 'items/region_form.dart';

/// UX-GLOB-017 · /settings/region · patch__api_v1_me_preferences.
/// Each setting is independent; lessons never move when language changes.
class RegionScreen extends StatefulWidget {
  const RegionScreen({super.key});

  @override
  State<RegionScreen> createState() => _RegionScreenState();
}

class _RegionScreenState extends State<RegionScreen> {
  final viewModel = sl<RegionViewModel>();

  void _load() {
    final p = context.read<AppPreferencesCubit>().state.data;
    unawaited(
      viewModel.load(
        RegionSelection(
          locale: p.locale.name,
          country: p.marketCountry,
          zoneId: p.timezone,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<GenericCubit<Preference?>, GenericCubitState<Preference?>>(
        bloc: viewModel.saved,
        listenWhen: (p, c) => c is GenericUpdatedState && c.data != null,
        listener: (context, state) {
          final s = viewModel.selection.state.data;
          if (s == null) return;
          context.read<AppPreferencesCubit>().setRegion(
            locale: AppLocale.fromLanguageCode(s.locale),
            country: s.country,
            timezone: s.zoneId,
          );
        },
        child: UsaydMobileScaffold(
          screenId: 'UX-GLOB-017',
          header: NightHeader(
            title: context.l10n.accountRegion,
            onBack: () => context.canPop()
                ? context.pop()
                : context.go(AppRoute.settings),
          ),
          body: CubitStateView<RegionOptions>(
            cubit: viewModel.options,
            skeleton: SkeletonLayout.rows,
            onRetry: _load,
            writeScreen: true,
            data: (options) =>
                _RegionForm(options: options, viewModel: viewModel),
          ),
        ),
      );
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router/app_router.dart';
import '../../app/router/route_guard.dart';
import '../../features/app_status/presentation/app_gate_host.dart';
import '../../features/app_status/presentation/cubits/app_gate_cubit.dart';
import '../../features/auth/presentation/cubits/session_cubit.dart';
import '../../features/onboarding/presentation/cubits/onboarding_cubit.dart';
import '../../features/subscription/domain/payment_ports.dart';
import '../../features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import '../../shared/connection/connection_frame.dart';
import '../../shared/role_scope/role_scope.dart';
import '../blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../blocs/generic_cubit/generic_cubit.dart';
import '../blocs/status_banner_cubit/status_banner_cubit.dart';
import '../config/feature_flags.dart';
import '../config/user_preferences.dart';
import '../connection/connection_cubit.dart';
import '../design_system/design_system.dart';
import '../l10n/gen/app_localizations.dart';
import '../routing/app_route.dart';
import 'dependency_injection.dart';

part 'items/app_scopes.dart';

/// Root widget. App-wide cubits (session, preferences, status banner,
/// connection) are provided once here with `BlocProvider.value`; the app
/// status gate (USYD-755) runs in [AppGateHost] and guards the router.
class UsaydApp extends StatefulWidget {
  const UsaydApp({
    super.key,
    this.showSampleMarkers = false,
    this.overlayBuilder,
    this.initialLocation = AppRoute.splash,
    this.reload,
  });

  /// True when fixture data sources are bound (dev flavor).
  final bool showSampleMarkers;

  /// Dev-only overlay (state menu); null in production.
  final Widget Function(BuildContext context, Widget child)? overlayBuilder;
  final String initialLocation;

  /// Dev-only: each notification rebuilds the router at the current
  /// location so every screen remounts and reloads (dev state menu).
  final Listenable? reload;

  @override
  State<UsaydApp> createState() => _UsaydAppState();
}

class _UsaydAppState extends State<UsaydApp> {
  final session = sl<SessionCubit>();
  final preferences = sl<AppPreferencesCubit>();
  final banner = sl<StatusBannerCubit>();
  final connection = sl<ConnectionCubit>();
  final gate = sl<AppGateCubit>();
  final onboarding = sl<OnboardingCubit>();
  late GoRouter _router = _buildRouter(widget.initialLocation);

  GoRouter _buildRouter(String location) => buildAppRouter(
    session: session,
    preferences: preferences,
    gate: gate,
    onboarding: onboarding,
    flags: sl<FeatureFlags>(),
    initialLocation: location,
    returnPolicy: sl(),
    onSignedOut: () {
      sl<SubscribeDraft>().reset();
      sl<PaymentResume>().done = false;
      // The server still knows an open payment (findPending).
      unawaited(sl<PendingPaymentStore>().clear());
    },
  );

  @override
  void initState() {
    super.initState();
    unawaited(onboarding.load());
    widget.reload?.addListener(_rebuildRouter);
  }

  void _rebuildRouter() {
    final old = _router;
    setState(() => _router = _buildRouter(old.state.uri.toString()));
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  @override
  void dispose() {
    widget.reload?.removeListener(_rebuildRouter);
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: session),
      BlocProvider.value(value: preferences),
      BlocProvider.value(value: banner),
      BlocProvider.value(value: connection),
    ],
    child:
        BlocBuilder<
          GenericCubit<UserPreferences>,
          GenericCubitState<UserPreferences>
        >(
          bloc: preferences,
          builder: (context, state) {
            final prefs = state.data;
            final mode = prefs.interfaceMode;
            final arabic = prefs.locale.isRtl;
            ThemeData theme(Brightness b) => UsaydTheme.build(
              brightness: b,
              mode: mode,
              arabic: arabic,
              highContrast: prefs.highContrast,
            );
            return MaterialApp.router(
              routerConfig: _router,
              onGenerateTitle: (c) => AppLocalizations.of(c).appName,
              debugShowCheckedModeBanner: false,
              theme: theme(Brightness.light),
              darkTheme: theme(Brightness.dark),
              themeMode: prefs.themeMode,
              locale: prefs.locale.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                ...GlobalMaterialLocalizations.delegates,
              ],
              builder: (context, child) => MaterialUiCompatibilityBridge(
                // go_router and other packages still build legacy
                // package:flutter/material widgets; the bridge maps our theme
                // and localizations onto them.
                child: AppGateHost(
                  gate: gate,
                  router: _router,
                  child: _AppScopes(
                    preferences: prefs,
                    showSampleMarkers: widget.showSampleMarkers,
                    overlayBuilder: widget.overlayBuilder,
                    child: child ?? const SizedBox.shrink(),
                  ),
                ),
              ),
            );
          },
        ),
  );
}

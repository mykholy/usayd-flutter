part of '../main_app.dart';

/// Build-time scopes above the navigator: sample markers, role targets for
/// the denied state, a linear text scaler, the connection strip, the toasts
/// (under the strip, above every screen) and the optional dev overlay.
class _AppScopes extends StatelessWidget {
  const _AppScopes({
    required this.preferences,
    required this.showSampleMarkers,
    required this.overlayBuilder,
    required this.child,
  });

  final UserPreferences preferences;
  final bool showSampleMarkers;
  final Widget Function(BuildContext, Widget)? overlayBuilder;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    Widget content =
        BlocBuilder<
          GenericCubit<SessionValue>,
          GenericCubitState<SessionValue>
        >(
          bloc: context.read<SessionCubit>(),
          builder: (context, state) {
            final s = state.data;
            final mode = RouteGuard.effectiveMode(
              preferences.interfaceMode,
              sl<FeatureFlags>().kidsMode,
            );
            return RoleScope(
              isTeacher: s.isTeacher,
              homeRoute: RouteGuard.homeFor(s, mode),
              supportRoute: RouteGuard.supportFor(s, mode),
              child: child,
            );
          },
        );
    content = MediaQuery(
      data: media.copyWith(
        textScaler: TextScaler.linear(media.textScaler.scale(14) / 14),
      ),
      child: UsaydBuildScope(
        showSampleMarkers: showSampleMarkers,
        child: ConnectionFrame(
          cubit: context.read<ConnectionCubit>(),
          child: ToastHost(controller: sl<ToastController>(), child: content),
        ),
      ),
    );
    final overlay = overlayBuilder;
    return overlay == null ? content : overlay(context, content);
  }
}

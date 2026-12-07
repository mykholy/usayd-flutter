import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../connection/reconnect_listener.dart';
import '../role_scope/role_scope.dart';
import 'screen_state.dart';

part 'items/denied_panel.dart';
part 'items/offline_view.dart';
part 'items/success_view.dart';

/// Renders a [ScreenState]: skeleton, state panels or [data].
///
/// Error keeps the user's input (screens own their form state); retry and
/// reconnect re-run the screen's request via [onRetry]. Offline also reloads
/// by itself when the connection comes back.
class ScreenStateView<T> extends StatelessWidget {
  const ScreenStateView({
    super.key,
    required this.state,
    required this.data,
    required this.onRetry,
    this.isHome = false,
    this.writeScreen = false,
    this.successMessage,
    this.emptyTitle,
    this.emptyBody,
    this.emptyActionLabel,
    this.onEmptyAction,
    this.skeleton = SkeletonLayout.cards,
    this.skeletonCount = 3,
  });

  final ScreenState<T> state;
  final Widget Function(T data) data;
  final VoidCallback onRetry;

  /// On the role home the denied action becomes “Contact support”.
  final bool isHome;

  /// Write screens confirm “Your changes were saved”; read-only screens say
  /// “This view is up to date”.
  final bool writeScreen;
  final String? successMessage;
  final String? emptyTitle;
  final String? emptyBody;
  final String? emptyActionLabel;
  final VoidCallback? onEmptyAction;

  /// The loading skeleton's shape, close to the screen's real layout.
  final SkeletonLayout skeleton;
  final int skeletonCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    final content = switch (s) {
      ScreenLoading(:final previous) when previous != null => data(previous),
      ScreenLoading() => SkeletonView(layout: skeleton, count: skeletonCount),
      ScreenData(data: final value) => data(value),
      ScreenEmpty() => StatePanel(
        kind: StatePanelKind.empty,
        title: emptyTitle ?? l10n.stateEmptyTitle,
        body: emptyBody ?? l10n.stateEmptyBody,
        actionLabel: emptyActionLabel,
        onAction: onEmptyAction,
      ),
      ScreenError(:final code) => StatePanel(
        kind: StatePanelKind.error,
        title: l10n.stateErrorTitle,
        body: l10n.stateErrorBody(code),
        actionLabel: l10n.stateRetry,
        onAction: onRetry,
      ),
      ScreenDenied() => _DeniedPanel(isHome: isHome),
      ScreenOffline(:final cached) => ReconnectListener(
        onReconnect: onRetry,
        child: _OfflineView<T>(
          cached: cached,
          data: data,
          onReconnect: onRetry,
        ),
      ),
      ScreenSuccess(data: final value) => _SuccessView(
        message:
            successMessage ??
            (writeScreen ? l10n.stateSaved : l10n.stateUpToDate),
        child: data(value),
      ),
    };
    return SkeletonReveal(
      loading: s is ScreenLoading<T> && s.previous == null,
      child: content,
    );
  }
}

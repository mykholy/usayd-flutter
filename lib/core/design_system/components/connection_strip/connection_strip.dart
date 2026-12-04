import 'package:material_ui/material_ui.dart';

import '../../../connection/connection_status.dart';
import '../../foundation/usayd_icon.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../usayd_link/usayd_link.dart';

/// The connection strip at the very top of the app (USYD-754).
///
/// Offline it reads “No internet connection” (no network on the device) or
/// “Can’t connect right now” (a network, but the server does not answer),
/// in the calm offline tone, with “Retry”. While a check runs it shows
/// progress instead. When the connection returns it turns green for a
/// moment: “Back online”. It fills the status-bar area too, so it reads as
/// part of the system edge, not as a card in the page.
///
/// Announced as a live region, so screen readers hear each change.
class ConnectionStrip extends StatelessWidget {
  const ConnectionStrip({super.key, required this.value, this.onRetry});

  final ConnectionValue value;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final restored = value.status == ConnectionStatus.restored;
    final (bg, fg, text) = restored
        ? (c.okBg, c.ok, c.ok)
        : (c.lockBg, c.lock, c.tx);
    final (icon, title) = switch (value) {
      ConnectionValue(status: ConnectionStatus.restored) => (
        UsaydIcons.wifi,
        l10n.connectionRestored,
      ),
      ConnectionValue(checking: true) => (
        UsaydIcons.wifiSync,
        l10n.connectionChecking,
      ),
      ConnectionValue(status: ConnectionStatus.unreachable) => (
        UsaydIcons.cloudOff,
        l10n.connectionUnreachable,
      ),
      _ => (UsaydIcons.wifiOff, l10n.connectionNoNetwork),
    };
    final retry = onRetry;
    // Above the navigator there is no Material: give the text its theme.
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        liveRegion: true,
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            border: Border(bottom: BorderSide(color: c.line)),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              top: MediaQuery.paddingOf(context).top,
              start: UsaydSpace.gutter,
              end: value.isOffline && !value.checking && retry != null
                  ? UsaydSpace.s4
                  : UsaydSpace.gutter,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: context.mode.minTarget),
              child: Row(
                spacing: UsaydSpace.s10,
                children: [
                  UsaydIcon(icon, color: fg, size: UsaydSize.iconS),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.label.copyWith(color: text),
                    ),
                  ),
                  if (value.checking)
                    ExcludeSemantics(
                      child: SizedBox.square(
                        dimension: UsaydSize.iconS,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: fg,
                        ),
                      ),
                    )
                  else if (value.isOffline && retry != null)
                    UsaydLink(label: l10n.stateRetry, onPressed: retry),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

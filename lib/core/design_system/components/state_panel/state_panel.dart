import 'package:material_ui/material_ui.dart';

import '../../../constants/asset_paths.dart';
import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../usayd_button/usayd_button.dart';

/// Which state the panel represents (selects the spot illustration).
enum StatePanelKind { empty, error, denied, offline, success }

/// State panel for the non-data states (`.u-state`): spot illustration,
/// heading, body and one primary action.
class StatePanel extends StatelessWidget {
  const StatePanel({
    super.key,
    required this.kind,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
  });

  final StatePanelKind kind;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;

  String get _asset => switch (kind) {
    StatePanelKind.empty => UsaydAssets.spotEmpty,
    StatePanelKind.error => UsaydAssets.spotError,
    StatePanelKind.denied => UsaydAssets.spotDenied,
    StatePanelKind.offline => UsaydAssets.spotOffline,
    StatePanelKind.success => UsaydAssets.spotSuccess,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final text = body;
    final label = actionLabel;
    return Semantics(
      container: true,
      liveRegion: kind != StatePanelKind.empty,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: UsaydSpace.s32,
          horizontal: UsaydSpace.s8,
        ),
        child: Column(
          spacing: UsaydSpace.s12,
          children: [
            UsaydIllustration(_asset, width: 160, height: 120, themed: true),
            Semantics(
              header: true,
              child: Text(title, textAlign: TextAlign.center, style: t.h3),
            ),
            if (text != null)
              Text(
                text,
                textAlign: TextAlign.center,
                style: t.bodyS.copyWith(color: c.tx2),
              ),
            if (label != null)
              UsaydButton(
                label: label,
                onPressed: onAction,
                size: UsaydButtonSize.lg,
                expand: true,
              ),
          ],
        ),
      ),
    );
  }
}

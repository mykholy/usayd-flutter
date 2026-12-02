import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../inline_alert/inline_alert.dart';

/// Persistent offline banner at the top of the sheet while offline:
/// “You’re offline” + what still works for the role.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.teacher = false, this.action});

  final bool teacher;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return InlineAlert(
      tone: AlertTone.offline,
      title: l10n.stateOfflineTitle,
      body: teacher
          ? l10n.stateOfflineBodyTeacher
          : l10n.stateOfflineBodyLearner,
      action: action,
    );
  }
}

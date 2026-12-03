import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../inline_alert/inline_alert.dart';
import '../status_chip/status_chip.dart';
import '../usayd_button/usayd_button.dart';
import '../usayd_card/usayd_card.dart';

part 'items/suggestion_actions.dart';
part 'items/provenance_sheet.dart';

/// Teacher-review state of an AI suggestion. AI output is never final.
enum AiSuggestionStatus { awaiting, approved, declined }

/// AI suggestion card: status chip, title, body, provenance line and the
/// UI-only actions “Why this?” (provenance sheet) and “Dismiss” (local hide).
class AiSuggestionCard extends StatelessWidget {
  const AiSuggestionCard({
    super.key,
    required this.status,
    required this.title,
    required this.body,
    required this.sourceRef,
    this.onDismiss,
    this.showActions = true,
  });

  final AiSuggestionStatus status;
  final String title;
  final String body;

  /// Evidence reference, e.g. `#L-2041` (rendered in an LTR isolate).
  final String sourceRef;
  final VoidCallback? onDismiss;
  final bool showActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final t = context.type;
    final (label, tone, icon) = switch (status) {
      AiSuggestionStatus.awaiting => (
        l10n.aiAwaiting,
        ChipTone.ai,
        UsaydIcons.sparkles,
      ),
      AiSuggestionStatus.approved => (
        l10n.aiApproved,
        ChipTone.ok,
        UsaydIcons.circleCheck,
      ),
      AiSuggestionStatus.declined => (
        l10n.aiDeclined,
        ChipTone.lock,
        UsaydIcons.x,
      ),
    };
    final source = l10n.aiSource(sourceRef);
    return UsaydCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s8,
        children: [
          StatusChip(label: label, tone: tone, icon: icon),
          Text(title, style: t.title),
          Text(body, style: t.bodyS.copyWith(color: c.tx2)),
          Text(source, style: t.caption.copyWith(color: c.tx3)),
          if (showActions)
            _SuggestionActions(
              title: title,
              body: body,
              source: source,
              onDismiss: onDismiss,
            ),
        ],
      ),
    );
  }
}

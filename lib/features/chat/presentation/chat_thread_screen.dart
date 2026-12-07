import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';

/// UX-CHAT-002 · /messages/:id. Placeholder until the thread lands
/// (USYD-766); the inbox already marks the conversation read.
class ChatThreadScreen extends StatelessWidget {
  const ChatThreadScreen({super.key, required this.conversationId});

  final String conversationId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-CHAT-002',
      header: NightHeader(
        title: l10n.chatTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.messages),
      ),
      body: StatePanel(kind: StatePanelKind.empty, title: l10n.chatThreadSoon),
    );
  }
}

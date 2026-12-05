part of '../inbox_screen.dart';

/// Long-press actions for one conversation: pin, mute, read.
Future<void> _showConversationActions(
  BuildContext context,
  Conversation item,
  InboxViewModel viewModel,
) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  builder: (_) => _ConversationActionsSheet(item: item, viewModel: viewModel),
);

class _ConversationActionsSheet extends StatelessWidget {
  const _ConversationActionsSheet({
    required this.item,
    required this.viewModel,
  });

  final Conversation item;
  final InboxViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    void run(Future<void> Function(Conversation) action) {
      Navigator.of(context).pop();
      unawaited(action(item));
    }

    final actions = [
      (
        item.pinned ? UsaydIcons.pinOff : UsaydIcons.pin,
        item.pinned ? 'unpin' : 'pin',
        viewModel.togglePin,
      ),
      (
        item.muted ? UsaydIcons.bell : UsaydIcons.bellOff,
        item.muted ? 'unmute' : 'mute',
        viewModel.toggleMute,
      ),
      (
        item.hasUnread ? UsaydIcons.mailOpen : UsaydIcons.mail,
        item.hasUnread ? 'read' : 'unread',
        viewModel.toggleRead,
      ),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          0,
          UsaydSpace.gutter,
          UsaydSpace.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: UsaydSpace.s12,
              children: [
                _ConversationAvatar(person: item.peer, presence: item.presence),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(item.peer.name, style: t.h3),
                  ),
                ),
              ],
            ),
            const SizedBox(height: UsaydSpace.s8),
            for (final (i, (icon, action, toggle)) in actions.indexed)
              ListRow(
                title: l10n.chatAction(action),
                leadingIcon: icon,
                showDivider: i < actions.length - 1,
                onTap: () => run(toggle),
              ),
          ],
        ),
      ),
    );
  }
}

/// What a swipe reveals: an icon and its action on a solid colour.
class _SwipeAction extends StatelessWidget {
  const _SwipeAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onColor,
    required this.start,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color onColor;

  /// Revealed at the start edge (swipe in the reading direction).
  final bool start;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Align(
      alignment: start
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: UsaydSpace.s4,
          children: [
            UsaydIcon(icon, color: onColor),
            Text(
              label,
              style: context.type.labelS.copyWith(
                color: onColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

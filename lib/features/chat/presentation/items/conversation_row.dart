part of '../inbox_screen.dart';

/// One conversation. Tap opens it; swipe in the reading direction toggles
/// read, the other way toggles pin; long press (or the screen reader's
/// actions) offers pin, mute and read.
class _ConversationRow extends StatelessWidget {
  const _ConversationRow({
    super.key,
    required this.item,
    required this.now,
    required this.zone,
    required this.viewModel,
    required this.divider,
  });

  final Conversation item;
  final DateTime now;
  final String zone;
  final InboxViewModel viewModel;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    void open() {
      viewModel.open(item);
      unawaited(context.push(AppRoute.chatThread(item.id)));
    }

    void more() =>
        unawaited(_showConversationActions(context, item, viewModel));
    final readAction = item.hasUnread ? 'read' : 'unread';
    final pinAction = item.pinned ? 'unpin' : 'pin';
    final row = Semantics(
      container: true,
      button: true,
      label: _rowLabel(context, item, now, zone),
      excludeSemantics: true,
      onTap: open,
      onLongPress: more,
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.chatAction(readAction)): () =>
            unawaited(viewModel.toggleRead(item)),
        CustomSemanticsAction(label: l10n.chatAction(pinAction)): () =>
            unawaited(viewModel.togglePin(item)),
        CustomSemanticsAction(
          label: l10n.chatAction(item.muted ? 'unmute' : 'mute'),
        ): () =>
            unawaited(viewModel.toggleMute(item)),
      },
      child: InkWell(
        onTap: open,
        onLongPress: more,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            UsaydSpace.s14,
            UsaydSpace.s12,
            UsaydSpace.s14,
            UsaydSpace.s12,
          ),
          child: Row(
            spacing: UsaydSpace.s12,
            children: [
              _ConversationAvatar(person: item.peer, presence: item.presence),
              Expanded(child: _ConversationText(item: item)),
              _ConversationMeta(item: item, now: now, zone: zone),
            ],
          ),
        ),
      ),
    );
    return Column(
      children: [
        Dismissible(
          key: ValueKey('swipe-${item.id}'),
          confirmDismiss: (direction) async {
            unawaited(
              direction == DismissDirection.startToEnd
                  ? viewModel.toggleRead(item)
                  : viewModel.togglePin(item),
            );
            return false;
          },
          background: _SwipeAction(
            icon: item.hasUnread ? UsaydIcons.mailOpen : UsaydIcons.mail,
            label: l10n.chatAction(readAction),
            color: c.bgBrand,
            onColor: c.txOnBrand,
            start: true,
          ),
          secondaryBackground: _SwipeAction(
            icon: item.pinned ? UsaydIcons.pinOff : UsaydIcons.pin,
            label: l10n.chatAction(pinAction),
            color: c.lamp,
            onColor: c.onLamp,
            start: false,
          ),
          child: row,
        ),
        if (divider)
          Padding(
            // Inset past the avatar, as in native inboxes.
            padding: const EdgeInsetsDirectional.only(
              start: UsaydSpace.s14 + _ConversationAvatar.size + UsaydSpace.s12,
            ),
            child: Divider(height: UsaydSize.hairline, color: c.line),
          ),
      ],
    );
  }
}

/// What a screen reader announces for a row, in reading order.
String _rowLabel(
  BuildContext context,
  Conversation item,
  DateTime now,
  String zone,
) {
  final l10n = context.l10n;
  final m = item.lastMessage;
  final role = item.peer.role;
  final preview = switch (m) {
    _ when item.typing => l10n.chatTyping,
    null => '',
    final ChatMessage mine when mine.mine => _spoken(context, [
      '${l10n.chatYou}: ${_previewText(context, mine)}',
      l10n.chatDelivery(mine.status.name),
    ]),
    final ChatMessage theirs => _previewText(context, theirs),
  };
  return _spoken(context, [
    item.peer.name,
    if (role != null) context.loc(role),
    if (item.pinned) l10n.chatState('pinned'),
    if (item.muted) l10n.chatState('muted'),
    if (item.presence.online) l10n.chatState('online'),
    if (item.unread > 0)
      l10n.chatUnread(item.unread, context.fmt.count(item.unread))
    else if (item.markedUnread)
      l10n.chatFilter('unread'),
    if (preview.isNotEmpty) preview,
    if (m != null) _when(context, m.sentAt, now, zone),
  ]);
}

/// “7:40 PM” today, “Yesterday”, the weekday within a week, else “2 Dec”.
String _when(BuildContext context, DateTime at, DateTime now, String zone) {
  final fmt = context.fmt;
  if (fmt.isSameLocalDay(at, now, zone)) return fmt.time(at, zone);
  final yesterday = now.subtract(const Duration(days: 1));
  if (fmt.isSameLocalDay(at, yesterday, zone)) {
    return context.l10n.chatYesterday;
  }
  final parts = fmt.dateParts(at, zone);
  if (now.difference(at) < const Duration(days: 6)) return parts.weekday;
  return '${parts.day} ${parts.month}';
}

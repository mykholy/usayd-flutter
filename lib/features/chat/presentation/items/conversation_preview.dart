part of '../inbox_screen.dart';

/// Name (+ role, muted) over the last message, or “typing…”.
class _ConversationText extends StatelessWidget {
  const _ConversationText({required this.item});

  final Conversation item;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final m = item.lastMessage;
    final role = item.peer.role;
    final bold = item.hasUnread && !item.muted;
    final kind = m == null ? null : chatKindIcon(m.kind);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s2,
      children: [
        // The name comes first; the role takes what is left and fades.
        LayoutBuilder(
          builder: (context, box) => Row(
            spacing: UsaydSpace.s6,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(
                  // Room for the gaps (Row.spacing) and the muted icon.
                  maxWidth:
                      box.maxWidth -
                      (item.muted ? UsaydSize.iconS + UsaydSpace.s6 : 0) -
                      (role != null ? UsaydSpace.s6 : 0),
                ),
                child: Text(
                  item.peer.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.title.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
                  ),
                ),
              ),
              if (item.muted)
                UsaydIcon(
                  UsaydIcons.bellOff,
                  size: UsaydSize.iconS,
                  color: c.tx3,
                ),
              if (role != null)
                Flexible(
                  child: Text(
                    context.loc(role),
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: t.caption.copyWith(color: c.tx3),
                  ),
                ),
            ],
          ),
        ),
        if (item.typing)
          Row(
            spacing: UsaydSpace.s6,
            children: [
              TypingDots(color: c.txBrand),
              Flexible(
                child: Text(
                  context.l10n.chatTyping,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyS.copyWith(
                    color: c.txBrand,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          )
        else if (m != null)
          Row(
            spacing: UsaydSpace.s4,
            children: [
              if (m.mine) DeliveryTick(status: m.status),
              if (kind != null)
                UsaydIcon(
                  kind,
                  size: UsaydSize.iconS,
                  color: bold ? c.txBrand : c.tx3,
                ),
              Expanded(
                child: Text(
                  chatMessageSummary(context, m),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.bodyS.copyWith(
                    color: bold ? c.tx : c.tx2,
                    fontWeight: bold ? FontWeight.w500 : null,
                  ),
                ),
              ),
            ],
          ),
      ],
    );
  }
}

/// Time over the unread badge (or the marked-unread dot).
class _ConversationMeta extends StatelessWidget {
  const _ConversationMeta({
    required this.item,
    required this.now,
    required this.zone,
  });

  final Conversation item;
  final DateTime now;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final m = item.lastMessage;
    final lit = item.hasUnread && !item.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: UsaydSpace.s6,
      children: [
        if (m != null)
          Text(
            chatWhen(context, m.sentAt, now, zone),
            style: t.labelS.copyWith(
              color: lit ? c.txBrand : c.tx3,
              fontWeight: lit ? FontWeight.w700 : null,
            ),
          ),
        SizedBox(
          height: 22,
          child: Center(
            child: item.unread > 0
                ? _UnreadBadge(count: item.unread, muted: item.muted)
                : item.markedUnread
                ? DecoratedBox(
                    decoration: BoxDecoration(
                      color: item.muted ? c.tx3 : c.lamp,
                      shape: BoxShape.circle,
                    ),
                    child: const SizedBox.square(dimension: 10),
                  )
                : item.pinned
                ? UsaydIcon(UsaydIcons.pin, size: UsaydSize.iconS, color: c.tx3)
                : null,
          ),
        ),
      ],
    );
  }
}

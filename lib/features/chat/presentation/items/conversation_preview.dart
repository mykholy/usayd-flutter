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
    final kind = m == null ? null : _kindIcon(m.kind);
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
              _TypingDots(color: c.txBrand),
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
              if (m.mine) _DeliveryTick(status: m.status),
              if (kind != null)
                UsaydIcon(
                  kind,
                  size: UsaydSize.iconS,
                  color: bold ? c.txBrand : c.tx3,
                ),
              Expanded(
                child: Text(
                  _previewText(context, m),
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
            _when(context, m.sentAt, now, zone),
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

/// Clock, ✓, ✓✓ grey, ✓✓ brand (read) or an alert when sending failed.
class _DeliveryTick extends StatelessWidget {
  const _DeliveryTick({required this.status});

  final DeliveryStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final (icon, color) = switch (status) {
      DeliveryStatus.sending => (UsaydIcons.clock, c.tx3),
      DeliveryStatus.sent => (UsaydIcons.check, c.tx3),
      DeliveryStatus.delivered => (UsaydIcons.checkCheck, c.tx3),
      DeliveryStatus.read => (UsaydIcons.checkCheck, c.txBrand),
      DeliveryStatus.failed => (UsaydIcons.circleAlert, c.err),
    };
    return UsaydIcon(icon, size: UsaydSize.iconS, color: color);
  }
}

IconData? _kindIcon(MessageKind kind) => switch (kind) {
  MessageKind.text => null,
  MessageKind.voice => UsaydIcons.mic,
  MessageKind.image => UsaydIcons.image,
  MessageKind.file => UsaydIcons.paperclip,
  MessageKind.recitation => UsaydIcons.audioLines,
  MessageKind.homework => UsaydIcons.clipboardCheck,
  MessageKind.quran => UsaydIcons.bookOpenText,
  MessageKind.lesson => UsaydIcons.notebookPen,
  MessageKind.system => UsaydIcons.sparkles,
};

/// “Recitation · Al-Mulk 1–10 · 1:24”; plain text for text messages.
String _previewText(BuildContext context, ChatMessage m) {
  final l10n = context.l10n;
  final d = m.duration;
  final clock = d == null
      ? null
      : context.fmt.digits(
          '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}',
        );
  return [
    if (m.kind != MessageKind.text) l10n.chatKind(m.kind.name),
    if (m.text.isNotEmpty) m.text,
    ?clock,
  ].join(l10n.commonSeparator);
}

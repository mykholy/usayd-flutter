import 'entities/chat_entities.dart';

/// Inbox logic without UI: order, filters, search, live events and the
/// badge count (USYD-765).
abstract final class InboxRules {
  /// Pinned first, then the most recent activity. [filter] and [query]
  /// narrow the list; search ignores case, Arabic diacritics and letter
  /// variants (أ إ آ → ا, ة → ه, ى → ي).
  static List<Conversation> arrange(
    Iterable<Conversation> all, {
    InboxFilter filter = InboxFilter.all,
    String query = '',
  }) {
    final q = normalize(query);
    final shown = all.where(
      (c) =>
          switch (filter) {
            InboxFilter.all => true,
            InboxFilter.unread => c.hasUnread,
            InboxFilter.pinned => c.pinned,
          } &&
          (q.isEmpty ||
              normalize(c.peer.name).contains(q) ||
              normalize(c.lastMessage?.text ?? '').contains(q)),
    );
    return shown.toList()..sort(_order);
  }

  static int _order(Conversation a, Conversation b) {
    if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
    final at = a.lastMessage?.sentAt;
    final bt = b.lastMessage?.sentAt;
    if (at == null || bt == null) return at == null ? 1 : -1;
    return bt.compareTo(at);
  }

  static final _marks = RegExp(r'[\u064B-\u065F\u0670\u0640]');

  static String normalize(String text) => text
      .toLowerCase()
      .replaceAll(_marks, '')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ة', 'ه')
      .replaceAll('ى', 'ي')
      .trim();

  /// Unread messages in conversations that are not muted (the badge).
  static int unreadTotal(Iterable<Conversation> all) => all
      .where((c) => !c.muted)
      .fold(0, (sum, c) => sum + (c.unread > 0 ? c.unread : 0));

  /// Applies one realtime event to its conversation.
  static List<Conversation> apply(List<Conversation> all, ChatEvent event) => [
    for (final c in all)
      if (c.id != event.conversationId) c else _applyTo(c, event),
  ];

  static Conversation _applyTo(Conversation c, ChatEvent event) =>
      switch (event) {
        MessageReceived(:final message) => c.copyWith(
          lastMessage: message,
          unread: message.mine ? c.unread : c.unread + 1,
          typing: message.mine ? c.typing : false,
        ),
        MessageStatusChanged(:final messageId, :final status) =>
          c.lastMessage?.id == messageId
              ? c.copyWith(lastMessage: c.lastMessage!.withStatus(status))
              : c,
        TypingChanged(:final typing) => c.copyWith(typing: typing),
        PresenceChanged(:final presence) => c.copyWith(presence: presence),
        ConversationRead() => c.copyWith(unread: 0, markedUnread: false),
        MessageUpdated(:final message) =>
          c.lastMessage?.id == message.id
              ? c.copyWith(lastMessage: message)
              : c,
      };
}

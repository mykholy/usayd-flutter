import 'entities/chat_entities.dart';

/// One row of the thread list. [ThreadRules.items] returns them newest
/// first, for a list that grows upwards from the composer.
sealed class ThreadItem {
  const ThreadItem();
}

/// The day line above the first message of a day.
final class ThreadDay extends ThreadItem {
  const ThreadDay(this.at);

  /// The first message of that day.
  final DateTime at;
}

/// “New messages” above the first message unread when the thread opened.
final class ThreadNewMessages extends ThreadItem {
  const ThreadNewMessages(this.count);

  final int count;
}

/// A message bubble inside a run of messages from the same sender.
final class ThreadBubble extends ThreadItem {
  const ThreadBubble(this.message, {required this.first, required this.last});

  final ChatMessage message;

  /// Opens the run: more space above it.
  final bool first;

  /// Closes the run: carries the tail.
  final bool last;
}

/// A system event (a lesson booked or moved) as a centred pill.
final class ThreadNotice extends ThreadItem {
  const ThreadNotice(this.message);

  final ChatMessage message;
}

/// The other side is typing: dots at the bottom of the list.
final class ThreadTyping extends ThreadItem {
  const ThreadTyping();
}

/// Thread logic without UI (USYD-766): merging pages and live messages,
/// delivery receipts, runs and separators, and text direction.
abstract final class ThreadRules {
  /// Messages from the same sender closer than this form one run.
  static const runGap = Duration(minutes: 5);

  /// Messages per page of history.
  static const pageSize = 30;

  static int _rank(DeliveryStatus s) => switch (s) {
    DeliveryStatus.sending || DeliveryStatus.failed => 0,
    DeliveryStatus.sent => 1,
    DeliveryStatus.delivered => 2,
    DeliveryStatus.read => 3,
  };

  /// Receipts only move forward (sent → delivered → read), so a late
  /// “delivered” never undoes “read”. Only a message still sending can
  /// fail; a retry turns failed back into sending.
  static DeliveryStatus advance(DeliveryStatus from, DeliveryStatus to) {
    if (to == DeliveryStatus.failed) {
      return from == DeliveryStatus.sending ? to : from;
    }
    if (to == DeliveryStatus.sending) {
      return from == DeliveryStatus.failed ? to : from;
    }
    return from == DeliveryStatus.failed || _rank(to) > _rank(from) ? to : from;
  }

  /// Adds [incoming] or replaces the same message, matched by id or, for
  /// my confirmed messages, by client id. Confirmed messages are ordered by
  /// seq; pending ones follow in the order I sent them.
  static List<ChatMessage> merge(
    List<ChatMessage> current,
    Iterable<ChatMessage> incoming,
  ) {
    final all = [...current];
    for (final m in incoming) {
      final at = all.indexWhere(
        (e) => e.id == m.id || (m.clientId != null && e.clientId == m.clientId),
      );
      if (at < 0) {
        all.add(m);
      } else {
        all[at] = m.withStatus(advance(all[at].status, m.status));
      }
    }
    final confirmed = [
      for (final m in all)
        if (!m.pending) m,
    ]..sort((a, b) => a.seq.compareTo(b.seq));
    return [
      ...confirmed,
      for (final m in all)
        if (m.pending) m,
    ];
  }

  /// A receipt for my message [messageId] covers my earlier messages too:
  /// reading the last one means the ones before it were read.
  static List<ChatMessage> receipt(
    List<ChatMessage> all,
    String messageId,
    DeliveryStatus status,
  ) {
    final target = all.where((m) => m.id == messageId).firstOrNull;
    if (target == null || target.pending) return all;
    return [
      for (final m in all)
        m.mine && !m.pending && m.seq <= target.seq
            ? m.withStatus(advance(m.status, status))
            : m,
    ];
  }

  /// The rows, newest first: runs of bubbles, a day line above each day,
  /// “New messages” above the first of [unread] incoming messages, system
  /// notices, and the typing dots at the very bottom.
  static List<ThreadItem> items(
    List<ChatMessage> messages, {
    required bool Function(DateTime a, DateTime b) sameDay,
    int unread = 0,
    bool typing = false,
  }) {
    final firstUnread = _firstUnread(messages, unread);
    bool joins(ChatMessage? a, ChatMessage? b) =>
        a != null &&
        b != null &&
        a.kind != MessageKind.system &&
        b.kind != MessageKind.system &&
        a.mine == b.mine &&
        b.id != firstUnread &&
        sameDay(a.sentAt, b.sentAt) &&
        b.sentAt.difference(a.sentAt).abs() < runGap;

    final rows = <ThreadItem>[];
    for (var i = 0; i < messages.length; i++) {
      final m = messages[i];
      final before = i > 0 ? messages[i - 1] : null;
      final after = i + 1 < messages.length ? messages[i + 1] : null;
      if (before == null || !sameDay(before.sentAt, m.sentAt)) {
        rows.add(ThreadDay(m.sentAt));
      }
      if (m.id == firstUnread) rows.add(ThreadNewMessages(unread));
      rows.add(
        m.kind == MessageKind.system
            ? ThreadNotice(m)
            : ThreadBubble(m, first: !joins(before, m), last: !joins(m, after)),
      );
    }
    if (typing) rows.add(const ThreadTyping());
    return rows.reversed.toList();
  }

  /// The id of the oldest of the last [unread] messages from the other
  /// side (or the oldest loaded one, if fewer are loaded).
  static String? _firstUnread(List<ChatMessage> messages, int unread) {
    if (unread <= 0) return null;
    String? found;
    var seen = 0;
    for (final m in messages.reversed) {
      if (m.mine || m.kind == MessageKind.system) continue;
      found = m.id;
      if (++seen == unread) break;
    }
    return found;
  }

  /// Direction from the first strong letter: Arabic or Hebrew reads right
  /// to left, Latin, Greek or Cyrillic left to right. Null when there is no
  /// letter (digits, emoji): keep the surrounding direction.
  static bool? isRtl(String text) {
    for (final r in text.runes) {
      if (_rtl(r)) return true;
      if (_ltr(r)) return false;
    }
    return null;
  }

  static bool _rtl(int r) =>
      (r >= 0x0590 && r <= 0x08FF && !_arabicDigit(r)) ||
      (r >= 0xFB1D && r <= 0xFDFF) ||
      (r >= 0xFE70 && r <= 0xFEFF);

  static bool _arabicDigit(int r) =>
      (r >= 0x0660 && r <= 0x0669) || (r >= 0x06F0 && r <= 0x06F9);

  static bool _ltr(int r) =>
      (r >= 0x41 && r <= 0x5A) ||
      (r >= 0x61 && r <= 0x7A) ||
      (r >= 0xC0 && r <= 0x024F && r != 0xD7 && r != 0xF7) ||
      (r >= 0x0370 && r <= 0x052F);
}

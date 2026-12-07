import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/core/contracts/learning_models.dart';

import 'chat_entities.dart';

/// The next lesson between the two people (the thread header chip).
class ChatLesson {
  const ChatLesson({required this.booking, required this.title});

  final Booking booking;

  /// “Tajweed · An-Nun as-sakinah”.
  final LocalizedText title;
}

class Conversation {
  const Conversation({
    required this.id,
    required this.peer,
    this.lastMessage,
    this.unread = 0,
    this.markedUnread = false,
    this.pinned = false,
    this.muted = false,
    this.presence = const Presence(),
    this.typing = false,
    this.nextLesson,
  });

  final String id;
  final ChatPerson peer;
  final ChatMessage? lastMessage;

  /// Messages from the other side not read yet.
  final int unread;

  /// Marked unread by hand (swipe), with nothing new.
  final bool markedUnread;
  final bool pinned;
  final bool muted;
  final Presence presence;

  /// The other side is typing now.
  final bool typing;

  /// The next booked lesson together, if any.
  final ChatLesson? nextLesson;

  bool get hasUnread => unread > 0 || markedUnread;

  Conversation copyWith({
    ChatMessage? lastMessage,
    int? unread,
    bool? markedUnread,
    bool? pinned,
    bool? muted,
    Presence? presence,
    bool? typing,
  }) => Conversation(
    id: id,
    peer: peer,
    lastMessage: lastMessage ?? this.lastMessage,
    unread: unread ?? this.unread,
    markedUnread: markedUnread ?? this.markedUnread,
    pinned: pinned ?? this.pinned,
    muted: muted ?? this.muted,
    presence: presence ?? this.presence,
    typing: typing ?? this.typing,
    nextLesson: nextLesson,
  );
}

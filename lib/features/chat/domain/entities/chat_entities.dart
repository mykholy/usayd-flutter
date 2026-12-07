import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/core/contracts/learning_models.dart';

/// What a message carries. Rich kinds render as cards (USYD-768).
enum MessageKind {
  text,
  voice,
  image,
  file,
  recitation,
  homework,
  quran,
  lesson,
  system,
}

/// Delivery of my own messages: clock, ✓, ✓✓, ✓✓ in brand, or failed.
enum DeliveryStatus { sending, sent, delivered, read, failed }

/// Inbox filter chips.
enum InboxFilter { all, unread, pinned }

/// The other side of a conversation.
class ChatPerson {
  const ChatPerson({required this.id, required this.name, this.role});

  final String id;
  final String name;

  /// “Tajweed teacher” · «معلّم التجويد»; null for learners.
  final LocalizedText? role;
}

/// Online now, or the last time the person was seen.
class Presence {
  const Presence({this.online = false, this.lastSeenAt});

  final bool online;
  final DateTime? lastSeenAt;
}

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.conversationId,
    required this.mine,
    required this.kind,
    required this.sentAt,
    required this.seq,
    this.text = '',
    this.duration,
    this.status = DeliveryStatus.sent,
    this.clientId,
  });

  /// The server id; for my unconfirmed messages, the [clientId].
  final String id;
  final String conversationId;

  /// Sent by the signed-in user.
  final bool mine;
  final MessageKind kind;
  final DateTime sentAt;

  /// Server order within the conversation.
  final int seq;

  /// The text, a caption or a card title.
  final String text;

  /// Voice notes and recitations.
  final Duration? duration;
  final DeliveryStatus status;

  /// My messages only: a local id the server echoes back, so a resend after
  /// a dropped connection is not delivered twice.
  final String? clientId;

  /// Mine and not confirmed by the server yet: no [seq] (`-1`).
  bool get pending => seq < 0;

  ChatMessage copyWith({
    String? id,
    int? seq,
    DateTime? sentAt,
    DeliveryStatus? status,
  }) => ChatMessage(
    id: id ?? this.id,
    conversationId: conversationId,
    mine: mine,
    kind: kind,
    sentAt: sentAt ?? this.sentAt,
    seq: seq ?? this.seq,
    text: text,
    duration: duration,
    status: status ?? this.status,
    clientId: clientId,
  );

  ChatMessage withStatus(DeliveryStatus value) => copyWith(status: value);
}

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

/// Realtime events (PROPOSED Socket.IO `/chat`, USYD-757).
sealed class ChatEvent {
  const ChatEvent(this.conversationId);

  final String conversationId;
}

/// `chat:message`.
final class MessageReceived extends ChatEvent {
  MessageReceived(this.message) : super(message.conversationId);

  final ChatMessage message;
}

/// `chat:delivered` / `chat:read` for my message [messageId].
final class MessageStatusChanged extends ChatEvent {
  const MessageStatusChanged(super.conversationId, this.messageId, this.status);

  final String messageId;
  final DeliveryStatus status;
}

/// `chat:typing`.
final class TypingChanged extends ChatEvent {
  const TypingChanged(super.conversationId, {required this.typing});

  final bool typing;
}

/// `presence:update`, delivered per conversation.
final class PresenceChanged extends ChatEvent {
  const PresenceChanged(super.conversationId, this.presence);

  final Presence presence;
}

/// `conversation:read`: I read up to [seq], here or on another device.
final class ConversationRead extends ChatEvent {
  const ConversationRead(super.conversationId, this.seq);

  final int seq;
}

import 'package:usayd_flutter/core/contracts/api_contract.dart';

import 'message_body.dart';
import 'message_extras.dart';

export 'conversation.dart';
export 'message_body.dart';
export 'message_extras.dart';

/// What a message carries. Rich kinds render as cards, with a
/// [MessageBody] for the details (USYD-768).
enum MessageKind {
  text,
  voice,
  image,
  video,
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
    this.quote,
    this.reactions = const {},
    this.myReaction,
    this.editedAt,
    this.deleted = false,
    this.body,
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

  /// Voice notes, recitations and videos.
  final Duration? duration;
  final DeliveryStatus status;

  /// My messages only: a local id the server echoes back, so a resend after
  /// a dropped connection is not delivered twice.
  final String? clientId;

  /// The message this one replies to (USYD-767).
  final MessageQuote? quote;

  /// How many people chose each reaction, me included.
  final Map<ChatReaction, int> reactions;

  /// My own reaction, if any: one per person.
  final ChatReaction? myReaction;

  /// When the sender last edited the text.
  final DateTime? editedAt;

  /// Deleted for everyone: only “This message was deleted” is left.
  final bool deleted;

  /// The details of a rich message (USYD-768).
  final MessageBody? body;

  /// Mine and not confirmed by the server yet: no [seq] (`-1`).
  bool get pending => seq < 0;

  bool get edited => editedAt != null;

  /// A changed copy. [noReaction] clears [myReaction], [noBody] the body.
  ChatMessage copyWith({
    String? id,
    int? seq,
    DateTime? sentAt,
    DeliveryStatus? status,
    String? text,
    DateTime? editedAt,
    bool? deleted,
    Map<ChatReaction, int>? reactions,
    ChatReaction? myReaction,
    bool noReaction = false,
    MessageBody? body,
    bool noBody = false,
  }) => ChatMessage(
    id: id ?? this.id,
    conversationId: conversationId,
    mine: mine,
    kind: kind,
    sentAt: sentAt ?? this.sentAt,
    seq: seq ?? this.seq,
    text: text ?? this.text,
    duration: duration,
    status: status ?? this.status,
    clientId: clientId,
    quote: quote,
    reactions: reactions ?? this.reactions,
    myReaction: noReaction ? null : myReaction ?? this.myReaction,
    editedAt: editedAt ?? this.editedAt,
    deleted: deleted ?? this.deleted,
    body: noBody ? null : body ?? this.body,
  );

  ChatMessage withStatus(DeliveryStatus value) => copyWith(status: value);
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

/// `message:updated`: the server's latest version of a message, after an
/// edit, a delete for everyone or a reaction (USYD-767).
final class MessageUpdated extends ChatEvent {
  MessageUpdated(this.message) : super(message.conversationId);

  final ChatMessage message;
}

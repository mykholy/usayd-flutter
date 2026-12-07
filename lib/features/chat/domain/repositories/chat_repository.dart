import 'package:usayd_flutter/core/contracts/api_contract.dart';

import '../entities/chat_entities.dart';
import '../entities/chat_thread.dart';

/// Learner–teacher chat (USYD-756). Every operation is PROPOSED in USYD-757
/// and runs only with `proposed_api_v1`; production has no chat yet.
abstract interface class ChatRepository {
  /// The signed-in user's conversations.
  @ProposedApi('USYD-757', 'get__api_v1_conversations')
  Future<List<Conversation>> conversations();

  /// One conversation (a thread opened from a link or a notification).
  @ProposedApi('USYD-757', 'get__api_v1_conversations_id')
  Future<Conversation> conversation(String conversationId);

  /// A page of history, oldest first: the latest page, or the page before
  /// [beforeSeq].
  @ProposedApi('USYD-757', 'get__api_v1_conversations_id_messages')
  Future<ThreadPage> messages(String conversationId, {int? beforeSeq});

  /// Live events (Socket.IO `/chat`). Listening connects; cancelling the
  /// last subscription disconnects.
  Stream<ChatEvent> get events;

  /// Whether the live connection is up: the current value first, then each
  /// change.
  Stream<bool> get connection;

  /// Sends my [draft] (`chat:send` with an acknowledgement) and returns it
  /// confirmed: server id, seq and time, status sent. Fails with
  /// `Failure.offline` when the connection is down.
  @ProposedApi('USYD-757', 'socket_chat_send')
  Future<ChatMessage> send(ChatMessage draft);

  /// Pin, mute or mark unread for this user only.
  @ProposedApi('USYD-757', 'patch__api_v1_conversations_id')
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  });

  /// Replaces the text of my message (USYD-767): it comes back marked
  /// edited. Only inside `MessageRules.editWindow`.
  @ProposedApi('USYD-757', 'patch__api_v1_conversations_id_messages_mid')
  Future<ChatMessage> editMessage(
    String conversationId,
    String messageId,
    String text,
  );

  /// Removes a message from my view, or for everyone (mine only, inside
  /// `MessageRules.deleteWindow`); the other side then gets
  /// `message:updated` with the deleted message.
  @ProposedApi('USYD-757', 'delete__api_v1_conversations_id_messages_mid')
  Future<void> deleteMessage(
    String conversationId,
    String messageId, {
    required bool everyone,
  });

  /// Sets my reaction (one per person; null removes it) and returns the
  /// message with the new counts.
  @ProposedApi('USYD-757', 'put__api_v1_conversations_id_messages_mid_reaction')
  Future<ChatMessage> react(
    String conversationId,
    String messageId,
    ChatReaction? reaction,
  );

  /// Reports the other side's message for review.
  @ProposedApi('USYD-757', 'post__api_v1_conversations_id_messages_mid_report')
  Future<void> reportMessage(String conversationId, String messageId);

  /// The learner marks homework from the chat done, or not done again
  /// (USYD-768), and gets the message back with the new state.
  @ProposedApi(
    'USYD-757',
    'patch__api_v1_conversations_id_messages_mid_homework',
  )
  Future<ChatMessage> markHomework(
    String conversationId,
    String messageId, {
    required bool done,
  });

  /// Uploads my [file] for a message of [kind] (USYD-768): asks for a
  /// presigned URL, puts the bytes there, and returns the upload's id for
  /// `chat:send`. The server refuses with 413 (too large), 415 (type not
  /// allowed) or 403 (this conversation may not receive media).
  @ProposedApi('USYD-757', 'post__api_v1_chat_uploads')
  Future<String> upload(
    String conversationId,
    MessageKind kind,
    AttachmentBody file,
  );

  /// Read receipt up to [seq] (`chat:read`).
  void markRead(String conversationId, int seq);

  /// Tells the other side I am typing, or stopped (`chat:typing`).
  void setTyping(String conversationId, {required bool typing});
}

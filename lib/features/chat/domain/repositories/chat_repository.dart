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

  /// Read receipt up to [seq] (`chat:read`).
  void markRead(String conversationId, int seq);

  /// Tells the other side I am typing, or stopped (`chat:typing`).
  void setTyping(String conversationId, {required bool typing});
}

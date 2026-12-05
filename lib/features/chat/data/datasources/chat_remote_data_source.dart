import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/entities/chat_thread.dart';

/// REST side of the chat (USYD-757, PROPOSED). Errors propagate unmapped;
/// the repository maps them to `Failure`.
abstract interface class ChatRemoteDataSource {
  @ProposedApi('USYD-757', 'get__api_v1_conversations')
  Future<List<Conversation>> conversations();

  @ProposedApi('USYD-757', 'get__api_v1_conversations_id')
  Future<Conversation> conversation(String conversationId);

  @ProposedApi('USYD-757', 'get__api_v1_conversations_id_messages')
  Future<ThreadPage> messages(String conversationId, {int? beforeSeq});

  @ProposedApi('USYD-757', 'patch__api_v1_conversations_id')
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  });

  /// USYD-767: the edited message, marked edited.
  @ProposedApi('USYD-757', 'patch__api_v1_conversations_id_messages_mid')
  Future<ChatMessage> editMessage(
    String conversationId,
    String messageId,
    String text,
  );

  /// USYD-767: for me only, or for everyone (`?scope=me|everyone`).
  @ProposedApi('USYD-757', 'delete__api_v1_conversations_id_messages_mid')
  Future<void> deleteMessage(
    String conversationId,
    String messageId, {
    required bool everyone,
  });

  /// USYD-767: sets my reaction (null removes it); the updated message.
  @ProposedApi('USYD-757', 'put__api_v1_conversations_id_messages_mid_reaction')
  Future<ChatMessage> react(
    String conversationId,
    String messageId,
    ChatReaction? reaction,
  );

  /// USYD-767: reports the other side's message for review.
  @ProposedApi('USYD-757', 'post__api_v1_conversations_id_messages_mid_report')
  Future<void> reportMessage(String conversationId, String messageId);

  /// USYD-768: the learner marks homework done or not; the updated message.
  @ProposedApi(
    'USYD-757',
    'patch__api_v1_conversations_id_messages_mid_homework',
  )
  Future<ChatMessage> markHomework(String c, String m, {required bool done});

  /// USYD-768: uploads my file through a presigned URL; the upload's id.
  @ProposedApi('USYD-757', 'post__api_v1_chat_uploads')
  Future<String> upload(String c, MessageKind kind, AttachmentBody file);
}

/// Live side of the chat: the PROPOSED Socket.IO namespace `/chat`
/// (docs/CHAT.md). Listening to [events] connects; cancelling the last
/// listener disconnects. The Socket.IO adapter arrives with USYD-757.
abstract interface class ChatRealtime {
  Stream<ChatEvent> get events;

  /// The socket is connected: the current value first, then each change.
  Stream<bool> get connection;

  /// Emits `chat:send` (with `replyToId` for a reply) and resolves with the
  /// acknowledged message.
  @ProposedApi('USYD-757', 'socket_chat_send')
  Future<ChatMessage> send(ChatMessage draft);

  /// Emits `chat:read` up to [seq].
  void markRead(String conversationId, int seq);

  /// Emits `chat:typing`.
  void setTyping(String conversationId, {required bool typing});
}

/// Production binding until USYD-757 is approved and integrated: every
/// call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingChatRemoteDataSource implements ChatRemoteDataSource {
  const PendingChatRemoteDataSource();

  @override
  Future<List<Conversation>> conversations() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<Conversation> conversation(String conversationId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ThreadPage> messages(String conversationId, {int? beforeSeq}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<ChatMessage> editMessage(String c, String m, String text) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> deleteMessage(String c, String m, {required bool everyone}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ChatMessage> react(String c, String m, ChatReaction? reaction) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> reportMessage(String c, String m) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ChatMessage> markHomework(String c, String m, {required bool done}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<String> upload(String c, MessageKind kind, AttachmentBody file) =>
      Future.error(const Failure.notIntegrated());
}

/// Production binding: no socket yet, so never connected, no events, and
/// nothing is sent.
class UnavailableChatRealtime implements ChatRealtime {
  const UnavailableChatRealtime();

  @override
  Stream<ChatEvent> get events => const Stream.empty();

  @override
  Stream<bool> get connection => Stream.value(false);

  @override
  Future<ChatMessage> send(ChatMessage draft) =>
      Future.error(const Failure.notIntegrated());

  @override
  void markRead(String conversationId, int seq) {}

  @override
  void setTyping(String conversationId, {required bool typing}) {}
}

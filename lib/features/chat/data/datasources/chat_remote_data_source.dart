import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';

import '../../domain/entities/chat_entities.dart';

/// REST side of the chat (USYD-757, PROPOSED). Errors propagate unmapped;
/// the repository maps them to `Failure`.
abstract interface class ChatRemoteDataSource {
  @ProposedApi('USYD-757', 'get__api_v1_conversations')
  Future<List<Conversation>> conversations();

  @ProposedApi('USYD-757', 'patch__api_v1_conversations_id')
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  });
}

/// Live side of the chat: the PROPOSED Socket.IO namespace `/chat`
/// (docs/CHAT.md). Listening to [events] connects; cancelling the last
/// listener disconnects. The Socket.IO adapter arrives with USYD-757.
abstract interface class ChatRealtime {
  Stream<ChatEvent> get events;

  /// Emits `chat:read` up to [seq].
  void markRead(String conversationId, int seq);
}

/// Production binding until USYD-757 is approved and integrated: every
/// call fails with `NOT_INTEGRATED` (no fabricated data).
class PendingChatRemoteDataSource implements ChatRemoteDataSource {
  const PendingChatRemoteDataSource();

  @override
  Future<List<Conversation>> conversations() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  }) => Future.error(const Failure.notIntegrated());
}

/// Production binding: no socket yet, so no events and nothing is sent.
class UnavailableChatRealtime implements ChatRealtime {
  const UnavailableChatRealtime();

  @override
  Stream<ChatEvent> get events => const Stream.empty();

  @override
  void markRead(String conversationId, int seq) {}
}

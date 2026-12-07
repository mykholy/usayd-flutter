import 'package:usayd_flutter/core/contracts/api_contract.dart';

import '../entities/chat_entities.dart';

/// Learner–teacher chat (USYD-756). Every operation is PROPOSED in USYD-757
/// and runs only with `proposed_api_v1`; production has no chat yet.
abstract interface class ChatRepository {
  /// The signed-in user's conversations.
  @ProposedApi('USYD-757', 'get__api_v1_conversations')
  Future<List<Conversation>> conversations();

  /// Live events (Socket.IO `/chat`). Listening connects; cancelling the
  /// last subscription disconnects.
  Stream<ChatEvent> get events;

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
}

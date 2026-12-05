import 'package:usayd_flutter/core/network/failure_mapper.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/repositories/chat_repository.dart';
import '../datasources/chat_remote_data_source.dart';

/// [ChatRepository] over the REST source and the realtime port.
class ChatRepositoryImpl implements ChatRepository {
  const ChatRepositoryImpl(this._remote, this._realtime);

  final ChatRemoteDataSource _remote;
  final ChatRealtime _realtime;

  @override
  Future<List<Conversation>> conversations() =>
      guardFailure(_remote.conversations);

  @override
  Stream<ChatEvent> get events => _realtime.events;

  @override
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  }) => guardFailure(
    () => _remote.updateConversation(
      conversationId,
      pinned: pinned,
      muted: muted,
      markedUnread: markedUnread,
    ),
  );

  @override
  void markRead(String conversationId, int seq) =>
      _realtime.markRead(conversationId, seq);
}

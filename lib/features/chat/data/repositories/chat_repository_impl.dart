import 'package:usayd_flutter/core/network/failure_mapper.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/entities/chat_thread.dart';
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
  Future<Conversation> conversation(String conversationId) =>
      guardFailure(() => _remote.conversation(conversationId));

  @override
  Future<ThreadPage> messages(String conversationId, {int? beforeSeq}) =>
      guardFailure(
        () => _remote.messages(conversationId, beforeSeq: beforeSeq),
      );

  @override
  Stream<ChatEvent> get events => _realtime.events;

  @override
  Stream<bool> get connection => _realtime.connection;

  @override
  Future<ChatMessage> send(ChatMessage draft) =>
      guardFailure(() => _realtime.send(draft));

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

  @override
  void setTyping(String conversationId, {required bool typing}) =>
      _realtime.setTyping(conversationId, typing: typing);
}

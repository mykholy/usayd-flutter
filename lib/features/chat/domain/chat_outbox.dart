import 'dart:async';

import 'package:usayd_flutter/core/common/models/failure.dart';

import 'entities/chat_entities.dart';
import 'repositories/chat_repository.dart';

/// My messages on their way out (USYD-766).
///
/// A message written offline waits here, shown with a clock, and goes out
/// in order as soon as the live connection is back. The outbox lives for
/// the app session, so leaving the thread does not drop what is queued. A
/// message the server refuses turns failed and waits for Retry.
///
/// A photo, a video, a file or my voice note (USYD-768) is uploaded first,
/// then sent with its upload's id; a retry after a failed send does not
/// upload again.
class ChatOutbox {
  ChatOutbox(this._repository);

  final ChatRepository _repository;

  /// Sending or failed, oldest first.
  final _queue = <ChatMessage>[];
  final _updates = StreamController<ChatMessage>.broadcast();
  StreamSubscription<bool>? _link;
  bool _online = false;
  bool _flushing = false;
  int _drafts = 0;

  /// Each change to a queued message: queued, confirmed (with its server id
  /// and seq), failed, or sending again.
  Stream<ChatMessage> get updates => _updates.stream;

  /// What waits for [conversationId], oldest first.
  List<ChatMessage> pending(String conversationId) => [
    for (final m in _queue)
      if (m.conversationId == conversationId) m,
  ];

  /// A message from me, ready for [enqueue]: text, or a photo, a video, a
  /// file or a voice note ([kind] with [body] and [duration]); [quote]
  /// makes it a reply.
  ChatMessage draft(
    String conversationId,
    String text,
    DateTime nowUtc, {
    MessageQuote? quote,
    MessageKind kind = MessageKind.text,
    MessageBody? body,
    Duration? duration,
  }) {
    final clientId = 'local-${nowUtc.microsecondsSinceEpoch}-${_drafts++}';
    return ChatMessage(
      id: clientId,
      clientId: clientId,
      conversationId: conversationId,
      mine: true,
      kind: kind,
      sentAt: nowUtc,
      seq: -1,
      text: text,
      status: DeliveryStatus.sending,
      quote: quote,
      body: body,
      duration: duration,
    );
  }

  void enqueue(ChatMessage draft) {
    if (_updates.isClosed) return;
    _queue.add(draft);
    _updates.add(draft);
    _link ??= _repository.connection.listen(_onLink);
    unawaited(_flush());
  }

  /// Sends a failed message again.
  void retry(String clientId) {
    final at = _queue.indexWhere((m) => m.clientId == clientId);
    if (at < 0 || _queue[at].status != DeliveryStatus.failed) return;
    _replace(at, _queue[at].withStatus(DeliveryStatus.sending));
    unawaited(_flush());
  }

  /// Drops a failed message: deleted before it ever reached the server.
  /// One still sending may be on the wire already, so it stays.
  bool discard(String clientId) {
    final at = _queue.indexWhere(
      (m) => m.clientId == clientId && m.status == DeliveryStatus.failed,
    );
    if (at < 0) return false;
    _queue.removeAt(at);
    return true;
  }

  void _onLink(bool online) {
    _online = online;
    if (online) unawaited(_flush());
  }

  Future<void> _flush() async {
    if (_flushing || !_online) return;
    _flushing = true;
    try {
      while (_online && !_updates.isClosed) {
        final draft = _queue
            .where((m) => m.status == DeliveryStatus.sending)
            .firstOrNull;
        if (draft == null) break;
        try {
          final sent = await _repository.send(await _uploaded(draft));
          _queue.removeWhere((m) => m.clientId == draft.clientId);
          if (!_updates.isClosed) _updates.add(sent);
        } on Failure catch (f) {
          // No connection: it stays queued for the next connection.
          if (f.kind == FailureKind.offline) break;
          final at = _queue.indexWhere((m) => m.clientId == draft.clientId);
          // The queued copy keeps an upload that went through.
          if (at >= 0) {
            _replace(at, _queue[at].withStatus(DeliveryStatus.failed));
          }
        }
      }
    } finally {
      _flushing = false;
    }
  }

  /// [draft] with its file uploaded (kept in the queue for a retry), or
  /// as it is when it has no file to upload.
  Future<ChatMessage> _uploaded(ChatMessage draft) async {
    final body = draft.body;
    final file = switch (body) {
      AttachmentBody() => body,
      AudioBody(:final file) => file,
      _ => null,
    };
    if (file == null || file.uploadId != null) return draft;
    final id = await _repository.upload(draft.conversationId, draft.kind, file);
    final up = file.uploaded(id);
    final next = draft.copyWith(
      body: body is AudioBody ? body.withFile(up) : up,
    );
    final at = _queue.indexWhere((m) => m.clientId == draft.clientId);
    if (at >= 0) _queue[at] = next;
    return next;
  }

  void _replace(int at, ChatMessage next) {
    _queue[at] = next;
    if (!_updates.isClosed) _updates.add(next);
  }

  /// Stops listening to the connection. It does not wait for the socket
  /// stream to wind down, which may never happen once its zone is gone
  /// (an app reset between tests, for one).
  Future<void> close() async {
    if (_updates.isClosed) return;
    final link = _link;
    _link = null;
    unawaited(_updates.close());
    unawaited(link?.cancel());
  }
}

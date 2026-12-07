import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';

import '../../domain/chat_media_picker.dart';
import '../../domain/chat_outbox.dart';
import '../../domain/chat_recorder.dart';
import '../../domain/entities/chat_entities.dart';
import '../../domain/entities/chat_thread.dart';
import '../../domain/message_rules.dart';
import '../../domain/repositories/chat_repository.dart';
import '../../domain/thread_rules.dart';

part 'thread_actions.dart';

/// UX-CHAT-002 · thread (USYD-766). Loads the conversation and its latest
/// page, then follows live events, my outbox and the connection until
/// disposed. An open thread reads what arrives. The actions on one message
/// (USYD-767) are in [ThreadActions].
class ThreadViewModel {
  ThreadViewModel({
    required ChatRepository repository,
    required ChatOutbox outbox,
    required Clock clock,
  }) : _repository = repository,
       _outbox = outbox,
       _clock = clock;

  /// Typing stops after this long without a change in the composer.
  static const typingIdle = Duration(seconds: 4);

  /// After an older page fails, it is not asked for again before this.
  static const olderRetryAfter = Duration(seconds: 3);

  final ChatRepository _repository;
  final ChatOutbox _outbox;
  final Clock _clock;

  final GenericCubit<ChatThread?> thread = GenericCubit(null);

  String? _id;
  bool _online = true;
  bool _typing = false;
  bool _isDisposed = false;
  Timer? _typingIdle;
  DateTime? _olderFailedAt;
  StreamSubscription<ChatEvent>? _live;
  StreamSubscription<ChatMessage>? _out;
  StreamSubscription<bool>? _link;

  DateTime now() => _clock.nowUtc();

  Future<void> load(String conversationId) async {
    _id = conversationId;
    _link ??= _repository.connection.listen(_onLink);
    final loaded = await thread.load(() async {
      final c = await _repository.conversation(conversationId);
      final page = await _repository.messages(conversationId);
      return ChatThread(
        conversation: c.copyWith(unread: 0, markedUnread: false),
        messages: ThreadRules.merge(
          page.messages,
          _outbox.pending(conversationId),
        ),
        hasMore: page.hasMore,
        unreadAtOpen: c.unread,
        online: _online,
      );
    });
    if (!loaded || _isDisposed) return;
    _readAll();
    _live ??= _repository.events
        .where((e) => e.conversationId == conversationId)
        .listen(_onEvent);
    _out ??= _outbox.updates
        .where((m) => m.conversationId == conversationId)
        .listen((m) => _update((t) => t.copyWith(messages: _merge(t, m))));
  }

  /// The page before the oldest loaded message, when scrolled to the top.
  Future<void> loadOlder() async {
    final t = thread.state.data;
    final oldest = t?.messages.where((m) => !m.pending).firstOrNull;
    if (t == null || oldest == null || !t.hasMore || t.loadingOlder) return;
    final failed = _olderFailedAt;
    if (failed != null && now().difference(failed) < olderRetryAfter) return;
    _update((t) => t.copyWith(loadingOlder: true));
    try {
      final page = await _repository.messages(
        t.conversation.id,
        beforeSeq: oldest.seq,
      );
      _update(
        (t) => t.copyWith(
          messages: ThreadRules.merge(t.messages, page.messages),
          hasMore: page.hasMore,
          loadingOlder: false,
        ),
      );
      _olderFailedAt = null;
    } on Failure {
      // Scrolling to the top again retries, after a pause.
      _olderFailedAt = now();
      _update((t) => t.copyWith(loadingOlder: false));
    }
  }

  /// The composer changed. Typing starts with the first letter and stops
  /// after [typingIdle] without a change, when the text is cleared, or on
  /// send.
  void composing(String text) {
    final id = _id;
    if (id == null) return;
    if (text.trim().isEmpty) return _stopTyping();
    if (!_typing) {
      _typing = true;
      _repository.setTyping(id, typing: true);
    }
    _typingIdle?.cancel();
    _typingIdle = Timer(typingIdle, _stopTyping);
  }

  /// Sends [text] now, or queues it until the connection is back. While
  /// replying it carries the quote; while editing it saves the edit.
  void send(String text) {
    final t = thread.state.data;
    final body = text.trim();
    if (t == null || body.isEmpty) return;
    _stopTyping();
    if (t.editing != null) return unawaited(saveEdit(body));
    final reply = t.replyTo;
    final draft = _outbox.draft(
      t.conversation.id,
      body,
      now(),
      quote: reply == null ? null : MessageQuote.of(reply),
    );
    _update((t) => t.withTarget().copyWith(messages: _merge(t, draft)));
    _outbox.enqueue(draft);
  }

  /// Sends a failed message again.
  void retry(ChatMessage message) {
    final clientId = message.clientId;
    if (clientId != null) _outbox.retry(clientId);
  }

  /// Pin from the thread menu; rolled back if the server refuses.
  Future<void> togglePin() async {
    final c = thread.state.data?.conversation;
    if (c == null) return;
    _setConversation((x) => x.copyWith(pinned: !c.pinned));
    try {
      await _repository.updateConversation(c.id, pinned: !c.pinned);
    } on Failure {
      _setConversation((x) => x.copyWith(pinned: c.pinned));
    }
  }

  /// Mute from the thread menu; rolled back if the server refuses.
  Future<void> toggleMute() async {
    final c = thread.state.data?.conversation;
    if (c == null) return;
    _setConversation((x) => x.copyWith(muted: !c.muted));
    try {
      await _repository.updateConversation(c.id, muted: !c.muted);
    } on Failure {
      _setConversation((x) => x.copyWith(muted: c.muted));
    }
  }

  void _setConversation(Conversation Function(Conversation c) change) =>
      _update((t) => t.copyWith(conversation: change(t.conversation)));

  List<ChatMessage> _merge(ChatThread t, ChatMessage m) =>
      ThreadRules.merge(t.messages, [m]);

  void _onEvent(ChatEvent event) {
    _update(
      (t) => switch (event) {
        MessageReceived(:final message) => t.copyWith(
          messages: _merge(t, message),
          conversation: t.conversation.copyWith(
            lastMessage: message,
            typing: message.mine ? null : false,
          ),
        ),
        MessageStatusChanged(:final messageId, :final status) => t.copyWith(
          messages: ThreadRules.receipt(t.messages, messageId, status),
        ),
        TypingChanged(:final typing) => t.copyWith(
          conversation: t.conversation.copyWith(typing: typing),
        ),
        PresenceChanged(:final presence) => t.copyWith(
          conversation: t.conversation.copyWith(presence: presence),
        ),
        ConversationRead() => t,
        MessageUpdated(:final message) => _applyUpdate(t, message),
      },
    );
    // The thread is open: what arrives is read.
    if (event case MessageReceived(:final message) when !message.mine) {
      _repository.markRead(event.conversationId, message.seq);
    }
  }

  void _onLink(bool online) {
    _online = online;
    _update((t) => t.copyWith(online: online));
  }

  /// The receipt up to the newest message from the other side, when the
  /// thread opened with unread messages.
  void _readAll() {
    final t = thread.state.data;
    if (t == null || t.unreadAtOpen == 0) return;
    final theirs = t.messages.where((m) => !m.mine && !m.pending);
    if (theirs.isEmpty) return;
    _repository.markRead(t.conversation.id, theirs.last.seq);
  }

  void _update(ChatThread Function(ChatThread t) change) {
    final t = thread.state.data;
    if (t == null || _isDisposed) return;
    thread.onUpdateData(change(t));
  }

  void _stopTyping() {
    _typingIdle?.cancel();
    final id = _id;
    if (!_typing || id == null) return;
    _typing = false;
    _repository.setTyping(id, typing: false);
  }

  void dispose() {
    if (_isDisposed) return;
    _stopTyping();
    _isDisposed = true;
    unawaited(_live?.cancel());
    unawaited(_out?.cancel());
    unawaited(_link?.cancel());
    thread.close();
  }
}

import 'dart:async';

import '../../core/common/clock.dart';
import '../../core/common/models/failure.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/domain/entities/chat_entities.dart';
import '../../features/chat/domain/entities/chat_thread.dart';
import '../../features/chat/domain/inbox_rules.dart';
import '../../features/chat/domain/thread_rules.dart';
import 'fixture_chat_actions.dart';
import 'fixture_chat_peer.dart';
import 'fixture_chat_samples.dart';
import 'fixture_chat_threads.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// The simulated socket's link: up or down now, and its changes. Dev
/// builds follow the app connection; tests stay connected.
typedef ChatLink = ({bool Function() online, Stream<bool> Function() changes});

/// SAMPLE chat for dev builds and tests (USYD-765…767): conversations and
/// threads in memory for the app session, a simulated peer
/// ([SampleChatPeer]) and the message actions ([SampleChatActions]). The
/// peer plays only while someone listens to [events]; every timer stops
/// when the last listener leaves, and the script resumes where it stopped.
class FixtureChatDataSource implements ChatRemoteDataSource, ChatRealtime {
  FixtureChatDataSource(
    this._scenario,
    this._clock, {
    required this.role,
    ChatLink? link,
  }) : _link = link ?? (online: () => true, changes: Stream<bool>.empty);

  final FixtureScenario _scenario;
  final Clock _clock;
  final ChatLink _link;

  /// The signed-in role (`teacher` or `learner`).
  final String Function() role;

  bool get _teacher => role() == 'teacher';

  List<Conversation>? _all;
  final _threads = <String, List<ChatMessage>>{};
  bool? _forTeacher;
  int _played = 0;
  Timer? _scriptTimer;
  late final _peer = SampleChatPeer(
    emit: _emit,
    now: _clock.nowUtc,
    teacher: () => _teacher,
  );

  late final actions = SampleChatActions(
    scenario: _scenario,
    now: _clock.nowUtc,
    thread: _thread,
    hide: (c, id) => _threads[c] = [..._thread(c).where((m) => m.id != id)],
    emit: _emit,
  );

  /// Sent read receipts and typing signals, newest last (tests).
  final readReceipts = <(String, int)>[];
  final typingSent = <(String, bool)>[];

  late final _hub = StreamController<ChatEvent>.broadcast(
    onListen: _play,
    onCancel: _pause,
  );

  List<Conversation> get _current {
    if (_all == null || _forTeacher != _teacher) {
      _forTeacher = _teacher;
      _played = 0;
      _threads.clear();
      final now = _clock.nowUtc();
      final time = FixtureTime(_clock);
      _all = sampleConversations(
        now,
        teacher: _teacher,
        lessonAt: _scenario.lessonNow ? time.startingSoon() : time.todayUtc(16),
      );
    }
    return _all!;
  }

  List<ChatMessage> _thread(String id) {
    final all = _current;
    return _threads[id] ??= [
      for (final c in all)
        if (c.id == id) ...sampleThread(c, _clock.nowUtc(), teacher: _teacher),
    ];
  }

  @override
  Future<List<Conversation>> conversations() => _scenario.run(
    () => List.of(_current),
    empty: () => const [],
    errorCode: 'CONVERSATIONS_UNAVAILABLE',
  );

  @override
  Future<Conversation> conversation(String conversationId) => _scenario.run(
    () => _current.firstWhere(
      (c) => c.id == conversationId,
      orElse: () => throw const Failure('CONVERSATION_NOT_FOUND', code: 404),
    ),
    errorCode: 'CONVERSATION_UNAVAILABLE',
  );

  @override
  Future<ThreadPage> messages(String conversationId, {int? beforeSeq}) =>
      _scenario.run(
        () {
          final older = [
            for (final m in _thread(conversationId))
              if (beforeSeq == null || m.seq < beforeSeq) m,
          ];
          final extra = older.length - ThreadRules.pageSize;
          final from = extra > 0 ? extra : 0;
          return ThreadPage(messages: older.sublist(from), hasMore: from > 0);
        },
        empty: () => const ThreadPage(messages: [], hasMore: false),
        errorCode: 'MESSAGES_UNAVAILABLE',
      );

  @override
  Future<void> updateConversation(
    String conversationId, {
    bool? pinned,
    bool? muted,
    bool? markedUnread,
  }) => _scenario.run(() {
    _all = [
      for (final c in _current)
        c.id == conversationId
            ? c.copyWith(
                pinned: pinned,
                muted: muted,
                markedUnread: markedUnread,
                unread: markedUnread == false ? 0 : null,
              )
            : c,
    ];
  }, errorCode: 'CONVERSATION_UPDATE_FAILED');

  @override
  Future<ChatMessage> editMessage(String c, String m, String text) =>
      actions.edit(c, m, text);

  @override
  Future<void> deleteMessage(String c, String m, {required bool everyone}) =>
      actions.delete(c, m, everyone: everyone);

  @override
  Future<ChatMessage> react(String c, String m, ChatReaction? reaction) =>
      actions.react(c, m, reaction);

  @override
  Future<void> reportMessage(String c, String m) => actions.report(c, m);

  @override
  void markRead(String conversationId, int seq) {
    readReceipts.add((conversationId, seq));
    _emit(ConversationRead(conversationId, seq)); // To my other screens.
  }

  @override
  void setTyping(String conversationId, {required bool typing}) =>
      typingSent.add((conversationId, typing));

  @override
  Stream<bool> get connection async* {
    yield _link.online();
    yield* _link.changes();
  }

  @override
  Stream<ChatEvent> get events => _hub.stream;

  @override
  Future<ChatMessage> send(ChatMessage draft) async {
    if (!_link.online()) throw const Failure.offline();
    return _scenario.run(() {
      final thread = _thread(draft.conversationId);
      final known = thread.where((m) => m.clientId == draft.clientId);
      if (known.isNotEmpty) return known.first; // A resend: no duplicate.
      final sent = draft.copyWith(
        id: 'm-${draft.clientId}',
        seq: _nextSeq(draft.conversationId),
        sentAt: _clock.nowUtc(),
        status: DeliveryStatus.sent,
      );
      _emit(MessageReceived(sent)); // The echo to my other screens.
      if (_hub.hasListener) _peer.answer(sent);
      return sent;
    }, errorCode: 'MESSAGE_NOT_SENT');
  }

  int _nextSeq(String conversationId) {
    final thread = _thread(conversationId);
    return thread.isEmpty ? 1 : thread.last.seq + 1;
  }

  /// Applies [event] to the stored conversations and threads.
  ChatEvent _record(ChatEvent event) {
    final id = event.conversationId;
    final recorded = switch (event) {
      MessageReceived(:final message) when message.seq <= 0 => MessageReceived(
        message.copyWith(seq: _nextSeq(id)),
      ),
      _ => event,
    };
    switch (recorded) {
      case MessageReceived(:final message) || MessageUpdated(:final message):
        _threads[id] = ThreadRules.merge(_thread(id), [message]);
      case MessageStatusChanged(:final messageId, :final status):
        _threads[id] = ThreadRules.receipt(_thread(id), messageId, status);
      case TypingChanged() || PresenceChanged() || ConversationRead():
        break;
    }
    _all = InboxRules.apply(_current, recorded);
    return recorded;
  }

  void _emit(ChatEvent event) {
    final recorded = _record(event);
    if (_hub.hasListener) _hub.add(recorded);
  }

  void _play() {
    _current; // Settles the role (and its sample state) before playing.
    if (_scenario.value != FixtureState.data) return;
    final script = sampleChatScript(_clock.nowUtc, teacher: _teacher);
    void next() {
      if (_played >= script.length) return;
      _scriptTimer = Timer(script[_played].after, () {
        _emit(script[_played++].event());
        next();
      });
    }

    next();
  }

  void _pause() {
    _scriptTimer?.cancel();
    _peer.stop();
  }
}

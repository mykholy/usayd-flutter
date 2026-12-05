import 'dart:async';

import '../../core/common/clock.dart';
import '../../features/chat/data/datasources/chat_remote_data_source.dart';
import '../../features/chat/domain/entities/chat_entities.dart';
import '../../features/chat/domain/inbox_rules.dart';
import 'fixture_chat_samples.dart';
import 'fixture_scenario.dart';

/// SAMPLE chat for dev builds and tests (USYD-765): conversations kept in
/// memory plus a simulated realtime peer.
///
/// The script plays while someone listens to [events] and resumes where it
/// stopped on the next listen, so every timer is cancelled when the inbox
/// closes. Pin, mute and read changes stay for the app session.
class FixtureChatDataSource implements ChatRemoteDataSource, ChatRealtime {
  FixtureChatDataSource(this._scenario, this._clock, {required this.role});

  final FixtureScenario _scenario;
  final Clock _clock;

  /// The signed-in role (`teacher` or `learner`).
  final String Function() role;

  bool get _teacher => role() == 'teacher';

  List<Conversation>? _all;
  bool? _forTeacher;
  int _played = 0;

  /// Sent read receipts, newest last (tests).
  final readReceipts = <(String, int)>[];

  List<Conversation> get _current {
    if (_all == null || _forTeacher != _teacher) {
      _forTeacher = _teacher;
      _played = 0;
      _all = sampleConversations(_clock.nowUtc(), teacher: _teacher);
    }
    return _all!;
  }

  @override
  Future<List<Conversation>> conversations() => _scenario.run(
    () => List.of(_current),
    empty: () => const [],
    errorCode: 'CONVERSATIONS_UNAVAILABLE',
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
  void markRead(String conversationId, int seq) {
    readReceipts.add((conversationId, seq));
    _all = [
      for (final c in _current)
        c.id == conversationId ? c.copyWith(unread: 0, markedUnread: false) : c,
    ];
  }

  @override
  Stream<ChatEvent> get events {
    Timer? timer;
    late final StreamController<ChatEvent> out;
    _current; // Settles the role (and its sample state) before playing.
    final script = sampleChatScript(_clock.nowUtc, teacher: _teacher);
    void next() {
      if (_played >= script.length) return;
      timer = Timer(script[_played].after, () {
        final base = _current;
        final event = script[_played++].event();
        _all = InboxRules.apply(base, event);
        out.add(event);
        next();
      });
    }

    out = StreamController<ChatEvent>(
      onListen: () {
        if (_scenario.value == FixtureState.data) next();
      },
      onCancel: () => timer?.cancel(),
    );
    return out.stream;
  }
}

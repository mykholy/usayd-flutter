import 'dart:async';

import '../../features/chat/domain/entities/chat_entities.dart';
import 'fixture_chat_threads.dart';

/// The simulated other side of a thread (USYD-766). When I send, it
/// receives my message after 1 s, reads it after 2.5 s, starts typing, and
/// answers after 5.5 s. [stop] cancels whatever is still scheduled.
class SampleChatPeer {
  SampleChatPeer({
    required this.emit,
    required this.now,
    required this.teacher,
  });

  final void Function(ChatEvent event) emit;
  final DateTime Function() now;

  /// The signed-in user is a teacher, so the peer is a learner.
  final bool Function() teacher;

  final _timers = <Timer>{};
  int _answered = 0;

  void answer(ChatMessage mine) {
    final id = mine.conversationId;
    final n = _answered++;
    _later(const Duration(seconds: 1), () {
      emit(MessageStatusChanged(id, mine.id, DeliveryStatus.delivered));
    });
    _later(const Duration(milliseconds: 2500), () {
      emit(MessageStatusChanged(id, mine.id, DeliveryStatus.read));
      emit(TypingChanged(id, typing: true));
    });
    _later(const Duration(milliseconds: 5500), () {
      emit(
        MessageReceived(
          ChatMessage(
            id: '$id-reply-$n',
            conversationId: id,
            mine: false,
            kind: MessageKind.text,
            sentAt: now(),
            seq: 0,
            text: sampleReply(id, n, teacher: teacher()),
          ),
        ),
      );
    });
  }

  void _later(Duration after, void Function() run) {
    late final Timer timer;
    timer = Timer(after, () {
      _timers.remove(timer);
      run();
    });
    _timers.add(timer);
  }

  void stop() {
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }
}

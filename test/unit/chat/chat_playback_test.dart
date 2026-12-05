import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_playback.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_playback_unavailable.dart';
import 'package:usayd_flutter/features/chat/domain/chat_playback.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/message_rules.dart';

ChatMessage _note(
  String id, {
  int seconds = 10,
  MessageKind kind = MessageKind.voice,
  bool deleted = false,
}) => ChatMessage(
  id: id,
  conversationId: 'c',
  mine: true,
  kind: kind,
  sentAt: DateTime.utc(2026, 12, 1),
  seq: 1,
  text: '',
  duration: Duration(seconds: seconds),
  deleted: deleted,
);

void main() {
  test('only voice notes and recitations with a length play', () {
    expect(MessageRules.playable(_note('a')), isTrue);
    expect(
      MessageRules.playable(_note('a', kind: MessageKind.recitation)),
      isTrue,
    );
    expect(MessageRules.playable(_note('a', seconds: 0)), isFalse);
    expect(MessageRules.playable(_note('a', deleted: true)), isFalse);
    expect(MessageRules.playable(_note('a', kind: MessageKind.video)), isFalse);
  });

  test('another message sees the player at rest, at the same speed', () {
    const s = PlaybackState(
      messageId: 'a',
      position: Duration(seconds: 4),
      playing: true,
      speed: 1.5,
    );
    expect(s.of(_note('a')), same(s));
    expect(s.of(_note('b')), const PlaybackState(speed: 1.5));
    expect(s.progress(const Duration(seconds: 8)), 0.5);
    expect(s.progress(const Duration(seconds: 2)), 1, reason: 'clamped');
    expect(s.progress(Duration.zero), 0);
  });

  test('the dev player plays, pauses, resumes, speeds up and ends', () {
    fakeAsync((time) {
      final player = FixtureChatPlayback();
      final a = _note('a');
      player.play(a);
      time.elapse(const Duration(seconds: 2));
      expect(player.state.position, const Duration(seconds: 2));
      expect(player.state.playing, isTrue);

      player.pause();
      time.elapse(const Duration(seconds: 3));
      expect(player.state.position, const Duration(seconds: 2));
      expect(player.state.playing, isFalse);

      player
        ..cycleSpeed()
        ..play(a);
      expect(player.state.speed, 1.5);
      time.elapse(const Duration(seconds: 2));
      expect(player.state.position, const Duration(seconds: 5));

      time.elapse(const Duration(seconds: 10));
      expect(
        player.state,
        const PlaybackState(speed: 1.5),
        reason: 'back to rest at the end, keeping the speed',
      );
    });
  });

  test('playing another message stops the first; seek moves either', () {
    fakeAsync((time) {
      final player = FixtureChatPlayback();
      final a = _note('a');
      final b = _note('b', seconds: 20);
      player.play(a);
      time.elapse(const Duration(seconds: 1));
      player.seek(b, 0.5);
      expect(player.state.messageId, 'b');
      expect(player.state.position, const Duration(seconds: 10));
      expect(player.state.playing, isFalse, reason: 'a stopped, b waits');
      time.elapse(const Duration(seconds: 1));
      expect(player.state.position, const Duration(seconds: 10));

      player.play(b);
      time.elapse(const Duration(seconds: 1));
      expect(player.state.position, const Duration(seconds: 11));
      player.seek(b, 0.25);
      expect(player.state.position, const Duration(seconds: 5));
      expect(player.state.playing, isTrue);

      player
        ..cycleSpeed()
        ..cycleSpeed()
        ..cycleSpeed();
      expect(player.state.speed, 1, reason: 'the speeds go round');
      player.stop();
      expect(player.state, const PlaybackState());
      time.elapse(const Duration(seconds: 5));
      expect(time.pendingTimers, isEmpty);
    });
  });

  test('production has no player yet: play fails as not integrated', () {
    const player = UnavailableChatPlayback();
    expect(
      player.play(_note('a')),
      throwsA(
        isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
      ),
    );
  });
}

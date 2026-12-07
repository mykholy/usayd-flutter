import 'package:usayd_flutter/core/common/models/failure.dart';

import '../../domain/chat_playback.dart';
import '../../domain/entities/chat_entities.dart';

/// Production until the audio package and the signed media URLs are
/// approved (USYD-757, USYD-768): nothing plays, and [play] fails with
/// NOT_INTEGRATED so the thread can say so.
class UnavailableChatPlayback implements ChatPlayback {
  const UnavailableChatPlayback();

  @override
  PlaybackState get state => const PlaybackState();

  @override
  Stream<PlaybackState> get changes => const Stream.empty();

  @override
  Future<void> play(ChatMessage m) =>
      Future.error(const Failure.notIntegrated());

  @override
  void pause() {}

  @override
  void seek(ChatMessage m, double fraction) {}

  @override
  void cycleSpeed() {}

  @override
  void stop() {}
}
